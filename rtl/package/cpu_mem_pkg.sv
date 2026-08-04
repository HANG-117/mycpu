package cpu_mem_pkg;

    typedef struct packed {
        logic [31:0] pc;
        logic [31:0] instr;
        cpu_rob_pkg::phy_reg_t dst_phy;
        cpu_rob_pkg::rob_tag_t rob_tag;
        logic [4:0]  rd;
        logic [31:0] alu_result;
        // Store payload is carried to WB only as ROB completion metadata.
        // The irreversible request itself is authorized separately at the
        // oldest ROB head in MEM.
        logic [31:0] store_addr;
        logic [31:0] store_wdata;
        logic [3:0]  store_be;
        logic        store_is_mmio;
        logic [31:0] perip_rdata;
        logic [31:0] dram_rdata;
        logic [31:0] mul_result;
        logic [31:0] div_result;
        logic [31:0] pc_plus4;
        logic [31:0] next_pc;//应该执行的 PC:普通指令 ：pc + 4 ; taken branch / jump：actual_target
        logic        mul_valid;
        logic        div_valid;


        logic [11:0] csr_addr;
        logic [31:0] csr_rdata;
        logic [31:0] csr_wdata;
    } mem_wb_data_t;

    typedef struct packed {
        logic        rd_valid;
        logic [2:0]  wb_sel;
        logic        load;
        logic        mul;
        logic        div;

        logic        csr;
        logic        csr_write;

        logic        mem_unsigned;
        logic [1:0]  mem_size;
        logic        sys_ecall;
        logic        sys_ebreak;
        logic        sys_mret;
        logic        sys_wfi;

        logic        exc_valid;
        logic [31:0] exc_cause;
        logic [31:0] exc_tval;
    } mem_wb_ctrl_t;

endpackage
