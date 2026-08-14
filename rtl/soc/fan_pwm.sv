module fan_pwm #(
    parameter int unsigned CLK_HZ = 100_000_000,
    parameter int unsigned PWM_HZ = 25_000
)(
    input  logic       clk,
    input  logic [7:0] duty,      // 0~100
    output logic       pwm_out
);


localparam int unsigned PERIOD = CLK_HZ / PWM_HZ;
localparam int unsigned TICKS_PER_PERCENT = PERIOD / 100;


// 100MHz / 25kHz = 4000
logic [31:0] counter = 32'd0;


always_ff @(posedge clk)
begin
    if (counter >= PERIOD - 1)
        counter <= 32'd0;
    else
        counter <= counter + 1'b1;
end


logic [31:0] high_ticks;

assign high_ticks = TICKS_PER_PERCENT * duty;


assign pwm_out =
    (duty >= 100) ? 1'b1 :
    (duty ==   0) ? 1'b0 :
                    (counter < high_ticks);


endmodule
