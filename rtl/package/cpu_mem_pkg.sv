// cpu_mem_pkg.sv (或加入到你现有的 package 中)
package cpu_mem_pkg;

    // ==========================================
    // MEM 级输出发往 WB 级的【数据包】
    // ==========================================
    typedef struct packed {
        logic [31:0] pc;
        logic [31:0] instr;
        logic [4:0]  rd;
        logic [31:0] alu_result;  // ALU 的计算结果 (部分指令直接写回这个)
        logic [31:0] mem_result;  // 从内存读出的数据 (Load 指令写回这个)
        logic [31:0] pc_plus4;    // PC + 4 (JAL/JALR 指令写回这个)
    } mem_wb_data_t;

    // ==========================================
    // MEM 级输出发往 WB 级的【控制包】
    // (冲刷时，流水线寄存器必须清零这些位)
    // ==========================================
    typedef struct packed {
        logic        rd_valid;    // 是否需要写回寄存器
        logic [1:0]  wb_sel;      // 写回数据选择 (0: alu_result, 1: mem_result, 2: pc_plus4)
        logic        load;        // 是否是 Load 指令 (可选，有时调试或特殊控制有用)
    } mem_wb_ctrl_t;

    
endpackage