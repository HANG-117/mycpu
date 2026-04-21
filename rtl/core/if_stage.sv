module if_stage(
    input clk,                     // 新增：时钟信号
    input rst,                     // 新增：高电平复位信号
    input lsu_stall_i,             // 新增：来自控制单元或访存的全局停顿信号

    input [31:0] pc_from_reg_i,    // 来自 PC 寄存器的当前 PC 值
    output [31:0] if_pc_o,         // 透传至 IF/ID 寄存器的 PC

    output [31:0] if_irom_addr_o,  // 指令存储器地址
    input [31:0] if_irom_data_i,   // 从指令存储器读出的指令

    output [31:0] if_instr_o,      // 当前周期取到的指令
    output logic if_is_nop_o,      // IF阶段是否为空操作（NOP）
    
    output logic if_stall_o        // 新增：输出给控制单元的取指停顿请求
);

    // ==========================================
    // IROM BRAM 1拍延迟吸收状态机
    // ==========================================
    logic if_wait_q;
    
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            if_wait_q <= 1'b0;
        end else if (!lsu_stall_i) begin
            // 当流水线没有被访存卡住时，取指状态机自我交替翻转 (0等1放行)
            if_wait_q <= ~if_wait_q;
        end
    end

    // 当状态机为0时，说明刚发出地址，需要向控制器请求停顿流水线1拍
    assign if_stall_o = !if_wait_q;

    // 组合逻辑透传
    assign if_irom_addr_o = pc_from_reg_i; // 将 PC 直接送给指令 ROM
    assign if_instr_o = if_irom_data_i;    // 读出数据即为当前指令（在if_wait_q为1时生效）
    assign if_pc_o = pc_from_reg_i;        // PC 透传
    
    // IF 阶段是否为 NOP：取决于取到的指令是否为 NOP
    // NOP 指令编码为 32'h0000_0013 (ADDI x0, x0, 0)
    assign if_is_nop_o = 1'b0;

endmodule