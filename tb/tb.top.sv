
`timescale 1ns / 1ps

module tb_top();

    // 1. 信号声明
    logic i_sys_clk_p;
    logic i_sys_clk_n;
    logic i_uart_rx;
    
    wire        o_uart_tx;
    wire [31:0] virtual_led;
    wire [39:0] virtual_seg;

    // 2. 产生差分系统时钟 (50MHz)
    initial begin
        i_sys_clk_p = 1'b0;
        i_sys_clk_n = 1'b1;
        forever #10 begin 
            i_sys_clk_p = ~i_sys_clk_p;
            i_sys_clk_n = ~i_sys_clk_n;
        end
    end

    // 3. 增强版仿真控制逻辑
    initial begin
        i_uart_rx = 1'b1;

        $display("==================================================");
        $display("[TB] Simulation Started.");
        $display("==================================================");
        
        // 监视 PC 的变化
        // 如果嫌输出太多导致仿真太慢，可以在这行前面加 // 注释掉！
        $monitor("Time: %10t | PC: %h", $time, uut.student_top_inst.Core_cpu.pc_curr);

        // 设定仿真超时时间 (5,000,000 ns = 5 ms)
        // 如果程序很大跑不完，继续加大这个数字
        #100100; 
        
        $display("==================================================");
        $display("[TB] Simulation Timeout. Finishing...");
        $display("==================================================");
        $finish;
    end

    // 4. 例化被测设计 (UUT)
    top uut (
        .i_sys_clk_p (i_sys_clk_p),
        .i_sys_clk_n (i_sys_clk_n),
        .i_uart_rx    (i_uart_rx),
        .o_uart_tx    (o_uart_tx),
        .virtual_led  (virtual_led),
        .virtual_seg  (virtual_seg)
    );

endmodule
