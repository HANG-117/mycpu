module wbu (
    input  wire [4:0]  wb_rd_i,
    input  wire        wb_rd_valid_i,
    input  wire [31:0] wb_alu_result_i,
    input  wire [31:0] wb_mem_result_i,
    input  wire [31:0] wb_mul_result_i,
    input  wire [31:0] wb_div_result_i,
    input  wire [31:0] wb_pc_plus4_i,
    input  wire [31:0] wb_csr_result_i,
    input  wire [2:0]  wb_sel_i,
    input  wire        mem_wb_valid_i,

    output wire [4:0]  reg_rd_addr_o,
    output wire        reg_rd_wen_o,
    output wire [31:0] reg_rd_wdata_o
);

    reg [31:0] wb_data;

    always @(*) begin
        case (wb_sel_i)
            3'b000:  wb_data = wb_alu_result_i;
            3'b001:  wb_data = wb_mem_result_i;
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
