module hazard_forward_unit
    import cpu_ctrl_pkg::*;
(
    input  logic [4:0] IF_ID_rs1,
    input  logic [4:0] IF_ID_rs2,
    input  logic       IF_ID_rs1_used,
    input  logic       IF_ID_rs2_used,
    input  logic       IF_ID_Csr,
    input  logic       IF_ID_MemRead,
    input  logic       IF_ID_Store,
    input  logic       IF_ID_Branch,
    input  logic       IF_ID_JumpBaseRs1,
    input  logic       IF_ID_Mul,
    input  logic       IF_ID_Div,

    input  logic [4:0] ID_EX_rs1,
    input  logic [4:0] ID_EX_rs2,
    input  logic [4:0] ID_EX_rd,
    input  logic       ID_EX_rs1_used,
    input  logic       ID_EX_rs2_used,

    input  logic [4:0] EX1_EX2_rd,
    input  logic [4:0] EX_MEM_rd,
    input  logic [4:0] MEM_WB_rd,

    input  logic ID_EX_RegWrite,
    input  logic ID_EX_MemRead,
    input  logic ID_EX_Store,
    input  logic ID_EX_Branch,
    input  logic ID_EX_JumpBaseRs1,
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
    input  logic EX_MEM_LoadForwardValid,

    input  logic MEM_WB_RegWrite,

    input  logic lsu_stall,
    input  logic if_stall,

    input  logic IF_ID_Valid,
    input  logic ID_EX_Valid,
    input  logic EX1_EX2_Valid,
    input  logic EX1_EX2_LoadForwardable,
    input  logic EX_MEM_Valid,
    input  logic MEM_WB_Valid,

    output fwd_ctrl_t   fwd_ctrl_o,
    output stall_ctrl_t stall_ctrl_o,
    output flush_ctrl_t flush_ctrl_o,

    output logic raw_stall_id_ex_o,
    output logic raw_stall_id_ex_load_o,
    output logic raw_stall_id_ex_mul_o,
    output logic raw_stall_id_ex_div_o,
    output logic raw_stall_id_ex_csr_o,
    output logic raw_stall_id_ex_other_o,
    output logic raw_stall_ex1_ex2_load_o
);

    logic dep_if_id_id_ex;
    logic dep_if_id_id_ex_unforwardable;
    logic dep_if_id_ex1_ex2_load;
    logic id_ex_load_forward_safe;
    logic if_id_load_forward_safe;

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
            ID_EX_rs1_used &&
            (EX1_EX2_rd == ID_EX_rs1)) begin

            fwd_ctrl_o.ForwardA = FWD_EX2;

        end else if (EX_MEM_Valid &&
            ID_EX_Valid &&
            EX_MEM_RegWrite &&
            !EX_MEM_MemRead &&
            (EX_MEM_rd != 5'b0) &&
            ID_EX_rs1_used &&
            (EX_MEM_rd == ID_EX_rs1)) begin

            fwd_ctrl_o.ForwardA = FWD_EX_MEM;

        end else if (EX_MEM_Valid &&
            ID_EX_Valid &&
            EX_MEM_RegWrite &&
            EX_MEM_MemRead &&
            EX_MEM_LoadForwardValid &&
            id_ex_load_forward_safe &&
            (EX_MEM_rd != 5'b0) &&
            ID_EX_rs1_used &&
            (EX_MEM_rd == ID_EX_rs1)) begin

            fwd_ctrl_o.ForwardA = FWD_MEM_LOAD;

        end else if (MEM_WB_Valid &&
                     ID_EX_Valid &&
                     MEM_WB_RegWrite &&
                     (MEM_WB_rd != 5'b0) &&
                     ID_EX_rs1_used &&
                     (MEM_WB_rd == ID_EX_rs1)) begin

            fwd_ctrl_o.ForwardA = FWD_MEM_WB;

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
            ID_EX_rs2_used &&
            (EX1_EX2_rd == ID_EX_rs2)) begin

            fwd_ctrl_o.ForwardB = FWD_EX2;

        end else if (EX_MEM_Valid &&
            ID_EX_Valid &&
            EX_MEM_RegWrite &&
            !EX_MEM_MemRead &&
            (EX_MEM_rd != 5'b0) &&
            ID_EX_rs2_used &&
            (EX_MEM_rd == ID_EX_rs2)) begin

            fwd_ctrl_o.ForwardB = FWD_EX_MEM;

        end else if (EX_MEM_Valid &&
            ID_EX_Valid &&
            EX_MEM_RegWrite &&
            EX_MEM_MemRead &&
            EX_MEM_LoadForwardValid &&
            id_ex_load_forward_safe &&
            (EX_MEM_rd != 5'b0) &&
            ID_EX_rs2_used &&
            (EX_MEM_rd == ID_EX_rs2)) begin

            fwd_ctrl_o.ForwardB = FWD_MEM_LOAD;

        end else if (MEM_WB_Valid &&
                     ID_EX_Valid &&
                     MEM_WB_RegWrite &&
                     (MEM_WB_rd != 5'b0) &&
                     ID_EX_rs2_used &&
                     (MEM_WB_rd == ID_EX_rs2)) begin

            fwd_ctrl_o.ForwardB = FWD_MEM_WB;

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

    assign id_ex_load_forward_safe =
        !ID_EX_MemRead &&
        !ID_EX_Store &&
        !ID_EX_Branch &&
        !ID_EX_JumpBaseRs1 &&
        !ID_EX_Mul &&
        !ID_EX_Div &&
        !ID_EX_Csr;

    assign if_id_load_forward_safe =
        !IF_ID_MemRead &&
        !IF_ID_Store &&
        !IF_ID_Branch &&
        !IF_ID_JumpBaseRs1 &&
        !IF_ID_Mul &&
        !IF_ID_Div &&
        !IF_ID_Csr;

    always_comb begin
        dep_if_id_id_ex = 1'b0;
        dep_if_id_id_ex_unforwardable = 1'b0;
        dep_if_id_ex1_ex2_load = 1'b0;

        if (IF_ID_Valid &&
            ID_EX_Valid &&
            ID_EX_RegWrite &&
            (ID_EX_rd != 5'b0) &&
            ((IF_ID_rs1_used && (ID_EX_rd == IF_ID_rs1)) ||
             (IF_ID_rs2_used && (ID_EX_rd == IF_ID_rs2)))) begin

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
            ((IF_ID_rs1_used && (EX1_EX2_rd == IF_ID_rs1)) ||
             (IF_ID_rs2_used && (EX1_EX2_rd == IF_ID_rs2)))) begin

            dep_if_id_ex1_ex2_load =
                !EX1_EX2_LoadForwardable ||
                !if_id_load_forward_safe;
        end

    end

    assign raw_stall_id_ex_o          = dep_if_id_id_ex_unforwardable;
    assign raw_stall_id_ex_load_o     = dep_if_id_id_ex && ID_EX_MemRead;
    assign raw_stall_id_ex_mul_o      = dep_if_id_id_ex && !ID_EX_MemRead && ID_EX_Mul;
    assign raw_stall_id_ex_div_o      = dep_if_id_id_ex && !ID_EX_MemRead && !ID_EX_Mul && ID_EX_Div;
    assign raw_stall_id_ex_csr_o      = dep_if_id_id_ex && !ID_EX_MemRead && !ID_EX_Mul && !ID_EX_Div && ID_EX_Csr;
    assign raw_stall_id_ex_other_o    = dep_if_id_id_ex && !ID_EX_MemRead && !ID_EX_Mul && !ID_EX_Div && !ID_EX_Csr;
    assign raw_stall_ex1_ex2_load_o   = dep_if_id_ex1_ex2_load;


    always_comb begin
        stall_ctrl_o = '0;
        flush_ctrl_o = '0;

        // 如果 control.sv 已经单独处理 if_stall，
        // 并且实例化时 .if_stall(1'b0)，这个分支不会生效。
        if (if_stall) begin
            stall_ctrl_o.PC_hold     = 1'b1;
            stall_ctrl_o.IF_ID_hold  = 1'b1;
            stall_ctrl_o.ID_EX_hold  = 1'b0;
            stall_ctrl_o.EX1_EX2_hold = 1'b0;
            stall_ctrl_o.EX_MEM_hold = 1'b0;
            stall_ctrl_o.MEM_WB_hold = 1'b0;

            flush_ctrl_o.IF_ID_flush   = 1'b0;
            flush_ctrl_o.ID_EX_flush   = 1'b1;
            flush_ctrl_o.EX1_EX2_flush = 1'b0;
            flush_ctrl_o.EX_MEM_flush  = 1'b0;
            flush_ctrl_o.MEM_WB_flush  = 1'b0;

        end else if (dep_if_id_id_ex_unforwardable ||
                     dep_if_id_ex1_ex2_load) begin
            // PC 停住，IF/ID 保持 consumer
            stall_ctrl_o.PC_hold     = 1'b1;
            stall_ctrl_o.IF_ID_hold  = 1'b1;

            // ID/EX 不 hold，而是 flush 插 bubble
            stall_ctrl_o.ID_EX_hold   = 1'b0;
            stall_ctrl_o.EX1_EX2_hold = 1'b0;
            stall_ctrl_o.EX_MEM_hold  = 1'b0;
            stall_ctrl_o.MEM_WB_hold  = 1'b0;

            // 只 flush ID/EX
            flush_ctrl_o.IF_ID_flush   = 1'b0;
            flush_ctrl_o.ID_EX_flush   = 1'b1;
            flush_ctrl_o.EX1_EX2_flush = 1'b0;
            flush_ctrl_o.EX_MEM_flush  = 1'b0;
            flush_ctrl_o.MEM_WB_flush  = 1'b0;
        end
    end

endmodule
