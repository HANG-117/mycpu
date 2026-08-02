module cpu_redirect_ctrl (
    input  logic        trap_redirect_valid_i,
    input  logic [31:0] trap_redirect_pc_i,
    input  logic        trap_flush_i,
    input  logic        mem_mispredict_i,
    input  logic [31:0] mem_recovery_pc_i,

    input  logic        front_redirect_valid_i,
    input  logic [31:0] front_redirect_target_i,

    output logic        redirect_valid_o,
    output logic [31:0] redirect_target_o,
    output logic        pc_redirect_valid_o,
    output logic [31:0] pc_redirect_target_o
);

    // Architectural redirects are ordered by severity/age: trap or MRET,
    // then a resolved backend branch.  An IF-queue L1 correction repairs only
    // the frontend and therefore has the lowest priority.
    always_comb begin
        redirect_valid_o  = 1'b0;
        redirect_target_o = 32'b0;
        if (trap_redirect_valid_i) begin
            redirect_valid_o  = 1'b1;
            redirect_target_o = trap_redirect_pc_i;
        end else if (mem_mispredict_i) begin
            redirect_valid_o  = 1'b1;
            redirect_target_o = mem_recovery_pc_i;
        end
    end

    assign pc_redirect_valid_o = redirect_valid_o ||
        (!trap_flush_i && !mem_mispredict_i && front_redirect_valid_i);
    assign pc_redirect_target_o = redirect_valid_o
                                ? redirect_target_o
                                : front_redirect_target_i;

endmodule
