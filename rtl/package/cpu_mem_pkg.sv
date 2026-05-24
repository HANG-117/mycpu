package cpu_mem_pkg;

    typedef struct packed {
        logic [31:0] pc;
        logic [31:0] instr;
        logic [4:0]  rd;
        logic [31:0] alu_result;
        logic [31:0] mem_result;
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
        
        logic [1:0]  mem_size;     // 标识访存大小 (00:Byte, 01:Half, 10:Word)
        logic        mem_unsigned; // 标识是否无符号扩展 (1:无符号, 0:有符号)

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
    } mem_wb_ctrl_t;

endpackage
