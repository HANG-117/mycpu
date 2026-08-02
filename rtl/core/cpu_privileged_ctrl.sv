module cpu_privileged_ctrl (
    input  logic                          clk_i,
    input  logic                          rst_i,

    input  logic                          ex1_ex2_valid_i,
    input  cpu_ex_pkg::ex1_ex2_data_t     ex1_ex2_data_i,
    input  cpu_ex_pkg::ex1_ex2_ctrl_t     ex1_ex2_ctrl_i,
    input  logic                          ex_mem_valid_i,
    input  cpu_ex_pkg::ex_mem_data_t      ex_mem_data_i,
    input  cpu_ex_pkg::ex_mem_ctrl_t      ex_mem_ctrl_i,
    input  logic                          mem_wb_valid_i,
    input  cpu_mem_pkg::mem_wb_data_t     mem_wb_data_i,
    input  cpu_mem_pkg::mem_wb_ctrl_t     mem_wb_ctrl_i,
    input  logic                          wb_complete_valid_i,
    input  logic [1:0]                    retire_count_i,
    input  logic                          retire_boundary_valid_i,
    input  logic [31:0]                   retire_boundary_pc_i,
    input  logic [31:0]                   retire_boundary_next_pc_i,
    input  logic                          retire_boundary_exc_valid_i,
    input  logic [31:0]                   retire_boundary_exc_cause_i,
    input  logic [31:0]                   retire_boundary_exc_tval_i,
    input  logic                          retire_boundary_mret_i,
    input  logic                          csr_commit_valid_i,
    input  logic [11:0]                   csr_commit_addr_i,
    input  logic [31:0]                   csr_commit_wdata_i,
    input  logic                          rob_csr_bypass_valid_i,
    input  logic [31:0]                   rob_csr_bypass_value_i,

    input  logic                          irq_soft_i,
    input  logic                          irq_timer_i,
    input  logic                          irq_ext_i,

    output logic [31:0]                   csr_rdata_o,
    output logic                          csr_illegal_o,
    output logic [1:0]                    current_priv_o,
    output logic                          irq_pending_o,
    output logic                          trap_kill_younger_o,
    output logic                          trap_is_irq_o,
    output logic                          trap_redirect_valid_o,
    output logic [31:0]                   trap_redirect_pc_o,
    output logic                          trap_flush_o
);

    import cpu_csr_pkg::*;

    logic [31:0] csr_rdata_raw;
    logic [31:0] mtvec;
    logic [31:0] mepc;
    logic        irq_pending;
    logic [31:0] irq_cause;
    logic        trap_enter;
    logic [31:0] trap_pc;
    logic [31:0] trap_cause;
    logic [31:0] trap_tval;
    logic        trap_mret;

    // CSR read bypass remains an execution-stage concern.  Packaging it with
    // csr_file makes the read/commit split visible at one module boundary.
    always_comb begin
        csr_rdata_o = csr_rdata_raw;

        if (ex1_ex2_valid_i && ex1_ex2_ctrl_i.csr &&
            ex_mem_valid_i && ex_mem_ctrl_i.csr_write &&
            (ex_mem_data_i.csr_addr == ex1_ex2_data_i.csr_addr) &&
            (ex1_ex2_data_i.csr_addr != CSR_SATP)) begin
            csr_rdata_o = ex_mem_data_i.csr_wdata;
        end else if (ex1_ex2_valid_i && ex1_ex2_ctrl_i.csr &&
                     mem_wb_valid_i && mem_wb_ctrl_i.csr_write &&
                     (mem_wb_data_i.csr_addr == ex1_ex2_data_i.csr_addr) &&
                     (ex1_ex2_data_i.csr_addr != CSR_SATP)) begin
            csr_rdata_o = mem_wb_data_i.csr_wdata;
        end else if (ex1_ex2_valid_i && ex1_ex2_ctrl_i.csr &&
                     rob_csr_bypass_valid_i &&
                     (ex1_ex2_data_i.csr_addr != CSR_SATP)) begin
            csr_rdata_o = rob_csr_bypass_value_i;
        end else if (ex1_ex2_valid_i && ex1_ex2_ctrl_i.csr &&
                     csr_commit_valid_i &&
                     (csr_commit_addr_i == ex1_ex2_data_i.csr_addr) &&
                     (ex1_ex2_data_i.csr_addr != CSR_SATP)) begin
            csr_rdata_o = csr_commit_wdata_i;
        end
    end

    // A synchronous terminal instruction is known at WB one cycle before its
    // ROB-head trap transition.  Kill a younger MEM token immediately, then
    // use the ROB retirement boundary for the architectural redirect/state.
    assign trap_kill_younger_o =
        (wb_complete_valid_i &&
         (mem_wb_ctrl_i.exc_valid || mem_wb_ctrl_i.sys_mret)) ||
        trap_flush_o;
    assign irq_pending_o = irq_pending;

    csr_file u_csr_file (
        .clk            (clk_i),
        .rst            (rst_i),
        .csr_raddr_i    (ex1_ex2_data_i.csr_addr),
        .csr_rdata_o    (csr_rdata_raw),
        .csr_illegal_o  (csr_illegal_o),
        .csr_we_i       (csr_commit_valid_i),
        .csr_waddr_i    (csr_commit_addr_i),
        .csr_wdata_i    (csr_commit_wdata_i),
        .current_priv_o (current_priv_o),
        .trap_enter_i   (trap_enter),
        .trap_is_irq_i  (trap_is_irq_o),
        .trap_pc_i      (trap_pc),
        .trap_cause_i   (trap_cause),
        .trap_tval_i    (trap_tval),
        .mret_i         (trap_mret),
        .retire_count_i (retire_count_i),
        .msip_i         (irq_soft_i),
        .mtip_i         (irq_timer_i),
        .meip_i         (irq_ext_i),
        .mtvec_o        (mtvec),
        .mepc_o         (mepc),
        .irq_pending_o  (irq_pending),
        .irq_cause_o    (irq_cause)
    );

    trap_ctrl u_trap_ctrl (
        .commit_valid_i   (retire_boundary_valid_i),
        .commit_pc_i      (retire_boundary_pc_i),
        .commit_next_pc_i (retire_boundary_next_pc_i),
        .exc_valid_i      (retire_boundary_exc_valid_i),
        .exc_cause_i      (retire_boundary_exc_cause_i),
        .exc_tval_i       (retire_boundary_exc_tval_i),
        .sys_mret_i       (retire_boundary_mret_i),
        .irq_pending_i    (irq_pending),
        .irq_cause_i      (irq_cause),
        .mtvec_i          (mtvec),
        .mepc_i           (mepc),
        .trap_enter_o     (trap_enter),
        .trap_is_irq_o    (trap_is_irq_o),
        .trap_pc_o        (trap_pc),
        .trap_cause_o     (trap_cause),
        .trap_tval_o      (trap_tval),
        .mret_o           (trap_mret),
        .redirect_valid_o (trap_redirect_valid_o),
        .redirect_pc_o    (trap_redirect_pc_o),
        .flush_o          (trap_flush_o)
    );

endmodule
