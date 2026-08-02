module IROM (
    input  logic [15:0] a,
    output logic [31:0] spo
);
    logic [31:0] mem [0:16383];
    string hex_file; // 声明一个字符串变量用来存路径

    initial begin
        // 去命令行里找 "+hex_file=xxxx" 这个参数
        if ($value$plusargs("hex_file=%s", hex_file)) begin
            $readmemh(hex_file, mem);
            $display("[RTL] IROM Loaded from: %s", hex_file);
        end else begin
            $display("[RTL] WARNING: No hex_file specified. Memory uninitialized!");
        end
    end
    assign spo = mem[a[11:0]];
endmodule

