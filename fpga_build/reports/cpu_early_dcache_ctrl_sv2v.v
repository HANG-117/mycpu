module cpu_early_dcache_ctrl (
	clk_i,
	rst_i,
	redirect_valid_i,
	trap_flush_i,
	mem_allowin_i,
	ex2_result_valid_i,
	ex_data_i,
	ex_ctrl_i,
	id_ex_valid_i,
	id_ex_data_i,
	id_ex_ctrl_i,
	id_ex_early_load_addr_i,
	id_ex_early_load_addr_valid_i,
	ex1_ex2_valid_i,
	ex1_ex2_data_i,
	ex1_ex2_ctrl_i,
	ex2_bypass_valid_i,
	ex2_bypass_value_i,
	ex_mem_valid_i,
	ex_mem_data_i,
	ex_mem_ctrl_i,
	wb_wen_i,
	wb_rd_i,
	wb_wdata_i,
	early_probe_safe_o,
	early_probe_candidate_o,
	early_probe_blocked_dependency_o,
	early_probe_valid_o,
	early_probe_addr_o,
	early_store_valid_o,
	early_store_addr_o,
	early_store_wdata_o,
	early_store_be_o
);
	reg _sv2v_0;
	input wire clk_i;
	input wire rst_i;
	input wire redirect_valid_i;
	input wire trap_flush_i;
	input wire mem_allowin_i;
	input wire ex2_result_valid_i;
	localparam signed [31:0] cpu_rob_pkg_ROB_GENERATION_WIDTH = 8;
	localparam signed [31:0] cpu_rob_pkg_ROB_ENTRY_NUM = 16;
	localparam signed [31:0] cpu_rob_pkg_ROB_INDEX_WIDTH = 4;
	localparam signed [31:0] cpu_rob_pkg_ROB_TAG_WIDTH = cpu_rob_pkg_ROB_INDEX_WIDTH + cpu_rob_pkg_ROB_GENERATION_WIDTH;
	input wire [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 503:0] ex_data_i;
	input wire [92:0] ex_ctrl_i;
	input wire id_ex_valid_i;
	input wire [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 253:0] id_ex_data_i;
	input wire [105:0] id_ex_ctrl_i;
	input wire [31:0] id_ex_early_load_addr_i;
	input wire id_ex_early_load_addr_valid_i;
	input wire ex1_ex2_valid_i;
	input wire [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 367:0] ex1_ex2_data_i;
	input wire [100:0] ex1_ex2_ctrl_i;
	input wire ex2_bypass_valid_i;
	input wire [31:0] ex2_bypass_value_i;
	input wire ex_mem_valid_i;
	input wire [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 503:0] ex_mem_data_i;
	input wire [92:0] ex_mem_ctrl_i;
	input wire wb_wen_i;
	input wire [4:0] wb_rd_i;
	input wire [31:0] wb_wdata_i;
	output reg early_probe_safe_o;
	output reg early_probe_candidate_o;
	output reg early_probe_blocked_dependency_o;
	output reg early_probe_valid_o;
	output reg [31:0] early_probe_addr_o;
	output reg early_store_valid_o;
	output reg [31:0] early_store_addr_o;
	output reg [31:0] early_store_wdata_o;
	output reg [3:0] early_store_be_o;
	reg [31:0] ex2_store_wdata;
	reg [3:0] ex2_store_be;
	reg probe_dependency;
	reg wb_base_forward;
	reg ex_mem_base_match;
	reg ex_mem_base_forward;
	reg ex2_base_match;
	reg ex2_base_forward;
	reg older_base_valid;
	reg [31:0] older_base;
	always @(*) begin
		if (_sv2v_0)
			;
		(* full_case, parallel_case *)
		case (ex_ctrl_i[84-:2])
			2'b00: begin
				ex2_store_be = 4'b0001 << ex_data_i[436:435];
				ex2_store_wdata = {4 {ex_data_i[410:403]}};
			end
			2'b01: begin
				ex2_store_be = 4'b0011 << {ex_data_i[436], 1'b0};
				ex2_store_wdata = {2 {ex_data_i[418:403]}};
			end
			default: begin
				ex2_store_be = 4'b1111;
				ex2_store_wdata = ex_data_i[434-:32];
			end
		endcase
	end
	always @(posedge clk_i)
		if (rst_i)
			early_store_valid_o <= 1'b0;
		else if (redirect_valid_i || trap_flush_i)
			early_store_valid_o <= 1'b0;
		else if (mem_allowin_i) begin
			early_store_valid_o <= (ex2_result_valid_i && ex_ctrl_i[90]) && !ex_ctrl_i[64];
			early_store_addr_o <= ex_data_i[466-:32];
			early_store_wdata_o <= ex2_store_wdata;
			early_store_be_o <= ex2_store_be;
		end
	always @(*) begin
		if (_sv2v_0)
			;
		wb_base_forward = (wb_wen_i && (wb_rd_i != 5'd0)) && (wb_rd_i == id_ex_data_i[221-:5]);
		ex_mem_base_match = ((ex_mem_valid_i && ex_mem_ctrl_i[88]) && (ex_mem_data_i[503-:5] != 5'd0)) && (ex_mem_data_i[503-:5] == id_ex_data_i[221-:5]);
		ex_mem_base_forward = ex_mem_base_match && ex_mem_data_i[370];
		ex2_base_match = ((ex1_ex2_valid_i && ex1_ex2_ctrl_i[96]) && (ex1_ex2_data_i[367-:5] != 5'd0)) && (ex1_ex2_data_i[367-:5] == id_ex_data_i[221-:5]);
		ex2_base_forward = ex2_base_match && ex2_bypass_valid_i;
		older_base_valid = ex_mem_base_forward || wb_base_forward;
		if (ex_mem_base_forward)
			older_base = ex_mem_data_i[369-:32];
		else
			older_base = wb_wdata_i;
		if (ex2_base_forward)
			early_probe_addr_o = ex2_bypass_value_i + id_ex_data_i[253-:32];
		else if (older_base_valid)
			early_probe_addr_o = older_base + id_ex_data_i[253-:32];
		else
			early_probe_addr_o = id_ex_early_load_addr_i;
		probe_dependency = (ex2_base_match && !ex2_base_forward) || (ex_mem_base_match && !ex_mem_base_forward);
		early_probe_candidate_o = (id_ex_valid_i && id_ex_ctrl_i[104]) && ((id_ex_early_load_addr_valid_i || ex2_base_forward) || older_base_valid);
		early_probe_blocked_dependency_o = early_probe_candidate_o && probe_dependency;
		early_probe_safe_o = (early_probe_candidate_o && !probe_dependency) && (early_probe_addr_o[31:18] == 14'h2004);
		early_probe_valid_o = early_probe_safe_o;
	end
	initial _sv2v_0 = 0;
endmodule