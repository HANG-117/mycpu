module if_stage(
    input clk,
    input rst,
    input if_id_hold_i,     // 新增：来自控制器的 IF/ID 寄存器保持信号
    input if_id_flush_i,    // 新增：来自控制器的 IF/ID 冲刷信号

    input [31:0] pc_from_reg_i,    // 当前最新的 PC
    output [31:0] if_pc_o,         // 延迟一拍后，与指令对齐的 PC

    output [31:0] if_irom_addr_o,  // 直接送给 BRAM 的地址
    input  [31:0] if_irom_data_i,  // BRAM 吐出的 1 拍延迟指令

    output [31:0] if_instr_o,      // 最终送给 IF/ID 的指令
    output logic  if_is_nop_o,
    
    output logic  if_stall_o       // 告诉控制器：IF阶段不再请求主动停顿了！
);

    // 彻底消灭取指主动停顿，IPC恢复 1.0！
    assign if_stall_o = 1'b0; 

    // BRAM 地址直接接当前 PC，让它一直读
    assign if_irom_addr_o = pc_from_reg_i;

    // ==========================================
    // 1. PC 延迟一拍 (对其 BRAM 的读延迟)
    // ==========================================
    logic [31:0] pc_delayed;
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            pc_delayed <= 32'h8000_0000;
        end else if (!if_id_hold_i) begin
            // 只有在流水线没被冻结时，才更新延迟的 PC
            pc_delayed <= pc_from_reg_i;
        end
    end
    assign if_pc_o = pc_delayed;

    // ==========================================
    // 2. 分支冲刷的第二拍气泡产生器 (吸收 BRAM 废数据)
    // ==========================================
    logic flush_delay_q;
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            flush_delay_q <= 1'b0;
        end else begin
            // 记住上一拍是否发生了冲刷
            flush_delay_q <= if_id_flush_i;
        end
    end

    // ==========================================
    // 3. Skid Buffer (阴影寄存器) - 防止数据丢失
    // ==========================================
    logic [31:0] shadow_instr;
    logic shadow_valid;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            shadow_valid <= 1'b0;
            shadow_instr <= 32'b0;
        end else if (if_id_flush_i || flush_delay_q) begin
            // 如果正在冲刷，阴影寄存器清空
            shadow_valid <= 1'b0;
        end else if (if_id_hold_i && !shadow_valid) begin
            // 流水线刚被冻结的第一拍，把 BRAM 吐出的指令抢救到阴影寄存器中
            shadow_valid <= 1'b1;
            shadow_instr <= if_irom_data_i;
        end else if (!if_id_hold_i) begin
            // 冻结解除，清空阴影寄存器状态
            shadow_valid <= 1'b0;
        end
    end

    // ==========================================
    // 4. 最终指令输出多路选择
    // ==========================================
    logic [31:0] actual_instr;
    // 如果阴影寄存器里有抢救下来的数据，优先用它；否则用 BRAM 刚吐出的数据
    assign actual_instr = shadow_valid ? shadow_instr : if_irom_data_i;
    
    // 如果正处于冲刷的第二拍，强制塞入 NOP (0x0000_0013)
    assign if_instr_o = flush_delay_q ? 32'h0000_0013 : actual_instr;
    
    // 传递给验证平台或后级的 NOP 标志
    assign if_is_nop_o = flush_delay_q;

endmodule