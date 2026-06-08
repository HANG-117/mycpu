`timescale 1ns / 1ps

module tb_top();

    // 1. 信号声明
    logic i_sys_clk_p;
    logic i_sys_clk_n;
    logic i_uart_rx;

    wire        o_uart_tx;
    wire [31:0] virtual_led;
    wire [39:0] virtual_seg;

    reg  [31:0] last_led;
    reg  [39:0] last_seg;

    // 2. 产生差分系统时钟，50MHz
    initial begin
        i_sys_clk_p = 1'b0;
        i_sys_clk_n = 1'b1;
        forever #10 begin
            i_sys_clk_p = ~i_sys_clk_p;
            i_sys_clk_n = ~i_sys_clk_n;
        end
    end

    // 3. 仿真控制逻辑
    initial begin
        i_uart_rx = 1'b1;
        last_led  = 32'b0;
        last_seg  = 40'b0;

        $display("[TB] Simulation Started.");

        #200000;
        $display("[TB] Simulation Timeout. Final LED=0x%08X, SEG=0x%010X", virtual_led, virtual_seg);
        $finish;
    end

    // 4. LED 变化时打印
    always @(virtual_led) begin
        if (virtual_led !== last_led) begin
            $display("[LED] Time: %0t ns | LED = 0x%08X (%0d)", $time, virtual_led, virtual_led);
            last_led <= virtual_led;
        end
    end

    // 5. SEG 变化时打印
    always @(virtual_seg) begin
        if (virtual_seg !== last_seg) begin
            $display("[SEG] Time: %0t ns | SEG = 0x%010X", $time, virtual_seg);
            last_seg <= virtual_seg;
        end
    end

    // 6. 例化顶层
    top uut (
        .i_sys_clk_p (i_sys_clk_p),
        .i_sys_clk_n (i_sys_clk_n),
        .i_uart_rx   (i_uart_rx),
        .o_uart_tx   (o_uart_tx),
        .virtual_led (virtual_led),
        .virtual_seg (virtual_seg)
    );

endmodule
