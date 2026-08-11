// Fixed-frequency platform time source for the RISC-V time/timeh CSRs.
// ref_clk_i is the board's fixed 50 MHz clock; cpu_clk_i may change frequency.
module ref_time_counter (
    input  logic        ref_clk_i,
    input  logic        cpu_clk_i,
    input  logic        rst_i,
    output logic [63:0] time_ticks_cpu_o
);
    logic [63:0] ref_time_bin_q;
    logic [63:0] ref_time_gray;
    (* ASYNC_REG = "TRUE" *) logic [63:0] ref_gray_cpu_d1;
    (* ASYNC_REG = "TRUE" *) logic [63:0] ref_gray_cpu_d2;

    function automatic logic [63:0] gray_to_bin64(input logic [63:0] gray);
        logic [63:0] value;
        begin
            // Parallel-prefix conversion: logarithmic XOR depth instead of a
            // 64-level serial chain on the CPU-side CSR timing path.
            value = gray;
            value = value ^ (value >> 1);
            value = value ^ (value >> 2);
            value = value ^ (value >> 4);
            value = value ^ (value >> 8);
            value = value ^ (value >> 16);
            value = value ^ (value >> 32);
            gray_to_bin64 = value;
        end
    endfunction

    always_ff @(posedge ref_clk_i or posedge rst_i) begin
        if (rst_i) begin
            ref_time_bin_q <= 64'd0;
        end else begin
            ref_time_bin_q <= ref_time_bin_q + 64'd1;
        end
    end

    assign ref_time_gray = ref_time_bin_q ^ (ref_time_bin_q >> 1);

    always_ff @(posedge cpu_clk_i or posedge rst_i) begin
        if (rst_i) begin
            ref_gray_cpu_d1 <= 64'd0;
            ref_gray_cpu_d2 <= 64'd0;
            time_ticks_cpu_o <= 64'd0;
        end else begin
            ref_gray_cpu_d1 <= ref_time_gray;
            ref_gray_cpu_d2 <= ref_gray_cpu_d1;
            time_ticks_cpu_o <= gray_to_bin64(ref_gray_cpu_d2);
        end
    end
endmodule
