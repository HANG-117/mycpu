module lsu (
    input  wire [31:0] alu_result,      
    input  wire [31:0] rs2_data,        // 要写入内存的数据
    input  wire [2:0]  funct3,          
    input  wire        mem_read,        // 读使能
    input  wire        mem_write,       // 写使能

    output wire [31:0] dmem_addr,       // 地址
    output reg  [31:0] dmem_wdata,      // 数据
    output wire        dmem_we,         // 内存写使能
    output reg  [3:0]  dmem_wmask,      
    input  wire [31:0] dmem_rdata,      

    output reg  [31:0] lsu_result       
);

    assign dmem_addr = {alu_result[31:2], 2'b00}; 
    assign dmem_we = mem_write;


    wire [1:0] addr_offset = alu_result[1:0];


    // Store 

    always @(*) begin
        dmem_wdata = 32'b0;
        dmem_wmask = 4'b0000;

        if (mem_write) begin
            case (funct3)
                // SB
                3'b000: begin
                    case (addr_offset)
                        2'b00: begin dmem_wmask = 4'b0001; dmem_wdata = {24'b0, rs2_data[7:0]}; end
                        2'b01: begin dmem_wmask = 4'b0010; dmem_wdata = {16'b0, rs2_data[7:0], 8'b0}; end
                        2'b10: begin dmem_wmask = 4'b0100; dmem_wdata = {8'b0, rs2_data[7:0], 16'b0}; end
                        2'b11: begin dmem_wmask = 4'b1000; dmem_wdata = {rs2_data[7:0], 24'b0}; end
                    endcase
                end
                // SH
                3'b001: begin
                    case (addr_offset[1]) 
                        1'b0: begin dmem_wmask = 4'b0011; dmem_wdata = {16'b0, rs2_data[15:0]}; end
                        1'b1: begin dmem_wmask = 4'b1100; dmem_wdata = {rs2_data[15:0], 16'b0}; end
                    endcase
                end
                // SW
                3'b010: begin
                    dmem_wmask = 4'b1111;
                    dmem_wdata = rs2_data;
                end
                default: dmem_wmask = 4'b0000;
            endcase
        end
    end

    // Load 
    always @(*) begin
        lsu_result = dmem_rdata;

        if (mem_read) begin
            case (funct3)
                // LB
                3'b000: begin
                    case (addr_offset)
                        2'b00: lsu_result = {{24{dmem_rdata[7]}},  dmem_rdata[7:0]};
                        2'b01: lsu_result = {{24{dmem_rdata[15]}}, dmem_rdata[15:8]};
                        2'b10: lsu_result = {{24{dmem_rdata[23]}}, dmem_rdata[23:16]};
                        2'b11: lsu_result = {{24{dmem_rdata[31]}}, dmem_rdata[31:24]};
                    endcase
                end
                // LH
                3'b001: begin
                    case (addr_offset[1])
                        1'b0: lsu_result = {{16{dmem_rdata[15]}}, dmem_rdata[15:0]};
                        1'b1: lsu_result = {{16{dmem_rdata[31]}}, dmem_rdata[31:16]};
                    endcase
                end
                // LW
                3'b010: begin
                    lsu_result = dmem_rdata;
                end
                // LBU
                3'b100: begin
                    case (addr_offset)
                        2'b00: lsu_result = {24'b0, dmem_rdata[7:0]};
                        2'b01: lsu_result = {24'b0, dmem_rdata[15:8]};
                        2'b10: lsu_result = {24'b0, dmem_rdata[23:16]};
                        2'b11: lsu_result = {24'b0, dmem_rdata[31:24]};
                    endcase
                end
                // LHU
                3'b101: begin
                    case (addr_offset[1])
                        1'b0: lsu_result = {16'b0, dmem_rdata[15:0]};
                        1'b1: lsu_result = {16'b0, dmem_rdata[31:16]};
                    endcase
                end
                default: lsu_result = dmem_rdata;
            endcase
        end
    end

endmodule