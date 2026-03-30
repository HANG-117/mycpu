module lsu (
    input  wire        clk,             
    input  wire        rst,
    input  wire [31:0] alu_result,      
    input  wire [31:0] rs2_data,        
    input  wire        mem_unsigned,    // 对应ex_mem_mem_unsigned_o
    input  wire [1:0]  mem_size,        // 对应ex_mem_mem_size_o        
    input  wire        mem_read,        //读使能
    input  wire        mem_write,       //写使能

    output wire [31:0] dmem_addr,       //RAM地址
    output reg  [31:0] dmem_wdata,      //写入RAM的数据
    output wire        dmem_we,         //RAM写使能
    output reg  [3:0]  dmem_wmask,      //写掩码
    input  wire [31:0] dmem_rdata,      //从RAM读出的数据

    output reg  [31:0] lsu_result,
    output reg         addr_exception,  //地址异常
    output wire        lsu_stall        //LSU是否需要stall
);

assign dmem_addr = {alu_result[31:2],2'b00};
assign dmem_we = mem_write && !addr_exception;
wire [1:0] addr_offset = alu_result[1:0];//地址偏移量
wire [2:0] funct3 = {mem_unsigned, mem_size};

//地址异常检查
always @(*) begin
    addr_exception = 1'b0;
    if(mem_read || mem_write)begin
        case(funct3[1:0])
            2'b10:if(addr_offset != 2'b00) addr_exception = 1'b1; //字对齐检查
            2'b01:if(addr_offset[0] != 1'b0) addr_exception = 1'b1; //半字对齐检查
            default: addr_exception = 1'b0;
        endcase
    end
end
//store
always @(*) begin
    dmem_wdata = 32'b0;
    dmem_wmask = 4'b0000;
    if(mem_write && !addr_exception)begin
        case (funct3)
            3'b000:
            begin //SB
                dmem_wdata = {4{rs2_data[7:0]}};
                case(addr_offset)
                    2'b00: dmem_wmask = 4'b0001; 
                    2'b01: dmem_wmask = 4'b0010;
                    2'b10: dmem_wmask = 4'b0100;
                    2'b11: dmem_wmask = 4'b1000;
                endcase
            end
            3'b001:
            begin //SH
                dmem_wdata = {2{rs2_data[15:0]}};
                case(addr_offset[1])
                    1'b0: dmem_wmask = 4'b0011;
                    1'b1: dmem_wmask = 4'b1100;
                endcase
            end
            3'b010:
            begin //SW
                dmem_wdata = rs2_data;  
                dmem_wmask = 4'b1111;
            end
            default:; //不支持的存储类型
        endcase
    end
end     



//
reg [1:0] addr_offset_q;
reg [2:0] funct3_q;
reg mem_read_q;

always @(posedge clk) begin
    if(rst)begin
        addr_offset_q <= 2'b0;
        funct3_q      <= 3'b0;
        mem_read_q    <= 1'b0;
    end else begin 
        addr_offset_q <= addr_offset;
        funct3_q      <= funct3;
        mem_read_q    <= mem_read && !addr_exception; 
    end
end

//load
always @(*) begin 
    lsu_result = 32'b0; // 默认值，防止产生锁存器 (Latch)
    
    if(mem_read_q) begin
        case(funct3_q)
            3'b000: begin // LB
                case(addr_offset_q)
                    2'b00: lsu_result = {{24{dmem_rdata[7]}},  dmem_rdata[7:0]};
                    2'b01: lsu_result = {{24{dmem_rdata[15]}}, dmem_rdata[15:8]};
                    2'b10: lsu_result = {{24{dmem_rdata[23]}}, dmem_rdata[23:16]};
                    2'b11: lsu_result = {{24{dmem_rdata[31]}}, dmem_rdata[31:24]};
                endcase
            end
            
            3'b001: begin // LH
                case(addr_offset_q[1])
                    1'b0: lsu_result = {{16{dmem_rdata[15]}}, dmem_rdata[15:0]};
                    1'b1: lsu_result = {{16{dmem_rdata[31]}}, dmem_rdata[31:16]};
                endcase
            end
            
            3'b010: begin // LW
                lsu_result = dmem_rdata;
            end
            
            3'b100: begin // LBU
                case(addr_offset_q)
                    2'b00: lsu_result = {24'b0, dmem_rdata[7:0]};
                    2'b01: lsu_result = {24'b0, dmem_rdata[15:8]};
                    2'b10: lsu_result = {24'b0, dmem_rdata[23:16]};
                    2'b11: lsu_result = {24'b0, dmem_rdata[31:24]};
                endcase
            end
            
            3'b101: begin // LHU
                case(addr_offset_q[1])
                    1'b0: lsu_result = {16'b0, dmem_rdata[15:0]};
                    1'b1: lsu_result = {16'b0, dmem_rdata[31:16]};
                endcase
            end
            
            default: begin 
                lsu_result = 32'b0; 
            end
        endcase
    end
end

    assign lsu_stall = mem_read && !mem_read_q && !addr_exception; 

endmodule