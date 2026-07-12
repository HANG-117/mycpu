module control
    import cpu_ctrl_pkg::*;
(
    input  [4:0] IF_ID_rs1, IF_ID_rs2,
    input  [4:0] ID_EX_rs1, ID_EX_rs2,
    input  [4:0] ID_EX_rd, EX_MEM_rd, MEM_WB_rd,

    input  ID_EX_MemRead,
    input  EX_MEM_RegWrite,
    input  MEM_WB_RegWrite,

    input  redirect_mispredict_i,

    input  lsu_stall,
    input  mul_stall,
    input  div_stall,
    input  if_stall,
    input  trap_flush,

    input  IF_ID_Valid,
    input  ID_EX_Valid,
    input [4:0] EX1_EX2_rd,

    input ID_EX_RegWrite,
    input EX1_EX2_RegWrite,
    input EX1_EX2_MemRead,
    input EX_MEM_MemRead,
    input ID_EX_Mul,
    input ID_EX_Div,
    input ID_EX_Csr,
    input EX1_EX2_Mul,
    input EX1_EX2_Div,
    input EX1_EX2_Csr,

    input EX1_EX2_Valid,
    input  EX_MEM_Valid,
    input  MEM_WB_Valid,

    output reg PC_hold,
    output reg IF_ID_hold,
    output reg ID_EX_hold,
    output reg EX1_EX2_hold,
    output reg EX_MEM_hold,
    output reg MEM_WB_hold,

    output reg IF_ID_flush,
    output reg ID_EX_flush,
    output reg EX1_EX2_flush,
    output reg EX_MEM_flush,
    output reg MEM_WB_flush,

    output fwd_ctrl_t fwd_ctrl_o,

    output logic raw_stall_id_ex_o,
    output logic raw_stall_id_ex_load_o,
    output logic raw_stall_id_ex_mul_o,
    output logic raw_stall_id_ex_div_o,
    output logic raw_stall_id_ex_csr_o,
    output logic raw_stall_id_ex_other_o,
    output logic raw_stall_ex1_ex2_load_o
);

    logic decode_stall;
    logic jump_req;

    // 相邻级握手：ready 从 MEM 向 IF 反向传播。
    // 当前每级之间只有一个流水寄存器，没有额外的 skid buffer；因此任一
    // 执行级不能前进时，其上游寄存器也必须保持。这仍是 ready/valid 协议，
    // 只是 backpressure 会在同一个周期穿透整条流水线。
    logic mem_ready;
    logic ex2_ready;
    logic ex1_ready;
    logic id_ready;
    logic if_ready;

    hazard_forward_unit u_hfu (
        .IF_ID_rs1        (IF_ID_rs1),
        .IF_ID_rs2        (IF_ID_rs2),

        .ID_EX_rs1        (ID_EX_rs1),
        .ID_EX_rs2        (ID_EX_rs2),
        .ID_EX_rd         (ID_EX_rd),

        .EX_MEM_rd        (EX_MEM_rd),
        .MEM_WB_rd        (MEM_WB_rd),

        .ID_EX_RegWrite       (ID_EX_RegWrite),
        .ID_EX_MemRead        (ID_EX_MemRead),
        .ID_EX_Mul            (ID_EX_Mul),
        .ID_EX_Div            (ID_EX_Div),
        .ID_EX_Csr            (ID_EX_Csr),

        .EX1_EX2_rd           (EX1_EX2_rd),
        .EX1_EX2_RegWrite     (EX1_EX2_RegWrite),
        .EX1_EX2_MemRead      (EX1_EX2_MemRead),
        .EX1_EX2_Mul          (EX1_EX2_Mul),
        .EX1_EX2_Div          (EX1_EX2_Div),
        .EX1_EX2_Csr          (EX1_EX2_Csr),
        .EX1_EX2_Valid        (EX1_EX2_Valid),

        .EX_MEM_RegWrite      (EX_MEM_RegWrite),
        .EX_MEM_MemRead       (EX_MEM_MemRead),

        .MEM_WB_RegWrite      (MEM_WB_RegWrite),

        .IF_ID_Valid      (IF_ID_Valid),
        .ID_EX_Valid      (ID_EX_Valid),
        .EX_MEM_Valid     (EX_MEM_Valid),
        .MEM_WB_Valid     (MEM_WB_Valid),

        .fwd_ctrl_o       (fwd_ctrl_o),
        .decode_stall_o   (decode_stall),

        .raw_stall_id_ex_o        (raw_stall_id_ex_o),
        .raw_stall_id_ex_load_o   (raw_stall_id_ex_load_o),
        .raw_stall_id_ex_mul_o    (raw_stall_id_ex_mul_o),
        .raw_stall_id_ex_div_o    (raw_stall_id_ex_div_o),
        .raw_stall_id_ex_csr_o    (raw_stall_id_ex_csr_o),
        .raw_stall_id_ex_other_o  (raw_stall_id_ex_other_o),
        .raw_stall_ex1_ex2_load_o (raw_stall_ex1_ex2_load_o)
    );

    jump_unit u_ju (
        .EX_Mispredict_i  (redirect_mispredict_i),
        .jump_req_o       (jump_req)
    );

    always_comb begin
        // ready=1 代表本周期可以接收上游的新数据。先从最末端的 MEM
        // 开始计算，再将反压逐级传回 IF。
        mem_ready = !lsu_stall;
        ex2_ready = mem_ready && !mul_stall && !div_stall;
        ex1_ready = ex2_ready;
        id_ready  = ex1_ready && !decode_stall;
        if_ready  = id_ready && !if_stall;

        PC_hold      = 1'b0;
        IF_ID_hold   = 1'b0;
        ID_EX_hold   = 1'b0;
        EX1_EX2_hold = 1'b0;
        EX_MEM_hold  = 1'b0;
        MEM_WB_hold  = 1'b0;

        IF_ID_flush   = 1'b0;
        ID_EX_flush   = 1'b0;
        EX1_EX2_flush = 1'b0;
        EX_MEM_flush  = 1'b0;
        MEM_WB_flush  = 1'b0;

        if (trap_flush) begin
            // redirect/flush 优先于所有反压
        end else if (jump_req) begin
            // redirect/flush 优先于所有反压
        end else if (!ex1_ready) begin
            // EX2 或 MEM 未 ready：反压沿寄存器链直接传回 PC。
            PC_hold      = 1'b1;
            IF_ID_hold   = 1'b1;
            ID_EX_hold   = 1'b1;
            EX1_EX2_hold = 1'b1;
            EX_MEM_hold  = 1'b1;
            MEM_WB_hold  = 1'b1;
        end else if (decode_stall) begin
            // ID 不能接收 consumer；IF/ID 保留 consumer，ID/EX 接收 bubble。
            PC_hold    = 1'b1;
            IF_ID_hold = 1'b1;
        end else if (!if_ready) begin
            // ICache miss：PC 停住，IF/ID 插 bubble，后级继续流动
            PC_hold     = 1'b1;
            IF_ID_hold  = 1'b0;
            ID_EX_hold  = 1'b0;
            EX1_EX2_hold = 1'b0;
            EX_MEM_hold = 1'b0;
            MEM_WB_hold = 1'b0;
        end

        if (trap_flush) begin
            IF_ID_flush  = 1'b1;
            ID_EX_flush  = 1'b1;
            EX1_EX2_flush = 1'b1;
            EX_MEM_flush = 1'b1;
            MEM_WB_flush = 1'b1;
        end else if (jump_req) begin
            // 如果 redirect 已经改到 EX/MEM 后触发，这里需要 flush EX_MEM。
            // 如果你还没做 MEM 阶段 redirect，而仍是 EX redirect，
            // 临时可以把 EX_MEM_flush 改回 1'b0。
            IF_ID_flush  = 1'b1;
            ID_EX_flush  = 1'b1;
            EX1_EX2_flush = 1'b1;
            EX_MEM_flush = 1'b1;
            MEM_WB_flush = 1'b0;
        end else if (!ex1_ready) begin
            // 下游反压期间不得制造或销毁气泡。
        end else if (decode_stall) begin
            ID_EX_flush = 1'b1;
        end else if (!if_ready) begin
            IF_ID_flush  = 1'b1;
            ID_EX_flush  = 1'b0;
            EX1_EX2_flush = 1'b0;
            EX_MEM_flush = 1'b0;
            MEM_WB_flush = 1'b0;
        end
    end

endmodule
