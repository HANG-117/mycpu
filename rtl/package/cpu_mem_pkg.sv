package cpu_mem_pkg;

    typedef struct packed {
        logic [31:0] pc;
        logic [31:0] instr;
        logic [4:0]  rd;
        // MEM has already selected and formatted the architectural result.
        // Keeping only this value in MEM/WB removes the former wide WBU mux
        // from the WB -> register-file -> ID timing path.
        logic [31:0] wb_value;
        logic [31:0] next_pc;//应该执行的 PC:普通指令 ：pc + 4 ; taken branch / jump：actual_target

        // Board-only memory diagnostics.  This tag is generated from the
        // request address in MEM, then travels with the already-registered
        // architectural result.  Keeping it out of the IROM read-data path
        // prevents diagnostic capture from extending BRAM -> MEM timing.
        logic [1:0]  diag_capture_kind;

        logic [11:0] csr_addr;
        logic [31:0] csr_wdata;
    } mem_wb_data_t;

    typedef struct packed {
        logic        rd_valid;

        logic        csr;
        logic        csr_write;

        logic        sys_ecall;
        logic        sys_ebreak;
        logic        sys_mret;
        logic        sys_wfi;

        logic        exc_valid;
        logic [31:0] exc_cause;
        logic [31:0] exc_tval;
    } mem_wb_ctrl_t;

endpackage
