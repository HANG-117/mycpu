module pc_reg(
    input clk,
    input rst,
    input stall_i,            // ��ˮ����ͣ�źţ�1 = ���� PC ���䣩
    input pc_sel_i,           // PC ��Դѡ��0 = PC+4��1 = ��תĿ���ַ
    input [31:0] pc_target_i, // ��֧/��תĿ���ַ
    output logic [31:0] pc_curr_o     // ��ǰ PC ֵ
);

    wire [31:0] next_pc_val = (pc_sel_i) ? pc_target_i : (pc_curr_o + 32'd4);

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            pc_curr_o <= 32'h0000_0000; // ��λ�� PC �� 0x8000_0000 ��ʼ
        end else if (!stall_i) begin
            pc_curr_o <= next_pc_val;
        end
        // stall_i == 1 ʱ���ֵ�ǰ PC����ˮ����ͣ��
    end

endmodule
