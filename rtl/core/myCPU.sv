module myCPU{
    input clk,
    input rst,
    
    output [31:0] irom_addr,
    input [31:0] irom_data,

    
    output [31:0] perip_addr,
    output perip_wen,
    output [1:0] perip_wmask,
    output [31:0] perip_wdata,
    input [31:0] perip_rdata
}

    logic [31:0] pc;


endmodule~