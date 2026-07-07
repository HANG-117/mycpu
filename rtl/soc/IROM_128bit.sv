module IROM_128bit (
    input  logic [9:0]  a,    // 输入的 128-bit 块地址 (来自 student_top 的 cache_mem_addr[13:4])
    output logic [127:0] spo   // 拼接好的 128-bit 输出
);

    // 用于接收 4 个例化的 32-bit 输出
    wire [31:0] word0, word1, word2, word3;

    // a[9:0] 是 128-bit 块地址，末两位直接拼出块内 4 个 32-bit 字地址。
    // 不使用 base_addr + 常数，避免加法器进入 IROM 地址路径。
    wire [15:0] word0_addr = {4'b0000, a, 2'b00};
    wire [15:0] word1_addr = {4'b0000, a, 2'b01};
    wire [15:0] word2_addr = {4'b0000, a, 2'b10};
    wire [15:0] word3_addr = {4'b0000, a, 2'b11};

    // ============================================================
    // 例化 4 个 32-bit IROM
    // 它们内部加载相同的 hex 文件/IP COE 文件，但读取相邻的 4 个字
    // ============================================================

    IROM u_irom_word0 (
        .a   (word0_addr),
        .spo (word0)
    );

    IROM u_irom_word1 (
        .a   (word1_addr),
        .spo (word1)
    );

    IROM u_irom_word2 (
        .a   (word2_addr),
        .spo (word2)
    );

    IROM u_irom_word3 (
        .a   (word3_addr),
        .spo (word3)
    );

    // ============================================================
    // 拼接输出 (小端模式：低地址的字放在低位)
    // ============================================================
    assign spo = {word3, word2, word1, word0};

endmodule
