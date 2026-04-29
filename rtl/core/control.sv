module control(
    // ���룺�Ĵ�����ţ���������ǰ�ݺ� Load-Use ��ͻ��⣩
    input  [4:0] IF_ID_rs1, IF_ID_rs2,
    input  [4:0] ID_EX_rs1, ID_EX_rs2,
    input  [4:0] ID_EX_rd,
    input  [4:0] EX_MEM_rd,
    input  [4:0] MEM_WB_rd,

    // ���룺��Ҫ�Ŀ����ź�
    input  ID_EX_MemRead,
    input  EX_MEM_RegWrite,
    input  MEM_WB_RegWrite,
    
    // ���룺��ת��ͣ���ź�
    input  EX_Mispredict,    // ��֧Ԥ��ʧ��
    input  lsu_stall,        // MEM �׶� BRAM ���ӳ�ͣ��
    input  if_stall,         // IF �׶� BRAM ���ӳ�ͣ��

    // ���������ǰ���ź� (00:���ԼĴ���, 10:����EX/MEM, 01:����MEM/WB)
    output reg [1:0] ForwardA, ForwardB,

    // �������ˮ�߼Ĵ��������ź�
    output reg PC_hold,
    output reg IF_ID_hold,
    output reg ID_EX_hold,
    output reg EX_MEM_hold,
    output reg IF_ID_flush,
    output reg ID_EX_flush,
    output reg MEM_WB_flush
);

    // ==========================================
    // 1. ����ǰ�� (Forwarding Unit)
    // ==========================================
    always @(*) begin
        ForwardA = 2'b00;
        ForwardB = 2'b00;

        // ת������ EX/MEM ���Ľ��
        if (EX_MEM_RegWrite && (EX_MEM_rd != 5'b0) && (EX_MEM_rd == ID_EX_rs1))
            ForwardA = 2'b10;
        // ת������ MEM/WB ���Ľ��
        else if (MEM_WB_RegWrite && (MEM_WB_rd != 5'b0) && (MEM_WB_rd == ID_EX_rs1))
            ForwardA = 2'b01;

        if (EX_MEM_RegWrite && (EX_MEM_rd != 5'b0) && (EX_MEM_rd == ID_EX_rs2))
            ForwardB = 2'b10;
        else if (MEM_WB_RegWrite && (MEM_WB_rd != 5'b0) && (MEM_WB_rd == ID_EX_rs2))
            ForwardB = 2'b01;
    end

    // ==========================================
    // 2. ͣ�����ˢ���� (Hazard Detection Unit)
    // ==========================================
    always @(*) begin
        // 默认不暂停、不冲刷
        PC_hold      = 1'b0;
        IF_ID_hold   = 1'b0;
        ID_EX_hold   = 1'b0;
        EX_MEM_hold  = 1'b0;
        IF_ID_flush  = 1'b0;
        ID_EX_flush  = 1'b0;
        MEM_WB_flush = 1'b0;

        // --- 优先级 1：LSU 访存停顿 (最高优先级，必须冻结全线) ---
        if (lsu_stall) begin
            PC_hold      = 1'b1;
            IF_ID_hold   = 1'b1; 
            ID_EX_hold   = 1'b1; 
            EX_MEM_hold  = 1'b1;
            MEM_WB_flush = 1'b1;
        end
        
        // 优先级 2：分支预测失败纠错 (必须提权！)
        else if (EX_Mispredict) begin
            // 明确把 PC_hold 设为 0，允许 pc_reg 吞入 ex_recovery_target_i
            PC_hold      = 1'b0; 
            IF_ID_flush  = 1'b1;
            ID_EX_flush  = 1'b1;
        end

        // 优先级 3：取指停顿 (降级)
        else if (if_stall) begin
            PC_hold      = 1'b1;
            IF_ID_hold   = 1'b1;
            ID_EX_flush  = 1'b1; // 给 ID/EX 发气泡，避免流水线重复执行
        end

        // --- 优先级 4：Load-Use 数据冒险 ---
        else if (ID_EX_MemRead && (ID_EX_rd != 5'b0) && 
                ((ID_EX_rd == IF_ID_rs1) || (ID_EX_rd == IF_ID_rs2))) begin
            PC_hold     = 1'b1;
            IF_ID_hold  = 1'b1;
            ID_EX_flush = 1'b1;
        end
    end

endmodule