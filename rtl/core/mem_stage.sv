module mem_stage (
    input  wire        clk,             
    input  wire        rst,
    input  wire [31:0] mem_pc_i,
    input  wire [31:0] mem_instr_i,
    input  wire [31:0] alu_result_i,      
    input  wire [31:0] mem_rs2_val_i,
    input  wire [4:0]  mem_rd_i,
    input  wire [31:0] mem_imm_i,
    input  wire        mem_exec_i,
    input  wire        mem_load_i,
    input  wire        mem_store_i,
    input  wire        mem_branch_i,
    input  wire        mem_rd_valid_i,
           
    input  wire        mem_unsigned_i,    // 对应ex_mem_mem_unsigned_o
    input  wire [1:0]  mem_size_i,        // 对应ex_mem_mem_size_o        
    input  wire        mem_read_i,        // 读使能
    input  wire        mem_write_i,       // 写使能

    output wire [31:0] dmem_addr_o,       // RAM地址
    output reg  [31:0] dmem_wdata_o,      // 写入RAM的数据
    output wire        dmem_we_o,         // RAM写使能
    output reg  [3:0]  dmem_wmask_o,      // 写掩码
    input  wire [31:0] dmem_rdata_i,      // 从RAM读出的数据

    output reg  [31:0] mem_result_o,      // 最终写回寄存器的数据
    output reg         addr_exception_o,  // 地址异常
    output wire        mem_stall_o        // LSU是否需要stall
);

    // 内部变量声明
    reg         addr_exception;
    reg  [31:0] dmem_wdata;
    reg  [3:0]  dmem_wmask;

    assign dmem_addr_o = {alu_result_i[31:2], 2'b00};
    assign dmem_we_o   = mem_write_i && !addr_exception;
    wire [1:0] addr_offset = alu_result_i[1:0]; // 地址偏移量
    wire [2:0] funct3      = {mem_unsigned_i, mem_size_i};

    // 地址异常检查
    always @(*) begin
        addr_exception   = 1'b0;
        addr_exception_o = 1'b0;
        if (mem_read_i || mem_write_i) begin
            case (funct3[1:0])
                2'b10: if (addr_offset != 2'b00)  begin addr_exception = 1'b1; addr_exception_o = 1'b1; end // 字对齐
                2'b01: if (addr_offset[0] != 1'b0) begin addr_exception = 1'b1; addr_exception_o = 1'b1; end // 半字对齐
                default: begin addr_exception = 1'b0; addr_exception_o = 1'b0; end
            endcase
        end
    end

    // Store 写数据 & 写掩码
    always @(*) begin
        dmem_wdata   = 32'b0;
        dmem_wmask   = 4'b0000;
        dmem_wdata_o = 32'b0;
        dmem_wmask_o = 4'b0000;
        if (mem_write_i && !addr_exception) begin
            case (funct3[1:0])  // 只用 size 位
                2'b00: begin // SB
                    dmem_wdata = {4{mem_rs2_val_i[7:0]}};
                    case (addr_offset)
                        2'b00: dmem_wmask = 4'b0001;
                        2'b01: dmem_wmask = 4'b0010;
                        2'b10: dmem_wmask = 4'b0100;
                        2'b11: dmem_wmask = 4'b1000;
                    endcase
                end
                2'b01: begin // SH
                    dmem_wdata = {2{mem_rs2_val_i[15:0]}};
                    case (addr_offset[1])
                        1'b0: dmem_wmask = 4'b0011;
                        1'b1: dmem_wmask = 4'b1100;
                    endcase
                end
                2'b10: begin // SW
                    dmem_wdata = mem_rs2_val_i;
                    dmem_wmask = 4'b1111;
                end
                default:; // 不支持的存储类型
            endcase
            dmem_wdata_o = dmem_wdata;
            dmem_wmask_o = dmem_wmask;
        end
    end

    // 流水线寄存器：用于 load 数据对齐（SRAM 读延迟 1 拍）
    reg [1:0] addr_offset_q;
    reg [2:0] funct3_q;
    reg       mem_read_q;

    always @(posedge clk) begin
        if (rst) begin
            addr_offset_q <= 2'b0;
            funct3_q      <= 3'b0;
            mem_read_q    <= 1'b0;
        end else begin
            addr_offset_q <= addr_offset;
            funct3_q      <= funct3;
            mem_read_q    <= mem_read_i && !addr_exception;
        end
    end

    // Load 数据选择与符号扩展
    always @(*) begin
        mem_result_o = 32'b0;
        if (mem_read_q) begin
            case (funct3_q)
                3'b000: begin // LB
                    case (addr_offset_q)
                        2'b00: mem_result_o = {{24{dmem_rdata_i[7]}},  dmem_rdata_i[7:0]};
                        2'b01: mem_result_o = {{24{dmem_rdata_i[15]}}, dmem_rdata_i[15:8]};
                        2'b10: mem_result_o = {{24{dmem_rdata_i[23]}}, dmem_rdata_i[23:16]};
                        2'b11: mem_result_o = {{24{dmem_rdata_i[31]}}, dmem_rdata_i[31:24]};
                    endcase
                end
                3'b001: begin // LH
                    case (addr_offset_q[1])
                        1'b0: mem_result_o = {{16{dmem_rdata_i[15]}}, dmem_rdata_i[15:0]};
                        1'b1: mem_result_o = {{16{dmem_rdata_i[31]}}, dmem_rdata_i[31:16]};
                    endcase
                end
                3'b010: begin // LW
                    mem_result_o = dmem_rdata_i;
                end
                3'b100: begin // LBU
                    case (addr_offset_q)
                        2'b00: mem_result_o = {24'b0, dmem_rdata_i[7:0]};
                        2'b01: mem_result_o = {24'b0, dmem_rdata_i[15:8]};
                        2'b10: mem_result_o = {24'b0, dmem_rdata_i[23:16]};
                        2'b11: mem_result_o = {24'b0, dmem_rdata_i[31:24]};
                    endcase
                end
                3'b101: begin // LHU
                    case (addr_offset_q[1])
                        1'b0: mem_result_o = {16'b0, dmem_rdata_i[15:0]};
                        1'b1: mem_result_o = {16'b0, dmem_rdata_i[31:16]};
                    endcase
                end
                default: mem_result_o = 32'b0;
            endcase
        end
    end

    assign mem_stall_o = mem_read_i && !mem_read_q && !addr_exception;

endmodule
