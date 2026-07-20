import cpu_ex_pkg::*;
import cpu_mem_pkg::*;

module mem_stage (
    input  wire        clk,
    input  wire        rst,

    input  logic       ex_mem_valid_i,
    input  logic       request_enable_i,
    input  logic       store_enable_i,

    input  ex_mem_data_t data_i,
    input  ex_mem_ctrl_t ctrl_i,

    input  logic        early_lookup_valid_i,
    input  logic [31:0] early_lookup_addr_i,
    output logic        early_lookup_hit_o,
    output logic [31:0] early_lookup_rdata_o,
 
    output mem_wb_data_t data_o,
    output mem_wb_ctrl_t ctrl_o,

    output wire [31:0] perip_addr_o,
    output reg  [31:0] perip_wdata_o,
    output wire        perip_wen_o,
    output logic [3:0] perip_wea_o,
    input  wire [31:0] perip_rdata_i,

    output logic        dram_req_valid_o,
    output logic [31:0] dram_req_addr_o,
    output logic        dram_req_write_o,
    output logic [31:0] dram_req_wdata_o,
    output logic [3:0]  dram_req_be_o,
    input  logic        dram_req_ready_i,
    input  logic        dram_rsp_valid_i,
    input  logic [31:0] dram_rsp_rdata_i,

    output logic        dcache_load_hit_o,
    output logic        dcache_load_miss_o,
    output logic        dcache_store_hit_o,
    output logic        dcache_store_miss_o,
    output logic        dcache_refill_wait_o,

    output logic        load_fwd_valid_o,
    output logic [31:0] load_fwd_data_o,

    output wire        mem_stall_o
);
    localparam logic [31:0] IROM_ADDR_START = 32'h8000_0000;
    localparam logic [31:0] IROM_ADDR_END   = 32'h8000_4000;
    localparam logic [31:0] DRAM_ADDR_START = 32'h8010_0000;
    localparam logic [17:0] IROM_ADDR_TAG   = IROM_ADDR_START[31:14];
    localparam logic [13:0] DRAM_ADDR_TAG   = DRAM_ADDR_START[31:18];
    localparam logic [19:0] MMIO_ADDR_TAG   = 20'h80200;
    localparam logic [31:0] CLINT_MSIP_ADDR       = 32'h0200_0000;
    localparam logic [31:0] CLINT_MTIMECMP_LO_ADDR = 32'h0200_4000;
    localparam logic [31:0] CLINT_MTIMECMP_HI_ADDR = 32'h0200_4004;
    localparam logic [31:0] CLINT_MTIME_LO_ADDR    = 32'h0200_BFF8;
    localparam logic [31:0] CLINT_MTIME_HI_ADDR    = 32'h0200_BFFC;
    logic dram_hit;
    logic irom_hit;
    logic mmio_hit;
    logic clint_hit;
    logic decoded_addr_hit;
    logic dcache_req_valid;
    logic dcache_req_ready;
    logic dcache_rsp_valid;
    logic [31:0] dcache_rsp_rdata;
    logic dcache_lookup_hit;
    logic [31:0] dcache_lookup_rdata;
    logic [31:0] dcache_rsp_load_result;
    logic [31:0] dram_load_result;
    logic [31:0] mmio_load_result;
    logic [31:0] perip_load_raw_data;
    logic [31:0] wb_value;
    logic early_lookup_dram_hit;
    logic slow_irom_load;
    logic slow_irom_load_stall;
    logic irom_wait_q;
    logic mem_addr_active;
    logic [31:0] raw_mem_addr;

    wire [1:0] addr_offset = data_i.alu_result[1:0];

    function automatic logic is_one(input logic value);
        begin
            unique case (value)
                1'b1:   is_one = 1'b1;
                default: is_one = 1'b0;
            endcase
        end
    endfunction

    function automatic logic is_zero(input logic value);
        begin
            unique case (value)
                1'b0:   is_zero = 1'b1;
                default: is_zero = 1'b0;
            endcase
        end
    endfunction

    assign mem_addr_active = is_one(ex_mem_valid_i) &&
                             is_zero(ctrl_i.exc_valid) &&
                             (is_one(ctrl_i.load) || is_one(ctrl_i.store));
    assign raw_mem_addr = data_i.alu_result & 32'hffff_fffc;
    assign perip_addr_o = mem_addr_active
                          ? (decoded_addr_hit ? raw_mem_addr : 32'd0)
                          : 32'd0;
    // X-safe address decode: unknown address bits must not become an X hit.
    always_comb begin
        dram_hit = 1'b0;
        unique case (raw_mem_addr[31:18])
            DRAM_ADDR_TAG: dram_hit = 1'b1;
            default:       dram_hit = 1'b0;
        endcase

        irom_hit = 1'b0;
        unique case (raw_mem_addr[31:14])
            IROM_ADDR_TAG: irom_hit = 1'b1;
            default:       irom_hit = 1'b0;
        endcase

        mmio_hit = 1'b0;
        unique case (raw_mem_addr[31:12])
            MMIO_ADDR_TAG: mmio_hit = 1'b1;
            default:       mmio_hit = 1'b0;
        endcase

        clint_hit = 1'b0;
        unique case (raw_mem_addr)
            CLINT_MSIP_ADDR,
            CLINT_MTIMECMP_LO_ADDR,
            CLINT_MTIMECMP_HI_ADDR,
            CLINT_MTIME_LO_ADDR,
            CLINT_MTIME_HI_ADDR: clint_hit = 1'b1;
            default:             clint_hit = 1'b0;
        endcase

        decoded_addr_hit = dram_hit || irom_hit || mmio_hit || clint_hit;

        early_lookup_dram_hit = 1'b0;
        unique case (early_lookup_addr_i[31:18])
            DRAM_ADDR_TAG: early_lookup_dram_hit = 1'b1;
            default:       early_lookup_dram_hit = 1'b0;
        endcase
    end
    assign early_lookup_hit_o = early_lookup_valid_i &&
                                early_lookup_dram_hit &&
                                dcache_lookup_hit;
    assign early_lookup_rdata_o = dcache_lookup_rdata;
    assign dcache_req_valid = ex_mem_valid_i &&
                              !ctrl_i.exc_valid &&
                              ((ctrl_i.load && request_enable_i) ||
                               (ctrl_i.store && store_enable_i)) &&
                              dram_hit;

    assign slow_irom_load = ex_mem_valid_i &&
                            request_enable_i &&
                            ctrl_i.load &&
                            !ctrl_i.exc_valid &&
                            irom_hit;
    assign slow_irom_load_stall = slow_irom_load && !irom_wait_q;

    assign mem_stall_o = slow_irom_load_stall ||
                         (dcache_req_valid &&
                          (ctrl_i.store ? !dcache_req_ready : !dcache_rsp_valid));

    function automatic logic [31:0] format_load_word(
        input logic [31:0] raw_data,
        input logic [1:0]  offset,
        input logic [1:0]  size,
        input logic        is_unsigned
    );
        logic [7:0]  byte_sel;
        logic [15:0] half_sel;
        begin
            unique case (offset)
                2'b00:   byte_sel = raw_data[7:0];
                2'b01:   byte_sel = raw_data[15:8];
                2'b10:   byte_sel = raw_data[23:16];
                default: byte_sel = raw_data[31:24];
            endcase

            half_sel = offset[1] ? raw_data[31:16] : raw_data[15:0];

            unique case (size)
                2'b00: format_load_word = is_unsigned
                                            ? {24'b0, byte_sel}
                                            : {{24{byte_sel[7]}}, byte_sel};
                2'b01: format_load_word = is_unsigned
                                            ? {16'b0, half_sel}
                                            : {{16{half_sel[15]}}, half_sel};
                default: format_load_word = raw_data;
            endcase
        end
    endfunction

    always_comb begin
        dcache_rsp_load_result = format_load_word(
            dcache_rsp_rdata, addr_offset, ctrl_i.mem_size, ctrl_i.mem_unsigned);
        dram_load_result = data_i.dcache_lookup_hit
                           ? data_i.load_result
                           : dcache_rsp_load_result;
        perip_load_raw_data = perip_rdata_i;
        mmio_load_result = format_load_word(
            perip_load_raw_data, addr_offset, ctrl_i.mem_size, ctrl_i.mem_unsigned);

        unique case (ctrl_i.wb_sel)
            3'b000:  wb_value = data_i.alu_result;
            3'b001:  wb_value = dram_hit ? dram_load_result : mmio_load_result;
            3'b010:  wb_value = data_i.pc_plus4;
            3'b011:  wb_value = data_i.mul_result;
            3'b100:  wb_value = data_i.div_result;
            3'b101:  wb_value = data_i.csr_rdata;
            default: wb_value = data_i.alu_result;
        endcase
    end

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            irom_wait_q <= 1'b0;
        end else if (!slow_irom_load) begin
            irom_wait_q <= 1'b0;
        end else begin
            // EX/MEM is held while irom_wait_q is clear.  On the next cycle
            // the bridge's registered IROM data is valid and the load drains.
            irom_wait_q <= !irom_wait_q;
        end
    end

    assign load_fwd_valid_o = ex_mem_valid_i &&
                              ctrl_i.load &&
                              !ctrl_i.exc_valid &&
                              dram_hit &&
                              dcache_rsp_valid;
    assign load_fwd_data_o  = dram_load_result;

    // DRAM writes are consumed by DCache.  The legacy peripheral bus only
    // carries uncached IROM/CLINT/board-MMIO accesses.
    assign perip_wen_o = is_one(ctrl_i.store) &&
                         is_one(ex_mem_valid_i) &&
                         is_one(store_enable_i) &&
                         is_zero(ctrl_i.exc_valid) &&
                         !dram_hit &&
                         (mmio_hit || clint_hit);

    always_comb begin
        perip_wea_o = 4'b0000;
        if (ctrl_i.store && ex_mem_valid_i && !ctrl_i.exc_valid) begin
            case (ctrl_i.mem_size)
                2'b00: perip_wea_o = 4'b0001 << addr_offset;
                2'b01: perip_wea_o = 4'b0011 << {addr_offset[1], 1'b0};
                2'b10: perip_wea_o = 4'b1111;
                default: perip_wea_o = 4'b0000;
            endcase
        end
    end

    always_comb begin
        case (ctrl_i.mem_size)
            2'b00: perip_wdata_o = {4{data_i.rs2_val[7:0]}};
            2'b01: perip_wdata_o = {2{data_i.rs2_val[15:0]}};
            default: perip_wdata_o = data_i.rs2_val;
        endcase
    end

    assign data_o.pc         = data_i.pc;
    assign data_o.instr      = data_i.instr;
    assign data_o.rd         = data_i.rd;
    assign data_o.alu_result = data_i.alu_result;
    assign data_o.mul_result = data_i.mul_result;
    assign data_o.div_result = data_i.div_result;
    assign data_o.mul_valid  = data_i.mul_valid;
    assign data_o.div_valid  = data_i.div_valid;
    assign data_o.dram_rdata  = (ctrl_i.load && dram_hit) ? dram_load_result : 32'd0;
    assign data_o.perip_rdata = (ctrl_i.load && !dram_hit) ? perip_load_raw_data : 32'd0;
    assign data_o.pc_plus4   = data_i.pc_plus4;
    assign data_o.next_pc =
            ((ctrl_i.branch || ctrl_i.jump) && data_i.actual_taken)
            ? data_i.actual_target
            : data_i.pc_plus4;

    assign data_o.csr_addr   = data_i.csr_addr;
    assign data_o.csr_rdata  = data_i.csr_rdata;
    assign data_o.csr_wdata  = data_i.csr_wdata;
    assign data_o.wb_value   = wb_value;
    assign ctrl_o.mem_unsigned = ctrl_i.mem_unsigned;
    assign ctrl_o.mem_size = ctrl_i.mem_size;
    assign ctrl_o.rd_valid   = ctrl_i.rd_valid;
    assign ctrl_o.wb_sel     = ctrl_i.wb_sel;
    assign ctrl_o.load       = ctrl_i.load;
    assign ctrl_o.mul        = ctrl_i.mul;
    assign ctrl_o.div        = ctrl_i.div;

    assign ctrl_o.csr        = ctrl_i.csr;
    assign ctrl_o.csr_write  = ctrl_i.csr_write;

    assign ctrl_o.sys_ecall  = ctrl_i.sys_ecall;
    assign ctrl_o.sys_ebreak = ctrl_i.sys_ebreak;
    assign ctrl_o.sys_mret   = ctrl_i.sys_mret;
    assign ctrl_o.sys_wfi    = ctrl_i.sys_wfi;

    assign ctrl_o.exc_valid  = ctrl_i.exc_valid;
    assign ctrl_o.exc_cause  = ctrl_i.exc_cause;
    assign ctrl_o.exc_tval   = ctrl_i.exc_tval;

    dcache #(
        .INDEX_BITS(8)
    ) u_dcache (
        .clk                (clk),
        .rst                (rst),
        .lookup_valid_i     (early_lookup_valid_i && early_lookup_dram_hit),
        .lookup_addr_i      (early_lookup_addr_i),
        .lookup_hit_o       (dcache_lookup_hit),
        .lookup_rdata_o     (dcache_lookup_rdata),
        .cpu_req_valid_i    (dcache_req_valid),
        .cpu_req_addr_i     (perip_addr_o),
        .cpu_req_write_i    (ctrl_i.store),
        .cpu_req_lookup_hit_i(data_i.dcache_lookup_hit),
        .cpu_req_wdata_i    (perip_wdata_o),
        .cpu_req_be_i       (perip_wea_o),
        .cpu_rsp_ready_i    (store_enable_i),
        .cpu_req_ready_o    (dcache_req_ready),
        .cpu_rsp_valid_o    (dcache_rsp_valid),
        .cpu_rsp_rdata_o    (dcache_rsp_rdata),
        .busy_o             (),
        .mem_req_valid_o    (dram_req_valid_o),
        .mem_req_addr_o     (dram_req_addr_o),
        .mem_req_write_o    (dram_req_write_o),
        .mem_req_wdata_o    (dram_req_wdata_o),
        .mem_req_be_o       (dram_req_be_o),
        .mem_req_ready_i    (dram_req_ready_i),
        .mem_rsp_valid_i    (dram_rsp_valid_i),
        .mem_rsp_rdata_i    (dram_rsp_rdata_i),
        .stat_load_hit_o    (dcache_load_hit_o),
        .stat_load_miss_o   (dcache_load_miss_o),
        .stat_store_hit_o   (dcache_store_hit_o),
        .stat_store_miss_o  (dcache_store_miss_o),
        .stat_refill_wait_o (dcache_refill_wait_o)
    );

    `ifdef VERILATOR
    logic        mmio_load_pending;
    logic [31:0] mmio_load_pc;
    logic [31:0] mmio_load_inst;
    logic [31:0] mmio_load_raw_addr;
    logic [31:0] mmio_load_addr;
    logic [31:0] mmio_load_rdata;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            mmio_load_pending <= 1'b0;
        end else begin
            // ============================================================
            // MMIO store trace
            //
            // 注意：
            //   mem_stage 里的 byte enable 端口叫 perip_wea_o，
            //   不是 perip_be。
            // ============================================================
            if (!$test$plusargs("quiet_mmio") &&
                perip_wen_o && perip_addr_o[31:12] == 20'h80200) begin
                $display("[MMIO-WR] time=%0t pc=0x%08h inst=0x%08h raw_addr=0x%08h addr=0x%08h wdata=0x%08h be=%b",
                        $time,
                        data_i.pc,
                        data_i.instr,
                        data_i.alu_result,
                        perip_addr_o,
                        perip_wdata_o,
                        perip_wea_o);
            end

            // ============================================================
            // MMIO load trace
            //
            // 这里记录的是请求与下一拍的返回值，不再通过停顿来等待。
            // ============================================================
            if (mmio_load_pending && !$test$plusargs("quiet_mmio")) begin
                $display("[MMIO-RD] time=%0t pc=0x%08h inst=0x%08h raw_addr=0x%08h addr=0x%08h rdata=0x%08h",
                        $time,
                        mmio_load_pc,
                        mmio_load_inst,
                        mmio_load_raw_addr,
                        mmio_load_addr,
                        mmio_load_rdata);
                mmio_load_pending <= 1'b0;
            end

            if (ctrl_i.load && ex_mem_valid_i && !ctrl_i.exc_valid && perip_addr_o[31:12] == 20'h80200) begin
                mmio_load_pending <= 1'b1;
                mmio_load_pc       <= data_i.pc;
                mmio_load_inst     <= data_i.instr;
                mmio_load_raw_addr <= data_i.alu_result;
                mmio_load_addr     <= perip_addr_o;
                mmio_load_rdata    <= perip_rdata_i;
            end

        end
    end
    `endif


endmodule
