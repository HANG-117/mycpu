module pc_reg(
    input  logic        clk,
    input  logic        rst,
    input  logic        stall_i,

    // Unified redirect interface: trap/mret/branch recovery all use this path.
    input  logic        redirect_valid_i,
    input  logic [31:0] redirect_target_i,

    // Branch prediction interface.
    input  logic        if_pred_taken_i,
    input  logic [31:0] if_pred_target_i,

    output logic [31:0] pc_curr_o
);

    logic [31:0] pc_plus4;
    logic [31:0] pc_step_target;
    logic [31:0] pc_next;

    assign pc_plus4       = pc_curr_o + 32'd4;
    assign pc_step_target = if_pred_taken_i ? if_pred_target_i : pc_plus4;

    always_comb begin
        pc_next = pc_curr_o;
        if (redirect_valid_i) begin
            pc_next = redirect_target_i;
        end else if (!stall_i) begin
            pc_next = pc_step_target;
        end
    end

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            pc_curr_o <= 32'h8000_0000;
        end else if (redirect_valid_i || !stall_i) begin
            // Redirect must have priority over stall.
            pc_curr_o <= pc_next;
        end
        // stall_i == 1 and no redirect: hold current PC.
    end

endmodule
