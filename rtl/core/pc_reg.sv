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

    localparam logic [31:0] RESET_PC = 32'h8000_0000;
    localparam logic [17:0] IROM_PC_TAG = 18'h20000;

    logic [31:0] pc_plus4;
    logic [31:0] pc_step_target;
    logic [31:0] pc_next;
    logic        pc_curr_in_irom;
    logic        pred_target_in_irom;
    logic        redirect_target_in_irom;
    logic        pred_taken_req;
    logic        redirect_req;
    logic        stall_clear;

    function automatic logic is_one(input logic value);
        begin
            unique case (value)
                1'b1:   is_one = 1'b1;
                default: is_one = 1'b0;
            endcase
        end
    endfunction

    function automatic logic is_zero(input logic value);
        begin
            unique case (value)
                1'b0:   is_zero = 1'b1;
                default: is_zero = 1'b0;
            endcase
        end
    endfunction

    function automatic logic pc_in_irom(input logic [31:0] pc_value);
        begin
            unique case (pc_value[31:14])
                IROM_PC_TAG: pc_in_irom = 1'b1;
                default:     pc_in_irom = 1'b0;
            endcase
        end
    endfunction

    assign pc_plus4       = pc_curr_o + 32'd4;
    assign pc_curr_in_irom = pc_in_irom(pc_curr_o);
    assign pred_target_in_irom = pc_in_irom(if_pred_target_i);
    assign redirect_target_in_irom = pc_in_irom(redirect_target_i);
    assign pred_taken_req = is_one(if_pred_taken_i) && pred_target_in_irom;
    assign redirect_req = is_one(redirect_valid_i) && redirect_target_in_irom;
    assign stall_clear = is_zero(stall_i);

    always_comb begin
        pc_step_target = pc_curr_in_irom ? pc_plus4 : RESET_PC;
        if (pred_taken_req) begin
            pc_step_target = if_pred_target_i;
        end
    end

    always_comb begin
        pc_next = pc_curr_o;
        if (redirect_req) begin
            pc_next = redirect_target_i;
        end else if (stall_clear) begin
            pc_next = pc_step_target;
        end
    end

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            pc_curr_o <= RESET_PC;
        end else if (redirect_req || stall_clear) begin
            // Redirect must have priority over stall.
            pc_curr_o <= pc_next;
        end
        // stall_i == 1 and no redirect: hold current PC.
    end

`ifndef SYNTHESIS
    always_ff @(posedge clk) begin
        if (!rst) begin
            if (is_one(redirect_valid_i) && !redirect_target_in_irom) begin
                $display("[PC-XSAFE] ignored redirect target outside IROM or unknown: target=0x%08h",
                         redirect_target_i);
            end
            if (is_one(if_pred_taken_i) && !pred_target_in_irom) begin
                $display("[PC-XSAFE] ignored predicted target outside IROM or unknown: target=0x%08h",
                         if_pred_target_i);
            end
        end
    end
`endif

endmodule
