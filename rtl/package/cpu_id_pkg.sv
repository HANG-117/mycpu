package cpu_id_pkg;

    typedef struct packed {
        logic [31:0] pc;
        logic [31:0] instr;
        logic [31:0] imm;
        logic [4:0]  rs1;
        logic [4:0]  rs2;
        logic [4:0]  rd;
        logic [31:0] rs1_val;
        logic [31:0] rs2_val;
        logic [31:0] branch_target;
        logic [31:0] pc_plus4;
        logic [31:0] pred_target;
        logic [1:0] local_pht_state;
        logic [1:0] global_pht_state;
        logic [1:0] chooser_state;
        logic [7:0] local_pht_idx;
        logic [7:0] global_pht_idx;
        logic [7:0] chooser_idx;

        // CSR 元信息
        logic [11:0] csr_addr;
        logic [4:0]  csr_zimm;
    } id_ex_data_t;

    typedef struct packed {
        logic        exec;
        logic        load;
        logic        store;
        logic        branch;
        logic        rd_valid;
        logic        uses_rs1;
        logic        uses_rs2;
        logic        jump;
        logic        jump_base_rs1;
        logic        mem_unsigned;
        logic [1:0]  mem_size;
        logic [2:0]  br_type;
        logic [3:0]  alu_op;
        logic [2:0]  wb_sel;
        logic        alu_rs1_sel;
        logic        alu_rs2_sel;
        logic        pred_taken;
        logic        mul;
        logic        mul_rs1_sign;
        logic        mul_rs2_sign;
        logic        mul_sel_hign;
        logic        div;
        logic        div_signed;
        logic        div_rem;

        // CSR / SYSTEM 控制
        logic        csr;
        logic [2:0]  csr_op;
        logic        csr_imm;

        logic        sys_ecall;
        logic        sys_ebreak;
        logic        sys_mret;
        logic        sys_wfi;

        // 前级只携带异常有效位和 cause。非法指令的 tval 在 EX2
        // 使用已经寄存的 instr 重建，避免 32 位 instr/tval 选择网络
        // 进入 ID/EX 的宽控制路径。
        logic        exc_valid;
        logic [31:0] exc_cause;
    } id_ex_ctrl_t;

endpackage
