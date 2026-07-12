module hazard_forward_unit
    import cpu_ctrl_pkg::*;
(
    input  logic [4:0] IF_ID_rs1,
    input  logic [4:0] IF_ID_rs2,

    input  logic [4:0] ID_EX_rs1,
    input  logic [4:0] ID_EX_rs2,
    input  logic [4:0] ID_EX_rd,

    input  logic [4:0] EX1_EX2_rd,
    input  logic [4:0] EX_MEM_rd,
    input  logic [4:0] MEM_WB_rd,

    input  logic ID_EX_RegWrite,
    input  logic ID_EX_MemRead,
    input  logic ID_EX_Mul,
    input  logic ID_EX_Div,
    input  logic ID_EX_Csr,

    input  logic EX1_EX2_RegWrite,
    input  logic EX1_EX2_MemRead,
    input  logic EX1_EX2_Mul,
    input  logic EX1_EX2_Div,
    input  logic EX1_EX2_Csr,

    input  logic EX_MEM_RegWrite,
    input  logic EX_MEM_MemRead,

    input  logic MEM_WB_RegWrite,

    input  logic IF_ID_Valid,
    input  logic ID_EX_Valid,
    input  logic EX1_EX2_Valid,
    input  logic EX_MEM_Valid,
    input  logic MEM_WB_Valid,

    output fwd_ctrl_t   fwd_ctrl_o,
    // ID 级不能向 ID/EX 发送下一条指令。由 control 的相邻级
    // ready/valid 握手将该反压传回 IF，而不是在这里生成整条流水线的
    // hold/flush 向量。
    output logic        decode_stall_o,

    output logic raw_stall_id_ex_o,
    output logic raw_stall_id_ex_load_o,
    output logic raw_stall_id_ex_mul_o,
    output logic raw_stall_id_ex_div_o,
    output logic raw_stall_id_ex_csr_o,
    output logic raw_stall_id_ex_other_o,
    output logic raw_stall_ex1_ex2_load_o
);

    // ============================================================
    // Forwarding
    //
    // 前递优先级：
    // 1. EX2 当前组合结果
    // 2. EX/MEM 寄存结果
    // 3. MEM/WB 写回结果
    // EX1_EX2 中的 Load/MUL/DIV/CSR 仍保持保守处理。
    // ============================================================

    always_comb begin
        fwd_ctrl_o = '0;

        // ForwardA for rs1
        if (EX1_EX2_Valid &&
            ID_EX_Valid &&
            EX1_EX2_RegWrite &&
            !EX1_EX2_MemRead &&
            !EX1_EX2_Mul &&
            !EX1_EX2_Div &&
            !EX1_EX2_Csr &&
            (EX1_EX2_rd != 5'b0) &&
            (EX1_EX2_rd == ID_EX_rs1)) begin

            fwd_ctrl_o.ForwardA = 2'b11;

        end else if (EX_MEM_Valid &&
            ID_EX_Valid &&
            EX_MEM_RegWrite &&
            !EX_MEM_MemRead &&
            (EX_MEM_rd != 5'b0) &&
            (EX_MEM_rd == ID_EX_rs1)) begin

            fwd_ctrl_o.ForwardA = 2'b10;

        end else if (MEM_WB_Valid &&
                     ID_EX_Valid &&
                     MEM_WB_RegWrite &&
                     (MEM_WB_rd != 5'b0) &&
                     (MEM_WB_rd == ID_EX_rs1)) begin

            fwd_ctrl_o.ForwardA = 2'b01;
        end

        // ForwardB for rs2
        if (EX1_EX2_Valid &&
            ID_EX_Valid &&
            EX1_EX2_RegWrite &&
            !EX1_EX2_MemRead &&
            !EX1_EX2_Mul &&
            !EX1_EX2_Div &&
            !EX1_EX2_Csr &&
            (EX1_EX2_rd != 5'b0) &&
            (EX1_EX2_rd == ID_EX_rs2)) begin

            fwd_ctrl_o.ForwardB = 2'b11;

        end else if (EX_MEM_Valid &&
            ID_EX_Valid &&
            EX_MEM_RegWrite &&
            !EX_MEM_MemRead &&
            (EX_MEM_rd != 5'b0) &&
            (EX_MEM_rd == ID_EX_rs2)) begin

            fwd_ctrl_o.ForwardB = 2'b10;

        end else if (MEM_WB_Valid &&
                     ID_EX_Valid &&
                     MEM_WB_RegWrite &&
                     (MEM_WB_rd != 5'b0) &&
                     (MEM_WB_rd == ID_EX_rs2)) begin

            fwd_ctrl_o.ForwardB = 2'b01;
        end
    end


    // ============================================================
    // Stall / Flush
    //
    // dep_if_id_id_ex:
    //   IF/ID 依赖 ID/EX 当前指令的 rd。
    //   普通 ALU/JAL 结果可由 EX2->EX1 前递，不再 stall。
    //
    // dep_if_id_ex1_ex2_load:
    //   IF/ID 依赖 EX1/EX2 中的 load。
    //   load 数据还没有到 MEM/WB，必须继续 stall。
    // ============================================================

    logic dep_if_id_id_ex;
    logic dep_if_id_id_ex_unforwardable;
    logic dep_if_id_ex1_ex2_load;

    always_comb begin
        dep_if_id_id_ex = 1'b0;
        dep_if_id_id_ex_unforwardable = 1'b0;
        dep_if_id_ex1_ex2_load = 1'b0;

        if (IF_ID_Valid &&
            ID_EX_Valid &&
            ID_EX_RegWrite &&
            (ID_EX_rd != 5'b0) &&
            ((ID_EX_rd == IF_ID_rs1) || (ID_EX_rd == IF_ID_rs2))) begin

            dep_if_id_id_ex = 1'b1;
        end

        dep_if_id_id_ex_unforwardable =
            dep_if_id_id_ex &&
            (ID_EX_MemRead || ID_EX_Mul || ID_EX_Div || ID_EX_Csr);

        if (IF_ID_Valid &&
            EX1_EX2_Valid &&
            EX1_EX2_RegWrite &&
            EX1_EX2_MemRead &&
            (EX1_EX2_rd != 5'b0) &&
            ((EX1_EX2_rd == IF_ID_rs1) || (EX1_EX2_rd == IF_ID_rs2))) begin

            dep_if_id_ex1_ex2_load = 1'b1;
        end
    end

    assign raw_stall_id_ex_o          = dep_if_id_id_ex_unforwardable;
    assign raw_stall_id_ex_load_o     = dep_if_id_id_ex && ID_EX_MemRead;
    assign raw_stall_id_ex_mul_o      = dep_if_id_id_ex && !ID_EX_MemRead && ID_EX_Mul;
    assign raw_stall_id_ex_div_o      = dep_if_id_id_ex && !ID_EX_MemRead && !ID_EX_Mul && ID_EX_Div;
    assign raw_stall_id_ex_csr_o      = dep_if_id_id_ex && !ID_EX_MemRead && !ID_EX_Mul && !ID_EX_Div && ID_EX_Csr;
    assign raw_stall_id_ex_other_o    = dep_if_id_id_ex && !ID_EX_MemRead && !ID_EX_Mul && !ID_EX_Div && !ID_EX_Csr;
    assign raw_stall_ex1_ex2_load_o   = dep_if_id_ex1_ex2_load;


    // 这只是 ID -> IF 的局部反压请求。插入 bubble 和各级寄存器
    // 是否可写由 control.sv 的 ready 链统一决定。
    assign decode_stall_o = dep_if_id_id_ex_unforwardable ||
                            dep_if_id_ex1_ex2_load;

endmodule
