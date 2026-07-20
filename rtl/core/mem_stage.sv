import cpu_ex_pkg::*;
import cpu_mem_pkg::*;

module mem_stage (
    input  wire        clk,
    input  wire        rst,

    input  logic       ex_mem_valid_i,
    input  logic       request_enable_i,
    input  logic       store_enable_i,
    // EX2 supplies the address one cycle before the packet reaches MEM.
    input  logic       dcache_probe_valid_i,
    input  logic [31:0] dcache_probe_addr_i,

    input  ex_mem_data_t data_i,
    input  ex_mem_ctrl_t ctrl_i,
 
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
    output logic [4:0]  load_fwd_rd_o,
    output logic [31:0] load_fwd_data_o,

    output wire        mem_stall_o,
    // MEM 自己拥有对 EX/MEM 的反压：未收到 DCache 响应时不接收新包。
    output logic       allowin_o
);
    localparam logic [31:0] DRAM_ADDR_START = 32'h8010_0000;
    logic dram_hit;
    logic dcache_req_valid;
    logic dcache_req_ready;
    logic dcache_rsp_valid;
    logic [31:0] dcache_rsp_rdata;
    logic        dram_access_valid;
    logic [31:0] dcache_load_result;

    wire [1:0] addr_offset = data_i.alu_result[1:0];


    assign perip_addr_o = data_i.alu_result & 32'hffff_fffc;
    // 0x8010_0000..0x8013_ffff share the same upper 14 address bits.
    // Keeping this as an equality avoids two 32-bit comparators on the hit path.
    assign dram_hit = (perip_addr_o[31:18] == DRAM_ADDR_START[31:18]);
    assign dram_access_valid = ex_mem_valid_i &&
                               !ctrl_i.exc_valid &&
                               ((ctrl_i.load && request_enable_i) ||
                                (ctrl_i.store && store_enable_i)) &&
                               dram_hit;

    // DCache now performs a synchronous BRAM lookup.  Its response and hit
    // decision originate from local registers, so they can safely control the
    // MEM handshake without the old asynchronous LUTRAM path.
    assign dcache_req_valid = dram_access_valid;
    assign mem_stall_o = dram_access_valid &&
                         (ctrl_i.store ? !dcache_req_ready
                                       : !dcache_rsp_valid);
    assign allowin_o = !mem_stall_o;

    // DRAM writes are consumed by DCache.  The legacy peripheral bus only
    // carries uncached IROM/CLINT/board-MMIO accesses.
    assign perip_wen_o = ctrl_i.store &&
                         ex_mem_valid_i &&
                         store_enable_i &&
                         !ctrl_i.exc_valid &&
                         !dram_hit;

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

    always_comb begin
        logic [7:0]  selected_byte;
        logic [15:0] selected_half;

        unique case (addr_offset)
            2'b00:   selected_byte = dcache_rsp_rdata[7:0];
            2'b01:   selected_byte = dcache_rsp_rdata[15:8];
            2'b10:   selected_byte = dcache_rsp_rdata[23:16];
            default: selected_byte = dcache_rsp_rdata[31:24];
        endcase

        selected_half = addr_offset[1] ? dcache_rsp_rdata[31:16]
                                       : dcache_rsp_rdata[15:0];

        unique case (ctrl_i.mem_size)
            2'b00: dcache_load_result = ctrl_i.mem_unsigned
                                       ? {24'b0, selected_byte}
                                       : {{24{selected_byte[7]}}, selected_byte};
            2'b01: dcache_load_result = ctrl_i.mem_unsigned
                                       ? {16'b0, selected_half}
                                       : {{16{selected_half[15]}}, selected_half};
            default: dcache_load_result = dcache_rsp_rdata;
        endcase
    end

    // Registered BRAM data may feed the immediately following EX1 consumer.
    // A miss naturally holds EX1 until dcache_rsp_valid becomes true.
    assign load_fwd_valid_o = ex_mem_valid_i && request_enable_i &&
                              ctrl_i.load && !ctrl_i.exc_valid &&
                              dram_hit && dcache_rsp_valid;
    assign load_fwd_rd_o    = data_i.rd;
    assign load_fwd_data_o  = dcache_load_result;

    assign data_o.pc         = data_i.pc;
    assign data_o.instr      = data_i.instr;
    assign data_o.rd         = data_i.rd;
    assign data_o.alu_result = data_i.alu_result;
    assign data_o.mul_result = data_i.mul_result;
    assign data_o.div_result = data_i.div_result;
    assign data_o.mul_valid  = data_i.mul_valid;
    assign data_o.div_valid  = data_i.div_valid;
    assign data_o.dram_rdata  = dcache_rsp_rdata;
    assign data_o.perip_rdata  = perip_rdata_i;
    assign data_o.pc_plus4   = data_i.pc_plus4;
    assign data_o.next_pc =
            ((ctrl_i.branch || ctrl_i.jump) && data_i.actual_taken)
            ? data_i.actual_target
            : data_i.pc_plus4;

    assign data_o.csr_addr   = data_i.csr_addr;
    assign data_o.csr_rdata  = data_i.csr_rdata;
    assign data_o.csr_wdata  = data_i.csr_wdata;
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

    dcache u_dcache (
        .clk                (clk),
        .rst                (rst),
        .cpu_req_valid_i    (dcache_req_valid),
        .cpu_req_addr_i     (perip_addr_o),
        .cpu_req_write_i    (ctrl_i.store),
        .cpu_req_wdata_i    (perip_wdata_o),
        .cpu_req_be_i       (perip_wea_o),
        .cpu_rsp_ready_i    (store_enable_i),
        .cpu_req_ready_o    (dcache_req_ready),
        .cpu_rsp_valid_o    (dcache_rsp_valid),
        .cpu_rsp_rdata_o    (dcache_rsp_rdata),
        .busy_o             (),
        .probe_valid_i      (dcache_probe_valid_i),
        .probe_addr_i       (dcache_probe_addr_i),
        .probe_hit_o        (),
        .probe_rdata_o      (),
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
            if (perip_wen_o && perip_addr_o[31:12] == 20'h80200) begin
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
            if (mmio_load_pending) begin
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
