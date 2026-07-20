`timescale 1ns / 1ps

module tb_top();

    // 1. 信号声明
    logic i_sys_clk_p;
    logic i_sys_clk_n;
    logic i_uart_rx;

    wire        o_uart_tx;
    wire [31:0] virtual_led;
    wire [39:0] virtual_seg;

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

        $display("[TB] Simulation Started.");

        // 注意：CPU 实例名是 cpu_inst，不是 Core_cpu
        $monitor("Time: %t | PC: %h",
                 $time,
                 uut.student_top_inst.cpu_inst.pc_curr);

        #10000000;
        $display("[TB] Simulation Timeout. Finishing...");
        $finish;
    end

    // 4. 例化顶层
    top uut (
        .i_sys_clk_p (i_sys_clk_p),
        .i_sys_clk_n (i_sys_clk_n),
        .i_uart_rx   (i_uart_rx),
        .o_uart_tx   (o_uart_tx),
        .virtual_led (virtual_led),
        .virtual_seg (virtual_seg)
    );

endmodule