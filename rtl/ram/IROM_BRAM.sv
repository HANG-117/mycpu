// Synchronous instruction ROM.  The address is sampled on clk and the
// corresponding word is returned with a one-cycle valid pulse.
module IROM_BRAM #(
    parameter int ADDR_WIDTH = 14,
    parameter int DEPTH      = 1 << ADDR_WIDTH,
    // A synthesis-time image can be supplied by the FPGA wrapper; simulation
    // still overrides it with +hex_file when that plusarg is present.
    parameter string INIT_FILE = ""
) (
    input  logic                  clk,
    input  logic                  en,
    input  logic [ADDR_WIDTH-1:0] addr,
    output logic                  valid,
    output logic [31:0]           data
);
    (* ram_style = "block" *) logic [31:0] mem [0:DEPTH-1];
    string hex_file;

    initial begin
`ifndef SYNTHESIS
        if ($value$plusargs("hex_file=%s", hex_file)) begin
            $readmemh(hex_file, mem);
            $display("[RTL] IROM_BRAM Loaded from: %s", hex_file);
        end else if (INIT_FILE != "") begin
`else
        if (INIT_FILE != "") begin
`endif
            $readmemh(INIT_FILE, mem);
`ifndef SYNTHESIS
            $display("[RTL] IROM_BRAM Loaded INIT_FILE: %s", INIT_FILE);
`endif
        end else begin
`ifndef SYNTHESIS
            $display("[RTL] WARNING: No hex_file specified for IROM_BRAM");
`endif
        end
    end

    always_ff @(posedge clk) begin
        valid <= en;
        if (en)
            data <= mem[addr];
    end
endmodule
