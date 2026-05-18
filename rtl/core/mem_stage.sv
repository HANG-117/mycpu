import cpu_ex_pkg::*;
import cpu_mem_pkg::*;

module mem_stage (
    input  wire        clk,
    input  wire        rst,
    
    // ==========================================
    // 独立控制信号 (护照)
    // ==========================================
    input  logic       ex_mem_valid_i,

    // ==========================================
    // 打包的输入 (来自 EX/MEM 寄存器)
    // ==========================================
    input  ex_mem_data_t data_i,
    input  ex_mem_ctrl_t ctrl_i,

    // ==========================================
    // 打包的输出 (发往 MEM/WB 寄存器前)
    // ==========================================
    output mem_wb_data_t data_o,
    output mem_wb_ctrl_t ctrl_o,

    // ==========================================
    // 物理内存接口
    // ==========================================
    output wire [31:0] perip_addr_o,      
    output reg  [31:0] perip_wdata_o,     
    output wire        perip_wen_o,       // 外设写使能信号，1位有效
    output logic [3:0] perip_wea_o,       // 控制具体写的哪些字节
    input  wire [31:0] perip_rdata_i,
    
    output wire        mem_stall_o       
);

    wire [1:0] addr_offset = data_i.alu_result[1:0];

    // ====================================================================
    // 1. 暂停状态机（模拟 BRAM 的1周期读取延迟）
    // ====================================================================
logic mem_wait_q;
    logic [31:0] loaded_pc_q; // 用来记住当前正在等哪条指令

    assign mem_stall_o = ctrl_i.load && ex_mem_valid_i && !mem_wait_q;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            mem_wait_q <= 1'b0;
            loaded_pc_q <= 32'b0;
        end 
        else if (ctrl_i.load && ex_mem_valid_i) begin
            if (!mem_wait_q) begin
                // 第一次见到这条 Load 指令，开始等待，并记住它的 PC
                mem_wait_q <= 1'b1;
                loaded_pc_q <= data_i.pc;
            end 
            else if (data_i.pc == loaded_pc_q) begin
                // 周期到了，但我一看 PC 还是刚才那条，说明流水线被别的地方卡死了！
                // 此时继续保持 wait_q 为 1，不报 stall，死死等它走！
                mem_wait_q <= 1'b1;
            end 
            else begin
                // PC 变了，说明真的是一条全新的 Load 指令来了
                mem_wait_q <= 1'b0;
            end
        end 
        else begin
            mem_wait_q <= 1'b0;
        end
    end

    // ====================================================================
    // 2. 生成内存访问信号
    // ====================================================================
    assign perip_addr_o = data_i.alu_result & 32'hfffffffc; // 地址4字节对齐
    
    // 【核心修复】：只有当指令有效时，才允许产生写使能！绝杀 Store 跑飞问题
    assign perip_wen_o  = ctrl_i.store && ex_mem_valid_i && !mem_stall_o; 
    

    // ====================================================================
    // 3. Vivado硬件直连方式：Store操作（写内存）
    // ====================================================================
    always_comb begin
        perip_wea_o = 4'b0000;
        // 加上 valid 保护
        if (ctrl_i.store && ex_mem_valid_i) begin
            case (ctrl_i.mem_size)
                2'b00: perip_wea_o = 4'b0001 << addr_offset;                 // SB
                2'b01: perip_wea_o = 4'b0011 << {addr_offset[1], 1'b0};      // SH
                2'b10: perip_wea_o = 4'b1111;                                // SW
                default: perip_wea_o = 4'b0000;
            endcase
        end
    end

    always_comb begin
        case (ctrl_i.mem_size)
            2'b00: perip_wdata_o = {4{data_i.rs2_val[7:0]}};   // SB
            2'b01: perip_wdata_o = {2{data_i.rs2_val[15:0]}};  // SH
            default: perip_wdata_o = data_i.rs2_val;           // SW
        endcase
    end

    // ====================================================================
    // 4. Load 操作 (读内存) - 暴力单层 LUT 拍平版
    // ====================================================================
    logic [7:0]  selected_byte;
    logic [15:0] selected_half;
    logic [31:0] load_result_w; // 内部 wire，用于暂存格式化后的数据

    always_comb begin
        case (addr_offset)
            2'b00: selected_byte = perip_rdata_i[7:0];
            2'b01: selected_byte = perip_rdata_i[15:8];
            2'b10: selected_byte = perip_rdata_i[23:16];
            2'b11: selected_byte = perip_rdata_i[31:24];
        endcase
    end

    assign selected_half = (addr_offset[1] == 1'b0) ? perip_rdata_i[15:0] : perip_rdata_i[31:16];

    always_comb begin
        case (ctrl_i.mem_size)
            2'b00: load_result_w = ctrl_i.mem_unsigned ? {24'b0, selected_byte} : {{24{selected_byte[7]}}, selected_byte};
            2'b01: load_result_w = ctrl_i.mem_unsigned ? {16'b0, selected_half} : {{16{selected_half[15]}}, selected_half};
            default: load_result_w = perip_rdata_i; // SW 指令直接输出
        endcase
    end

    // ====================================================================
    // 5. 将结果打包进输出结构体 (发往 MEM/WB 寄存器)
    // ====================================================================
    assign data_o.pc         = data_i.pc;
    assign data_o.instr      = data_i.instr;
    assign data_o.rd         = data_i.rd;
    assign data_o.alu_result = data_i.alu_result;
    assign data_o.mem_result = load_result_w; // 挂载读内存的格式化结果
    assign data_o.pc_plus4   = data_i.pc_plus4;

    assign ctrl_o.rd_valid   = ctrl_i.rd_valid;
    assign ctrl_o.wb_sel     = ctrl_i.wb_sel;
    assign ctrl_o.load       = ctrl_i.load; // WBU 如果不需 load 信号可省


endmodule