module IROM (
    input  logic        clka,
    input  logic [13:0] addra,
    input  logic        ena,
    output logic [31:0] douta
);
    logic [31:0] mem [0:16383];
    string hex_file;

    initial begin
        if ($value$plusargs("hex_file=%s", hex_file)) begin
            $readmemh(hex_file, mem);
            $display("[RTL] IROM Loaded from: %s", hex_file);
        end else begin
            $display("[RTL] WARNING: No hex_file specified. Memory uninitialized!");
        end
    end

    // Match the Vivado Block Memory Generator configuration used on FPGA:
    // synchronous read with its output register enabled.  The IP interface
    // remains exactly clka/addra/ena/douta; consumers see a fixed two-cycle
    // read latency (address sample, then registered output).
    logic [31:0] bram_dout;
    always_ff @(posedge clka) begin
        if (ena) begin
            bram_dout <= mem[addra];
        end
        douta <= bram_dout;
    end
endmodule
