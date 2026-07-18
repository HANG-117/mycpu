`timescale 1ns/1ps

module tb_ex1_mem_base;
    import cpu_id_pkg::*;
    import cpu_ex_pkg::*;
    import cpu_ctrl_pkg::*;

    id_ex_data_t data_i;
    id_ex_ctrl_t ctrl_i;
    fwd_ctrl_t fwd_ctrl;
    ex_mem_data_t ex2_data;
    ex_mem_ctrl_t ex2_ctrl;
    ex_mem_data_t ex_mem_data;
    ex_mem_ctrl_t ex_mem_ctrl;
    logic [31:0] mem_load_fwd_data;
    logic [31:0] wb_wdata;
    ex1_ex2_data_t data_o;
    ex1_ex2_ctrl_t ctrl_o;

    ex1_stage dut (
        .data_i(data_i),
        .ctrl_i(ctrl_i),
        .fwd_ctrl_i(fwd_ctrl),
        .fwd_ex2_data_i(ex2_data),
        .fwd_ex2_ctrl_i(ex2_ctrl),
        .fwd_ex_mem_data_i(ex_mem_data),
        .fwd_ex_mem_ctrl_i(ex_mem_ctrl),
        .mem_load_fwd_data_i(mem_load_fwd_data),
        .wb_wdata_i(wb_wdata),
        .data_o(data_o),
        .ctrl_o(ctrl_o)
    );

    initial begin
        data_i = '0;
        ctrl_i = '0;
        fwd_ctrl = '0;
        ex2_data = '0;
        ex2_ctrl = '0;
        ex_mem_data = '0;
        ex_mem_ctrl = '0;

        data_i.rs1_val = 32'h1000_0000;
        data_i.imm = 32'd4;
        ctrl_i.load = 1'b1;
        ctrl_i.alu_rs1_sel = 1'b0;
        ctrl_i.alu_rs2_sel = 1'b1;
        ex2_data.alu_result = 32'h2000_0000;
        ex2_ctrl.wb_sel = 3'b000;
        ex_mem_data.alu_result = 32'h3000_0000;
        ex_mem_ctrl.wb_sel = 3'b000;
        wb_wdata = 32'h4000_0000;
        mem_load_fwd_data = 32'hdead_beef;

        fwd_ctrl.ForwardA = FWD_NONE;
        #1;
        if (data_o.mem_addr !== 32'h1000_0004)
            $fatal(1, "raw memory base was %08x", data_o.mem_addr);

        fwd_ctrl.ForwardA = FWD_EX2;
        #1;
        if (data_o.mem_addr !== 32'h2000_0004)
            $fatal(1, "EX2 memory base was %08x", data_o.mem_addr);

        fwd_ctrl.ForwardA = FWD_EX_MEM;
        #1;
        if (data_o.mem_addr !== 32'h3000_0004)
            $fatal(1, "EX/MEM memory base was %08x", data_o.mem_addr);

        fwd_ctrl.ForwardA = FWD_MEM_WB;
        #1;
        if (data_o.mem_addr !== 32'h4000_0004)
            $fatal(1, "MEM/WB memory base was %08x", data_o.mem_addr);

        fwd_ctrl.ForwardA = FWD_MEM_LOAD;
        #1;
        if (data_o.mem_addr !== 32'h1000_0004)
            $fatal(1, "MEM load data entered memory base: %08x", data_o.mem_addr);
        if (data_o.alu_a !== 32'hdead_beef)
            $fatal(1, "MEM load data did not remain available to ALU consumer");

        $display("[EX1-MEM-BASE-TB] PASS");
        $finish;
    end
endmodule
