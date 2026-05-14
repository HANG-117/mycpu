package cpu_id_pkg;

    // ID/EX 数据包裹：这些是“重数据”，不需要复位
    typedef struct packed {
        logic [31:0] pc;
        logic [31:0] instr;
        logic [31:0] imm;
        logic [4:0]  rs1;
        logic [4:0]  rs2;
        logic [4:0]  rd;
        logic [31:0] rs1_val;       // 来自寄存器堆
        logic [31:0] rs2_val;       // 来自寄存器堆
        logic [31:0] branch_target;
        logic [31:0] pc_plus4;
        logic [31:0] pred_target;
    } id_ex_data_t;

    // ID/EX 控制包裹：这些是“灵魂”，必须受 flush 控制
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
    } id_ex_ctrl_t;

endpackage