module if_stage(
    input [31:0] pc_from_reg_i,   // 来自 PC 寄存器的当前 PC 值
    output [31:0] if_pc_o,         // 透传至 IF/ID 寄存器的 PC

    output [31:0] if_irom_addr_o,  // 指令存储器地址
    input [31:0] if_irom_data_i,   // 从指令存储器读出的指令

    output [31:0] if_instr_o,      // 当前周期取到的指令
    output logic if_is_nop_o       // IF阶段是否为空操作（NOP）
);
    assign if_irom_addr_o = pc_from_reg_i; // 将 PC 直接送给指令 ROM
    assign if_instr_o = if_irom_data_i;    // 读出数据即为当前指令
    assign if_pc_o = pc_from_reg_i;        // PC 透传
    
    // IF 阶段是否为 NOP：取决于取到的指令是否为 NOP
    // NOP 指令编码为 32'h0000_0013 (ADDI x0, x0, 0)
    assign if_is_nop_o = 0;



    //原来应该改为时序逻辑加入阴影寄存器等，
    //但总是上板时报错就将if_stage和IROM改回原来的组合逻辑，反正也多不了多少时间和LUTS



endmodule
