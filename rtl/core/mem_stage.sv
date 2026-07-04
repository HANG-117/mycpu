import cpu_ex_pkg::*;
import cpu_mem_pkg::*;

module mem_stage (
    input  wire        clk,
    input  wire        rst,

    input  logic       ex_mem_valid_i,

    input  ex_mem_data_t data_i,
    input  ex_mem_ctrl_t ctrl_i,

    output mem_wb_data_t data_o,
    output mem_wb_ctrl_t ctrl_o,

    output wire [31:0] perip_addr_o,
    output reg  [31:0] perip_wdata_o,
    output wire        perip_wen_o,
    output logic [3:0] perip_wea_o,
    input  wire [31:0] perip_rdata_i,

    output wire        mem_stall_o
);

    wire [1:0] addr_offset = data_i.alu_result[1:0];

    logic [1:0] load_wait_cnt;
    logic       load_active;

    assign load_active = ctrl_i.load && ex_mem_valid_i && !ctrl_i.exc_valid;

    // load 现在等待 2 个周期：
    // 第 1 拍：给同步 BRAM 出数据
    // 第 2 拍：把 load_result_w 捕获到 load_result_q
    assign mem_stall_o = load_active && (load_wait_cnt != 2'd2);

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            load_wait_cnt <= 2'd0;
        end else if (!load_active) begin
            load_wait_cnt <= 2'd0;
        end else if (load_wait_cnt == 2'd2) begin 

            load_wait_cnt <= 2'd0;
        end else begin
            load_wait_cnt <= load_wait_cnt + 2'd1;
        end
    end

    assign perip_addr_o = data_i.alu_result & 32'hffff_fffc;
    assign perip_wen_o  = ctrl_i.store && ex_mem_valid_i && !mem_stall_o && !ctrl_i.exc_valid;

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

    logic [7:0]  selected_byte;
    logic [15:0] selected_half;
    logic [31:0] load_result_w;
    logic [31:0] perip_rdata_q;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            perip_rdata_q <= 32'd0;
        end else if (load_active && load_wait_cnt == 2'd1) begin
            perip_rdata_q <= perip_rdata_i;
        end
    end

    always_comb begin
        case (addr_offset)
            2'b00: selected_byte = perip_rdata_q[7:0];
            2'b01: selected_byte = perip_rdata_q[15:8];
            2'b10: selected_byte = perip_rdata_q[23:16];
            2'b11: selected_byte = perip_rdata_q[31:24];
        endcase
    end

    assign selected_half = (addr_offset[1] == 1'b0)
                        ? perip_rdata_q[15:0]
                        : perip_rdata_q[31:16];

    always_comb begin
        case (ctrl_i.mem_size)
            2'b00: load_result_w = ctrl_i.mem_unsigned ? {24'b0, selected_byte} : {{24{selected_byte[7]}}, selected_byte};
            2'b01: load_result_w = ctrl_i.mem_unsigned ? {16'b0, selected_half} : {{16{selected_half[15]}}, selected_half};
            default: load_result_w = perip_rdata_q;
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
    assign data_o.mem_result = load_result_w;

    assign data_o.pc_plus4   = data_i.pc_plus4;
    assign data_o.next_pc =
            ((ctrl_i.branch || ctrl_i.jump) && data_i.actual_taken)
            ? data_i.actual_target
            : data_i.pc_plus4;

    assign data_o.csr_addr   = data_i.csr_addr;
    assign data_o.csr_rdata  = data_i.csr_rdata;
    assign data_o.csr_wdata  = data_i.csr_wdata;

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

    `ifdef VERILATOR
    always_ff @(posedge clk) begin
        if (!rst) begin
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
            // load_wait_cnt == 1 时，本模块正要采样 perip_rdata_i。
            // 这里直接打印 perip_rdata_i，方便看真实 MMIO 返回值。
            // ============================================================
            if (load_active &&
                load_wait_cnt == 2'd1 &&
                perip_addr_o[31:12] == 20'h80200) begin
                $display("[MMIO-RD] time=%0t pc=0x%08h inst=0x%08h raw_addr=0x%08h addr=0x%08h rdata=0x%08h",
                        $time,
                        data_i.pc,
                        data_i.instr,
                        data_i.alu_result,
                        perip_addr_o,
                        perip_rdata_i);
            end
        end
    end
    `endif


endmodule
