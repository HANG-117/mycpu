package cpu_ex_pkg;

    typedef struct packed {
        logic [31:0] pc;
        logic [31:0] instr;
        cpu_rob_pkg::phy_reg_t dst_phy;
        cpu_rob_pkg::rob_tag_t rob_tag;
        logic [4:0]  rd;
        logic [31:0] imm;

        logic [31:0] rs1_val;      // forwarded rs1
        logic [31:0] rs2_val;      // forwarded rs2 / store data
        logic [31:0] alu_a;
        logic [31:0] alu_b;

        // The small L0 is looked up in EX1 and its result is registered here.
        // EX2 may therefore forward a hit without putting a cache signal on the
        // pipeline ready chain.
        logic        load_hit_early;
        logic [31:0] load_rdata_early;
        // Snapshot the store epoch in the same EX1 cycle as the L0 data.
        // Sampling it later can pair pre-store data with a post-store epoch.
        logic [7:0]  load_store_epoch;

        logic [31:0] pc_plus4;
        logic [31:0] branch_target;
        logic [31:0] pred_target;

        logic [1:0] local_pht_state;
        logic [1:0] global_pht_state;
        logic [1:0] chooser_state;
        logic [7:0] local_pht_idx;
        logic [7:0] global_pht_idx;
        logic [7:0] chooser_idx;

        logic [11:0] csr_addr;
        logic [31:0] csr_src;
    } ex1_ex2_data_t;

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
        logic [2:0]  wb_sel;
        logic        pred_taken;

        logic        mul;
        logic        mul_rs1_sign;
        logic        mul_rs2_sign;
        logic        mul_sel_hign;

        logic        div;
        logic        div_signed;
        logic        div_rem;

        logic        csr;
        logic [2:0]  csr_op;

        logic        sys_ecall;
        logic        sys_ebreak;
        logic        sys_mret;
        logic        sys_wfi;

        logic        exc_valid;
        logic [31:0] exc_cause;
        logic [31:0] exc_tval;
    } ex1_ex2_ctrl_t;

    typedef struct packed {
        logic [31:0] pc;
        logic [31:0] instr;
        cpu_rob_pkg::phy_reg_t dst_phy;
        cpu_rob_pkg::rob_tag_t rob_tag;
        logic [4:0]  rd;
        logic [31:0] imm;
        logic [31:0] alu_result;
        // LOAD/STORE effective address is always rs1 + imm.  Keep it
        // separate from the generic ALU result so LSU metadata cannot depend
        // on the decoded ALU operation.
        logic [31:0] lsu_addr;
        logic [31:0] rs2_val;
        logic [31:0] rs1_val;

        // EX2 selects and formats the producer value once.  EX1 consumes this
        // compact packet directly rather than rebuilding wb_sel/load-format
        // muxes for every forwarded operand.
        logic        bypass_valid;
        logic [31:0] bypass_value;

        // Address-region decode is registered beside the EX2 result so a late
        // load response does not use alu_result[31:18] as a wide data selector.
        logic        is_dram;
        logic [1:0]  addr_offset;
        logic [7:0]  dcache_index;
        logic [5:0]  dcache_tag;
        logic [1:0]  dcache_word;
        logic [5:0]  l0_index;
        logic [9:0]  l0_tag;
        // EX2 周期 DCache 的只读提前探测结果。命中时随 EX/MEM 寄存，
        // 供下一条指令前递；miss 保持为 0，仍走正常 MEM/refill 流程。
        logic        load_hit_early;
        logic [31:0] load_rdata_early;
        logic [7:0]  load_store_epoch;
        logic [31:0] pc_plus4;

        logic        actual_taken;
        logic [31:0] actual_target;
 
        // EX 阶段产生，EX/MEM 寄存后用于 PC redirect
        logic        mispredict;
        logic [31:0] recovery_pc;

        logic [31:0] mul_result;
        logic [31:0] div_result;
        logic        mul_valid;
        logic        div_valid;

        logic [1:0]  local_pht_state;
        logic [1:0]  global_pht_state;
        logic [1:0]  chooser_state;
        logic [7:0]  local_pht_idx;
        logic [7:0]  global_pht_idx;
        logic [7:0]  chooser_idx;

        // CSR 在 EX 阶段读旧值、算新值，WB 阶段提交写入
        logic [11:0] csr_addr;
        logic [31:0] csr_rdata;
        logic [31:0] csr_wdata;

    } ex_mem_data_t;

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
        logic [2:0]  wb_sel;
        logic        mul;
        logic        div;

        logic        csr;
        logic        csr_write;

        logic        sys_ecall;
        logic        sys_ebreak;
        logic        sys_mret;
        logic        sys_wfi;

        logic        exc_valid;
        logic [31:0] exc_cause;
        logic [31:0] exc_tval;
    } ex_mem_ctrl_t;

endpackage

