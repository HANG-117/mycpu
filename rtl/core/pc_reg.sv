module pc_reg(
    input clk,
    input rst,
    input stall_i,            // 流水线暂停信号

    // ==========================================================
    // 新增：分支预测与异常恢复接口
    // ==========================================================
    input ex_mispredict_i,         // 最高优先级：EX级发出的预测失败/需要冲刷的信号
    input [31:0] ex_recovery_target_i, // 预测失败时，真正应该跳转的恢复地址

    input if_pred_taken_i,         // 次高优先级：IF级分支预测器说“预测要跳”
    input [31:0] if_pred_target_i, // IF级分支预测器给出的预测地址

    output logic [31:0] pc_curr_o  // 当前 PC 值
);

    // 内部信号定义
    logic rst_done; 

    // 【核心修改】：拍平的多路选择器 (扁平化，极大优化时序)
    logic [31:0] next_pc_val;
    always_comb begin
        if (ex_mispredict_i) begin
            // 优先级 1：发现预测错了，必须强行纠正回正确的路线
            next_pc_val = ex_recovery_target_i; 
        end else if (if_pred_taken_i) begin
            // 优先级 2：目前没发现错误，且预测器说要跳，那就跟着预测走
            next_pc_val = if_pred_target_i;     
        end else begin
            // 优先级 3：什么事都没有，老老实实执行下一条指令
            next_pc_val = pc_curr_o + 32'd4;    
        end
    end

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            pc_curr_o <= 32'h8000_0000; // 复位回到入口地址
            rst_done  <= 1'b0;          // 复位期间标记为“未就绪”
        end else if (!stall_i) begin
            if (!rst_done) begin
                // 保留原有的优良设计：强制停顿一拍等待 BRAM 数据
                pc_curr_o <= 32'h8000_0000; 
                rst_done  <= 1'b1;      
            end else begin
                pc_curr_o <= next_pc_val; // 接收全新的扁平化选择器结果
            end
        end
    end

endmodule