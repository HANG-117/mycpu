module IROM_128bit (
    input  logic        clka,
    input  logic        ena,
    input  logic [11:0] a,    // 128-bit 块地址
    output logic [127:0] spo   // 拼接好的 128-bit 输出
);

    // 用于接收 4 个例化的 32-bit 输出
    wire [31:0] word0, word1, word2, word3;

    // 末两位直接拼出块内 4 个 32-bit 字地址，避免加法器进入地址路径。
    wire [13:0] word0_addr = {a, 2'b00};
    wire [13:0] word1_addr = {a, 2'b01};
    wire [13:0] word2_addr = {a, 2'b10};
    wire [13:0] word3_addr = {a, 2'b11};

    // ============================================================
    // 例化 4 个同步读 32-bit IROM；它们加载相同镜像并读取相邻 4 个字。
    // ============================================================

    IROM u_irom_word0 (
        .clka  (clka),
        .addra (word0_addr),
        .ena   (ena),
        .douta (word0)
    );

    IROM u_irom_word1 (
        .clka  (clka),
        .addra (word1_addr),
        .ena   (ena),
        .douta (word1)
    );

    IROM u_irom_word2 (
        .clka  (clka),
        .addra (word2_addr),
        .ena   (ena),
        .douta (word2)
    );

    IROM u_irom_word3 (
        .clka  (clka),
        .addra (word3_addr),
        .ena   (ena),
        .douta (word3)
    );

    // ============================================================
    // 拼接输出 (小端模式：低地址的字放在低位)
    // ============================================================
    assign spo = {word3, word2, word1, word0};

endmodule
