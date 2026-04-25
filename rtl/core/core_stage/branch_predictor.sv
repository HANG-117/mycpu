module branch_predictor #(
    // Branch History Table Address Width 
    parameter BTB_AW = 6  // 64����� (2^6)
)(
    input  logic        clk,
    input  logic        rst,

    // IF �׶�Ԥ��ӿ� (����߼�)
    input  logic [31:0] if_pc_i,          // ��ǰȡָ PC
    output logic        pred_taken_o,     // Ԥ���Ƿ���ת
    output logic [31:0] pred_target_o,    // Ԥ�����תĿ��

    // EX �׶θ��½ӿ� (ʱ���߼�)
    input  logic [31:0] ex_pc_i,          // EX �׶�ָ��� PC
    input  logic        ex_is_branch_i,   // EX �׶��Ƿ�Ϊ��֧/��תָ��
    input  logic        ex_actual_taken_i,// ʵ���Ƿ���ת
    input  logic [31:0] ex_actual_target_i// ʵ����תĿ��
);

    // �� 1 �����ƶ� BTB_AW λ���ұ��Զ��� 0���� 2 �� BTB_AW �η�
    localparam BTB_DEPTH = 1 << BTB_AW;

    // ==========================================================
    // 0. ״̬���������� (��� enum���������� Vivado ���� Bug)
    // ==========================================================
    localparam logic [1:0]
        Not_Taken_Strongly = 2'b00,
        Not_Taken_Weakly   = 2'b01,
        Taken_Weakly       = 2'b10,
        Taken_Strongly     = 2'b11;

    // ==========================================================
    // 1. �洢�ṹ���� (�ϸ����� RAM �� ������)
    // ==========================================================
    
    // �������塿��ǿ���� RAM��ʡ��Դ����� -1.4ns ʱ��Υ��
    (* ram_style = "distributed" *) logic [31:0] btb_target [BTB_DEPTH];
    (* ram_style = "distributed" *) logic [23:0] btb_tag    [BTB_DEPTH];

    // ������λ������ RAM ���ԣ��ۺϳɴ������� (Flip-Flops)
    // ֻ�д����������ڸ�λʱһ�����㣬��ֹ�ϰ���ʱ PC ���ٳֵ� 0 �ռ�
    logic       btb_valid [BTB_DEPTH];
    logic [1:0] bht_state [BTB_DEPTH]; // ֱ��ʹ�� logic [1:0] ����

    // ==========================================================
    // 2. ��ַ�����߼� (��ȡ Index �� Tag)
    // ==========================================================
    // IF �׶ζ�ȡ��ַ����
    wire [BTB_AW-1:0] if_idx = if_pc_i[BTB_AW+1:2];
    wire [23:0]       if_tag = if_pc_i[31:BTB_AW+2];

    // EX �׶θ��µ�ַ����
    wire [BTB_AW-1:0] ex_idx = ex_pc_i[BTB_AW+1:2];
    wire [23:0]       ex_tag = ex_pc_i[31:BTB_AW+2];

    // ==========================================================
    // 3. IF �׶Σ�Ԥ���߼� (����߼�)
    // ==========================================================
    assign pred_taken_o  = btb_valid[if_idx] && (btb_tag[if_idx] == if_tag) && (bht_state[if_idx][1]);
    
    // 如果预测不跳转，直接强行输出 0，绝对不允许未初始化的 BTB 吐出 X 态进入流水线！
    assign pred_target_o = pred_taken_o ? btb_target[if_idx] : 32'h0000_0000;
    // ==============================================

    // ==========================================================
    // 4. EX �׶Σ���λ������߼� (ʱ���߼�)
    // ==========================================================
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            for (int i = 0; i < BTB_DEPTH; i++) begin
                // ����λ����λ����������֤�ϵ���԰��������Բ���λ RAM��
                btb_valid[i] <= 1'b0;
                bht_state[i] <= Not_Taken_Weakly; 
            end
        end
        else if (ex_is_branch_i) begin
            // 1. ���� BTB ��������Ч��д���ǩ��д��Ŀ���ַ��
            btb_valid[ex_idx] <= 1'b1;
            btb_tag[ex_idx]   <= ex_tag;
            
            if (ex_actual_taken_i) begin
                btb_target[ex_idx] <= ex_actual_target_i;
            end

            // 2. ���� BHT��2 λ���ͼ�����״̬��
            // չ��Ϊ������ if-else �飬��ʹ�� (? :) ��Ŀ���������ֹ Vivado ����ð��ʱ����
            case (bht_state[ex_idx])
                Not_Taken_Strongly: begin
                    if (ex_actual_taken_i) bht_state[ex_idx] <= Not_Taken_Weakly;
                    else                   bht_state[ex_idx] <= Not_Taken_Strongly;
                end
                
                Not_Taken_Weakly: begin
                    if (ex_actual_taken_i) bht_state[ex_idx] <= Taken_Weakly;
                    else                   bht_state[ex_idx] <= Not_Taken_Strongly;
                end
                
                Taken_Weakly: begin
                    if (ex_actual_taken_i) bht_state[ex_idx] <= Taken_Strongly;
                    else                   bht_state[ex_idx] <= Not_Taken_Weakly;
                end
                
                Taken_Strongly: begin
                    if (ex_actual_taken_i) bht_state[ex_idx] <= Taken_Strongly;
                    else                   bht_state[ex_idx] <= Taken_Weakly;
                end
                
                default: begin
                    bht_state[ex_idx] <= Not_Taken_Weakly;
                end
            endcase
        end
    end

endmodule