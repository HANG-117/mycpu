// 文件：cpu_pkg.sv
package cpu_pkg;

    // 将 ID 级译码出的所有控制信号和元数据打包
    typedef struct packed {
        // --- 1. 指令元数据 (Metadata) ---
        logic [31:0] pc;              // 当前指令的 PC
        logic [31:0] instr;           // 原始机器码 (主要用于查错打印)
        logic [4:0]  rd;              // 目标寄存器索引
        
        // --- 2. EX 级使用的控制信号 ---
        logic [3:0]  alu_op;          // ALU 操作码
        logic        alu_rs1_sel;     // ALU 源操作数1选择
        logic        alu_rs2_sel;     // ALU 源操作数2选择
        logic [2:0]  br_type;         // 分支类型
        logic        branch;          // 是否为普通分支指令
        logic        jump;            // 是否为跳转指令 (JAL/JALR)
        logic        jump_base_rs1;   // 是否基于 rs1 跳转 (JALR特有)
        
        // --- 3. MEM 级使用的控制信号 ---
        logic        load;            // 是否为读内存指令
        logic        store;           // 是否为写内存指令
        logic [1:0]  mem_size;        // 访存位宽 (00=B, 01=H, 10=W)
        logic        mem_unsigned;    // 是否无符号拓展
        
        // --- 4. WB 级使用的控制信号 ---
        logic        rd_valid;        // 是否需要写回寄存器堆
        logic [1:0]  wb_sel;          // 写回数据来源 (00=ALU, 01=MEM, 10=PC+4)
        
        // --- 5. 其他标记 ---
        logic        exec;            // 执行标记 (你的原版代码自带)
    } ctrl_t;

endpackage