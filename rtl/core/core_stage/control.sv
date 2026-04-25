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
        // Ĭ�ϲ���ͣ������ˢ
        PC_hold      = 1'b0;
        IF_ID_hold   = 1'b0;
        ID_EX_hold   = 1'b0;
        EX_MEM_hold  = 1'b0;
        IF_ID_flush  = 1'b0;
        ID_EX_flush  = 1'b0;
        MEM_WB_flush = 1'b0;

        // --- ���ȼ� 1��LSU �ô�ͣ�� (BRAM ģʽ����) ---
        // �� MEM �׶����ڵȴ� BRAM ���� Load ����ʱ
        if (lsu_stall) begin
            PC_hold      = 1'b1;
            IF_ID_hold   = 1'b1; 
            ID_EX_hold   = 1'b1; 
            EX_MEM_hold  = 1'b1; 
            // �ؼ����� WB ���� Flush������һ�����ݣ���ֹ����һ��д����Ч�� 0
            MEM_WB_flush = 1'b1; 
        end
        
        // --- ���ȼ� 2��ȡָͣ�� ---
        else if (if_stall) begin
            PC_hold      = 1'b1;
            IF_ID_hold   = 1'b1;
            ID_EX_flush  = 1'b1; // �� ID/EX ������
            if (EX_Mispredict) IF_ID_flush = 1'b1;
        end

        // --- ���ȼ� 3����֧Ԥ��ʧ�ܾ��� ---
        else if (EX_Mispredict) begin
            IF_ID_flush  = 1'b1;
            ID_EX_flush  = 1'b1;
        end

        // --- ���ȼ� 4��Load-Use ����ð�� ---
        else if (ID_EX_MemRead && (ID_EX_rd != 5'b0) && 
                ((ID_EX_rd == IF_ID_rs1) || (ID_EX_rd == IF_ID_rs2))) begin
            PC_hold     = 1'b1;
            IF_ID_hold  = 1'b1;
            ID_EX_flush = 1'b1;
        end
    end

endmodule
