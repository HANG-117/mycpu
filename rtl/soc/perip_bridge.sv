`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/04/22 10:25:24
// Design Name: 
// Module Name: perip_bridge
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module perip_bridge(
    input  logic         clk                ,
    input  logic         cnt_clk            ,
    input  logic         rst                ,

    input  logic [31:0]  perip_addr         ,
    input  logic [31:0]  perip_wdata        ,
    input  logic         perip_wen          ,
    input  logic [3:0]   perip_be           ,
    output logic [31:0]  perip_rdata        ,

    input  logic [63:0]  virtual_sw_input   ,
    input  logic [7:0]   virtual_key_input  ,   

    output logic [39:0]  virtual_seg_output ,
    output logic [31:0]  virtual_led_output,

    output logic         irq_soft_o,
    output logic         irq_timer_o,
    output logic         irq_ext_o
);
    localparam DRAM_ADDR_START = 32'h8010_0000;
    localparam DRAM_ADDR_END   = 32'h8013_FFFF;
    localparam SW0_ADDR  = 32'h8020_0000;
    localparam SW1_ADDR  = 32'h8020_0004;
    localparam KEY_ADDR  = 32'h8020_0010;
    localparam SEG_ADDR  = 32'h8020_0020;
    localparam LED_ADDR  = 32'h8020_0040;
    localparam CNT_ADDR  = 32'h8020_0050;

    logic [31:0] LED;
    logic [31:0] seg_wdata, cnt_rdata, mmio_rdata, dram_rdata;
    logic [31:0] clint_rdata;
    logic        clint_hit;
    logic [39:0] seg_output;

    // 100MHz 域指令解析逻辑
    logic cnt_enable_cpu; 
    always_ff @(posedge clk) begin
        if (rst) begin
            LED <= 32'd0;
            seg_wdata <= 32'd0;
            cnt_enable_cpu <= 1'b0;
        end else if (perip_wen) begin
            case (perip_addr)
                LED_ADDR:   LED <= perip_wdata;
                SEG_ADDR:   seg_wdata <= perip_wdata;
                CNT_ADDR: begin
                    if (perip_wdata == 32'h8000_0000)
                        cnt_enable_cpu <= 1'b1;
                    else if (perip_wdata == 32'hFFFF_FFFF)
                        cnt_enable_cpu <= 1'b0;
                end
            endcase
        end
    end

    // MMIO 读逻辑：仅包含 0 延迟外设
    always_comb begin
        case (perip_addr)
            SW0_ADDR:  mmio_rdata = virtual_sw_input[31:0];
            SW1_ADDR:  mmio_rdata = virtual_sw_input[63:32];
            KEY_ADDR:  mmio_rdata = {24'd0, virtual_key_input};
            SEG_ADDR:  mmio_rdata = seg_wdata;
            default:   mmio_rdata = 32'h0;
        endcase
    end

    display_seg seg_driver (
        .clk    (clk),
        .rst    (rst),
        .s      (seg_wdata),
        .seg1   (seg_output[6:0]),
        .seg2   (seg_output[16:10]),
        .seg3   (seg_output[26:20]),
        .seg4   (seg_output[36:30]),
        .ans    ({seg_output[39:38], seg_output[29:28], seg_output[19:18], seg_output[9:8]})
    ); 
   
    assign seg_output[7]  = 0;
    assign seg_output[17] = 0;
    assign seg_output[27] = 0;
    assign seg_output[37] = 0;
    
    dram_driver dram_driver_inst (
        .clk                (clk),
        .perip_addr         (perip_addr[17:0]),
        .perip_wdata        (perip_wdata),
        .perip_be           (perip_be),
        .dram_wen           (perip_wen & (perip_addr >= DRAM_ADDR_START && perip_addr < DRAM_ADDR_END)),
        .perip_rdata        (dram_rdata)
    );

    counter counter_inst (
        .cpu_clk            (clk),             
        .cnt_clk            (cnt_clk),         
        .rst                (rst),
        .cnt_enable_cpu     (cnt_enable_cpu),  
        .perip_rdata        (cnt_rdata)        
    );


    clint_timer clint_timer_inst (
        .clk          (clk),
        .rst          (rst),
        .bus_addr_i   (perip_addr),
        .bus_wdata_i  (perip_wdata),
        .bus_we_i     (perip_wen),
        .bus_be_i     (perip_be),
        .bus_rdata_o  (clint_rdata),
        .bus_hit_o    (clint_hit),
        .msip_o       (irq_soft_o),
        .mtip_o       (irq_timer_o)
    );

    assign irq_ext_o = 1'b0;

    // 【核心修复】：用组合逻辑选择器替代按位或，彻底干掉 DEAD_BEEF 等潜在污染
    always_comb begin
        if (clint_hit) begin
            perip_rdata = clint_rdata;
        end else if (perip_addr >= DRAM_ADDR_START && perip_addr < DRAM_ADDR_END) begin
            perip_rdata = dram_rdata;
        end else if (perip_addr == CNT_ADDR) begin
            perip_rdata = cnt_rdata;
        end else begin
            perip_rdata = mmio_rdata;
        end
    end
    
    assign virtual_led_output = LED;
    assign virtual_seg_output = seg_output;

endmodule
