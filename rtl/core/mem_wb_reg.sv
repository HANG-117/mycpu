import cpu_mem_pkg::*;

module mem_wb_reg (
    input  wire        clk,
    input  wire        rst,
    input  wire        stall_i,
    input  wire        flush_i,

    input  wire        valid_i,
    output logic       valid_o,

    input  mem_wb_data_t data_i,
    input  mem_wb_ctrl_t ctrl_i,

    output mem_wb_data_t data_o,
    output mem_wb_ctrl_t ctrl_o,
    output logic         shadow_mem_wb_rd_valid_o,
    output logic [4:0]   shadow_mem_wb_rd_o
);

    (* max_fanout = "4" *) logic [4:0] shadow_mem_wb_rd;
    (* max_fanout = "4" *) logic       shadow_mem_wb_rd_valid;

    function automatic mem_wb_data_t bubble_data();
        begin
            bubble_data = '0;
            bubble_data.instr = 32'h0000_0013;
        end
    endfunction

    always_ff @(posedge clk) begin
        if (rst) begin
            data_o                  <= bubble_data();
            ctrl_o                  <= '0;
            shadow_mem_wb_rd        <= 5'd0;
            shadow_mem_wb_rd_valid  <= 1'b0;
            valid_o                 <= 1'b0;
        end else if (flush_i) begin
            data_o                  <= bubble_data();
            ctrl_o                  <= '0;
            shadow_mem_wb_rd        <= 5'd0;
            shadow_mem_wb_rd_valid  <= 1'b0;
            valid_o                 <= 1'b0;
        end else if (!stall_i) begin
            data_o                  <= data_i;
            ctrl_o                  <= ctrl_i;
            shadow_mem_wb_rd        <= data_i.rd;
            shadow_mem_wb_rd_valid  <= ctrl_i.rd_valid;
            valid_o                 <= valid_i;
        end
    end

    assign shadow_mem_wb_rd_valid_o = shadow_mem_wb_rd_valid;
    assign shadow_mem_wb_rd_o = shadow_mem_wb_rd;

endmodule
