module mem_stage (
    input  wire        clk,
    input  wire        rst,
    input  wire [31:0] mem_pc_i,
    input  wire [31:0] mem_instr_i,
    input  wire [31:0] alu_result_i,      // ALU 计算结果（访存地址）
    input  wire [31:0] mem_rs2_val_i,     // Store 要写入的源数据
    input  wire [4:0]  mem_rd_i,
    input  wire [31:0] mem_imm_i,
    input  wire        mem_exec_i,
    input  wire        mem_load_i,
    input  wire        mem_store_i,
    input  wire        mem_branch_i,
    input  wire        mem_rd_valid_i,
           
    input  wire        mem_unsigned_i,    // 无符号加载标志（对应 ex_mem_mem_unsigned_o）
    input  wire [1:0]  mem_size_i,        // 访存宽度（对应 ex_mem_mem_size_o）
    input  wire        mem_read_i,        // 读使能
    input  wire        mem_write_i,       // 写使能

    output wire [31:0] dmem_addr_o,       // 数据 RAM 地址（字对齐）
    output reg  [31:0] dmem_wdata_o,      // 写入 RAM 的数据
    output wire        dmem_we_o,         // RAM 写使能
    output reg  [3:0]  dmem_wmask_o,      // 字节写掩码
    input  wire [31:0] dmem_rdata_i,      // 从 RAM 读出的数据

    output reg  [31:0] mem_result_o,      // 最终写回寄存器的数据
    output reg         addr_exception_o,  // 地址未对齐异常标志
    output wire        mem_stall_o        // LSU 是否需要停顿流水线（当前恒为0）
);

    // 地址计算（组合逻辑）
    assign dmem_addr_o = {alu_result_i[31:2], 2'b00}; // 强制字对齐
    assign dmem_we_o   = mem_write_i && !addr_exception_o;
    wire [1:0] addr_offset = alu_result_i[1:0]; // 字节地址偏移
    wire [2:0] funct3      = {mem_unsigned_i, mem_size_i}; // 拼接访问类型

    // 地址对齐检查
    always @(*) begin
        addr_exception_o = 1'b0;
        if (mem_read_i || mem_write_i) begin
            case (funct3[1:0])
                2'b10: if (addr_offset != 2'b00)  addr_exception_o = 1'b1; // 字（4 字节）需对齐
                2'b01: if (addr_offset[0] != 1'b0) addr_exception_o = 1'b1; // 半字（2 字节）需对齐
                default: ;
            endcase
        end
    end

    // Store 写数据与字节写掩码生成
    always @(*) begin
        dmem_wdata_o = 32'b0;
        dmem_wmask_o = 4'b0000;
        if (mem_write_i && !addr_exception_o) begin
            case (funct3[1:0])  // 只用宽度位
                2'b00: begin // SB：字节写
                    dmem_wdata_o = {4{mem_rs2_val_i[7:0]}};
                    case (addr_offset)
                        2'b00: dmem_wmask_o = 4'b0001;
                        2'b01: dmem_wmask_o = 4'b0010;
                        2'b10: dmem_wmask_o = 4'b0100;
                        2'b11: dmem_wmask_o = 4'b1000;
                    endcase
                end
                2'b01: begin // SH：半字写
                    dmem_wdata_o = {2{mem_rs2_val_i[15:0]}};
                    case (addr_offset[1])
                        1'b0: dmem_wmask_o = 4'b0011;
                        1'b1: dmem_wmask_o = 4'b1100;
                    endcase
                end
                2'b10: begin // SW：字写
                    dmem_wdata_o = mem_rs2_val_i;
                    dmem_wmask_o = 4'b1111;
                end
                default: ;
            endcase
        end
    end

    // Load 数据选择与符号扩展（纯组合逻辑，同一周期内完成）
    always @(*) begin
        mem_result_o = 32'b0;
        if (mem_read_i && !addr_exception_o) begin
            case (funct3)
                3'b000: begin // LB：有符号字节加载
                    case (addr_offset)
                        2'b00: mem_result_o = {{24{dmem_rdata_i[7]}},  dmem_rdata_i[7:0]};
                        2'b01: mem_result_o = {{24{dmem_rdata_i[15]}}, dmem_rdata_i[15:8]};
                        2'b10: mem_result_o = {{24{dmem_rdata_i[23]}}, dmem_rdata_i[23:16]};
                        2'b11: mem_result_o = {{24{dmem_rdata_i[31]}}, dmem_rdata_i[31:24]};
                    endcase
                end
                3'b001: begin // LH：有符号半字加载
                    case (addr_offset[1])
                        1'b0: mem_result_o = {{16{dmem_rdata_i[15]}}, dmem_rdata_i[15:0]};
                        1'b1: mem_result_o = {{16{dmem_rdata_i[31]}}, dmem_rdata_i[31:16]};
                    endcase
                end
                3'b010: begin // LW：字加载
                    mem_result_o = dmem_rdata_i;
                end
                3'b100: begin // LBU：无符号字节加载
                    case (addr_offset)
                        2'b00: mem_result_o = {24'b0, dmem_rdata_i[7:0]};
                        2'b01: mem_result_o = {24'b0, dmem_rdata_i[15:8]};
                        2'b10: mem_result_o = {24'b0, dmem_rdata_i[23:16]};
                        2'b11: mem_result_o = {24'b0, dmem_rdata_i[31:24]};
                    endcase
                end
                3'b101: begin // LHU：无符号半字加载
                    case (addr_offset[1])
                        1'b0: mem_result_o = {16'b0, dmem_rdata_i[15:0]};
                        1'b1: mem_result_o = {16'b0, dmem_rdata_i[31:16]};
                    endcase
                end
                default: mem_result_o = 32'b0;
            endcase
        end
    end

    // mem_stall_o：当前为纯组合逻辑读取，无需停顿
    // 保留输出端口（恒为 0），保持接口兼容
    assign mem_stall_o = 1'b0;

endmodule
