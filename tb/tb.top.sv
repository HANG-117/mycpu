`timescale 1ns / 1ps

module tb_top();

    // 1. 声明连接 top 顶层的信号
    logic i_sys_clk_p;
    logic i_sys_clk_n;
    logic i_uart_rx;
    
    // 2. 产生差分时钟 (假设输入板载时钟是 50MHz，周期 20ns)
    initial begin
        i_sys_clk_p = 1'b0;
        i_sys_clk_n = 1'b1;
        forever #10 begin // 每 10ns 翻转一次
            i_sys_clk_p = ~i_sys_clk_p;
            i_sys_clk_n = ~i_sys_clk_n;
        end
    end

    // 3. 产生复位和外设初始状态
    initial begin
        i_uart_rx = 1'b1; // UART 空闲为高电平
        
        // 如果你的系统需要按键复位，你可能需要在这里驱动对应的虚拟按键
        // 例如：virtual_key[0] = 0; #100 virtual_key[0] = 1;
    end

    // 4. 例化你的真实顶层 top
    top u_top (
        .i_sys_clk_p (i_sys_clk_p),
        .i_sys_clk_n (i_sys_clk_n),
        .i_uart_rx   (i_uart_rx)
        // 这里的其他输入输出如果不连，默认就是高阻态 Z，对于输出无所谓
    );

endmodule