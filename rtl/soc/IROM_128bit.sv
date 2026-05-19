module IROM_128bit (
    input  logic [9:0]  a,    // 输入的 128-bit 块地址 (来自 student_top 的 cache_mem_addr[13:4])
    output logic [127:0] spo   // 拼接好的 128-bit 输出
);

    // 用于接收 4 个例化的 32-bit 输出
    wire [31:0] word0, word1, word2, word3;

    // a[9:0] 是块地址，左移两位（拼接 2'b00）后即为该块第 0 个字的基地址
    // 由于 IROM 的地址线要求是 16 位，我们做一下高位补零扩展
    wire [15:0] base_addr = {4'b0000, a, 2'b00};

    // ============================================================
    // 例化 4 个 32-bit IROM
    // 它们内部加载相同的 hex 文件/IP COE 文件，但读取相邻的 4 个字
    // ============================================================

    IROM u_irom_word0 (
        .a   (base_addr + 16'd0), 
        .spo (word0)
    );

    IROM u_irom_word1 (
        .a   (base_addr + 16'd1), 
        .spo (word1)
    );

    IROM u_irom_word2 (
        .a   (base_addr + 16'd2), 
        .spo (word2)
    );

    IROM u_irom_word3 (
        .a   (base_addr + 16'd3), 
        .spo (word3)
    );

    // ============================================================
    // 拼接输出 (小端模式：低地址的字放在低位)
    // ============================================================
    assign spo = {word3, word2, word1, word0};

endmodule