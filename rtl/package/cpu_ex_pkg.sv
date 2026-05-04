package cpu_ex_pkg;

    // ==========================================
    // EX 到 MEM 的【数据包】 (冲刷时不需要清零)
    // ==========================================
    typedef struct packed {
        logic [31:0] pc;
        logic [31:0] instr;
        logic [4:0]  rd;
        logic [31:0] imm;
        logic [31:0] alu_result;
        logic [31:0] rs2_val;
        logic [31:0] rs1_val;
        logic [31:0] pc_plus4;
        
        // --- 新增：用于在 MEM 阶段更新预测器的“物证” ---
        logic        actual_taken;  // 记录：分支实际到底跳没跳
        logic [31:0] actual_target; // 记录：实际跳去的正确目标地址是什么
        // ------------------------------------------------
        
    } ex_mem_data_t;

    // ==========================================
    // EX 到 MEM 的【控制包】 (冲刷时必须清零关键位)
    // ==========================================
    typedef struct packed {
        logic        exec;
        logic        load;
        logic        store;
        logic        branch;
        logic        rd_valid;
        logic        jump;
        logic        jump_base_rs1;
        logic        mem_unsigned;
        logic [1:0]  mem_size;
        logic [2:0]  br_type;
        logic [3:0]  alu_op;
        logic [1:0]  wb_sel;
    } ex_mem_ctrl_t;

endpackage