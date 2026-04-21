`timescale 1ns / 1ps

module tb_top();

    // ==========================================
    // 1. 声明连接 top 模块的输入信号 (必须是 reg 或 logic)
    // ==========================================
    logic i_sys_clk_p;
    logic i_sys_clk_n;
    logic i_uart_rx;
    
    // ==========================================
    // 2. 声明连接 top 模块的输出信号 (必须是 wire)
    // ==========================================
    wire        o_uart_tx;
    wire [31:0] virtual_led;
    wire [39:0] virtual_seg;

    // ==========================================
    // 3. 产生差分系统时钟
    // 假设板载差分输入时钟为 50MHz (周期 20ns)，则半周期为 10ns
    // 如果你的板子物理晶振是 200MHz，请把这里的 #10 改成 #2.5
    // ==========================================
    initial begin
        i_sys_clk_p = 1'b0;
        i_sys_clk_n = 1'b1;
        forever #10 begin // 每 10ns 翻转一次
            i_sys_clk_p = ~i_sys_clk_p;
            i_sys_clk_n = ~i_sys_clk_n;
        end
    end

    // ==========================================
    // 4. 产生外设初始状态与控制仿真运行时间
    // ==========================================
    initial begin
        i_uart_rx = 1'b1; // UART 接收端默认保持高电平（空闲状态）
        
        // 你的系统复位是靠 PLL 内部的 locked 信号产生的 (w_clk_rst = ~locked)，
        // 所以我们不需要在 TB 里手动给复位，只需等待时钟稳定即可。

        // 设定仿真运行时长 (例如 50000ns)，时间到了自动停止，防止电脑卡死
        #50000; 
        $display("========================================");
        $display("   Simulation Completed Successfully!   ");
        $display("========================================");
        $finish; // 结束仿真
    end

    // ==========================================
    // 5. 实例化你的顶层模块 top
    // ==========================================
    top u_top (
        .i_sys_clk_p (i_sys_clk_p),
        .i_sys_clk_n (i_sys_clk_n),
        .i_uart_rx   (i_uart_rx),
        
        // 【关键修复】：将输出端口全部接出，确保仿真器能抓取到波形
        .o_uart_tx   (o_uart_tx),
        .virtual_led (virtual_led),
        .virtual_seg (virtual_seg)
    );

endmodule