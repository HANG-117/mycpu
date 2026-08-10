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

    // Match a Vivado Block Memory Generator without an extra output
    // register: address is sampled on clka, then douta changes after the edge.
    always_ff @(posedge clka) begin
        if (ena) begin
            douta <= mem[addra];
        end
    end
endmodule
