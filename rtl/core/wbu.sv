module wbu (
    input  wire [4:0]  wb_rd_i,
    input  wire        wb_rd_valid_i,
    input  wire [31:0] wb_alu_result_i,
    input  wire [31:0] wb_dram_rdata_i,
    input  wire [31:0] wb_mmio_rdata_prev_i,
    input  wire [31:0] wb_mul_result_i,
    input  wire [31:0] wb_div_result_i,
    input  wire [31:0] wb_pc_plus4_i,
    input  wire [31:0] wb_csr_result_i,
    input  wire [2:0]  wb_sel_i,
    input  wire        mem_wb_valid_i,
    input  wire [1:0]  mem_size_i,
    input  wire        mem_unsigned_i, 
    output wire [4:0]  reg_rd_addr_o,
    output wire        reg_rd_wen_o,
    output wire [31:0] reg_rd_wdata_o
);

    logic [31:0] wb_data;
    logic [31:0] load_result_w;
    logic [1:0]  addr_offset = wb_alu_result_i[1:0];
    logic        dram_load_hit;

    // DRAM is the aligned 256 KiB region [0x8010_0000, 0x8014_0000).
    // Checking its common upper bits is equivalent to the former pair of
    // 32-bit range comparators, while keeping the WB forwarding cone short.
    localparam logic [13:0] DRAM_REGION = 14'h2004;

    assign dram_load_hit = (wb_alu_result_i[31:18] == DRAM_REGION);
    // === 1. 位选择（1级）===
    logic [7:0] byte_sel;
    always_comb begin
        case (addr_offset)
            2'b00: byte_sel = dram_load_hit ? wb_dram_rdata_i[7:0]   : wb_mmio_rdata_prev_i[7:0];
            2'b01: byte_sel = dram_load_hit ? wb_dram_rdata_i[15:8]  : wb_mmio_rdata_prev_i[15:8];
            2'b10: byte_sel = dram_load_hit ? wb_dram_rdata_i[23:16] : wb_mmio_rdata_prev_i[23:16];
            2'b11: byte_sel = dram_load_hit ? wb_dram_rdata_i[31:24] : wb_mmio_rdata_prev_i[31:24];
            default: byte_sel = '0;
        endcase
    end

    logic [15:0] half_sel;
    assign half_sel = addr_offset[1]
                    ? (dram_load_hit ? wb_dram_rdata_i[31:16] : wb_mmio_rdata_prev_i[31:16])
                    : (dram_load_hit ? wb_dram_rdata_i[15:0]  : wb_mmio_rdata_prev_i[15:0]);

    // === 2. 符号扩展（1级）===
    logic [31:0] sb_ext = mem_unsigned_i ? {24'b0, byte_sel} : {{24{byte_sel[7]}}, byte_sel};
    logic [31:0] sh_ext = mem_unsigned_i ? {16'b0, half_sel} : {{16{half_sel[15]}}, half_sel};

    // === 3. 最终选择（1级，但仅2路）===
    always_comb begin
        unique case (mem_size_i)
            2'b00: load_result_w = sb_ext;
            2'b01: load_result_w = sh_ext;
            2'b10: load_result_w = dram_load_hit ? wb_dram_rdata_i : wb_mmio_rdata_prev_i;  // SW，已对齐（否则应在EX阶段抛异常）
            default: load_result_w = dram_load_hit ? wb_dram_rdata_i : wb_mmio_rdata_prev_i;
        endcase
    end
    always @(*) begin
        case (wb_sel_i)
            3'b000:  wb_data = wb_alu_result_i;
            3'b001:  wb_data = load_result_w;
            3'b010:  wb_data = wb_pc_plus4_i;
            3'b011:  wb_data = wb_mul_result_i;
            3'b100:  wb_data = wb_div_result_i;
            3'b101:  wb_data = wb_csr_result_i; // CSR 指令写回旧 CSR 值
            default: wb_data = wb_alu_result_i;
        endcase
    end

    assign reg_rd_addr_o  = wb_rd_i;
    assign reg_rd_wen_o   = wb_rd_valid_i & mem_wb_valid_i;
    assign reg_rd_wdata_o = wb_data;

endmodule
