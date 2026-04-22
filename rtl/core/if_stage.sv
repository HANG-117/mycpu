module if_stage(
    input  wire        clk,
    input  wire        rst,
    input  wire        if_id_hold_i,
    input  wire        if_id_flush_i,

    input  wire [31:0] pc_from_reg_i, // IF1: pc_reg 吐出的当前地址
    output wire [31:0] if_pc_o,        // IF2: 传给 if_id_reg 的 PC

    output wire [31:0] if_irom_addr_o, 
    input  wire [31:0] if_irom_data_i, // BRAM 延迟一拍吐出的数据

    output wire [31:0] if_instr_o,
    output wire        if_is_nop_o,
    output wire        if_stall_o      // 恒为 0
);
    assign if_stall_o = 1'b0;
    assign if_irom_addr_o = pc_from_reg_i;

    // --- PC 伴随寄存器 (IF1 -> IF2) ---
    // 这一拍存下地址，下一拍指令出来时，它刚好就是对应的 PC
    reg [31:0] pc_f2_q;
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            pc_f2_q <= 32'h8000_0000; 
        end else if (!if_id_hold_i) begin
            pc_f2_q <= pc_from_reg_i;
        end
    end

    assign if_pc_o = pc_f2_q;

    // --- 状态控制 ---
    reg flush_delay_q, rst_q;
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            flush_delay_q <= 1'b0;
            rst_q         <= 1'b1;
        end else begin
            flush_delay_q <= if_id_flush_i;
            rst_q         <= 1'b0;
        end
    end

    // --- Skid Buffer (阴影寄存器) ---
    // 比赛必备：解决当流水线 Stall 时，BRAM 还在路上的那条指令不丢失
    reg [31:0] shadow_instr_q;
    reg        shadow_valid_q;
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            shadow_valid_q <= 1'b0;
            shadow_instr_q <= 32'h0000_0013;
        end else if (if_id_flush_i || flush_delay_q) begin
            shadow_valid_q <= 1'b0;
        end else if (if_id_hold_i && !shadow_valid_q) begin
            shadow_valid_q <= 1'b1;
            shadow_instr_q <= if_irom_data_i;
        end else if (!if_id_hold_i) begin
            shadow_valid_q <= 1'b0;
        end
    end

    wire [31:0] actual_instr = shadow_valid_q ? shadow_instr_q : if_irom_data_i;
    wire        is_bubble    = flush_delay_q || rst_q;

    assign if_instr_o  = is_bubble ? 32'h0000_0013 : actual_instr;
    assign if_is_nop_o = is_bubble;

endmodule