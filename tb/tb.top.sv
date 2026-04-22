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
        // 初始化信号
        i_uart_rx = 1'b1;

        // 【关键改动】：虽然 top.sv 内部有复位，但我们在 TB 启动瞬间
        // 最好确保初态是确定的。
        $display("[TB] Simulation Started.");
        
        // 监视 PC 的变化，方便你在控制台一眼看到 PC 是不是从 80000000 开始的
        // 注意：这里的路径 "uut.Core_cpu.pc_curr" 需根据你实际层级检查
        $monitor("Time: %t | PC: %h", $time, uut.student_top_inst.Core_cpu.pc_curr);

        // 设定仿真运行总时长
        #100000; 
        $display("[TB] Simulation Timeout. Finishing...");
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