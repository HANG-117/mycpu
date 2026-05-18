module trap_ctrl import cpu_csr_pkg::*; (
    input  logic        commit_valid_i,
    input  logic [31:0] commit_pc_i,
    input  logic [31:0] commit_next_pc_i,

    input  logic        exc_valid_i,
    input  logic [31:0] exc_cause_i,
    input  logic [31:0] exc_tval_i,

    input  logic        sys_mret_i,

    input  logic        irq_pending_i,
    input  logic [31:0] irq_cause_i,

    input  logic [31:0] mtvec_i,
    input  logic [31:0] mepc_i,

    output logic        trap_enter_o,
    output logic        trap_is_irq_o,
    output logic [31:0] trap_pc_o,
    output logic [31:0] trap_cause_o,
    output logic [31:0] trap_tval_o,

    output logic        mret_o,

    output logic        redirect_valid_o,
    output logic [31:0] redirect_pc_o,

    output logic        flush_o
);

    logic [31:0] mtvec_base;
    logic [1:0]  mtvec_mode;

    assign mtvec_base = {mtvec_i[31:2], 2'b00};
    assign mtvec_mode = mtvec_i[1:0];

    always_comb begin
        trap_enter_o    = 1'b0;
        trap_is_irq_o   = 1'b0;
        trap_pc_o       = 32'b0;
        trap_cause_o    = 32'b0;
        trap_tval_o     = 32'b0;
        mret_o          = 1'b0;
        redirect_valid_o = 1'b0;
        redirect_pc_o    = 32'b0;
        flush_o          = 1'b0;

        if (commit_valid_i && exc_valid_i) begin
            // 同步异常：mepc 指向当前出问题的指令
            trap_enter_o     = 1'b1;
            trap_is_irq_o    = 1'b0;
            trap_pc_o        = commit_pc_i;
            trap_cause_o     = exc_cause_i;
            trap_tval_o      = exc_tval_i;
            redirect_valid_o = 1'b1;
            redirect_pc_o    = mtvec_base;
            flush_o          = 1'b1;
        end else if (commit_valid_i && sys_mret_i) begin
            // mret：从 trap handler 返回
            mret_o           = 1'b1;
            redirect_valid_o = 1'b1;
            redirect_pc_o    = mepc_i;
            flush_o          = 1'b1;
        end else if (commit_valid_i && irq_pending_i) begin
            // 异步中断：当前指令已经提交，mepc 指向下一条
            trap_enter_o     = 1'b1;
            trap_is_irq_o    = 1'b1;
            trap_pc_o        = commit_next_pc_i;
            trap_cause_o     = irq_cause_i;
            trap_tval_o      = 32'b0;
            redirect_valid_o = 1'b1;

            if (mtvec_mode == 2'b01)
                redirect_pc_o = mtvec_base + {irq_cause_i[29:0], 2'b00};
            else
                redirect_pc_o = mtvec_base;

            flush_o = 1'b1;
        end
    end

endmodule
