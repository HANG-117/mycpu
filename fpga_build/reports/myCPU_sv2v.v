module alu (
	alu_op,
	alu_a,
	alu_b,
	alu_result
);
	input wire [3:0] alu_op;
	input wire [31:0] alu_a;
	input wire [31:0] alu_b;
	output reg [31:0] alu_result;
	always @(*)
		case (alu_op)
			4'b0000: alu_result = alu_a + alu_b;
			4'b1000: alu_result = alu_a - alu_b;
			4'b0111: alu_result = alu_a & alu_b;
			4'b0110: alu_result = alu_a | alu_b;
			4'b0100: alu_result = alu_a ^ alu_b;
			4'b0001: alu_result = alu_a << alu_b[4:0];
			4'b0101: alu_result = alu_a >> alu_b[4:0];
			4'b1101: alu_result = $signed(alu_a) >>> alu_b[4:0];
			4'b0011: alu_result = (alu_a < alu_b ? 32'd1 : 32'd0);
			4'b0010: alu_result = ($signed(alu_a) < $signed(alu_b) ? 32'd1 : 32'd0);
			4'b1110: alu_result = alu_b;
			default: alu_result = 32'b00000000000000000000000000000000;
		endcase
endmodule
module branch_predictor (
	clk,
	rst,
	if_pc_i,
	pred_taken_o,
	pred_target_o,
	if_lane1_pc_i,
	lane1_pred_taken_o,
	lane1_pred_target_o,
	if_local_pht_state_o,
	if_global_pht_state_o,
	if_chooser_state_o,
	if_local_pht_idx_o,
	if_global_pht_idx_o,
	if_chooser_idx_o,
	if_lane1_local_pht_state_o,
	if_lane1_global_pht_state_o,
	if_lane1_chooser_state_o,
	if_lane1_local_pht_idx_o,
	if_lane1_global_pht_idx_o,
	if_lane1_chooser_idx_o,
	l1_valid_o,
	l1_pc_o,
	l1_pred_taken_o,
	l1_pred_target_o,
	l1_local_pht_state_o,
	l1_global_pht_state_o,
	l1_chooser_state_o,
	l1_local_pht_idx_o,
	l1_global_pht_idx_o,
	l1_chooser_idx_o,
	l1_lane1_valid_o,
	l1_lane1_pc_o,
	l1_lane1_pred_taken_o,
	l1_lane1_pred_target_o,
	l1_lane1_local_pht_state_o,
	l1_lane1_global_pht_state_o,
	l1_lane1_chooser_state_o,
	l1_lane1_local_pht_idx_o,
	l1_lane1_global_pht_idx_o,
	l1_lane1_chooser_idx_o,
	mem_pc_i,
	mem_is_branch_i,
	mem_is_jump_i,
	mem_actual_taken_i,
	mem_actual_target_i,
	mem_old_local_pht_state_i,
	mem_old_global_pht_state_i,
	mem_old_chooser_state_i,
	mem_old_local_pht_idx_i,
	mem_old_global_pht_idx_i,
	mem_old_chooser_idx_i
);
	parameter signed [31:0] BTB_AW = 6;
	parameter signed [31:0] PHT_AW = 8;
	parameter signed [31:0] TAG_BITS = 10;
	parameter signed [31:0] GHR_BITS = 12;
	input wire clk;
	input wire rst;
	input wire [31:0] if_pc_i;
	output wire pred_taken_o;
	output wire [31:0] pred_target_o;
	input wire [31:0] if_lane1_pc_i;
	output wire lane1_pred_taken_o;
	output wire [31:0] lane1_pred_target_o;
	output wire [1:0] if_local_pht_state_o;
	output wire [1:0] if_global_pht_state_o;
	output wire [1:0] if_chooser_state_o;
	output wire [PHT_AW - 1:0] if_local_pht_idx_o;
	output wire [PHT_AW - 1:0] if_global_pht_idx_o;
	output wire [PHT_AW - 1:0] if_chooser_idx_o;
	output wire [1:0] if_lane1_local_pht_state_o;
	output wire [1:0] if_lane1_global_pht_state_o;
	output wire [1:0] if_lane1_chooser_state_o;
	output wire [PHT_AW - 1:0] if_lane1_local_pht_idx_o;
	output wire [PHT_AW - 1:0] if_lane1_global_pht_idx_o;
	output wire [PHT_AW - 1:0] if_lane1_chooser_idx_o;
	output reg l1_valid_o;
	output reg [31:0] l1_pc_o;
	output reg l1_pred_taken_o;
	output reg [31:0] l1_pred_target_o;
	output reg [1:0] l1_local_pht_state_o;
	output reg [1:0] l1_global_pht_state_o;
	output reg [1:0] l1_chooser_state_o;
	output reg [PHT_AW - 1:0] l1_local_pht_idx_o;
	output reg [PHT_AW - 1:0] l1_global_pht_idx_o;
	output reg [PHT_AW - 1:0] l1_chooser_idx_o;
	output reg l1_lane1_valid_o;
	output reg [31:0] l1_lane1_pc_o;
	output reg l1_lane1_pred_taken_o;
	output reg [31:0] l1_lane1_pred_target_o;
	output reg [1:0] l1_lane1_local_pht_state_o;
	output reg [1:0] l1_lane1_global_pht_state_o;
	output reg [1:0] l1_lane1_chooser_state_o;
	output reg [PHT_AW - 1:0] l1_lane1_local_pht_idx_o;
	output reg [PHT_AW - 1:0] l1_lane1_global_pht_idx_o;
	output reg [PHT_AW - 1:0] l1_lane1_chooser_idx_o;
	input wire [31:0] mem_pc_i;
	input wire mem_is_branch_i;
	input wire mem_is_jump_i;
	input wire mem_actual_taken_i;
	input wire [31:0] mem_actual_target_i;
	input wire [1:0] mem_old_local_pht_state_i;
	input wire [1:0] mem_old_global_pht_state_i;
	input wire [1:0] mem_old_chooser_state_i;
	input wire [PHT_AW - 1:0] mem_old_local_pht_idx_i;
	input wire [PHT_AW - 1:0] mem_old_global_pht_idx_i;
	input wire [PHT_AW - 1:0] mem_old_chooser_idx_i;
	localparam signed [31:0] BTB_DEPTH = 1 << BTB_AW;
	localparam signed [31:0] PHT_DEPTH = 1 << PHT_AW;
	localparam [1:0] NT_STRONG = 2'b00;
	localparam [1:0] NT_WEAK = 2'b01;
	localparam [1:0] T_WEAK = 2'b10;
	localparam [1:0] T_STRONG = 2'b11;
	(* ram_style = "distributed" *) reg [31:0] btb_target [0:BTB_DEPTH - 1];
	(* ram_style = "distributed" *) reg [TAG_BITS - 1:0] btb_tag [0:BTB_DEPTH - 1];
	reg btb_valid [0:BTB_DEPTH - 1];
	reg btb_is_jump [0:BTB_DEPTH - 1];
	(* ram_style = "distributed" *) reg [1:0] l0_pht [0:BTB_DEPTH - 1];
	(* ram_style = "distributed" *) reg [PHT_AW - 1:0] local_hist [0:BTB_DEPTH - 1];
	(* ram_style = "distributed" *) reg [1:0] local_pht [0:PHT_DEPTH - 1];
	(* ram_style = "distributed" *) reg [1:0] global_pht [0:PHT_DEPTH - 1];
	(* ram_style = "distributed" *) reg [1:0] chooser [0:PHT_DEPTH - 1];
	reg [GHR_BITS - 1:0] global_history;
	(* keep = "true", max_fanout = "8" *) reg [GHR_BITS - 1:0] global_history_if_q;
	wire [GHR_BITS - 1:0] global_history_next;
	function automatic [1:0] sat_update;
		input reg [1:0] state;
		input reg taken;
		(* full_case, parallel_case *)
		case (state)
			NT_STRONG: sat_update = (taken ? NT_WEAK : NT_STRONG);
			NT_WEAK: sat_update = (taken ? T_WEAK : NT_STRONG);
			T_WEAK: sat_update = (taken ? T_STRONG : NT_WEAK);
			T_STRONG: sat_update = (taken ? T_STRONG : T_WEAK);
			default: sat_update = T_WEAK;
		endcase
	endfunction
	function automatic [PHT_AW - 1:0] pc_hash;
		input reg [31:0] pc;
		pc_hash = pc[PHT_AW + 1:2] ^ pc[(2 * PHT_AW) + 1:PHT_AW + 2];
	endfunction
	function automatic [PHT_AW - 1:0] fold_history;
		input reg [GHR_BITS - 1:0] hist;
		reg [PHT_AW - 1:0] folded;
		begin
			folded = 1'sb0;
			begin : sv2v_autoblock_1
				reg signed [31:0] i;
				for (i = 0; i < GHR_BITS; i = i + 1)
					folded[i % PHT_AW] = folded[i % PHT_AW] ^ hist[i];
			end
			fold_history = folded;
		end
	endfunction
	function automatic choose_taken;
		input reg [1:0] local_state;
		input reg [1:0] global_state;
		input reg [1:0] chooser_state;
		reg local_taken;
		reg global_taken;
		begin
			local_taken = local_state[1];
			global_taken = global_state[1];
			choose_taken = (local_taken == global_taken ? local_taken : (chooser_state[1] ? global_taken : local_taken));
		end
	endfunction
	wire [BTB_AW - 1:0] if_btb_idx = if_pc_i[BTB_AW + 1:2];
	wire [TAG_BITS - 1:0] if_tag = if_pc_i[(BTB_AW + TAG_BITS) + 1:BTB_AW + 2];
	wire if_btb_hit = btb_valid[if_btb_idx] && (btb_tag[if_btb_idx] == if_tag);
	wire [1:0] if_l0_state = l0_pht[if_btb_idx];
	assign pred_taken_o = if_btb_hit && (btb_is_jump[if_btb_idx] || if_l0_state[1]);
	assign pred_target_o = (if_btb_hit ? btb_target[if_btb_idx] : 32'h00000000);
	wire [PHT_AW - 1:0] if_local_hist = local_hist[if_btb_idx];
	wire [PHT_AW - 1:0] if_pc_hash = pc_hash(if_pc_i);
	wire [PHT_AW - 1:0] if_global_fold = fold_history(global_history_if_q);
	wire [PHT_AW - 1:0] if_local_idx = if_pc_hash ^ if_local_hist;
	wire [PHT_AW - 1:0] if_global_idx = if_pc_hash ^ if_global_fold;
	wire [PHT_AW - 1:0] if_chooser_idx = (if_pc_hash ^ if_local_hist) ^ if_global_fold;
	wire [1:0] if_local_state = local_pht[if_local_idx];
	wire [1:0] if_global_state = global_pht[if_global_idx];
	wire [1:0] if_chooser_state = chooser[if_chooser_idx];
	wire if_l1_dir_taken = choose_taken(if_local_state, if_global_state, if_chooser_state);
	wire if_l1_pred_taken = if_btb_hit && (btb_is_jump[if_btb_idx] || if_l1_dir_taken);
	assign if_local_pht_state_o = if_l0_state;
	assign if_global_pht_state_o = if_l0_state;
	assign if_chooser_state_o = T_WEAK;
	assign if_local_pht_idx_o = {{PHT_AW - BTB_AW {1'b0}}, if_btb_idx};
	assign if_global_pht_idx_o = {{PHT_AW - BTB_AW {1'b0}}, if_btb_idx};
	assign if_chooser_idx_o = {{PHT_AW - BTB_AW {1'b0}}, if_btb_idx};
	wire [BTB_AW - 1:0] if_lane1_btb_idx = if_lane1_pc_i[BTB_AW + 1:2];
	wire [TAG_BITS - 1:0] if_lane1_tag = if_lane1_pc_i[(BTB_AW + TAG_BITS) + 1:BTB_AW + 2];
	wire if_lane1_btb_hit = btb_valid[if_lane1_btb_idx] && (btb_tag[if_lane1_btb_idx] == if_lane1_tag);
	wire [1:0] if_lane1_l0_state = l0_pht[if_lane1_btb_idx];
	assign lane1_pred_taken_o = if_lane1_btb_hit && (btb_is_jump[if_lane1_btb_idx] || if_lane1_l0_state[1]);
	assign lane1_pred_target_o = (if_lane1_btb_hit ? btb_target[if_lane1_btb_idx] : 32'h00000000);
	wire [PHT_AW - 1:0] if_lane1_local_hist = local_hist[if_lane1_btb_idx];
	wire [PHT_AW - 1:0] if_lane1_pc_hash = pc_hash(if_lane1_pc_i);
	wire [PHT_AW - 1:0] if_lane1_local_idx = if_lane1_pc_hash ^ if_lane1_local_hist;
	wire [PHT_AW - 1:0] if_lane1_global_idx = if_lane1_pc_hash ^ if_global_fold;
	wire [PHT_AW - 1:0] if_lane1_chooser_idx = (if_lane1_pc_hash ^ if_lane1_local_hist) ^ if_global_fold;
	wire [1:0] if_lane1_local_state = local_pht[if_lane1_local_idx];
	wire [1:0] if_lane1_global_state = global_pht[if_lane1_global_idx];
	wire [1:0] if_lane1_chooser_state = chooser[if_lane1_chooser_idx];
	wire if_lane1_l1_dir_taken = choose_taken(if_lane1_local_state, if_lane1_global_state, if_lane1_chooser_state);
	wire if_lane1_l1_pred_taken = if_lane1_btb_hit && (btb_is_jump[if_lane1_btb_idx] || if_lane1_l1_dir_taken);
	assign if_lane1_local_pht_state_o = if_lane1_l0_state;
	assign if_lane1_global_pht_state_o = if_lane1_l0_state;
	assign if_lane1_chooser_state_o = T_WEAK;
	assign if_lane1_local_pht_idx_o = {{PHT_AW - BTB_AW {1'b0}}, if_lane1_btb_idx};
	assign if_lane1_global_pht_idx_o = {{PHT_AW - BTB_AW {1'b0}}, if_lane1_btb_idx};
	assign if_lane1_chooser_idx_o = {{PHT_AW - BTB_AW {1'b0}}, if_lane1_btb_idx};
	wire [BTB_AW - 1:0] mem_btb_idx = mem_pc_i[BTB_AW + 1:2];
	wire [TAG_BITS - 1:0] mem_tag = mem_pc_i[(BTB_AW + TAG_BITS) + 1:BTB_AW + 2];
	wire mem_update_valid = mem_is_branch_i;
	wire mem_update_cond = mem_update_valid && !mem_is_jump_i;
	wire [PHT_AW - 1:0] mem_local_hist = local_hist[mem_btb_idx];
	wire [PHT_AW - 1:0] mem_local_hist_next = {mem_local_hist[PHT_AW - 2:0], mem_actual_taken_i};
	assign global_history_next = (mem_update_cond ? {global_history[GHR_BITS - 2:0], mem_actual_taken_i} : global_history);
	wire mem_local_was_right = mem_old_local_pht_state_i[1] == mem_actual_taken_i;
	wire mem_global_was_right = mem_old_global_pht_state_i[1] == mem_actual_taken_i;
	initial begin
		begin : sv2v_autoblock_2
			reg signed [31:0] i;
			for (i = 0; i < BTB_DEPTH; i = i + 1)
				begin
					l0_pht[i] = T_WEAK;
					local_hist[i] = 1'sb0;
				end
		end
		begin : sv2v_autoblock_3
			reg signed [31:0] i;
			for (i = 0; i < PHT_DEPTH; i = i + 1)
				begin
					local_pht[i] = T_WEAK;
					global_pht[i] = T_WEAK;
					chooser[i] = T_WEAK;
				end
		end
	end
	always @(posedge clk or posedge rst)
		if (rst) begin
			global_history <= 1'sb0;
			global_history_if_q <= 1'sb0;
			l1_valid_o <= 1'b0;
			l1_lane1_valid_o <= 1'b0;
			begin : sv2v_autoblock_4
				reg signed [31:0] i;
				for (i = 0; i < BTB_DEPTH; i = i + 1)
					begin
						btb_valid[i] <= 1'b0;
						btb_is_jump[i] <= 1'b0;
					end
			end
		end
		else begin
			global_history_if_q <= global_history_next;
			l1_valid_o <= if_btb_hit;
			l1_lane1_valid_o <= if_lane1_btb_hit;
			if (mem_update_valid) begin
				btb_valid[mem_btb_idx] <= 1'b1;
				btb_is_jump[mem_btb_idx] <= mem_is_jump_i;
				if (mem_update_cond)
					global_history <= global_history_next;
			end
		end
	always @(posedge clk) begin
		l1_pc_o <= if_pc_i;
		l1_pred_taken_o <= if_l1_pred_taken;
		l1_pred_target_o <= (if_btb_hit ? btb_target[if_btb_idx] : 32'h00000000);
		l1_local_pht_state_o <= if_local_state;
		l1_global_pht_state_o <= if_global_state;
		l1_chooser_state_o <= if_chooser_state;
		l1_local_pht_idx_o <= if_local_idx;
		l1_global_pht_idx_o <= if_global_idx;
		l1_chooser_idx_o <= if_chooser_idx;
		l1_lane1_pc_o <= if_lane1_pc_i;
		l1_lane1_pred_taken_o <= if_lane1_l1_pred_taken;
		l1_lane1_pred_target_o <= (if_lane1_btb_hit ? btb_target[if_lane1_btb_idx] : 32'h00000000);
		l1_lane1_local_pht_state_o <= if_lane1_local_state;
		l1_lane1_global_pht_state_o <= if_lane1_global_state;
		l1_lane1_chooser_state_o <= if_lane1_chooser_state;
		l1_lane1_local_pht_idx_o <= if_lane1_local_idx;
		l1_lane1_global_pht_idx_o <= if_lane1_global_idx;
		l1_lane1_chooser_idx_o <= if_lane1_chooser_idx;
		if (mem_update_valid) begin
			btb_tag[mem_btb_idx] <= mem_tag;
			btb_target[mem_btb_idx] <= mem_actual_target_i;
			l0_pht[mem_btb_idx] <= (mem_is_jump_i ? T_STRONG : sat_update(l0_pht[mem_btb_idx], mem_actual_taken_i));
			if (mem_update_cond) begin
				local_pht[mem_old_local_pht_idx_i] <= sat_update(mem_old_local_pht_state_i, mem_actual_taken_i);
				global_pht[mem_old_global_pht_idx_i] <= sat_update(mem_old_global_pht_state_i, mem_actual_taken_i);
				if (mem_local_was_right != mem_global_was_right)
					chooser[mem_old_chooser_idx_i] <= sat_update(mem_old_chooser_state_i, mem_global_was_right);
				local_hist[mem_btb_idx] <= mem_local_hist_next;
			end
		end
	end
endmodule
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
module cpu_privileged_ctrl (
	clk_i,
	rst_i,
	ex1_ex2_valid_i,
	ex1_ex2_data_i,
	ex1_ex2_ctrl_i,
	ex_mem_valid_i,
	ex_mem_data_i,
	ex_mem_ctrl_i,
	mem_wb_valid_i,
	mem_wb_data_i,
	mem_wb_ctrl_i,
	wb_complete_valid_i,
	retire_count_i,
	irq_soft_i,
	irq_timer_i,
	irq_ext_i,
	csr_rdata_o,
	csr_illegal_o,
	current_priv_o,
	trap_kill_younger_o,
	trap_is_irq_o,
	trap_redirect_valid_o,
	trap_redirect_pc_o,
	trap_flush_o
);
	reg _sv2v_0;
	input wire clk_i;
	input wire rst_i;
	input wire ex1_ex2_valid_i;
	localparam signed [31:0] cpu_rob_pkg_ROB_GENERATION_WIDTH = 8;
	localparam signed [31:0] cpu_rob_pkg_ROB_ENTRY_NUM = 16;
	localparam signed [31:0] cpu_rob_pkg_ROB_INDEX_WIDTH = 4;
	localparam signed [31:0] cpu_rob_pkg_ROB_TAG_WIDTH = cpu_rob_pkg_ROB_INDEX_WIDTH + cpu_rob_pkg_ROB_GENERATION_WIDTH;
	input wire [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 367:0] ex1_ex2_data_i;
	input wire [100:0] ex1_ex2_ctrl_i;
	input wire ex_mem_valid_i;
	input wire [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 503:0] ex_mem_data_i;
	input wire [92:0] ex_mem_ctrl_i;
	input wire mem_wb_valid_i;
	input wire [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 306:0] mem_wb_data_i;
	input wire [80:0] mem_wb_ctrl_i;
	input wire wb_complete_valid_i;
	input wire [1:0] retire_count_i;
	input wire irq_soft_i;
	input wire irq_timer_i;
	input wire irq_ext_i;
	output reg [31:0] csr_rdata_o;
	output wire csr_illegal_o;
	output wire [1:0] current_priv_o;
	output wire trap_kill_younger_o;
	output wire trap_is_irq_o;
	output wire trap_redirect_valid_o;
	output wire [31:0] trap_redirect_pc_o;
	output wire trap_flush_o;
	wire [31:0] csr_rdata_raw;
	wire [31:0] mtvec;
	wire [31:0] mepc;
	wire irq_pending;
	wire [31:0] irq_cause;
	wire trap_enter;
	wire [31:0] trap_pc;
	wire [31:0] trap_cause;
	wire [31:0] trap_tval;
	wire trap_mret;
	localparam [11:0] cpu_csr_pkg_CSR_SATP = 12'h180;
	always @(*) begin
		if (_sv2v_0)
			;
		csr_rdata_o = csr_rdata_raw;
		if (((((ex1_ex2_valid_i && ex1_ex2_ctrl_i[72]) && ex_mem_valid_i) && ex_mem_ctrl_i[69]) && (ex_mem_data_i[75-:12] == ex1_ex2_data_i[43-:12])) && (ex1_ex2_data_i[43-:12] != cpu_csr_pkg_CSR_SATP))
			csr_rdata_o = ex_mem_data_i[31-:32];
		else if (((((ex1_ex2_valid_i && ex1_ex2_ctrl_i[72]) && mem_wb_valid_i) && mem_wb_ctrl_i[72]) && (mem_wb_data_i[75-:12] == ex1_ex2_data_i[43-:12])) && (ex1_ex2_data_i[43-:12] != cpu_csr_pkg_CSR_SATP))
			csr_rdata_o = mem_wb_data_i[31-:32];
	end
	assign trap_kill_younger_o = wb_complete_valid_i && ((mem_wb_ctrl_i[64] || mem_wb_ctrl_i[66]) || irq_pending);
	csr_file u_csr_file(
		.clk(clk_i),
		.rst(rst_i),
		.csr_raddr_i(ex1_ex2_data_i[43-:12]),
		.csr_rdata_o(csr_rdata_raw),
		.csr_illegal_o(csr_illegal_o),
		.csr_we_i(((wb_complete_valid_i && mem_wb_ctrl_i[73]) && mem_wb_ctrl_i[72]) && !mem_wb_ctrl_i[64]),
		.csr_waddr_i(mem_wb_data_i[75-:12]),
		.csr_wdata_i(mem_wb_data_i[31-:32]),
		.current_priv_o(current_priv_o),
		.trap_enter_i(trap_enter),
		.trap_is_irq_i(trap_is_irq_o),
		.trap_pc_i(trap_pc),
		.trap_cause_i(trap_cause),
		.trap_tval_i(trap_tval),
		.mret_i(trap_mret),
		.retire_count_i(retire_count_i),
		.msip_i(irq_soft_i),
		.mtip_i(irq_timer_i),
		.meip_i(irq_ext_i),
		.mtvec_o(mtvec),
		.mepc_o(mepc),
		.irq_pending_o(irq_pending),
		.irq_cause_o(irq_cause)
	);
	trap_ctrl u_trap_ctrl(
		.commit_valid_i(wb_complete_valid_i),
		.commit_pc_i(mem_wb_data_i[64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306)-:((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306)) >= (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 307)) ? ((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306)) - (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 307))) + 1 : ((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 307)) - (64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306))) + 1)]),
		.commit_next_pc_i(mem_wb_data_i[109-:32]),
		.exc_valid_i(mem_wb_ctrl_i[64]),
		.exc_cause_i(mem_wb_ctrl_i[63-:32]),
		.exc_tval_i(mem_wb_ctrl_i[31-:32]),
		.sys_mret_i(mem_wb_ctrl_i[66]),
		.irq_pending_i(irq_pending),
		.irq_cause_i(irq_cause),
		.mtvec_i(mtvec),
		.mepc_i(mepc),
		.trap_enter_o(trap_enter),
		.trap_is_irq_o(trap_is_irq_o),
		.trap_pc_o(trap_pc),
		.trap_cause_o(trap_cause),
		.trap_tval_o(trap_tval),
		.mret_o(trap_mret),
		.redirect_valid_o(trap_redirect_valid_o),
		.redirect_pc_o(trap_redirect_pc_o),
		.flush_o(trap_flush_o)
	);
	initial _sv2v_0 = 0;
endmodule
module cpu_redirect_ctrl (
	trap_redirect_valid_i,
	trap_redirect_pc_i,
	trap_flush_i,
	mem_mispredict_i,
	mem_recovery_pc_i,
	front_redirect_valid_i,
	front_redirect_target_i,
	redirect_valid_o,
	redirect_target_o,
	pc_redirect_valid_o,
	pc_redirect_target_o
);
	reg _sv2v_0;
	input wire trap_redirect_valid_i;
	input wire [31:0] trap_redirect_pc_i;
	input wire trap_flush_i;
	input wire mem_mispredict_i;
	input wire [31:0] mem_recovery_pc_i;
	input wire front_redirect_valid_i;
	input wire [31:0] front_redirect_target_i;
	output reg redirect_valid_o;
	output reg [31:0] redirect_target_o;
	output wire pc_redirect_valid_o;
	output wire [31:0] pc_redirect_target_o;
	always @(*) begin
		if (_sv2v_0)
			;
		redirect_valid_o = 1'b0;
		redirect_target_o = 32'b00000000000000000000000000000000;
		if (trap_redirect_valid_i) begin
			redirect_valid_o = 1'b1;
			redirect_target_o = trap_redirect_pc_i;
		end
		else if (mem_mispredict_i) begin
			redirect_valid_o = 1'b1;
			redirect_target_o = mem_recovery_pc_i;
		end
	end
	assign pc_redirect_valid_o = redirect_valid_o || ((!trap_flush_i && !mem_mispredict_i) && front_redirect_valid_i);
	assign pc_redirect_target_o = (redirect_valid_o ? redirect_target_o : front_redirect_target_i);
	initial _sv2v_0 = 0;
endmodule
module cpu_retire_ctrl (
	clk_i,
	rst_i,
	id_issue_valid_i,
	ex1_allowin_i,
	id_data_i,
	id_ctrl_i,
	redirect_valid_i,
	trap_flush_i,
	wb_complete_valid_i,
	wb_data_i,
	wb_ctrl_i,
	wb_rd_wen_i,
	wb_rd_i,
	wb_rd_wdata_i,
	recover_valid_i,
	recover_tag_i,
	trap_is_irq_i,
	dispatch_ready_o,
	dispatch_tag_o,
	gpr_commit0_wen_o,
	gpr_commit0_rd_o,
	gpr_commit0_wdata_o,
	gpr_commit1_wen_o,
	gpr_commit1_rd_o,
	gpr_commit1_wdata_o,
	gpr_irq_bridge_wen_o,
	gpr_irq_bridge_rd_o,
	gpr_irq_bridge_wdata_o,
	retire_count_o,
	external_retire_o
);
	reg _sv2v_0;
	input wire clk_i;
	input wire rst_i;
	input wire id_issue_valid_i;
	input wire ex1_allowin_i;
	localparam signed [31:0] cpu_rob_pkg_ROB_GENERATION_WIDTH = 8;
	localparam signed [31:0] cpu_rob_pkg_ROB_ENTRY_NUM = 16;
	localparam signed [31:0] cpu_rob_pkg_ROB_INDEX_WIDTH = 4;
	localparam signed [31:0] cpu_rob_pkg_ROB_TAG_WIDTH = cpu_rob_pkg_ROB_INDEX_WIDTH + cpu_rob_pkg_ROB_GENERATION_WIDTH;
	input wire [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 253:0] id_data_i;
	input wire [105:0] id_ctrl_i;
	input wire redirect_valid_i;
	input wire trap_flush_i;
	input wire wb_complete_valid_i;
	input wire [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 306:0] wb_data_i;
	input wire [80:0] wb_ctrl_i;
	input wire wb_rd_wen_i;
	input wire [4:0] wb_rd_i;
	input wire [31:0] wb_rd_wdata_i;
	input wire recover_valid_i;
	input wire [cpu_rob_pkg_ROB_TAG_WIDTH - 1:0] recover_tag_i;
	input wire trap_is_irq_i;
	output wire dispatch_ready_o;
	output wire [cpu_rob_pkg_ROB_TAG_WIDTH - 1:0] dispatch_tag_o;
	output wire gpr_commit0_wen_o;
	output wire [4:0] gpr_commit0_rd_o;
	output wire [31:0] gpr_commit0_wdata_o;
	output wire gpr_commit1_wen_o;
	output wire [4:0] gpr_commit1_rd_o;
	output wire [31:0] gpr_commit1_wdata_o;
	output wire gpr_irq_bridge_wen_o;
	output wire [4:0] gpr_irq_bridge_rd_o;
	output wire [31:0] gpr_irq_bridge_wdata_o;
	output reg [1:0] retire_count_o;
	output reg [207:0] external_retire_o;
	localparam signed [31:0] cpu_rob_pkg_PHY_REG_WIDTH = 6;
	reg [175:0] rob_alloc;
	wire [1:0] rob_alloc_ready;
	wire [cpu_rob_pkg_ROB_TAG_WIDTH - 1:0] rob_alloc_tag0;
	wire [cpu_rob_pkg_ROB_TAG_WIDTH - 1:0] rob_alloc_tag1;
	reg [((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242))) - 1:0] rob_complete;
	wire [1:0] rob_complete_accept;
	wire rob_recover_accept;
	wire [((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) + (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215))) - 1:0] rob_retire;
	wire [1:0] rob_retire_accept;
	wire [207:0] rob_retire_arch;
	wire rob_empty;
	wire rob_full;
	localparam signed [31:0] cpu_rob_pkg_ROB_COUNT_WIDTH = 5;
	wire [4:0] rob_count;
	wire [cpu_rob_pkg_ROB_TAG_WIDTH - 1:0] rob_head_tag;
	reg legacy_terminal_retire;
	reg [2:0] retire_count_ext;
	always @(*) begin
		if (_sv2v_0)
			;
		rob_alloc = 1'sb0;
		rob_alloc[175] = ((id_issue_valid_i && ex1_allowin_i) && !redirect_valid_i) && !trap_flush_i;
		rob_alloc[174-:32] = id_data_i[64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 253)-:((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 253)) >= (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 254)) ? ((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 253)) - (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 254))) + 1 : ((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 254)) - (64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 253))) + 1)];
		rob_alloc[142-:32] = id_data_i[32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 253)-:((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 253)) >= (cpu_rob_pkg_ROB_TAG_WIDTH + 254) ? ((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 253)) - (cpu_rob_pkg_ROB_TAG_WIDTH + 254)) + 1 : ((cpu_rob_pkg_ROB_TAG_WIDTH + 254) - (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 253))) + 1)];
		rob_alloc[110] = id_ctrl_i[101] && (id_data_i[211-:5] != 5'd0);
		rob_alloc[109-:5] = id_data_i[211-:5];
		rob_alloc[92] = id_ctrl_i[102] || id_ctrl_i[98];
		rob_alloc[91] = id_ctrl_i[103];
		rob_alloc[90] = id_ctrl_i[73];
		rob_alloc[88] = id_ctrl_i[66];
		rob_complete = 1'sb0;
		rob_complete[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1)) - (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) - (1 + (cpu_rob_pkg_ROB_TAG_WIDTH + 242))) : ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + 0) - (1 + (cpu_rob_pkg_ROB_TAG_WIDTH + 242)))] = wb_complete_valid_i && !trap_flush_i;
		rob_complete[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1)) - (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH + 242)) : ((((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + 0) - (cpu_rob_pkg_ROB_TAG_WIDTH + 242)) + ((cpu_rob_pkg_ROB_TAG_WIDTH + 242) >= 243 ? cpu_rob_pkg_ROB_TAG_WIDTH + 0 : 244 - (cpu_rob_pkg_ROB_TAG_WIDTH + 242))) - 1)-:((cpu_rob_pkg_ROB_TAG_WIDTH + 242) >= 243 ? cpu_rob_pkg_ROB_TAG_WIDTH + 0 : 244 - (cpu_rob_pkg_ROB_TAG_WIDTH + 242))] = wb_data_i[cpu_rob_pkg_ROB_TAG_WIDTH + 306-:((cpu_rob_pkg_ROB_TAG_WIDTH + 306) >= 307 ? cpu_rob_pkg_ROB_TAG_WIDTH + 0 : 308 - (cpu_rob_pkg_ROB_TAG_WIDTH + 306))];
		rob_complete[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1)) - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 0) : (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 211)-:32] = wb_rd_wdata_i;
		rob_complete[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1)) - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 98) : (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 113)-:32] = wb_data_i[109-:32];
		rob_complete[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1)) - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 130) : (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 81)-:32] = wb_data_i[301-:32];
		rob_complete[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1)) - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 198) : (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 44)] = wb_ctrl_i[73] && wb_ctrl_i[72];
		rob_complete[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1)) - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 199) : (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 32)-:12] = wb_data_i[75-:12];
		rob_complete[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1)) - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 211) : (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + 0)-:32] = wb_data_i[31-:32];
	end
	assign dispatch_ready_o = rob_alloc_ready[0];
	assign dispatch_tag_o = rob_alloc_tag0;
	rob u_rob(
		.clk(clk_i),
		.rst(rst_i),
		.flush_i(trap_flush_i),
		.alloc_i(rob_alloc),
		.alloc_ready_o(rob_alloc_ready),
		.alloc_tag0_o(rob_alloc_tag0),
		.alloc_tag1_o(rob_alloc_tag1),
		.complete_i(rob_complete),
		.complete_accept_o(rob_complete_accept),
		.recover_valid_i(recover_valid_i),
		.recover_tag_i(recover_tag_i),
		.recover_accept_o(rob_recover_accept),
		.retire_capacity_i(2'd2),
		.retire_accept_o(rob_retire_accept),
		.retire_o(rob_retire),
		.retire_bundle_o(rob_retire_arch),
		.empty_o(rob_empty),
		.full_o(rob_full),
		.entry_count_o(rob_count),
		.head_tag_o(rob_head_tag)
	);
	assign gpr_commit0_wen_o = rob_retire_accept[0] && rob_retire[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 1)) - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) - 50) : (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 265)];
	assign gpr_commit0_rd_o = rob_retire[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 1)) - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) - 49) : (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 260)-:5];
	assign gpr_commit0_wdata_o = rob_retire[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 1)) - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) - 44) : (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 228)-:32];
	assign gpr_commit1_wen_o = rob_retire_accept[1] && rob_retire[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 1) - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) - 50) : -265)];
	assign gpr_commit1_rd_o = rob_retire[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 1) - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) - 49) : -260)-:5];
	assign gpr_commit1_wdata_o = rob_retire[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 1) - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) - 44) : -228)-:32];
	always @(*) begin
		if (_sv2v_0)
			;
		legacy_terminal_retire = (wb_complete_valid_i && trap_flush_i) && (wb_ctrl_i[66] || (trap_is_irq_i && !wb_ctrl_i[64]));
		retire_count_ext = 3'd0;
		if (rob_retire_accept[0] && !rob_retire[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 1)) - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 5) : (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 210)])
			retire_count_ext = retire_count_ext + 3'd1;
		if (rob_retire_accept[1] && !rob_retire[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 1) - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 5) : -210)])
			retire_count_ext = retire_count_ext + 3'd1;
		if (legacy_terminal_retire)
			retire_count_ext = retire_count_ext + 3'd1;
		retire_count_o = retire_count_ext[1:0];
	end
	assign gpr_irq_bridge_wen_o = ((trap_flush_i && trap_is_irq_i) && wb_rd_wen_i) && (wb_rd_i != 5'd0);
	assign gpr_irq_bridge_rd_o = wb_rd_i;
	assign gpr_irq_bridge_wdata_o = wb_rd_wdata_i;
	always @(*) begin
		if (_sv2v_0)
			;
		external_retire_o = 1'sb0;
		external_retire_o[207] = wb_complete_valid_i;
		external_retire_o[206-:32] = wb_data_i[64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306)-:((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306)) >= (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 307)) ? ((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306)) - (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 307))) + 1 : ((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 307)) - (64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306))) + 1)];
		external_retire_o[174-:32] = wb_data_i[32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306)-:((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306)) >= (cpu_rob_pkg_ROB_TAG_WIDTH + 307) ? ((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306)) - (cpu_rob_pkg_ROB_TAG_WIDTH + 307)) + 1 : ((cpu_rob_pkg_ROB_TAG_WIDTH + 307) - (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306))) + 1)];
		external_retire_o[142] = wb_rd_wen_i;
		external_retire_o[141-:5] = wb_rd_i;
		external_retire_o[136-:32] = wb_rd_wdata_i;
		external_retire_o[104] = wb_complete_valid_i && (wb_ctrl_i[64] || wb_ctrl_i[66]);
	end
	initial _sv2v_0 = 0;
endmodule
module cpu_verification_monitor (
	clk_i,
	rst_i,
	retire_i,
	commit_valid_i,
	mem_result_fire_i,
	ex_mem_data_i,
	ex_mem_ctrl_i,
	trap_flush_i,
	lsu_stall_i,
	mul_stall_i,
	div_stall_i,
	mem_mispredict_i,
	if_id_valid_i,
	ex1_allowin_i,
	raw_stall_id_ex_i,
	raw_stall_id_ex_load_i,
	raw_stall_id_ex_mul_i,
	raw_stall_id_ex_div_i,
	raw_stall_id_ex_csr_i,
	raw_stall_id_ex_other_i,
	raw_stall_ex1_ex2_load_i,
	dcache_load_hit_i,
	dcache_load_miss_i,
	dcache_store_hit_i,
	dcache_store_miss_i,
	dcache_refill_wait_i,
	early_probe_candidate_i,
	early_probe_blocked_i,
	early_probe_hit_i,
	trap_kill_younger_i,
	dram_req_valid_i,
	dram_req_write_i,
	perip_wen_i
);
	input wire clk_i;
	input wire rst_i;
	input wire [207:0] retire_i;
	input wire commit_valid_i;
	input wire mem_result_fire_i;
	localparam signed [31:0] cpu_rob_pkg_ROB_GENERATION_WIDTH = 8;
	localparam signed [31:0] cpu_rob_pkg_ROB_ENTRY_NUM = 16;
	localparam signed [31:0] cpu_rob_pkg_ROB_INDEX_WIDTH = 4;
	localparam signed [31:0] cpu_rob_pkg_ROB_TAG_WIDTH = cpu_rob_pkg_ROB_INDEX_WIDTH + cpu_rob_pkg_ROB_GENERATION_WIDTH;
	input wire [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 503:0] ex_mem_data_i;
	input wire [92:0] ex_mem_ctrl_i;
	input wire trap_flush_i;
	input wire lsu_stall_i;
	input wire mul_stall_i;
	input wire div_stall_i;
	input wire mem_mispredict_i;
	input wire if_id_valid_i;
	input wire ex1_allowin_i;
	input wire raw_stall_id_ex_i;
	input wire raw_stall_id_ex_load_i;
	input wire raw_stall_id_ex_mul_i;
	input wire raw_stall_id_ex_div_i;
	input wire raw_stall_id_ex_csr_i;
	input wire raw_stall_id_ex_other_i;
	input wire raw_stall_ex1_ex2_load_i;
	input wire dcache_load_hit_i;
	input wire dcache_load_miss_i;
	input wire dcache_store_hit_i;
	input wire dcache_store_miss_i;
	input wire dcache_refill_wait_i;
	input wire early_probe_candidate_i;
	input wire early_probe_blocked_i;
	input wire early_probe_hit_i;
	input wire trap_kill_younger_i;
	input wire dram_req_valid_i;
	input wire dram_req_write_i;
	input wire perip_wen_i;
endmodule
module csr_file (
	clk,
	rst,
	csr_raddr_i,
	csr_rdata_o,
	csr_illegal_o,
	csr_we_i,
	csr_waddr_i,
	csr_wdata_i,
	trap_enter_i,
	trap_is_irq_i,
	trap_pc_i,
	trap_cause_i,
	trap_tval_i,
	mret_i,
	retire_count_i,
	msip_i,
	mtip_i,
	meip_i,
	mtvec_o,
	mepc_o,
	irq_pending_o,
	irq_cause_o,
	current_priv_o
);
	reg _sv2v_0;
	input wire clk;
	input wire rst;
	input wire [11:0] csr_raddr_i;
	output reg [31:0] csr_rdata_o;
	output reg csr_illegal_o;
	input wire csr_we_i;
	input wire [11:0] csr_waddr_i;
	input wire [31:0] csr_wdata_i;
	input wire trap_enter_i;
	input wire trap_is_irq_i;
	input wire [31:0] trap_pc_i;
	input wire [31:0] trap_cause_i;
	input wire [31:0] trap_tval_i;
	input wire mret_i;
	input wire [1:0] retire_count_i;
	input wire msip_i;
	input wire mtip_i;
	input wire meip_i;
	output wire [31:0] mtvec_o;
	output wire [31:0] mepc_o;
	output reg irq_pending_o;
	output reg [31:0] irq_cause_o;
	output wire [1:0] current_priv_o;
	reg [31:0] mstatus;
	reg [31:0] mie;
	reg [31:0] mtvec;
	reg [31:0] mscratch;
	reg [31:0] mepc;
	reg [31:0] mcause;
	reg [31:0] mtval;
	reg [63:0] mcycle;
	reg [63:0] minstret;
	reg [31:0] mip_comb;
	wire [31:0] misa_const;
	reg [31:0] satp;
	reg [31:0] mnstatus;
	reg [31:0] pmpcfg0;
	reg [31:0] pmpcfg1;
	reg [31:0] pmpcfg2;
	reg [31:0] pmpcfg3;
	reg [31:0] pmpaddr0;
	reg [31:0] pmpaddr1;
	reg [31:0] pmpaddr2;
	reg [31:0] pmpaddr3;
	reg [31:0] pmpaddr4;
	reg [31:0] pmpaddr5;
	reg [31:0] pmpaddr6;
	reg [31:0] pmpaddr7;
	reg [31:0] pmpaddr8;
	reg [31:0] pmpaddr9;
	reg [31:0] pmpaddr10;
	reg [31:0] pmpaddr11;
	reg [31:0] pmpaddr12;
	reg [31:0] pmpaddr13;
	reg [31:0] pmpaddr14;
	reg [31:0] pmpaddr15;
	reg [31:0] medeleg;
	reg [31:0] mideleg;
	reg [31:0] mcounteren;
	reg [1:0] current_priv;
	assign misa_const = 32'h40001100;
	assign mtvec_o = mtvec;
	assign mepc_o = {mepc[31:2], 2'b00};
	assign current_priv_o = current_priv;
	localparam signed [31:0] cpu_csr_pkg_IRQ_MEIP = 11;
	localparam signed [31:0] cpu_csr_pkg_IRQ_MSIP = 3;
	localparam signed [31:0] cpu_csr_pkg_IRQ_MTIP = 7;
	always @(*) begin
		if (_sv2v_0)
			;
		mip_comb = 32'b00000000000000000000000000000000;
		mip_comb[cpu_csr_pkg_IRQ_MSIP] = msip_i;
		mip_comb[cpu_csr_pkg_IRQ_MTIP] = mtip_i;
		mip_comb[cpu_csr_pkg_IRQ_MEIP] = meip_i;
	end
	localparam [11:0] cpu_csr_pkg_CSR_MARCHID = 12'hf12;
	localparam [11:0] cpu_csr_pkg_CSR_MCAUSE = 12'h342;
	localparam [11:0] cpu_csr_pkg_CSR_MCOUNTEREN = 12'h306;
	localparam [11:0] cpu_csr_pkg_CSR_MCYCLE = 12'hb00;
	localparam [11:0] cpu_csr_pkg_CSR_MCYCLEH = 12'hb80;
	localparam [11:0] cpu_csr_pkg_CSR_MEDELEG = 12'h302;
	localparam [11:0] cpu_csr_pkg_CSR_MEPC = 12'h341;
	localparam [11:0] cpu_csr_pkg_CSR_MHARTID = 12'hf14;
	localparam [11:0] cpu_csr_pkg_CSR_MIDELEG = 12'h303;
	localparam [11:0] cpu_csr_pkg_CSR_MIE = 12'h304;
	localparam [11:0] cpu_csr_pkg_CSR_MIMPID = 12'hf13;
	localparam [11:0] cpu_csr_pkg_CSR_MINSTRET = 12'hb02;
	localparam [11:0] cpu_csr_pkg_CSR_MINSTRETH = 12'hb82;
	localparam [11:0] cpu_csr_pkg_CSR_MIP = 12'h344;
	localparam [11:0] cpu_csr_pkg_CSR_MISA = 12'h301;
	localparam [11:0] cpu_csr_pkg_CSR_MNSTATUS = 12'h744;
	localparam [11:0] cpu_csr_pkg_CSR_MSCRATCH = 12'h340;
	localparam [11:0] cpu_csr_pkg_CSR_MSTATUS = 12'h300;
	localparam [11:0] cpu_csr_pkg_CSR_MTVAL = 12'h343;
	localparam [11:0] cpu_csr_pkg_CSR_MTVEC = 12'h305;
	localparam [11:0] cpu_csr_pkg_CSR_MVENDORID = 12'hf11;
	localparam [11:0] cpu_csr_pkg_CSR_PMPADDR0 = 12'h3b0;
	localparam [11:0] cpu_csr_pkg_CSR_PMPADDR1 = 12'h3b1;
	localparam [11:0] cpu_csr_pkg_CSR_PMPADDR10 = 12'h3ba;
	localparam [11:0] cpu_csr_pkg_CSR_PMPADDR11 = 12'h3bb;
	localparam [11:0] cpu_csr_pkg_CSR_PMPADDR12 = 12'h3bc;
	localparam [11:0] cpu_csr_pkg_CSR_PMPADDR13 = 12'h3bd;
	localparam [11:0] cpu_csr_pkg_CSR_PMPADDR14 = 12'h3be;
	localparam [11:0] cpu_csr_pkg_CSR_PMPADDR15 = 12'h3bf;
	localparam [11:0] cpu_csr_pkg_CSR_PMPADDR2 = 12'h3b2;
	localparam [11:0] cpu_csr_pkg_CSR_PMPADDR3 = 12'h3b3;
	localparam [11:0] cpu_csr_pkg_CSR_PMPADDR4 = 12'h3b4;
	localparam [11:0] cpu_csr_pkg_CSR_PMPADDR5 = 12'h3b5;
	localparam [11:0] cpu_csr_pkg_CSR_PMPADDR6 = 12'h3b6;
	localparam [11:0] cpu_csr_pkg_CSR_PMPADDR7 = 12'h3b7;
	localparam [11:0] cpu_csr_pkg_CSR_PMPADDR8 = 12'h3b8;
	localparam [11:0] cpu_csr_pkg_CSR_PMPADDR9 = 12'h3b9;
	localparam [11:0] cpu_csr_pkg_CSR_PMPCFG0 = 12'h3a0;
	localparam [11:0] cpu_csr_pkg_CSR_PMPCFG1 = 12'h3a1;
	localparam [11:0] cpu_csr_pkg_CSR_PMPCFG2 = 12'h3a2;
	localparam [11:0] cpu_csr_pkg_CSR_PMPCFG3 = 12'h3a3;
	localparam [11:0] cpu_csr_pkg_CSR_SATP = 12'h180;
	always @(*) begin
		if (_sv2v_0)
			;
		csr_illegal_o = 1'b0;
		(* full_case, parallel_case *)
		case (csr_raddr_i)
			cpu_csr_pkg_CSR_MSTATUS: csr_rdata_o = mstatus;
			cpu_csr_pkg_CSR_MISA: csr_rdata_o = misa_const;
			cpu_csr_pkg_CSR_MIE: csr_rdata_o = mie;
			cpu_csr_pkg_CSR_MTVEC: csr_rdata_o = mtvec;
			cpu_csr_pkg_CSR_MSCRATCH: csr_rdata_o = mscratch;
			cpu_csr_pkg_CSR_MEPC: csr_rdata_o = {mepc[31:2], 2'b00};
			cpu_csr_pkg_CSR_MCAUSE: csr_rdata_o = mcause;
			cpu_csr_pkg_CSR_MTVAL: csr_rdata_o = mtval;
			cpu_csr_pkg_CSR_MIP: csr_rdata_o = mip_comb;
			cpu_csr_pkg_CSR_SATP: csr_rdata_o = 32'b00000000000000000000000000000000;
			cpu_csr_pkg_CSR_PMPCFG0: csr_rdata_o = pmpcfg0;
			cpu_csr_pkg_CSR_PMPCFG1: csr_rdata_o = pmpcfg1;
			cpu_csr_pkg_CSR_PMPCFG2: csr_rdata_o = pmpcfg2;
			cpu_csr_pkg_CSR_PMPCFG3: csr_rdata_o = pmpcfg3;
			cpu_csr_pkg_CSR_PMPADDR0: csr_rdata_o = pmpaddr0;
			cpu_csr_pkg_CSR_PMPADDR1: csr_rdata_o = pmpaddr1;
			cpu_csr_pkg_CSR_PMPADDR2: csr_rdata_o = pmpaddr2;
			cpu_csr_pkg_CSR_PMPADDR3: csr_rdata_o = pmpaddr3;
			cpu_csr_pkg_CSR_PMPADDR4: csr_rdata_o = pmpaddr4;
			cpu_csr_pkg_CSR_PMPADDR5: csr_rdata_o = pmpaddr5;
			cpu_csr_pkg_CSR_PMPADDR6: csr_rdata_o = pmpaddr6;
			cpu_csr_pkg_CSR_PMPADDR7: csr_rdata_o = pmpaddr7;
			cpu_csr_pkg_CSR_PMPADDR8: csr_rdata_o = pmpaddr8;
			cpu_csr_pkg_CSR_PMPADDR9: csr_rdata_o = pmpaddr9;
			cpu_csr_pkg_CSR_PMPADDR10: csr_rdata_o = pmpaddr10;
			cpu_csr_pkg_CSR_PMPADDR11: csr_rdata_o = pmpaddr11;
			cpu_csr_pkg_CSR_PMPADDR12: csr_rdata_o = pmpaddr12;
			cpu_csr_pkg_CSR_PMPADDR13: csr_rdata_o = pmpaddr13;
			cpu_csr_pkg_CSR_PMPADDR14: csr_rdata_o = pmpaddr14;
			cpu_csr_pkg_CSR_PMPADDR15: csr_rdata_o = pmpaddr15;
			cpu_csr_pkg_CSR_MEDELEG: csr_rdata_o = medeleg;
			cpu_csr_pkg_CSR_MIDELEG: csr_rdata_o = mideleg;
			cpu_csr_pkg_CSR_MCOUNTEREN: csr_rdata_o = mcounteren;
			cpu_csr_pkg_CSR_MNSTATUS: csr_rdata_o = mnstatus;
			cpu_csr_pkg_CSR_MVENDORID: csr_rdata_o = 32'b00000000000000000000000000000000;
			cpu_csr_pkg_CSR_MARCHID: csr_rdata_o = 32'b00000000000000000000000000000000;
			cpu_csr_pkg_CSR_MIMPID: csr_rdata_o = 32'b00000000000000000000000000000000;
			cpu_csr_pkg_CSR_MCYCLE: csr_rdata_o = mcycle[31:0];
			cpu_csr_pkg_CSR_MCYCLEH: csr_rdata_o = mcycle[63:32];
			cpu_csr_pkg_CSR_MINSTRET: csr_rdata_o = minstret[31:0];
			cpu_csr_pkg_CSR_MINSTRETH: csr_rdata_o = minstret[63:32];
			cpu_csr_pkg_CSR_MHARTID: csr_rdata_o = 32'b00000000000000000000000000000000;
			default: begin
				csr_rdata_o = 32'b00000000000000000000000000000000;
				csr_illegal_o = 1'b1;
			end
		endcase
	end
	wire [31:0] enabled_irq;
	assign enabled_irq = mie & mip_comb;
	localparam [31:0] cpu_csr_pkg_CAUSE_MEI = 32'd11;
	localparam [31:0] cpu_csr_pkg_CAUSE_MSI = 32'd3;
	localparam [31:0] cpu_csr_pkg_CAUSE_MTI = 32'd7;
	localparam signed [31:0] cpu_csr_pkg_MSTATUS_MIE = 3;
	always @(*) begin
		if (_sv2v_0)
			;
		irq_pending_o = 1'b0;
		irq_cause_o = 32'b00000000000000000000000000000000;
		if (mstatus[cpu_csr_pkg_MSTATUS_MIE]) begin
			if (enabled_irq[cpu_csr_pkg_IRQ_MEIP]) begin
				irq_pending_o = 1'b1;
				irq_cause_o = cpu_csr_pkg_CAUSE_MEI;
			end
			else if (enabled_irq[cpu_csr_pkg_IRQ_MSIP]) begin
				irq_pending_o = 1'b1;
				irq_cause_o = cpu_csr_pkg_CAUSE_MSI;
			end
			else if (enabled_irq[cpu_csr_pkg_IRQ_MTIP]) begin
				irq_pending_o = 1'b1;
				irq_cause_o = cpu_csr_pkg_CAUSE_MTI;
			end
		end
	end
	localparam signed [31:0] cpu_csr_pkg_MSTATUS_MPIE = 7;
	localparam signed [31:0] cpu_csr_pkg_MSTATUS_MPP_H = 12;
	localparam signed [31:0] cpu_csr_pkg_MSTATUS_MPP_L = 11;
	localparam [1:0] cpu_csr_pkg_PRIV_M = 2'b11;
	localparam [1:0] cpu_csr_pkg_PRIV_U = 2'b00;
	function automatic [63:0] sv2v_cast_64;
		input reg [63:0] inp;
		sv2v_cast_64 = inp;
	endfunction
	always @(posedge clk or posedge rst)
		if (rst) begin
			mstatus <= 32'b00000000000000000000000000000000;
			mie <= 32'b00000000000000000000000000000000;
			mtvec <= 32'b00000000000000000000000000000000;
			mscratch <= 32'b00000000000000000000000000000000;
			mepc <= 32'b00000000000000000000000000000000;
			mcause <= 32'b00000000000000000000000000000000;
			mtval <= 32'b00000000000000000000000000000000;
			mcycle <= 64'b0000000000000000000000000000000000000000000000000000000000000000;
			minstret <= 64'b0000000000000000000000000000000000000000000000000000000000000000;
			satp <= 32'b00000000000000000000000000000000;
			mnstatus <= 32'b00000000000000000000000000000000;
			pmpcfg0 <= 32'b00000000000000000000000000000000;
			pmpcfg1 <= 32'b00000000000000000000000000000000;
			pmpcfg2 <= 32'b00000000000000000000000000000000;
			pmpcfg3 <= 32'b00000000000000000000000000000000;
			pmpaddr0 <= 32'b00000000000000000000000000000000;
			pmpaddr1 <= 32'b00000000000000000000000000000000;
			pmpaddr2 <= 32'b00000000000000000000000000000000;
			pmpaddr3 <= 32'b00000000000000000000000000000000;
			pmpaddr4 <= 32'b00000000000000000000000000000000;
			pmpaddr5 <= 32'b00000000000000000000000000000000;
			pmpaddr6 <= 32'b00000000000000000000000000000000;
			pmpaddr7 <= 32'b00000000000000000000000000000000;
			pmpaddr8 <= 32'b00000000000000000000000000000000;
			pmpaddr9 <= 32'b00000000000000000000000000000000;
			pmpaddr10 <= 32'b00000000000000000000000000000000;
			pmpaddr11 <= 32'b00000000000000000000000000000000;
			pmpaddr12 <= 32'b00000000000000000000000000000000;
			pmpaddr13 <= 32'b00000000000000000000000000000000;
			pmpaddr14 <= 32'b00000000000000000000000000000000;
			pmpaddr15 <= 32'b00000000000000000000000000000000;
			medeleg <= 32'b00000000000000000000000000000000;
			mideleg <= 32'b00000000000000000000000000000000;
			mcounteren <= 32'b00000000000000000000000000000000;
			current_priv <= cpu_csr_pkg_PRIV_M;
		end
		else begin
			mcycle <= mcycle + 64'd1;
			if (retire_count_i != 2'd0)
				minstret <= minstret + sv2v_cast_64(retire_count_i);
			if (csr_we_i)
				(* full_case, parallel_case *)
				case (csr_waddr_i)
					cpu_csr_pkg_CSR_MSTATUS: begin
						mstatus[cpu_csr_pkg_MSTATUS_MIE] <= csr_wdata_i[cpu_csr_pkg_MSTATUS_MIE];
						mstatus[cpu_csr_pkg_MSTATUS_MPIE] <= csr_wdata_i[cpu_csr_pkg_MSTATUS_MPIE];
						mstatus[cpu_csr_pkg_MSTATUS_MPP_H:cpu_csr_pkg_MSTATUS_MPP_L] <= csr_wdata_i[cpu_csr_pkg_MSTATUS_MPP_H:cpu_csr_pkg_MSTATUS_MPP_L];
					end
					cpu_csr_pkg_CSR_MIE: begin
						mie[cpu_csr_pkg_IRQ_MSIP] <= csr_wdata_i[cpu_csr_pkg_IRQ_MSIP];
						mie[cpu_csr_pkg_IRQ_MTIP] <= csr_wdata_i[cpu_csr_pkg_IRQ_MTIP];
						mie[cpu_csr_pkg_IRQ_MEIP] <= csr_wdata_i[cpu_csr_pkg_IRQ_MEIP];
					end
					cpu_csr_pkg_CSR_MTVEC: mtvec <= {csr_wdata_i[31:2], csr_wdata_i[1:0]};
					cpu_csr_pkg_CSR_MSCRATCH: mscratch <= csr_wdata_i;
					cpu_csr_pkg_CSR_MEPC: mepc <= {csr_wdata_i[31:2], 2'b00};
					cpu_csr_pkg_CSR_MCAUSE: mcause <= csr_wdata_i;
					cpu_csr_pkg_CSR_MTVAL: mtval <= csr_wdata_i;
					cpu_csr_pkg_CSR_MCYCLE: mcycle[31:0] <= csr_wdata_i;
					cpu_csr_pkg_CSR_MCYCLEH: mcycle[63:32] <= csr_wdata_i;
					cpu_csr_pkg_CSR_MINSTRET: minstret[31:0] <= csr_wdata_i;
					cpu_csr_pkg_CSR_MINSTRETH: minstret[63:32] <= csr_wdata_i;
					cpu_csr_pkg_CSR_SATP: satp <= 32'b00000000000000000000000000000000;
					cpu_csr_pkg_CSR_PMPCFG0: pmpcfg0 <= csr_wdata_i;
					cpu_csr_pkg_CSR_PMPCFG1: pmpcfg1 <= csr_wdata_i;
					cpu_csr_pkg_CSR_PMPCFG2: pmpcfg2 <= csr_wdata_i;
					cpu_csr_pkg_CSR_PMPCFG3: pmpcfg3 <= csr_wdata_i;
					cpu_csr_pkg_CSR_PMPADDR0: pmpaddr0 <= csr_wdata_i;
					cpu_csr_pkg_CSR_PMPADDR1: pmpaddr1 <= csr_wdata_i;
					cpu_csr_pkg_CSR_PMPADDR2: pmpaddr2 <= csr_wdata_i;
					cpu_csr_pkg_CSR_PMPADDR3: pmpaddr3 <= csr_wdata_i;
					cpu_csr_pkg_CSR_PMPADDR4: pmpaddr4 <= csr_wdata_i;
					cpu_csr_pkg_CSR_PMPADDR5: pmpaddr5 <= csr_wdata_i;
					cpu_csr_pkg_CSR_PMPADDR6: pmpaddr6 <= csr_wdata_i;
					cpu_csr_pkg_CSR_PMPADDR7: pmpaddr7 <= csr_wdata_i;
					cpu_csr_pkg_CSR_PMPADDR8: pmpaddr8 <= csr_wdata_i;
					cpu_csr_pkg_CSR_PMPADDR9: pmpaddr9 <= csr_wdata_i;
					cpu_csr_pkg_CSR_PMPADDR10: pmpaddr10 <= csr_wdata_i;
					cpu_csr_pkg_CSR_PMPADDR11: pmpaddr11 <= csr_wdata_i;
					cpu_csr_pkg_CSR_PMPADDR12: pmpaddr12 <= csr_wdata_i;
					cpu_csr_pkg_CSR_PMPADDR13: pmpaddr13 <= csr_wdata_i;
					cpu_csr_pkg_CSR_PMPADDR14: pmpaddr14 <= csr_wdata_i;
					cpu_csr_pkg_CSR_PMPADDR15: pmpaddr15 <= csr_wdata_i;
					cpu_csr_pkg_CSR_MEDELEG: medeleg <= csr_wdata_i;
					cpu_csr_pkg_CSR_MIDELEG: mideleg <= csr_wdata_i;
					cpu_csr_pkg_CSR_MCOUNTEREN: mcounteren <= csr_wdata_i;
					cpu_csr_pkg_CSR_MNSTATUS: mnstatus <= csr_wdata_i;
					cpu_csr_pkg_CSR_MVENDORID, cpu_csr_pkg_CSR_MARCHID, cpu_csr_pkg_CSR_MIMPID:
						;
					default:
						;
				endcase
			if (trap_enter_i) begin
				mepc <= {trap_pc_i[31:2], 2'b00};
				mcause <= {trap_is_irq_i, trap_cause_i[30:0]};
				mtval <= trap_tval_i;
				mstatus[cpu_csr_pkg_MSTATUS_MPIE] <= mstatus[cpu_csr_pkg_MSTATUS_MIE];
				mstatus[cpu_csr_pkg_MSTATUS_MIE] <= 1'b0;
				mstatus[cpu_csr_pkg_MSTATUS_MPP_H:cpu_csr_pkg_MSTATUS_MPP_L] <= current_priv;
				current_priv <= cpu_csr_pkg_PRIV_M;
			end
			else if (mret_i) begin
				mstatus[cpu_csr_pkg_MSTATUS_MIE] <= mstatus[cpu_csr_pkg_MSTATUS_MPIE];
				mstatus[cpu_csr_pkg_MSTATUS_MPIE] <= 1'b1;
				current_priv <= mstatus[cpu_csr_pkg_MSTATUS_MPP_H:cpu_csr_pkg_MSTATUS_MPP_L];
				mstatus[cpu_csr_pkg_MSTATUS_MPP_H:cpu_csr_pkg_MSTATUS_MPP_L] <= cpu_csr_pkg_PRIV_U;
			end
		end
	initial _sv2v_0 = 0;
endmodule
module dcache (
	clk,
	rst,
	cpu_req_valid_i,
	cpu_req_addr_i,
	cpu_req_index_i,
	cpu_req_tag_i,
	cpu_req_word_i,
	cpu_req_l0_index_i,
	cpu_req_l0_tag_i,
	cpu_req_write_i,
	cpu_req_wdata_i,
	cpu_req_be_i,
	cpu_rsp_ready_i,
	cpu_req_ready_o,
	cpu_rsp_valid_o,
	cpu_rsp_rdata_o,
	cpu_rsp_forwardable_o,
	busy_o,
	probe_valid_i,
	probe_addr_i,
	probe_hit_o,
	probe_rdata_o,
	mem_req_valid_o,
	mem_req_addr_o,
	mem_req_write_o,
	mem_req_wdata_o,
	mem_req_be_o,
	mem_req_ready_i,
	mem_rsp_valid_i,
	mem_rsp_rdata_i,
	stat_load_hit_o,
	stat_load_miss_o,
	stat_store_hit_o,
	stat_store_miss_o,
	stat_refill_wait_o
);
	reg _sv2v_0;
	input wire clk;
	input wire rst;
	input wire cpu_req_valid_i;
	input wire [31:0] cpu_req_addr_i;
	input wire [7:0] cpu_req_index_i;
	input wire [5:0] cpu_req_tag_i;
	input wire [1:0] cpu_req_word_i;
	input wire [5:0] cpu_req_l0_index_i;
	input wire [9:0] cpu_req_l0_tag_i;
	input wire cpu_req_write_i;
	input wire [31:0] cpu_req_wdata_i;
	input wire [3:0] cpu_req_be_i;
	input wire cpu_rsp_ready_i;
	output reg cpu_req_ready_o;
	output reg cpu_rsp_valid_o;
	output reg [31:0] cpu_rsp_rdata_o;
	output reg cpu_rsp_forwardable_o;
	output wire busy_o;
	input wire probe_valid_i;
	input wire [31:0] probe_addr_i;
	output reg probe_hit_o;
	output reg [31:0] probe_rdata_o;
	output reg mem_req_valid_o;
	output reg [31:0] mem_req_addr_o;
	output reg mem_req_write_o;
	output reg [31:0] mem_req_wdata_o;
	output reg [3:0] mem_req_be_o;
	input wire mem_req_ready_i;
	input wire mem_rsp_valid_i;
	input wire [31:0] mem_rsp_rdata_i;
	output wire stat_load_hit_o;
	output wire stat_load_miss_o;
	output wire stat_store_hit_o;
	output wire stat_store_miss_o;
	output wire stat_refill_wait_o;
	localparam [31:0] DRAM_BASE = 32'h80100000;
	reg [1:0] state_q;
	(* ram_style = "distributed" *) reg valid_mem [0:255];
	reg cache_init_busy_q;
	reg [7:0] cache_init_index_q;
	(* ram_style = "distributed" *) reg [5:0] tag_mem [0:255];
	reg [63:0] l0_valid_q;
	(* ram_style = "distributed" *) reg [9:0] l0_tag [0:63];
	(* ram_style = "distributed" *) reg [31:0] l0_data [0:63];
	reg l0_update_valid_q;
	reg l0_update_fill_q;
	reg [5:0] l0_update_index_q;
	reg [9:0] l0_update_tag_q;
	reg [31:0] l0_update_data_q;
	(* ram_style = "distributed" *) reg [7:0] data_w0_b0 [0:255];
	(* ram_style = "distributed" *) reg [7:0] data_w0_b1 [0:255];
	(* ram_style = "distributed" *) reg [7:0] data_w0_b2 [0:255];
	(* ram_style = "distributed" *) reg [7:0] data_w0_b3 [0:255];
	(* ram_style = "distributed" *) reg [7:0] data_w1_b0 [0:255];
	(* ram_style = "distributed" *) reg [7:0] data_w1_b1 [0:255];
	(* ram_style = "distributed" *) reg [7:0] data_w1_b2 [0:255];
	(* ram_style = "distributed" *) reg [7:0] data_w1_b3 [0:255];
	(* ram_style = "distributed" *) reg [7:0] data_w2_b0 [0:255];
	(* ram_style = "distributed" *) reg [7:0] data_w2_b1 [0:255];
	(* ram_style = "distributed" *) reg [7:0] data_w2_b2 [0:255];
	(* ram_style = "distributed" *) reg [7:0] data_w2_b3 [0:255];
	(* ram_style = "distributed" *) reg [7:0] data_w3_b0 [0:255];
	(* ram_style = "distributed" *) reg [7:0] data_w3_b1 [0:255];
	(* ram_style = "distributed" *) reg [7:0] data_w3_b2 [0:255];
	(* ram_style = "distributed" *) reg [7:0] data_w3_b3 [0:255];
	(* keep = "true", max_fanout = "32" *) wire [7:0] cpu_meta_index = cpu_req_index_i;
	(* keep = "true", max_fanout = "32" *) wire [7:0] cpu_w0_index = cpu_req_index_i;
	(* keep = "true", max_fanout = "32" *) wire [7:0] cpu_w1_index = cpu_req_index_i;
	(* keep = "true", max_fanout = "32" *) wire [7:0] cpu_w2_index = cpu_req_index_i;
	(* keep = "true", max_fanout = "32" *) wire [7:0] cpu_w3_index = cpu_req_index_i;
	wire [5:0] cpu_tag = cpu_req_tag_i;
	wire [1:0] cpu_word = cpu_req_word_i;
	wire cpu_hit = (!cache_init_busy_q && valid_mem[cpu_meta_index]) && (tag_mem[cpu_meta_index] == cpu_tag);
	(* keep = "true", max_fanout = "24" *) wire [5:0] probe_l0_tag_index = probe_addr_i[7:2] ^ probe_addr_i[13:8];
	(* keep = "true", max_fanout = "24" *) wire [5:0] probe_l0_data_index = probe_addr_i[7:2] ^ probe_addr_i[13:8];
	wire [9:0] probe_l0_tag = probe_addr_i[17:8];
	wire probe_l0_hit = l0_valid_q[probe_l0_tag_index] && (l0_tag[probe_l0_tag_index] == probe_l0_tag);
	wire probe_l0_pending_index = l0_update_valid_q && (l0_update_index_q == probe_l0_tag_index);
	wire probe_l0_pending_hit = (probe_l0_pending_index && l0_update_fill_q) && (l0_update_tag_q == probe_l0_tag);
	wire [31:0] data_word0 = {data_w0_b3[cpu_w0_index], data_w0_b2[cpu_w0_index], data_w0_b1[cpu_w0_index], data_w0_b0[cpu_w0_index]};
	wire [31:0] data_word1 = {data_w1_b3[cpu_w1_index], data_w1_b2[cpu_w1_index], data_w1_b1[cpu_w1_index], data_w1_b0[cpu_w1_index]};
	wire [31:0] data_word2 = {data_w2_b3[cpu_w2_index], data_w2_b2[cpu_w2_index], data_w2_b1[cpu_w2_index], data_w2_b0[cpu_w2_index]};
	wire [31:0] data_word3 = {data_w3_b3[cpu_w3_index], data_w3_b2[cpu_w3_index], data_w3_b1[cpu_w3_index], data_w3_b0[cpu_w3_index]};
	reg [31:0] cpu_hit_data;
	reg [31:0] cpu_hit_data_raw;
	function automatic [31:0] apply_be;
		input reg [31:0] base;
		input reg [31:0] overlay;
		input reg [3:0] be;
		reg [31:0] result;
		begin
			result = base;
			if (be[0])
				result[7:0] = overlay[7:0];
			if (be[1])
				result[15:8] = overlay[15:8];
			if (be[2])
				result[23:16] = overlay[23:16];
			if (be[3])
				result[31:24] = overlay[31:24];
			apply_be = result;
		end
	endfunction
	reg [3:0] wr_cmd_be_q;
	reg [31:0] wr_cmd_data_q;
	reg [7:0] wr_cmd_index_q;
	reg wr_cmd_valid_q;
	reg [1:0] wr_cmd_word_q;
	always @(*) begin
		if (_sv2v_0)
			;
		case (cpu_word)
			2'd0: cpu_hit_data_raw = data_word0;
			2'd1: cpu_hit_data_raw = data_word1;
			2'd2: cpu_hit_data_raw = data_word2;
			default: cpu_hit_data_raw = data_word3;
		endcase
		cpu_hit_data = cpu_hit_data_raw;
		if ((wr_cmd_valid_q && (wr_cmd_index_q == cpu_meta_index)) && (wr_cmd_word_q == cpu_word))
			cpu_hit_data = apply_be(cpu_hit_data_raw, wr_cmd_data_q, wr_cmd_be_q);
	end
	always @(*) begin
		if (_sv2v_0)
			;
		if (probe_valid_i && probe_l0_pending_index) begin
			probe_hit_o = probe_l0_pending_hit;
			probe_rdata_o = (probe_l0_pending_hit ? l0_update_data_q : 32'd0);
		end
		else begin
			probe_hit_o = probe_valid_i && probe_l0_hit;
			probe_rdata_o = (probe_valid_i ? l0_data[probe_l0_data_index] : 32'd0);
		end
	end
	reg [31:0] miss_addr_q;
	reg [7:0] miss_index_q;
	reg [5:0] miss_tag_q;
	reg [1:0] miss_word_q;
	reg [2:0] issue_count_q;
	reg [2:0] response_count_q;
	reg [31:0] miss_word_data_q;
	reg miss_rsp_pending_q;
	reg miss_rsp_sent_q;
	wire [5:0] miss_l0_index = miss_addr_q[7:2] ^ miss_addr_q[13:8];
	wire [9:0] miss_l0_tag = miss_addr_q[17:8];
	wire load_hit_req = (((!cache_init_busy_q && (state_q == 2'd0)) && cpu_req_valid_i) && !cpu_req_write_i) && cpu_hit;
	wire load_miss_req = (((!cache_init_busy_q && (state_q == 2'd0)) && cpu_req_valid_i) && !cpu_req_write_i) && !cpu_hit;
	wire store_req = ((!cache_init_busy_q && (state_q == 2'd0)) && cpu_req_valid_i) && cpu_req_write_i;
	wire store_fire = (store_req && mem_req_ready_i) && cpu_rsp_ready_i;
	always @(*) begin
		if (_sv2v_0)
			;
		cpu_req_ready_o = 1'b0;
		cpu_rsp_valid_o = 1'b0;
		cpu_rsp_rdata_o = 32'd0;
		cpu_rsp_forwardable_o = 1'b0;
		mem_req_valid_o = 1'b0;
		mem_req_addr_o = 32'd0;
		mem_req_write_o = 1'b0;
		mem_req_wdata_o = 32'd0;
		mem_req_be_o = 4'd0;
		if (!cache_init_busy_q)
			case (state_q)
				2'd0:
					if (cpu_req_valid_i) begin
						if (cpu_req_write_i) begin
							mem_req_valid_o = cpu_rsp_ready_i;
							mem_req_addr_o = cpu_req_addr_i;
							mem_req_write_o = 1'b1;
							mem_req_wdata_o = cpu_req_wdata_i;
							mem_req_be_o = cpu_req_be_i;
							cpu_req_ready_o = mem_req_ready_i && cpu_rsp_ready_i;
						end
						else
							cpu_req_ready_o = 1'b1;
					end
				2'd1: begin
					if (issue_count_q < 3'd4) begin
						mem_req_valid_o = 1'b1;
						mem_req_addr_o = {miss_addr_q[31:4], 4'b0000} + {27'd0, issue_count_q, 2'b00};
						mem_req_write_o = 1'b0;
						mem_req_be_o = 4'b0000;
					end
					if (miss_rsp_pending_q && !miss_rsp_sent_q) begin
						cpu_rsp_valid_o = 1'b1;
						cpu_rsp_rdata_o = miss_word_data_q;
						cpu_rsp_forwardable_o = 1'b1;
					end
				end
				2'd2:
					if (miss_rsp_pending_q && !miss_rsp_sent_q) begin
						cpu_rsp_valid_o = 1'b1;
						cpu_rsp_rdata_o = miss_word_data_q;
						cpu_rsp_forwardable_o = 1'b1;
					end
				2'd3: begin
					cpu_req_ready_o = 1'b1;
					cpu_rsp_valid_o = 1'b1;
					cpu_rsp_rdata_o = miss_word_data_q;
					cpu_rsp_forwardable_o = 1'b1;
				end
				default:
					;
			endcase
	end
	assign busy_o = cache_init_busy_q || (state_q != 2'd0);
	assign stat_load_hit_o = load_hit_req;
	assign stat_load_miss_o = load_miss_req;
	assign stat_store_hit_o = store_fire && cpu_hit;
	assign stat_store_miss_o = store_fire && !cpu_hit;
	assign stat_refill_wait_o = (state_q == 2'd1) || (state_q == 2'd2);
	(* keep = "true", equivalent_register_removal = "no", max_fanout = "64" *) reg [7:0] wr_cmd_w0_index_q;
	(* keep = "true", equivalent_register_removal = "no", max_fanout = "64" *) reg [7:0] wr_cmd_w1_index_q;
	(* keep = "true", equivalent_register_removal = "no", max_fanout = "64" *) reg [7:0] wr_cmd_w2_index_q;
	(* keep = "true", equivalent_register_removal = "no", max_fanout = "64" *) reg [7:0] wr_cmd_w3_index_q;
	(* keep = "true", equivalent_register_removal = "no", max_fanout = "32" *) reg [7:0] wr_cmd_tag_index_q;
	reg wr_cmd_w0_valid_q;
	reg wr_cmd_w1_valid_q;
	reg wr_cmd_w2_valid_q;
	reg wr_cmd_w3_valid_q;
	reg [3:0] wr_cmd_w0_be_q;
	reg [3:0] wr_cmd_w1_be_q;
	reg [3:0] wr_cmd_w2_be_q;
	reg [3:0] wr_cmd_w3_be_q;
	reg wr_cmd_tag_valid_q;
	reg [5:0] wr_cmd_tag_q;
	always @(posedge clk) begin
		if (cache_init_busy_q)
			valid_mem[cache_init_index_q] <= 1'b0;
		else if ((state_q == 2'd0) && load_miss_req)
			valid_mem[cpu_meta_index] <= 1'b0;
		else if (state_q == 2'd2)
			valid_mem[miss_index_q] <= 1'b1;
		if (wr_cmd_w0_valid_q) begin
			if (wr_cmd_w0_be_q[0])
				data_w0_b0[wr_cmd_w0_index_q] <= wr_cmd_data_q[7:0];
			if (wr_cmd_w0_be_q[1])
				data_w0_b1[wr_cmd_w0_index_q] <= wr_cmd_data_q[15:8];
			if (wr_cmd_w0_be_q[2])
				data_w0_b2[wr_cmd_w0_index_q] <= wr_cmd_data_q[23:16];
			if (wr_cmd_w0_be_q[3])
				data_w0_b3[wr_cmd_w0_index_q] <= wr_cmd_data_q[31:24];
		end
		if (wr_cmd_w1_valid_q) begin
			if (wr_cmd_w1_be_q[0])
				data_w1_b0[wr_cmd_w1_index_q] <= wr_cmd_data_q[7:0];
			if (wr_cmd_w1_be_q[1])
				data_w1_b1[wr_cmd_w1_index_q] <= wr_cmd_data_q[15:8];
			if (wr_cmd_w1_be_q[2])
				data_w1_b2[wr_cmd_w1_index_q] <= wr_cmd_data_q[23:16];
			if (wr_cmd_w1_be_q[3])
				data_w1_b3[wr_cmd_w1_index_q] <= wr_cmd_data_q[31:24];
		end
		if (wr_cmd_w2_valid_q) begin
			if (wr_cmd_w2_be_q[0])
				data_w2_b0[wr_cmd_w2_index_q] <= wr_cmd_data_q[7:0];
			if (wr_cmd_w2_be_q[1])
				data_w2_b1[wr_cmd_w2_index_q] <= wr_cmd_data_q[15:8];
			if (wr_cmd_w2_be_q[2])
				data_w2_b2[wr_cmd_w2_index_q] <= wr_cmd_data_q[23:16];
			if (wr_cmd_w2_be_q[3])
				data_w2_b3[wr_cmd_w2_index_q] <= wr_cmd_data_q[31:24];
		end
		if (wr_cmd_w3_valid_q) begin
			if (wr_cmd_w3_be_q[0])
				data_w3_b0[wr_cmd_w3_index_q] <= wr_cmd_data_q[7:0];
			if (wr_cmd_w3_be_q[1])
				data_w3_b1[wr_cmd_w3_index_q] <= wr_cmd_data_q[15:8];
			if (wr_cmd_w3_be_q[2])
				data_w3_b2[wr_cmd_w3_index_q] <= wr_cmd_data_q[23:16];
			if (wr_cmd_w3_be_q[3])
				data_w3_b3[wr_cmd_w3_index_q] <= wr_cmd_data_q[31:24];
		end
		if (wr_cmd_tag_valid_q)
			tag_mem[wr_cmd_tag_index_q] <= wr_cmd_tag_q;
	end
	always @(posedge clk)
		if (rst) begin
			state_q <= 2'd0;
			cache_init_busy_q <= 1'b1;
			cache_init_index_q <= 8'd0;
			miss_addr_q <= 32'd0;
			miss_index_q <= 8'd0;
			miss_tag_q <= 6'd0;
			miss_word_q <= 2'd0;
			issue_count_q <= 3'd0;
			response_count_q <= 3'd0;
			miss_word_data_q <= 32'd0;
			miss_rsp_pending_q <= 1'b0;
			miss_rsp_sent_q <= 1'b0;
			wr_cmd_valid_q <= 1'b0;
			wr_cmd_index_q <= 8'd0;
			wr_cmd_w0_index_q <= 8'd0;
			wr_cmd_w1_index_q <= 8'd0;
			wr_cmd_w2_index_q <= 8'd0;
			wr_cmd_w3_index_q <= 8'd0;
			wr_cmd_tag_index_q <= 8'd0;
			wr_cmd_word_q <= 2'd0;
			wr_cmd_w0_valid_q <= 1'b0;
			wr_cmd_w1_valid_q <= 1'b0;
			wr_cmd_w2_valid_q <= 1'b0;
			wr_cmd_w3_valid_q <= 1'b0;
			wr_cmd_w0_be_q <= 4'b0000;
			wr_cmd_w1_be_q <= 4'b0000;
			wr_cmd_w2_be_q <= 4'b0000;
			wr_cmd_w3_be_q <= 4'b0000;
			wr_cmd_data_q <= 32'd0;
			wr_cmd_be_q <= 4'b0000;
			wr_cmd_tag_valid_q <= 1'b0;
			wr_cmd_tag_q <= 6'd0;
		end
		else begin
			wr_cmd_valid_q <= 1'b0;
			wr_cmd_tag_valid_q <= 1'b0;
			wr_cmd_w0_valid_q <= 1'b0;
			wr_cmd_w1_valid_q <= 1'b0;
			wr_cmd_w2_valid_q <= 1'b0;
			wr_cmd_w3_valid_q <= 1'b0;
			if (cache_init_busy_q) begin
				if (cache_init_index_q == 8'hff) begin
					cache_init_busy_q <= 1'b0;
					cache_init_index_q <= 8'd0;
				end
				else
					cache_init_index_q <= cache_init_index_q + 8'd1;
			end
			else
				case (state_q)
					2'd0: begin
						if (store_fire && cpu_hit) begin
							wr_cmd_valid_q <= 1'b1;
							wr_cmd_index_q <= cpu_meta_index;
							wr_cmd_w0_index_q <= cpu_meta_index;
							wr_cmd_w1_index_q <= cpu_meta_index;
							wr_cmd_w2_index_q <= cpu_meta_index;
							wr_cmd_w3_index_q <= cpu_meta_index;
							wr_cmd_tag_index_q <= cpu_meta_index;
							wr_cmd_word_q <= cpu_word;
							wr_cmd_w0_valid_q <= cpu_word == 2'd0;
							wr_cmd_w1_valid_q <= cpu_word == 2'd1;
							wr_cmd_w2_valid_q <= cpu_word == 2'd2;
							wr_cmd_w3_valid_q <= cpu_word == 2'd3;
							wr_cmd_w0_be_q <= cpu_req_be_i;
							wr_cmd_w1_be_q <= cpu_req_be_i;
							wr_cmd_w2_be_q <= cpu_req_be_i;
							wr_cmd_w3_be_q <= cpu_req_be_i;
							wr_cmd_data_q <= cpu_req_wdata_i;
							wr_cmd_be_q <= cpu_req_be_i;
						end
						if (load_hit_req) begin
							miss_addr_q <= cpu_req_addr_i;
							miss_word_data_q <= cpu_hit_data;
							state_q <= 2'd3;
						end
						else if (load_miss_req) begin
							miss_addr_q <= cpu_req_addr_i;
							miss_index_q <= cpu_meta_index;
							miss_tag_q <= cpu_tag;
							miss_word_q <= cpu_word;
							issue_count_q <= 3'd0;
							response_count_q <= 3'd0;
							miss_rsp_pending_q <= 1'b0;
							miss_rsp_sent_q <= 1'b0;
							state_q <= 2'd1;
						end
					end
					2'd1: begin
						if ((miss_rsp_pending_q && !miss_rsp_sent_q) && cpu_rsp_ready_i)
							miss_rsp_sent_q <= 1'b1;
						if (mem_req_valid_o && mem_req_ready_i)
							issue_count_q <= issue_count_q + 3'd1;
						if (mem_rsp_valid_i) begin
							wr_cmd_valid_q <= 1'b1;
							wr_cmd_index_q <= miss_index_q;
							wr_cmd_w0_index_q <= miss_index_q;
							wr_cmd_w1_index_q <= miss_index_q;
							wr_cmd_w2_index_q <= miss_index_q;
							wr_cmd_w3_index_q <= miss_index_q;
							wr_cmd_tag_index_q <= miss_index_q;
							wr_cmd_word_q <= response_count_q[1:0];
							wr_cmd_w0_valid_q <= response_count_q[1:0] == 2'd0;
							wr_cmd_w1_valid_q <= response_count_q[1:0] == 2'd1;
							wr_cmd_w2_valid_q <= response_count_q[1:0] == 2'd2;
							wr_cmd_w3_valid_q <= response_count_q[1:0] == 2'd3;
							wr_cmd_w0_be_q <= 4'b1111;
							wr_cmd_w1_be_q <= 4'b1111;
							wr_cmd_w2_be_q <= 4'b1111;
							wr_cmd_w3_be_q <= 4'b1111;
							wr_cmd_data_q <= mem_rsp_rdata_i;
							wr_cmd_be_q <= 4'b1111;
							if (response_count_q[1:0] == miss_word_q) begin
								miss_word_data_q <= mem_rsp_rdata_i;
								miss_rsp_pending_q <= 1'b1;
							end
							if (response_count_q == 3'd3) begin
								wr_cmd_tag_valid_q <= 1'b1;
								wr_cmd_tag_q <= miss_tag_q;
								state_q <= 2'd2;
							end
							else
								response_count_q <= response_count_q + 3'd1;
						end
					end
					2'd2:
						if (miss_rsp_sent_q || (miss_rsp_pending_q && cpu_rsp_ready_i)) begin
							miss_rsp_sent_q <= 1'b1;
							state_q <= 2'd0;
						end
					2'd3:
						if (cpu_rsp_ready_i)
							state_q <= 2'd0;
					default: state_q <= 2'd0;
				endcase
		end
	always @(posedge clk)
		if (rst) begin
			l0_valid_q <= 64'b0000000000000000000000000000000000000000000000000000000000000000;
			l0_update_valid_q <= 1'b0;
			l0_update_fill_q <= 1'b0;
			l0_update_index_q <= 6'd0;
			l0_update_tag_q <= 10'd0;
			l0_update_data_q <= 32'd0;
		end
		else begin
			if (l0_update_valid_q) begin
				if (l0_update_fill_q) begin
					l0_tag[l0_update_index_q] <= l0_update_tag_q;
					l0_data[l0_update_index_q] <= l0_update_data_q;
					l0_valid_q[l0_update_index_q] <= 1'b1;
				end
				else
					l0_valid_q[l0_update_index_q] <= 1'b0;
			end
			l0_update_valid_q <= 1'b0;
			if (store_fire) begin
				l0_update_valid_q <= 1'b1;
				l0_update_fill_q <= cpu_req_be_i == 4'b1111;
				l0_update_index_q <= cpu_req_l0_index_i;
				l0_update_tag_q <= cpu_req_l0_tag_i;
				l0_update_data_q <= cpu_req_wdata_i;
			end
			else if (load_hit_req) begin
				l0_update_valid_q <= 1'b1;
				l0_update_fill_q <= 1'b1;
				l0_update_index_q <= cpu_req_l0_index_i;
				l0_update_tag_q <= cpu_req_l0_tag_i;
				l0_update_data_q <= cpu_hit_data;
			end
			else if (state_q == 2'd2) begin
				l0_update_valid_q <= 1'b1;
				l0_update_fill_q <= 1'b1;
				l0_update_index_q <= miss_l0_index;
				l0_update_tag_q <= miss_l0_tag;
				l0_update_data_q <= miss_word_data_q;
			end
		end
	initial _sv2v_0 = 0;
endmodule
module decoder (
	opcode_i,
	exec_o,
	load_o,
	store_o,
	branch_o,
	rd_valid_o,
	jump_o,
	jump_base_rs1_o,
	mul_o,
	mul_rs1_sign_o,
	mul_rs2_sign_o,
	mul_sel_hign_o,
	div_o,
	div_signed_o,
	div_rem_o,
	mem_size_o,
	mem_unsigned_o,
	alu_op_o,
	wb_sel_o,
	alu_rs1_sel_o,
	alu_rs2_sel_o,
	uses_rs1_o,
	uses_rs2_o,
	csr_o,
	csr_op_o,
	csr_imm_o,
	sys_ecall_o,
	sys_ebreak_o,
	sys_mret_o,
	sys_wfi_o,
	illegal_instr_o
);
	reg _sv2v_0;
	input [31:0] opcode_i;
	output wire exec_o;
	output wire load_o;
	output wire store_o;
	output wire branch_o;
	output wire rd_valid_o;
	output wire jump_o;
	output wire jump_base_rs1_o;
	output wire mul_o;
	output wire mul_rs1_sign_o;
	output wire mul_rs2_sign_o;
	output wire mul_sel_hign_o;
	output wire div_o;
	output wire div_signed_o;
	output wire div_rem_o;
	output wire [1:0] mem_size_o;
	output wire mem_unsigned_o;
	output reg [3:0] alu_op_o;
	output wire [2:0] wb_sel_o;
	output reg alu_rs1_sel_o;
	output reg alu_rs2_sel_o;
	output reg uses_rs1_o;
	output reg uses_rs2_o;
	output wire csr_o;
	output wire [2:0] csr_op_o;
	output wire csr_imm_o;
	output wire sys_ecall_o;
	output wire sys_ebreak_o;
	output wire sys_mret_o;
	output wire sys_wfi_o;
	output reg illegal_instr_o;
	wire [6:0] opcode;
	wire [2:0] funct3;
	wire funct7_bit30;
	assign opcode = opcode_i[6:0];
	assign funct3 = opcode_i[14:12];
	assign funct7_bit30 = opcode_i[30];
	wire is_system = opcode == 7'b1110011;
	wire is_csr_instr = is_system && (funct3 != 3'b000);
	assign csr_o = is_csr_instr;
	localparam [2:0] cpu_csr_pkg_CSR_OP_NONE = 3'b000;
	assign csr_op_o = (is_csr_instr ? funct3 : cpu_csr_pkg_CSR_OP_NONE);
	assign csr_imm_o = (is_csr_instr ? funct3[2] : 1'b0);
	assign sys_ecall_o = opcode_i == 32'h00000073;
	assign sys_ebreak_o = opcode_i == 32'h00100073;
	assign sys_mret_o = opcode_i == 32'h30200073;
	assign sys_wfi_o = opcode_i == 32'h10500073;
	wire is_fence = (((opcode == 7'b0001111) && (funct3 == 3'b000)) && (opcode_i[11:7] == 5'b00000)) && (opcode_i[19:15] == 5'b00000);
	wire is_fence_i = opcode_i == 32'h0000100f;
	wire is_r_type_alu = opcode == 7'b0110011;
	wire is_i_type_alu = opcode == 7'b0010011;
	always @(*) begin : sv2v_autoblock_1
		reg uses_rs1;
		reg uses_rs2;
		if (_sv2v_0)
			;
		uses_rs1 = 1'b0;
		uses_rs2 = 1'b0;
		if (is_r_type_alu) begin
			uses_rs1 = 1'b1;
			uses_rs2 = 1'b1;
		end
		else begin
			(* parallel_case *)
			case (opcode)
				7'b0010011, 7'b0000011, 7'b1100111: uses_rs1 = 1'b1;
				7'b0100011, 7'b1100011: begin
					uses_rs1 = 1'b1;
					uses_rs2 = 1'b1;
				end
				default:
					;
			endcase
			if (is_csr_instr && !funct3[2])
				uses_rs1 = 1'b1;
		end
		uses_rs1_o = uses_rs1;
		uses_rs2_o = uses_rs2;
	end
	reg use_alt;
	always @(*) begin
		if (_sv2v_0)
			;
		use_alt = 1'b0;
		if (is_r_type_alu && (funct3 == 3'b000))
			use_alt = funct7_bit30;
		else if ((is_i_type_alu || is_r_type_alu) && (funct3 == 3'b101))
			use_alt = funct7_bit30;
	end
	always @(*) begin
		if (_sv2v_0)
			;
		alu_rs1_sel_o = 1'b0;
		alu_rs2_sel_o = 1'b0;
		case (opcode)
			7'b0010011, 7'b0000011, 7'b1100111, 7'b0100011: begin
				alu_rs1_sel_o = 1'b0;
				alu_rs2_sel_o = 1'b1;
			end
			7'b0110111: begin
				alu_rs1_sel_o = 1'b0;
				alu_rs2_sel_o = 1'b1;
			end
			7'b1100011: begin
				alu_rs1_sel_o = 1'b0;
				alu_rs2_sel_o = 1'b0;
			end
			7'b1101111: begin
				alu_rs1_sel_o = 1'b1;
				alu_rs2_sel_o = 1'b1;
			end
			7'b0010111: begin
				alu_rs1_sel_o = 1'b1;
				alu_rs2_sel_o = 1'b1;
			end
			default: begin
				alu_rs1_sel_o = 1'b0;
				alu_rs2_sel_o = 1'b0;
			end
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		if (opcode == 7'b0110111)
			alu_op_o = 4'b1110;
		else if (is_r_type_alu || is_i_type_alu)
			alu_op_o = {use_alt, funct3};
		else if (opcode == 7'b1100011)
			alu_op_o = 4'b1000;
		else
			alu_op_o = 4'b0000;
	end
	wire is_lsu = (opcode == 7'b0000011) || (opcode == 7'b0100011);
	assign mem_size_o = (is_lsu ? funct3[1:0] : 2'b10);
	assign mem_unsigned_o = (opcode == 7'b0000011) && funct3[2];
	wire is_jalr = (opcode_i & 32'h0000707f) == 32'h00000067;
	wire is_jal = (opcode_i & 32'h0000007f) == 32'h0000006f;
	wire is_lui = (opcode_i & 32'h0000007f) == 32'h00000037;
	wire is_auipc = (opcode_i & 32'h0000007f) == 32'h00000017;
	wire is_addi = (opcode_i & 32'h0000707f) == 32'h00000013;
	wire is_slli = (opcode_i & 32'hfc00707f) == 32'h00001013;
	wire is_slti = (opcode_i & 32'h0000707f) == 32'h00002013;
	wire is_sltiu = (opcode_i & 32'h0000707f) == 32'h00003013;
	wire is_xori = (opcode_i & 32'h0000707f) == 32'h00004013;
	wire is_srli = (opcode_i & 32'hfc00707f) == 32'h00005013;
	wire is_srai = (opcode_i & 32'hfc00707f) == 32'h40005013;
	wire is_ori = (opcode_i & 32'h0000707f) == 32'h00006013;
	wire is_andi = (opcode_i & 32'h0000707f) == 32'h00007013;
	wire is_add = (opcode_i & 32'hfe00707f) == 32'h00000033;
	wire is_sub = (opcode_i & 32'hfe00707f) == 32'h40000033;
	wire is_sll = (opcode_i & 32'hfe00707f) == 32'h00001033;
	wire is_slt = (opcode_i & 32'hfe00707f) == 32'h00002033;
	wire is_sltu = (opcode_i & 32'hfe00707f) == 32'h00003033;
	wire is_xor = (opcode_i & 32'hfe00707f) == 32'h00004033;
	wire is_srl = (opcode_i & 32'hfe00707f) == 32'h00005033;
	wire is_sra = (opcode_i & 32'hfe00707f) == 32'h40005033;
	wire is_or = (opcode_i & 32'hfe00707f) == 32'h00006033;
	wire is_and = (opcode_i & 32'hfe00707f) == 32'h00007033;
	wire is_lb = (opcode_i & 32'h0000707f) == 32'h00000003;
	wire is_lh = (opcode_i & 32'h0000707f) == 32'h00001003;
	wire is_lw = (opcode_i & 32'h0000707f) == 32'h00002003;
	wire is_lbu = (opcode_i & 32'h0000707f) == 32'h00004003;
	wire is_lhu = (opcode_i & 32'h0000707f) == 32'h00005003;
	wire is_sb = (opcode_i & 32'h0000707f) == 32'h00000023;
	wire is_sh = (opcode_i & 32'h0000707f) == 32'h00001023;
	wire is_sw = (opcode_i & 32'h0000707f) == 32'h00002023;
	wire is_beq = (opcode_i & 32'h0000707f) == 32'h00000063;
	wire is_bne = (opcode_i & 32'h0000707f) == 32'h00001063;
	wire is_blt = (opcode_i & 32'h0000707f) == 32'h00004063;
	wire is_bge = (opcode_i & 32'h0000707f) == 32'h00005063;
	wire is_bltu = (opcode_i & 32'h0000707f) == 32'h00006063;
	wire is_bgeu = (opcode_i & 32'h0000707f) == 32'h00007063;
	wire is_mul = (opcode_i & 32'hfe00707f) == 32'h02000033;
	wire is_mulh = (opcode_i & 32'hfe00707f) == 32'h02001033;
	wire is_mulhsu = (opcode_i & 32'hfe00707f) == 32'h02002033;
	wire is_mulhu = (opcode_i & 32'hfe00707f) == 32'h02003033;
	wire is_div = (opcode_i & 32'hfe00707f) == 32'h02004033;
	wire is_divu = (opcode_i & 32'hfe00707f) == 32'h02005033;
	wire is_rem = (opcode_i & 32'hfe00707f) == 32'h02006033;
	wire is_remu = (opcode_i & 32'hfe00707f) == 32'h02007033;
	assign rd_valid_o = (((((((((((((((((((((((((((((((((((is_jalr || is_jal) || is_lui) || is_auipc) || is_addi) || is_slli) || is_slti) || is_sltiu) || is_xori) || is_srli) || is_srai) || is_ori) || is_andi) || is_add) || is_sub) || is_sll) || is_slt) || is_sltu) || is_xor) || is_srl) || is_sra) || is_or) || is_and) || is_lb) || is_lh) || is_lw) || is_lbu) || is_lhu) || is_mul) || is_mulh) || is_mulhsu) || is_mulhu) || is_div) || is_divu) || is_rem) || is_remu) || is_csr_instr;
	assign exec_o = (((((((((((((((((((is_andi || is_addi) || is_slti) || is_sltiu) || is_ori) || is_xori) || is_slli) || is_srli) || is_srai) || is_lui) || is_auipc) || is_add) || is_sub) || is_slt) || is_sltu) || is_xor) || is_or) || is_and) || is_sll) || is_srl) || is_sra;
	assign load_o = (((is_lb || is_lh) || is_lw) || is_lbu) || is_lhu;
	assign store_o = (is_sb || is_sh) || is_sw;
	assign branch_o = ((((is_beq || is_bne) || is_blt) || is_bge) || is_bltu) || is_bgeu;
	assign jump_o = is_jal || is_jalr;
	assign jump_base_rs1_o = is_jalr;
	wire is_jump = is_jal || is_jalr;
	localparam [2:0] cpu_csr_pkg_WB_SEL_ALU = 3'b000;
	localparam [2:0] cpu_csr_pkg_WB_SEL_CSR = 3'b101;
	localparam [2:0] cpu_csr_pkg_WB_SEL_DIV = 3'b100;
	localparam [2:0] cpu_csr_pkg_WB_SEL_MEM = 3'b001;
	localparam [2:0] cpu_csr_pkg_WB_SEL_MUL = 3'b011;
	localparam [2:0] cpu_csr_pkg_WB_SEL_PC4 = 3'b010;
	assign wb_sel_o = (is_jump ? cpu_csr_pkg_WB_SEL_PC4 : (load_o ? cpu_csr_pkg_WB_SEL_MEM : (((is_mul || is_mulh) || is_mulhsu) || is_mulhu ? cpu_csr_pkg_WB_SEL_MUL : (((is_div || is_divu) || is_rem) || is_remu ? cpu_csr_pkg_WB_SEL_DIV : (is_csr_instr ? cpu_csr_pkg_WB_SEL_CSR : cpu_csr_pkg_WB_SEL_ALU)))));
	assign mul_o = ((is_mul || is_mulh) || is_mulhsu) || is_mulhu;
	assign mul_rs1_sign_o = is_mulh || is_mulhsu;
	assign mul_rs2_sign_o = is_mulh;
	assign mul_sel_hign_o = (is_mulh || is_mulhsu) || is_mulhu;
	assign div_o = ((is_div || is_divu) || is_rem) || is_remu;
	assign div_signed_o = is_div || is_rem;
	assign div_rem_o = is_rem || is_remu;
	wire legal_instr = (((((((rd_valid_o || store_o) || branch_o) || is_fence) || is_fence_i) || sys_ecall_o) || sys_ebreak_o) || sys_mret_o) || sys_wfi_o;
	always @(*) begin
		if (_sv2v_0)
			;
		illegal_instr_o = !legal_instr;
	end
	initial _sv2v_0 = 0;
endmodule
module div (
	clk,
	rst,
	cancel_i,
	valid_i,
	ready_i,
	dividend_i,
	divisor_i,
	is_signed_i,
	is_rem_i,
	valid_o,
	ready_o,
	busy_o,
	result_o
);
	input clk;
	input rst;
	input cancel_i;
	input valid_i;
	input ready_i;
	input [31:0] dividend_i;
	input [31:0] divisor_i;
	input is_signed_i;
	input is_rem_i;
	output wire valid_o;
	output wire ready_o;
	output wire busy_o;
	output wire [31:0] result_o;
	wire signed [31:0] dividend_signed = $signed(dividend_i);
	wire signed [31:0] divisor_signed = $signed(divisor_i);
	wire dividend_neg = is_signed_i && dividend_signed[31];
	wire divisor_neg = is_signed_i && divisor_signed[31];
	wire [31:0] dividend_abs = (dividend_neg ? -dividend_signed : dividend_i);
	wire [31:0] divisor_abs = (divisor_neg ? -divisor_signed : divisor_i);
	wire result_neg = (is_rem_i ? dividend_neg : dividend_neg ^ divisor_neg);
	function automatic signed [5:0] sv2v_cast_6_signed;
		input reg signed [5:0] inp;
		sv2v_cast_6_signed = inp;
	endfunction
	function automatic [5:0] get_lzc;
		input reg [31:0] val;
		reg [5:0] lzc;
		begin
			lzc = 6'd32;
			begin : sv2v_autoblock_1
				reg signed [31:0] i;
				for (i = 0; i < 32; i = i + 1)
					if (val[i])
						lzc = sv2v_cast_6_signed(31 - i);
			end
			get_lzc = lzc;
		end
	endfunction
	reg [1:0] state;
	reg [4:0] iter_cnt;
	reg [63:0] acc;
	reg [31:0] dividend_abs_r;
	reg [31:0] divisor_r;
	reg is_rem_r;
	reg result_neg_r;
	wire [63:0] acc_shift;
	wire [31:0] trial_rem;
	assign acc_shift = {acc[62:0], 1'b0};
	assign trial_rem = acc_shift[63:32];
	always @(posedge clk)
		if (rst || cancel_i) begin
			state <= 2'b00;
			iter_cnt <= 5'h00;
			acc <= 64'h0000000000000000;
			dividend_abs_r <= 32'h00000000;
			divisor_r <= 32'h00000000;
			is_rem_r <= 1'b0;
			result_neg_r <= 1'b0;
		end
		else
			case (state)
				2'b00:
					if (valid_i) begin
						dividend_abs_r <= dividend_abs;
						divisor_r <= divisor_abs;
						is_rem_r <= is_rem_i;
						result_neg_r <= result_neg;
						state <= 2'b01;
					end
				2'b01:
					if (divisor_r == 32'h00000000) begin
						acc <= {dividend_abs_r, 32'hffffffff};
						state <= 2'b11;
					end
					else if (dividend_abs_r < divisor_r) begin
						acc <= {dividend_abs_r, 32'h00000000};
						state <= 2'b11;
					end
					else if (dividend_abs_r == divisor_r) begin
						acc <= 64'h0000000000000001;
						state <= 2'b11;
					end
					else begin : sv2v_autoblock_2
						reg [5:0] lzc;
						lzc = get_lzc(dividend_abs_r);
						acc <= {32'h00000000, dividend_abs_r} << lzc;
						iter_cnt <= lzc[4:0];
						state <= 2'b10;
					end
				2'b10: begin
					if (trial_rem >= divisor_r)
						acc <= {trial_rem - divisor_r, acc_shift[31:1], 1'b1};
					else
						acc <= acc_shift;
					if (iter_cnt == 5'd31)
						state <= 2'b11;
					else
						iter_cnt <= iter_cnt + 5'd1;
				end
				2'b11:
					if (ready_i)
						state <= 2'b00;
				default: state <= 2'b00;
			endcase
	assign ready_o = state == 2'b00;
	assign valid_o = state == 2'b11;
	assign busy_o = state != 2'b00;
	wire [31:0] raw_result;
	wire [31:0] signed_result;
	assign raw_result = (is_rem_r ? acc[63:32] : acc[31:0]);
	assign signed_result = (result_neg_r ? -raw_result : raw_result);
	assign result_o = (!is_rem_r && (divisor_r == 32'h00000000) ? 32'hffffffff : signed_result);
endmodule
module ex1_ex2_reg (
	clk,
	rst,
	ex2_allowin_i,
	redirect_i,
	trap_flush_i,
	valid_i,
	data_i,
	ctrl_i,
	valid_o,
	data_o,
	ctrl_o
);
	input wire clk;
	input wire rst;
	input wire ex2_allowin_i;
	input wire redirect_i;
	input wire trap_flush_i;
	input wire valid_i;
	localparam signed [31:0] cpu_rob_pkg_ROB_GENERATION_WIDTH = 8;
	localparam signed [31:0] cpu_rob_pkg_ROB_ENTRY_NUM = 16;
	localparam signed [31:0] cpu_rob_pkg_ROB_INDEX_WIDTH = 4;
	localparam signed [31:0] cpu_rob_pkg_ROB_TAG_WIDTH = cpu_rob_pkg_ROB_INDEX_WIDTH + cpu_rob_pkg_ROB_GENERATION_WIDTH;
	input wire [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 367:0] data_i;
	input wire [100:0] ctrl_i;
	output reg valid_o;
	output reg [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 367:0] data_o;
	output reg [100:0] ctrl_o;
	always @(posedge clk)
		if (rst)
			valid_o <= 1'b0;
		else begin
			if (redirect_i || trap_flush_i)
				valid_o <= 1'b0;
			else if (ex2_allowin_i)
				valid_o <= valid_i;
			if (ex2_allowin_i) begin
				data_o <= data_i;
				ctrl_o <= ctrl_i;
			end
		end
endmodule
module ex1_stage (
	valid_i,
	data_i,
	ctrl_i,
	fwd_ex2_data_i,
	fwd_ex2_ctrl_i,
	fwd_ex2_valid_i,
	fwd_ex2_bypass_valid_i,
	fwd_ex2_bypass_value_i,
	fwd_ex_mem_data_i,
	fwd_ex_mem_ctrl_i,
	fwd_ex_mem_valid_i,
	fwd_ex_mem_result_valid_i,
	fwd_ex_mem_load_rdata_i,
	fwd_ex_mem_load_addr_offset_i,
	fwd_mem_wb_rd_i,
	fwd_mem_wb_rd_valid_i,
	fwd_mem_wb_valid_i,
	wb_wdata_i,
	early_load_hit_i,
	early_load_rdata_i,
	early_load_addr_i,
	early_load_probe_safe_i,
	fwd_ex2_lsu_base_i,
	fwd_ex2_lsu_offset_i,
	early_store_valid_i,
	early_store_addr_i,
	early_store_wdata_i,
	early_store_be_i,
	ex2_allowin_i,
	allowin_o,
	result_valid_o,
	data_o,
	ctrl_o
);
	reg _sv2v_0;
	input wire valid_i;
	localparam signed [31:0] cpu_rob_pkg_ROB_GENERATION_WIDTH = 8;
	localparam signed [31:0] cpu_rob_pkg_ROB_ENTRY_NUM = 16;
	localparam signed [31:0] cpu_rob_pkg_ROB_INDEX_WIDTH = 4;
	localparam signed [31:0] cpu_rob_pkg_ROB_TAG_WIDTH = cpu_rob_pkg_ROB_INDEX_WIDTH + cpu_rob_pkg_ROB_GENERATION_WIDTH;
	input wire [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 253:0] data_i;
	input wire [105:0] ctrl_i;
	input wire [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 503:0] fwd_ex2_data_i;
	input wire [92:0] fwd_ex2_ctrl_i;
	input wire fwd_ex2_valid_i;
	input wire fwd_ex2_bypass_valid_i;
	input wire [31:0] fwd_ex2_bypass_value_i;
	input wire [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 503:0] fwd_ex_mem_data_i;
	input wire [92:0] fwd_ex_mem_ctrl_i;
	input wire fwd_ex_mem_valid_i;
	input wire fwd_ex_mem_result_valid_i;
	input wire [31:0] fwd_ex_mem_load_rdata_i;
	input wire [1:0] fwd_ex_mem_load_addr_offset_i;
	input wire [4:0] fwd_mem_wb_rd_i;
	input wire fwd_mem_wb_rd_valid_i;
	input wire fwd_mem_wb_valid_i;
	input wire [31:0] wb_wdata_i;
	input wire early_load_hit_i;
	input wire [31:0] early_load_rdata_i;
	input wire [31:0] early_load_addr_i;
	input wire early_load_probe_safe_i;
	input wire [31:0] fwd_ex2_lsu_base_i;
	input wire [31:0] fwd_ex2_lsu_offset_i;
	input wire early_store_valid_i;
	input wire [31:0] early_store_addr_i;
	input wire [31:0] early_store_wdata_i;
	input wire [3:0] early_store_be_i;
	input wire ex2_allowin_i;
	output wire allowin_o;
	output wire result_valid_o;
	output wire [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 367:0] data_o;
	output wire [100:0] ctrl_o;
	reg [31:0] ex_rs1_val;
	reg [31:0] ex_rs2_val;
	wire [31:0] ex_mem_load_forward_val;
	wire ex2_load_dependency;
	wire ex2_load_wait;
	wire ex_mem_load_dependency;
	wire ex_mem_load_result_available;
	wire ex_mem_load_wait;
	wire [31:0] early_load_effective_addr;
	reg [31:0] early_load_forward_data;
	reg early_load_forward_hit;
	reg ex_mem_store_same_word;
	reg [31:0] ex2_store_wdata;
	reg [3:0] ex2_store_be;
	reg ex2_store_same_word;
	wire [31:0] ex2_store_addr_fast;
	reg [31:0] alu_a;
	reg [31:0] alu_b;
	assign ex2_load_dependency = ((((valid_i && fwd_ex2_valid_i) && fwd_ex2_ctrl_i[91]) && fwd_ex2_ctrl_i[88]) && (fwd_ex2_data_i[503-:5] != 5'd0)) && ((ctrl_i[100] && (fwd_ex2_data_i[503-:5] == data_i[221-:5])) || (ctrl_i[99] && (fwd_ex2_data_i[503-:5] == data_i[216-:5])));
	assign ex2_load_wait = ex2_load_dependency && !fwd_ex2_bypass_valid_i;
	assign ex_mem_load_dependency = ((((valid_i && fwd_ex_mem_valid_i) && fwd_ex_mem_ctrl_i[91]) && fwd_ex_mem_ctrl_i[88]) && (fwd_ex_mem_data_i[503-:5] != 5'd0)) && ((ctrl_i[100] && (fwd_ex_mem_data_i[503-:5] == data_i[221-:5])) || (ctrl_i[99] && (fwd_ex_mem_data_i[503-:5] == data_i[216-:5])));
	assign ex_mem_load_result_available = fwd_ex_mem_data_i[370] || (fwd_ex_mem_data_i[337] && fwd_ex_mem_result_valid_i);
	assign ex_mem_load_wait = ex_mem_load_dependency && !ex_mem_load_result_available;
	assign result_valid_o = (valid_i && !ex2_load_wait) && !ex_mem_load_wait;
	assign allowin_o = !valid_i || ((ex2_allowin_i && !ex2_load_wait) && !ex_mem_load_wait);
	function automatic [31:0] format_load;
		input reg [31:0] raw_word;
		input reg [1:0] addr_offset;
		input reg [1:0] mem_size;
		input reg mem_unsigned;
		reg [7:0] selected_byte;
		reg [15:0] selected_half;
		begin
			(* full_case, parallel_case *)
			case (addr_offset)
				2'd0: selected_byte = raw_word[7:0];
				2'd1: selected_byte = raw_word[15:8];
				2'd2: selected_byte = raw_word[23:16];
				default: selected_byte = raw_word[31:24];
			endcase
			selected_half = (addr_offset[1] ? raw_word[31:16] : raw_word[15:0]);
			(* full_case, parallel_case *)
			case (mem_size)
				2'b00: format_load = (mem_unsigned ? {24'b000000000000000000000000, selected_byte} : {{24 {selected_byte[7]}}, selected_byte});
				2'b01: format_load = (mem_unsigned ? {16'b0000000000000000, selected_half} : {{16 {selected_half[15]}}, selected_half});
				default: format_load = raw_word;
			endcase
		end
	endfunction
	function automatic [31:0] apply_be;
		input reg [31:0] base;
		input reg [31:0] overlay;
		input reg [3:0] be;
		reg [31:0] result;
		begin
			result = base;
			if (be[0])
				result[7:0] = overlay[7:0];
			if (be[1])
				result[15:8] = overlay[15:8];
			if (be[2])
				result[23:16] = overlay[23:16];
			if (be[3])
				result[31:24] = overlay[31:24];
			apply_be = result;
		end
	endfunction
	assign early_load_effective_addr = early_load_addr_i;
	assign ex2_store_addr_fast = fwd_ex2_lsu_base_i + fwd_ex2_lsu_offset_i;
	always @(*) begin
		if (_sv2v_0)
			;
		(* full_case, parallel_case *)
		case (fwd_ex2_ctrl_i[84-:2])
			2'b00: begin
				ex2_store_be = 4'b0001 << ex2_store_addr_fast[1:0];
				ex2_store_wdata = {4 {fwd_ex2_data_i[410:403]}};
			end
			2'b01: begin
				ex2_store_be = 4'b0011 << {ex2_store_addr_fast[1], 1'b0};
				ex2_store_wdata = {2 {fwd_ex2_data_i[418:403]}};
			end
			default: begin
				ex2_store_be = 4'b1111;
				ex2_store_wdata = fwd_ex2_data_i[434-:32];
			end
		endcase
		ex_mem_store_same_word = (((early_load_probe_safe_i && valid_i) && ctrl_i[104]) && early_store_valid_i) && (early_store_addr_i[17:2] == early_load_effective_addr[17:2]);
		ex2_store_same_word = (((((early_load_probe_safe_i && valid_i) && ctrl_i[104]) && fwd_ex2_valid_i) && fwd_ex2_ctrl_i[90]) && !fwd_ex2_ctrl_i[64]) && (ex2_store_addr_fast[17:2] == early_load_effective_addr[17:2]);
		early_load_forward_hit = early_load_hit_i;
		early_load_forward_data = early_load_rdata_i;
		if (ex_mem_store_same_word && (early_load_forward_hit || (early_store_be_i == 4'b1111))) begin
			early_load_forward_hit = 1'b1;
			early_load_forward_data = apply_be(early_load_forward_data, early_store_wdata_i, early_store_be_i);
		end
		if (ex2_store_same_word && (early_load_forward_hit || (ex2_store_be == 4'b1111))) begin
			early_load_forward_hit = 1'b1;
			early_load_forward_data = apply_be(early_load_forward_data, ex2_store_wdata, ex2_store_be);
		end
	end
	assign ex_mem_load_forward_val = format_load(fwd_ex_mem_load_rdata_i, fwd_ex_mem_load_addr_offset_i, fwd_ex_mem_ctrl_i[84-:2], fwd_ex_mem_ctrl_i[85]);
	always @(*) begin
		if (_sv2v_0)
			;
		ex_rs1_val = data_i[206-:32];
		ex_rs2_val = data_i[174-:32];
		if (((fwd_ex2_valid_i && fwd_ex2_bypass_valid_i) && (fwd_ex2_data_i[503-:5] != 5'd0)) && (fwd_ex2_data_i[503-:5] == data_i[221-:5]))
			ex_rs1_val = fwd_ex2_bypass_value_i;
		else if (((fwd_ex_mem_valid_i && fwd_ex_mem_data_i[370]) && (fwd_ex_mem_data_i[503-:5] != 5'd0)) && (fwd_ex_mem_data_i[503-:5] == data_i[221-:5]))
			ex_rs1_val = fwd_ex_mem_data_i[369-:32];
		else if ((((((fwd_ex_mem_valid_i && fwd_ex_mem_ctrl_i[88]) && fwd_ex_mem_ctrl_i[91]) && fwd_ex_mem_data_i[337]) && fwd_ex_mem_result_valid_i) && (fwd_ex_mem_data_i[503-:5] != 5'd0)) && (fwd_ex_mem_data_i[503-:5] == data_i[221-:5]))
			ex_rs1_val = ex_mem_load_forward_val;
		else if (((fwd_mem_wb_valid_i && fwd_mem_wb_rd_valid_i) && (fwd_mem_wb_rd_i != 5'd0)) && (fwd_mem_wb_rd_i == data_i[221-:5]))
			ex_rs1_val = wb_wdata_i;
		if (((fwd_ex2_valid_i && fwd_ex2_bypass_valid_i) && (fwd_ex2_data_i[503-:5] != 5'd0)) && (fwd_ex2_data_i[503-:5] == data_i[216-:5]))
			ex_rs2_val = fwd_ex2_bypass_value_i;
		else if (((fwd_ex_mem_valid_i && fwd_ex_mem_data_i[370]) && (fwd_ex_mem_data_i[503-:5] != 5'd0)) && (fwd_ex_mem_data_i[503-:5] == data_i[216-:5]))
			ex_rs2_val = fwd_ex_mem_data_i[369-:32];
		else if ((((((fwd_ex_mem_valid_i && fwd_ex_mem_ctrl_i[88]) && fwd_ex_mem_ctrl_i[91]) && fwd_ex_mem_data_i[337]) && fwd_ex_mem_result_valid_i) && (fwd_ex_mem_data_i[503-:5] != 5'd0)) && (fwd_ex_mem_data_i[503-:5] == data_i[216-:5]))
			ex_rs2_val = ex_mem_load_forward_val;
		else if (((fwd_mem_wb_valid_i && fwd_mem_wb_rd_valid_i) && (fwd_mem_wb_rd_i != 5'd0)) && (fwd_mem_wb_rd_i == data_i[216-:5]))
			ex_rs2_val = wb_wdata_i;
	end
	always @(*) begin
		if (_sv2v_0)
			;
		(* full_case, parallel_case *)
		case (ctrl_i[83])
			1'b0: alu_a = ex_rs1_val;
			1'b1: alu_a = data_i[64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 253)-:((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 253)) >= (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 254)) ? ((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 253)) - (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 254))) + 1 : ((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 254)) - (64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 253))) + 1)];
			default: alu_a = 32'b00000000000000000000000000000000;
		endcase
		(* full_case, parallel_case *)
		case (ctrl_i[82])
			1'b0: alu_b = ex_rs2_val;
			1'b1: alu_b = data_i[253-:32];
			default: alu_b = 32'b00000000000000000000000000000000;
		endcase
	end
	assign data_o[73-:2] = data_i[46-:2];
	assign data_o[71-:2] = data_i[44-:2];
	assign data_o[69-:2] = data_i[42-:2];
	assign data_o[67-:8] = data_i[40-:8];
	assign data_o[59-:8] = data_i[32-:8];
	assign data_o[51-:8] = data_i[24-:8];
	assign data_o[64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 367)-:((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 367)) >= (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 368)) ? ((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 367)) - (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 368))) + 1 : ((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 368)) - (64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 367))) + 1)] = data_i[64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 253)-:((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 253)) >= (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 254)) ? ((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 253)) - (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 254))) + 1 : ((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 254)) - (64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 253))) + 1)];
	assign data_o[32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 367)-:((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 367)) >= (cpu_rob_pkg_ROB_TAG_WIDTH + 368) ? ((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 367)) - (cpu_rob_pkg_ROB_TAG_WIDTH + 368)) + 1 : ((cpu_rob_pkg_ROB_TAG_WIDTH + 368) - (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 367))) + 1)] = data_i[32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 253)-:((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 253)) >= (cpu_rob_pkg_ROB_TAG_WIDTH + 254) ? ((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 253)) - (cpu_rob_pkg_ROB_TAG_WIDTH + 254)) + 1 : ((cpu_rob_pkg_ROB_TAG_WIDTH + 254) - (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 253))) + 1)];
	assign data_o[cpu_rob_pkg_ROB_TAG_WIDTH + 367-:((cpu_rob_pkg_ROB_TAG_WIDTH + 367) >= 368 ? cpu_rob_pkg_ROB_TAG_WIDTH + 0 : 369 - (cpu_rob_pkg_ROB_TAG_WIDTH + 367))] = data_i[cpu_rob_pkg_ROB_TAG_WIDTH + 253-:((cpu_rob_pkg_ROB_TAG_WIDTH + 253) >= 254 ? cpu_rob_pkg_ROB_TAG_WIDTH + 0 : 255 - (cpu_rob_pkg_ROB_TAG_WIDTH + 253))];
	assign data_o[367-:5] = data_i[211-:5];
	assign data_o[362-:32] = data_i[253-:32];
	assign data_o[330-:32] = ex_rs1_val;
	assign data_o[298-:32] = ex_rs2_val;
	assign data_o[266-:32] = alu_a;
	assign data_o[234-:32] = alu_b;
	assign data_o[202] = ((early_load_probe_safe_i && valid_i) && ctrl_i[104]) && early_load_forward_hit;
	assign data_o[201-:32] = (early_load_probe_safe_i ? early_load_forward_data : 32'd0);
	assign data_o[169-:32] = data_i[110-:32];
	assign data_o[137-:32] = data_i[142-:32];
	assign data_o[105-:32] = data_i[78-:32];
	assign data_o[43-:12] = data_i[16-:12];
	assign data_o[31-:32] = (ctrl_i[69] ? {27'b000000000000000000000000000, data_i[4-:5]} : ex_rs1_val);
	assign ctrl_o[100] = ctrl_i[105];
	assign ctrl_o[99] = ctrl_i[104];
	assign ctrl_o[98] = ctrl_i[103];
	assign ctrl_o[97] = ctrl_i[102];
	assign ctrl_o[96] = ctrl_i[101];
	assign ctrl_o[95] = ctrl_i[98];
	assign ctrl_o[94] = ctrl_i[97];
	assign ctrl_o[93] = ctrl_i[96];
	assign ctrl_o[92-:2] = ctrl_i[95-:2];
	assign ctrl_o[90-:3] = ctrl_i[93-:3];
	assign ctrl_o[87-:4] = ctrl_i[90-:4];
	assign ctrl_o[83-:3] = ctrl_i[86-:3];
	assign ctrl_o[80] = ctrl_i[81];
	assign ctrl_o[79] = ctrl_i[80];
	assign ctrl_o[78] = ctrl_i[79];
	assign ctrl_o[77] = ctrl_i[78];
	assign ctrl_o[76] = ctrl_i[77];
	assign ctrl_o[75] = ctrl_i[76];
	assign ctrl_o[74] = ctrl_i[75];
	assign ctrl_o[73] = ctrl_i[74];
	assign ctrl_o[72] = ctrl_i[73];
	assign ctrl_o[71-:3] = ctrl_i[72-:3];
	assign ctrl_o[68] = ctrl_i[68];
	assign ctrl_o[67] = ctrl_i[67];
	assign ctrl_o[66] = ctrl_i[66];
	assign ctrl_o[65] = ctrl_i[65];
	assign ctrl_o[64] = ctrl_i[64];
	assign ctrl_o[63-:32] = ctrl_i[63-:32];
	assign ctrl_o[31-:32] = ctrl_i[31-:32];
	initial _sv2v_0 = 0;
endmodule
module ex2_stage (
	clk,
	rst,
	flush_i,
	data_i,
	ctrl_i,
	valid_i,
	csr_rdata_i,
	csr_illegal_i,
	data_o,
	ctrl_o,
	fast_bypass_valid_o,
	fast_bypass_value_o,
	downstream_allowin_i,
	allowin_o,
	result_valid_o,
	mul_stall_o,
	div_stall_o
);
	reg _sv2v_0;
	input wire clk;
	input wire rst;
	input wire flush_i;
	localparam signed [31:0] cpu_rob_pkg_ROB_GENERATION_WIDTH = 8;
	localparam signed [31:0] cpu_rob_pkg_ROB_ENTRY_NUM = 16;
	localparam signed [31:0] cpu_rob_pkg_ROB_INDEX_WIDTH = 4;
	localparam signed [31:0] cpu_rob_pkg_ROB_TAG_WIDTH = cpu_rob_pkg_ROB_INDEX_WIDTH + cpu_rob_pkg_ROB_GENERATION_WIDTH;
	input wire [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 367:0] data_i;
	input wire [100:0] ctrl_i;
	input wire valid_i;
	input wire [31:0] csr_rdata_i;
	input wire csr_illegal_i;
	output reg [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 503:0] data_o;
	output reg [92:0] ctrl_o;
	output reg fast_bypass_valid_o;
	output reg [31:0] fast_bypass_value_o;
	input wire downstream_allowin_i;
	output wire allowin_o;
	output wire result_valid_o;
	output wire mul_stall_o;
	output wire div_stall_o;
	wire [31:0] alu_result;
	wire ex_mispredict;
	wire [31:0] ex_recovery_pc;
	wire ex_actual_taken;
	wire [31:0] ex_actual_target;
	wire [31:0] mul_result;
	wire [31:0] div_result;
	wire mul_valid_out;
	wire div_valid_out;
	reg [31:0] csr_src;
	reg [31:0] csr_wdata;
	reg csr_write;
	wire [31:0] formatted_early_load;
	wire [31:0] lsu_addr_fast;
	reg lsu_addr_misaligned;
	function automatic [31:0] format_load;
		input reg [31:0] raw_word;
		input reg [1:0] addr_offset;
		input reg [1:0] mem_size;
		input reg mem_unsigned;
		reg [7:0] selected_byte;
		reg [15:0] selected_half;
		begin
			(* full_case, parallel_case *)
			case (addr_offset)
				2'd0: selected_byte = raw_word[7:0];
				2'd1: selected_byte = raw_word[15:8];
				2'd2: selected_byte = raw_word[23:16];
				default: selected_byte = raw_word[31:24];
			endcase
			selected_half = (addr_offset[1] ? raw_word[31:16] : raw_word[15:0]);
			(* full_case, parallel_case *)
			case (mem_size)
				2'b00: format_load = (mem_unsigned ? {24'b000000000000000000000000, selected_byte} : {{24 {selected_byte[7]}}, selected_byte});
				2'b01: format_load = (mem_unsigned ? {16'b0000000000000000, selected_half} : {{16 {selected_half[15]}}, selected_half});
				default: format_load = raw_word;
			endcase
		end
	endfunction
	alu u_alu(
		.alu_op(ctrl_i[87-:4]),
		.alu_a(data_i[266-:32]),
		.alu_b(data_i[234-:32]),
		.alu_result(alu_result)
	);
	assign lsu_addr_fast = data_i[266-:32] + data_i[234-:32];
	always @(*) begin
		if (_sv2v_0)
			;
		(* full_case, parallel_case *)
		case (ctrl_i[92-:2])
			2'b00: lsu_addr_misaligned = 1'b0;
			2'b01: lsu_addr_misaligned = lsu_addr_fast[0];
			2'b10: lsu_addr_misaligned = |lsu_addr_fast[1:0];
			default: lsu_addr_misaligned = 1'b0;
		endcase
	end
	assign formatted_early_load = format_load(data_i[201-:32], lsu_addr_fast[1:0], ctrl_i[92-:2], ctrl_i[93]);
	wire mul_valid_in;
	wire mul_ready;
	wire mul_busy;
	assign mul_valid_in = valid_i && ctrl_i[79];
	mul u_mul(
		.clk(clk),
		.rst(rst),
		.cancel_i(flush_i),
		.valid_i(mul_valid_in),
		.ready_i(downstream_allowin_i),
		.rs1_val_i(data_i[330-:32]),
		.rs2_val_i(data_i[298-:32]),
		.rs1_signed_i(ctrl_i[78]),
		.rs2_signed_i(ctrl_i[77]),
		.sel_high_i(ctrl_i[76]),
		.valid_o(mul_valid_out),
		.ready_o(mul_ready),
		.busy_o(mul_busy),
		.result_o(mul_result)
	);
	assign mul_stall_o = !mul_valid_out && (mul_valid_in || mul_busy);
	wire div_valid_in;
	wire div_ready;
	wire div_busy;
	assign div_valid_in = valid_i && ctrl_i[75];
	div u_div(
		.clk(clk),
		.rst(rst),
		.cancel_i(flush_i),
		.valid_i(div_valid_in),
		.ready_i(downstream_allowin_i),
		.dividend_i(data_i[330-:32]),
		.divisor_i(data_i[298-:32]),
		.is_signed_i(ctrl_i[74]),
		.is_rem_i(ctrl_i[73]),
		.valid_o(div_valid_out),
		.ready_o(div_ready),
		.busy_o(div_busy),
		.result_o(div_result)
	);
	assign div_stall_o = !div_valid_out && (div_valid_in || div_busy);
	assign result_valid_o = (valid_i && (!ctrl_i[79] || mul_valid_out)) && (!ctrl_i[75] || div_valid_out);
	assign allowin_o = !valid_i || (result_valid_o && downstream_allowin_i);
	jump_check u_jump_check(
		.valid_i(valid_i),
		.data_i(data_i),
		.ctrl_i(ctrl_i),
		.mispredict(ex_mispredict),
		.recovery_pc(ex_recovery_pc),
		.actual_taken(ex_actual_taken),
		.actual_target(ex_actual_target)
	);
	localparam [2:0] cpu_csr_pkg_CSR_OP_RC = 3'b011;
	localparam [2:0] cpu_csr_pkg_CSR_OP_RCI = 3'b111;
	localparam [2:0] cpu_csr_pkg_CSR_OP_RS = 3'b010;
	localparam [2:0] cpu_csr_pkg_CSR_OP_RSI = 3'b110;
	localparam [2:0] cpu_csr_pkg_CSR_OP_RW = 3'b001;
	localparam [2:0] cpu_csr_pkg_CSR_OP_RWI = 3'b101;
	always @(*) begin
		if (_sv2v_0)
			;
		csr_src = data_i[31-:32];
		csr_wdata = 32'b00000000000000000000000000000000;
		csr_write = 1'b0;
		if (((valid_i && ctrl_i[72]) && !csr_illegal_i) && !ctrl_i[64])
			(* full_case, parallel_case *)
			case (ctrl_i[71-:3])
				cpu_csr_pkg_CSR_OP_RW, cpu_csr_pkg_CSR_OP_RWI: begin
					csr_wdata = csr_src;
					csr_write = 1'b1;
				end
				cpu_csr_pkg_CSR_OP_RS, cpu_csr_pkg_CSR_OP_RSI: begin
					csr_wdata = csr_rdata_i | csr_src;
					csr_write = csr_src != 32'b00000000000000000000000000000000;
				end
				cpu_csr_pkg_CSR_OP_RC, cpu_csr_pkg_CSR_OP_RCI: begin
					csr_wdata = csr_rdata_i & ~csr_src;
					csr_write = csr_src != 32'b00000000000000000000000000000000;
				end
				default: begin
					csr_wdata = 32'b00000000000000000000000000000000;
					csr_write = 1'b0;
				end
			endcase
	end
	wire [2:1] sv2v_tmp_62590;
	assign sv2v_tmp_62590 = data_i[73-:2];
	always @(*) data_o[105-:2] = sv2v_tmp_62590;
	wire [2:1] sv2v_tmp_F0996;
	assign sv2v_tmp_F0996 = data_i[71-:2];
	always @(*) data_o[103-:2] = sv2v_tmp_F0996;
	wire [2:1] sv2v_tmp_0A474;
	assign sv2v_tmp_0A474 = data_i[69-:2];
	always @(*) data_o[101-:2] = sv2v_tmp_0A474;
	wire [8:1] sv2v_tmp_97615;
	assign sv2v_tmp_97615 = data_i[67-:8];
	always @(*) data_o[99-:8] = sv2v_tmp_97615;
	wire [8:1] sv2v_tmp_04C63;
	assign sv2v_tmp_04C63 = data_i[59-:8];
	always @(*) data_o[91-:8] = sv2v_tmp_04C63;
	wire [8:1] sv2v_tmp_FBDDE;
	assign sv2v_tmp_FBDDE = data_i[51-:8];
	always @(*) data_o[83-:8] = sv2v_tmp_FBDDE;
	wire [((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503)) >= (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 504)) ? ((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503)) - (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 504))) + 1 : ((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 504)) - (64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503))) + 1) * 1:1] sv2v_tmp_D4427;
	assign sv2v_tmp_D4427 = data_i[64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 367)-:((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 367)) >= (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 368)) ? ((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 367)) - (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 368))) + 1 : ((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 368)) - (64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 367))) + 1)];
	always @(*) data_o[64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503)-:((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503)) >= (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 504)) ? ((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503)) - (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 504))) + 1 : ((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 504)) - (64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503))) + 1)] = sv2v_tmp_D4427;
	wire [((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503)) >= (cpu_rob_pkg_ROB_TAG_WIDTH + 504) ? ((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503)) - (cpu_rob_pkg_ROB_TAG_WIDTH + 504)) + 1 : ((cpu_rob_pkg_ROB_TAG_WIDTH + 504) - (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503))) + 1) * 1:1] sv2v_tmp_CF6AE;
	assign sv2v_tmp_CF6AE = data_i[32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 367)-:((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 367)) >= (cpu_rob_pkg_ROB_TAG_WIDTH + 368) ? ((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 367)) - (cpu_rob_pkg_ROB_TAG_WIDTH + 368)) + 1 : ((cpu_rob_pkg_ROB_TAG_WIDTH + 368) - (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 367))) + 1)];
	always @(*) data_o[32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503)-:((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503)) >= (cpu_rob_pkg_ROB_TAG_WIDTH + 504) ? ((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503)) - (cpu_rob_pkg_ROB_TAG_WIDTH + 504)) + 1 : ((cpu_rob_pkg_ROB_TAG_WIDTH + 504) - (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503))) + 1)] = sv2v_tmp_CF6AE;
	wire [((cpu_rob_pkg_ROB_TAG_WIDTH + 503) >= 504 ? cpu_rob_pkg_ROB_TAG_WIDTH + 0 : 505 - (cpu_rob_pkg_ROB_TAG_WIDTH + 503)) * 1:1] sv2v_tmp_0DAF1;
	assign sv2v_tmp_0DAF1 = data_i[cpu_rob_pkg_ROB_TAG_WIDTH + 367-:((cpu_rob_pkg_ROB_TAG_WIDTH + 367) >= 368 ? cpu_rob_pkg_ROB_TAG_WIDTH + 0 : 369 - (cpu_rob_pkg_ROB_TAG_WIDTH + 367))];
	always @(*) data_o[cpu_rob_pkg_ROB_TAG_WIDTH + 503-:((cpu_rob_pkg_ROB_TAG_WIDTH + 503) >= 504 ? cpu_rob_pkg_ROB_TAG_WIDTH + 0 : 505 - (cpu_rob_pkg_ROB_TAG_WIDTH + 503))] = sv2v_tmp_0DAF1;
	wire [5:1] sv2v_tmp_514E1;
	assign sv2v_tmp_514E1 = data_i[367-:5];
	always @(*) data_o[503-:5] = sv2v_tmp_514E1;
	wire [32:1] sv2v_tmp_5431A;
	assign sv2v_tmp_5431A = data_i[362-:32];
	always @(*) data_o[498-:32] = sv2v_tmp_5431A;
	wire [32:1] sv2v_tmp_E2D09;
	assign sv2v_tmp_E2D09 = alu_result;
	always @(*) data_o[466-:32] = sv2v_tmp_E2D09;
	wire [32:1] sv2v_tmp_C92DD;
	assign sv2v_tmp_C92DD = data_i[298-:32];
	always @(*) data_o[434-:32] = sv2v_tmp_C92DD;
	wire [32:1] sv2v_tmp_A3D4D;
	assign sv2v_tmp_A3D4D = data_i[330-:32];
	always @(*) data_o[402-:32] = sv2v_tmp_A3D4D;
	wire [1:1] sv2v_tmp_B6C4A;
	assign sv2v_tmp_B6C4A = ((valid_i && ctrl_i[99]) && !lsu_addr_misaligned) && data_i[202];
	always @(*) data_o[302] = sv2v_tmp_B6C4A;
	wire [32:1] sv2v_tmp_DA998;
	assign sv2v_tmp_DA998 = data_i[201-:32];
	always @(*) data_o[301-:32] = sv2v_tmp_DA998;
	wire [1:1] sv2v_tmp_5C693;
	assign sv2v_tmp_5C693 = lsu_addr_fast[31:18] == 14'h2004;
	always @(*) data_o[337] = sv2v_tmp_5C693;
	wire [2:1] sv2v_tmp_A227C;
	assign sv2v_tmp_A227C = lsu_addr_fast[1:0];
	always @(*) data_o[336-:2] = sv2v_tmp_A227C;
	wire [8:1] sv2v_tmp_9B6A8;
	assign sv2v_tmp_9B6A8 = lsu_addr_fast[11:4];
	always @(*) data_o[334-:8] = sv2v_tmp_9B6A8;
	wire [6:1] sv2v_tmp_05382;
	assign sv2v_tmp_05382 = lsu_addr_fast[17:12];
	always @(*) data_o[326-:6] = sv2v_tmp_05382;
	wire [2:1] sv2v_tmp_7A2D5;
	assign sv2v_tmp_7A2D5 = lsu_addr_fast[3:2];
	always @(*) data_o[320-:2] = sv2v_tmp_7A2D5;
	wire [6:1] sv2v_tmp_B7713;
	assign sv2v_tmp_B7713 = lsu_addr_fast[7:2] ^ lsu_addr_fast[13:8];
	always @(*) data_o[318-:6] = sv2v_tmp_B7713;
	wire [10:1] sv2v_tmp_1F1AE;
	assign sv2v_tmp_1F1AE = lsu_addr_fast[17:8];
	always @(*) data_o[312-:10] = sv2v_tmp_1F1AE;
	wire [32:1] sv2v_tmp_C8890;
	assign sv2v_tmp_C8890 = data_i[169-:32];
	always @(*) data_o[269-:32] = sv2v_tmp_C8890;
	always @(*) begin
		if (_sv2v_0)
			;
		fast_bypass_valid_o = 1'b0;
		fast_bypass_value_o = alu_result;
		if ((((((valid_i && ctrl_i[96]) && !ctrl_i[64]) && !ctrl_i[79]) && !ctrl_i[75]) && !ctrl_i[72]) && !(ctrl_i[99] && lsu_addr_misaligned)) begin
			if (ctrl_i[99]) begin
				fast_bypass_valid_o = data_i[202];
				fast_bypass_value_o = formatted_early_load;
			end
			else begin
				fast_bypass_valid_o = 1'b1;
				fast_bypass_value_o = (ctrl_i[95] ? data_i[169-:32] : alu_result);
			end
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		data_o[370] = fast_bypass_valid_o;
		data_o[369-:32] = fast_bypass_value_o;
		if ((valid_i && ctrl_i[96]) && !ctrl_i[64]) begin
			if (ctrl_i[79]) begin
				data_o[370] = mul_valid_out;
				data_o[369-:32] = mul_result;
			end
			else if (ctrl_i[75]) begin
				data_o[370] = div_valid_out;
				data_o[369-:32] = div_result;
			end
			else if (ctrl_i[72]) begin
				data_o[370] = !csr_illegal_i;
				data_o[369-:32] = csr_rdata_i;
			end
		end
	end
	wire [1:1] sv2v_tmp_0406A;
	assign sv2v_tmp_0406A = ex_actual_taken;
	always @(*) data_o[237] = sv2v_tmp_0406A;
	wire [32:1] sv2v_tmp_9244E;
	assign sv2v_tmp_9244E = ex_actual_target;
	always @(*) data_o[236-:32] = sv2v_tmp_9244E;
	wire [1:1] sv2v_tmp_F6FC6;
	assign sv2v_tmp_F6FC6 = ex_mispredict;
	always @(*) data_o[204] = sv2v_tmp_F6FC6;
	wire [32:1] sv2v_tmp_24B50;
	assign sv2v_tmp_24B50 = ex_recovery_pc;
	always @(*) data_o[203-:32] = sv2v_tmp_24B50;
	wire [32:1] sv2v_tmp_19AD6;
	assign sv2v_tmp_19AD6 = mul_result;
	always @(*) data_o[171-:32] = sv2v_tmp_19AD6;
	wire [32:1] sv2v_tmp_FDEFB;
	assign sv2v_tmp_FDEFB = div_result;
	always @(*) data_o[139-:32] = sv2v_tmp_FDEFB;
	wire [1:1] sv2v_tmp_29F0A;
	assign sv2v_tmp_29F0A = mul_valid_out;
	always @(*) data_o[107] = sv2v_tmp_29F0A;
	wire [1:1] sv2v_tmp_318F0;
	assign sv2v_tmp_318F0 = div_valid_out;
	always @(*) data_o[106] = sv2v_tmp_318F0;
	wire [12:1] sv2v_tmp_C48C1;
	assign sv2v_tmp_C48C1 = data_i[43-:12];
	always @(*) data_o[75-:12] = sv2v_tmp_C48C1;
	wire [32:1] sv2v_tmp_1BD6F;
	assign sv2v_tmp_1BD6F = csr_rdata_i;
	always @(*) data_o[63-:32] = sv2v_tmp_1BD6F;
	wire [32:1] sv2v_tmp_DA802;
	assign sv2v_tmp_DA802 = csr_wdata;
	always @(*) data_o[31-:32] = sv2v_tmp_DA802;
	wire [1:1] sv2v_tmp_E0056;
	assign sv2v_tmp_E0056 = ctrl_i[100];
	always @(*) ctrl_o[92] = sv2v_tmp_E0056;
	wire [1:1] sv2v_tmp_8C058;
	assign sv2v_tmp_8C058 = ctrl_i[99];
	always @(*) ctrl_o[91] = sv2v_tmp_8C058;
	wire [1:1] sv2v_tmp_7D017;
	assign sv2v_tmp_7D017 = ctrl_i[98];
	always @(*) ctrl_o[90] = sv2v_tmp_7D017;
	wire [1:1] sv2v_tmp_506AD;
	assign sv2v_tmp_506AD = ctrl_i[97];
	always @(*) ctrl_o[89] = sv2v_tmp_506AD;
	wire [1:1] sv2v_tmp_677FE;
	assign sv2v_tmp_677FE = ctrl_i[96];
	always @(*) ctrl_o[88] = sv2v_tmp_677FE;
	wire [1:1] sv2v_tmp_DDAD0;
	assign sv2v_tmp_DDAD0 = ctrl_i[95];
	always @(*) ctrl_o[87] = sv2v_tmp_DDAD0;
	wire [1:1] sv2v_tmp_8EB63;
	assign sv2v_tmp_8EB63 = ctrl_i[94];
	always @(*) ctrl_o[86] = sv2v_tmp_8EB63;
	wire [1:1] sv2v_tmp_01AF1;
	assign sv2v_tmp_01AF1 = ctrl_i[93];
	always @(*) ctrl_o[85] = sv2v_tmp_01AF1;
	wire [2:1] sv2v_tmp_0FFB4;
	assign sv2v_tmp_0FFB4 = ctrl_i[92-:2];
	always @(*) ctrl_o[84-:2] = sv2v_tmp_0FFB4;
	wire [3:1] sv2v_tmp_88A1F;
	assign sv2v_tmp_88A1F = ctrl_i[90-:3];
	always @(*) ctrl_o[82-:3] = sv2v_tmp_88A1F;
	wire [4:1] sv2v_tmp_3C4F3;
	assign sv2v_tmp_3C4F3 = ctrl_i[87-:4];
	always @(*) ctrl_o[79-:4] = sv2v_tmp_3C4F3;
	wire [3:1] sv2v_tmp_4B7E1;
	assign sv2v_tmp_4B7E1 = ctrl_i[83-:3];
	always @(*) ctrl_o[75-:3] = sv2v_tmp_4B7E1;
	wire [1:1] sv2v_tmp_61534;
	assign sv2v_tmp_61534 = ctrl_i[79];
	always @(*) ctrl_o[72] = sv2v_tmp_61534;
	wire [1:1] sv2v_tmp_2AE80;
	assign sv2v_tmp_2AE80 = ctrl_i[75];
	always @(*) ctrl_o[71] = sv2v_tmp_2AE80;
	wire [1:1] sv2v_tmp_D64E9;
	assign sv2v_tmp_D64E9 = ctrl_i[72];
	always @(*) ctrl_o[70] = sv2v_tmp_D64E9;
	wire [1:1] sv2v_tmp_6B8BE;
	assign sv2v_tmp_6B8BE = csr_write;
	always @(*) ctrl_o[69] = sv2v_tmp_6B8BE;
	wire [1:1] sv2v_tmp_3058E;
	assign sv2v_tmp_3058E = ctrl_i[68];
	always @(*) ctrl_o[68] = sv2v_tmp_3058E;
	wire [1:1] sv2v_tmp_69D3F;
	assign sv2v_tmp_69D3F = ctrl_i[67];
	always @(*) ctrl_o[67] = sv2v_tmp_69D3F;
	wire [1:1] sv2v_tmp_6C1EB;
	assign sv2v_tmp_6C1EB = ctrl_i[66];
	always @(*) ctrl_o[66] = sv2v_tmp_6C1EB;
	wire [1:1] sv2v_tmp_D8339;
	assign sv2v_tmp_D8339 = ctrl_i[65];
	always @(*) ctrl_o[65] = sv2v_tmp_D8339;
	localparam [31:0] cpu_csr_pkg_CAUSE_ILLEGAL_INSN = 32'd2;
	localparam [31:0] cpu_csr_pkg_CAUSE_LOAD_ADDR_MISALIGNED = 32'd4;
	localparam [31:0] cpu_csr_pkg_CAUSE_STORE_ADDR_MISALIGNED = 32'd6;
	always @(*) begin
		if (_sv2v_0)
			;
		ctrl_o[64] = ctrl_i[64];
		ctrl_o[63-:32] = ctrl_i[63-:32];
		ctrl_o[31-:32] = ctrl_i[31-:32];
		if (((!ctrl_i[64] && valid_i) && ctrl_i[72]) && csr_illegal_i) begin
			ctrl_o[64] = 1'b1;
			ctrl_o[63-:32] = cpu_csr_pkg_CAUSE_ILLEGAL_INSN;
			ctrl_o[31-:32] = data_i[32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 367)-:((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 367)) >= (cpu_rob_pkg_ROB_TAG_WIDTH + 368) ? ((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 367)) - (cpu_rob_pkg_ROB_TAG_WIDTH + 368)) + 1 : ((cpu_rob_pkg_ROB_TAG_WIDTH + 368) - (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 367))) + 1)];
		end
		else if (((!ctrl_i[64] && valid_i) && (ctrl_i[99] || ctrl_i[98])) && lsu_addr_misaligned) begin
			ctrl_o[64] = 1'b1;
			ctrl_o[63-:32] = (ctrl_i[99] ? cpu_csr_pkg_CAUSE_LOAD_ADDR_MISALIGNED : cpu_csr_pkg_CAUSE_STORE_ADDR_MISALIGNED);
			ctrl_o[31-:32] = lsu_addr_fast;
		end
	end
	initial _sv2v_0 = 0;
endmodule
module ex_mem_reg (
	clk,
	rst,
	ex2_allowin_i,
	redirect_i,
	trap_flush_i,
	valid_i,
	valid_o,
	data_i,
	ctrl_i,
	data_o,
	ctrl_o,
	shadow_ex_mem_rd_valid_o,
	shadow_ex_mem_rd_o
);
	input clk;
	input rst;
	input ex2_allowin_i;
	input redirect_i;
	input trap_flush_i;
	input valid_i;
	output reg valid_o;
	localparam signed [31:0] cpu_rob_pkg_ROB_GENERATION_WIDTH = 8;
	localparam signed [31:0] cpu_rob_pkg_ROB_ENTRY_NUM = 16;
	localparam signed [31:0] cpu_rob_pkg_ROB_INDEX_WIDTH = 4;
	localparam signed [31:0] cpu_rob_pkg_ROB_TAG_WIDTH = cpu_rob_pkg_ROB_INDEX_WIDTH + cpu_rob_pkg_ROB_GENERATION_WIDTH;
	input wire [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 503:0] data_i;
	input wire [92:0] ctrl_i;
	output reg [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 503:0] data_o;
	output reg [92:0] ctrl_o;
	output wire shadow_ex_mem_rd_valid_o;
	output wire [4:0] shadow_ex_mem_rd_o;
	(* max_fanout = "4" *) reg [4:0] shadow_ex_mem_rd;
	(* max_fanout = "4" *) reg shadow_ex_mem_rd_valid;
	(* keep = "true", max_fanout = "16" *) wire metadata_update_en;
	(* keep = "true", max_fanout = "16" *) wire payload_update_en;
	(* keep = "true", max_fanout = "16" *) wire sideband_update_en;
	(* keep = "true", max_fanout = "16" *) wire control_update_en;
	(* keep = "true", max_fanout = "16" *) wire shadow_update_en;
	(* keep = "true", max_fanout = "16" *) wire valid_update_en;
	assign metadata_update_en = ex2_allowin_i;
	assign payload_update_en = ex2_allowin_i;
	assign sideband_update_en = ex2_allowin_i;
	assign control_update_en = ex2_allowin_i;
	assign shadow_update_en = ex2_allowin_i;
	assign valid_update_en = ex2_allowin_i;
	always @(posedge clk)
		if (rst)
			valid_o <= 1'b0;
		else begin
			if (metadata_update_en) begin
				data_o[64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503)-:((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503)) >= (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 504)) ? ((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503)) - (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 504))) + 1 : ((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 504)) - (64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503))) + 1)] <= data_i[64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503)-:((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503)) >= (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 504)) ? ((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503)) - (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 504))) + 1 : ((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 504)) - (64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503))) + 1)];
				data_o[32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503)-:((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503)) >= (cpu_rob_pkg_ROB_TAG_WIDTH + 504) ? ((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503)) - (cpu_rob_pkg_ROB_TAG_WIDTH + 504)) + 1 : ((cpu_rob_pkg_ROB_TAG_WIDTH + 504) - (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503))) + 1)] <= data_i[32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503)-:((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503)) >= (cpu_rob_pkg_ROB_TAG_WIDTH + 504) ? ((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503)) - (cpu_rob_pkg_ROB_TAG_WIDTH + 504)) + 1 : ((cpu_rob_pkg_ROB_TAG_WIDTH + 504) - (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503))) + 1)];
				data_o[cpu_rob_pkg_ROB_TAG_WIDTH + 503-:((cpu_rob_pkg_ROB_TAG_WIDTH + 503) >= 504 ? cpu_rob_pkg_ROB_TAG_WIDTH + 0 : 505 - (cpu_rob_pkg_ROB_TAG_WIDTH + 503))] <= data_i[cpu_rob_pkg_ROB_TAG_WIDTH + 503-:((cpu_rob_pkg_ROB_TAG_WIDTH + 503) >= 504 ? cpu_rob_pkg_ROB_TAG_WIDTH + 0 : 505 - (cpu_rob_pkg_ROB_TAG_WIDTH + 503))];
				data_o[503-:5] <= data_i[503-:5];
				data_o[498-:32] <= data_i[498-:32];
				data_o[269-:32] <= data_i[269-:32];
				data_o[237] <= data_i[237];
				data_o[236-:32] <= data_i[236-:32];
				data_o[204] <= data_i[204];
				data_o[203-:32] <= data_i[203-:32];
			end
			if (payload_update_en) begin
				data_o[466-:32] <= data_i[466-:32];
				data_o[434-:32] <= data_i[434-:32];
				data_o[402-:32] <= data_i[402-:32];
				data_o[301-:32] <= data_i[301-:32];
				data_o[369-:32] <= data_i[369-:32];
				data_o[171-:32] <= data_i[171-:32];
				data_o[139-:32] <= data_i[139-:32];
				data_o[107] <= data_i[107];
				data_o[106] <= data_i[106];
				data_o[75-:12] <= data_i[75-:12];
				data_o[63-:32] <= data_i[63-:32];
				data_o[31-:32] <= data_i[31-:32];
			end
			if (sideband_update_en) begin
				data_o[336-:2] <= data_i[336-:2];
				data_o[334-:8] <= data_i[334-:8];
				data_o[326-:6] <= data_i[326-:6];
				data_o[320-:2] <= data_i[320-:2];
				data_o[318-:6] <= data_i[318-:6];
				data_o[312-:10] <= data_i[312-:10];
			end
			if (control_update_en)
				ctrl_o <= ctrl_i;
			if (shadow_update_en) begin
				data_o[302] <= data_i[302];
				data_o[370] <= data_i[370];
				data_o[337] <= data_i[337];
				data_o[105-:2] <= data_i[105-:2];
				data_o[103-:2] <= data_i[103-:2];
				data_o[101-:2] <= data_i[101-:2];
				data_o[99-:8] <= data_i[99-:8];
				data_o[91-:8] <= data_i[91-:8];
				data_o[83-:8] <= data_i[83-:8];
				shadow_ex_mem_rd <= data_i[503-:5];
				shadow_ex_mem_rd_valid <= ctrl_i[88];
			end
			if (redirect_i || trap_flush_i)
				valid_o <= 1'b0;
			else if (valid_update_en)
				valid_o <= valid_i;
		end
	assign shadow_ex_mem_rd_o = shadow_ex_mem_rd;
	assign shadow_ex_mem_rd_valid_o = shadow_ex_mem_rd_valid;
endmodule
module id_ex_reg (
	clk,
	rst,
	ex1_allowin_i,
	redirect_i,
	trap_flush_i,
	valid_i,
	wb_wen_i,
	wb_rd_i,
	wb_wdata_i,
	id_data_i,
	id_ctrl_i,
	valid_o,
	id_ex_data_o,
	id_ex_ctrl_o,
	early_load_addr_o,
	early_load_addr_valid_o
);
	input clk;
	input rst;
	input wire ex1_allowin_i;
	input wire redirect_i;
	input wire trap_flush_i;
	input wire valid_i;
	input wire wb_wen_i;
	input wire [4:0] wb_rd_i;
	input wire [31:0] wb_wdata_i;
	localparam signed [31:0] cpu_rob_pkg_ROB_GENERATION_WIDTH = 8;
	localparam signed [31:0] cpu_rob_pkg_ROB_ENTRY_NUM = 16;
	localparam signed [31:0] cpu_rob_pkg_ROB_INDEX_WIDTH = 4;
	localparam signed [31:0] cpu_rob_pkg_ROB_TAG_WIDTH = cpu_rob_pkg_ROB_INDEX_WIDTH + cpu_rob_pkg_ROB_GENERATION_WIDTH;
	input wire [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 253:0] id_data_i;
	input wire [105:0] id_ctrl_i;
	output reg valid_o;
	output reg [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 253:0] id_ex_data_o;
	output reg [105:0] id_ex_ctrl_o;
	output reg [31:0] early_load_addr_o;
	output reg early_load_addr_valid_o;
	always @(posedge clk)
		if (rst) begin
			valid_o <= 1'b0;
			early_load_addr_valid_o <= 1'b0;
		end
		else begin
			if (redirect_i || trap_flush_i) begin
				valid_o <= 1'b0;
				early_load_addr_valid_o <= 1'b0;
			end
			else if (ex1_allowin_i)
				valid_o <= valid_i;
			if (ex1_allowin_i) begin
				id_ex_data_o <= id_data_i;
				id_ex_ctrl_o <= id_ctrl_i;
				early_load_addr_o <= id_data_i[206-:32] + id_data_i[253-:32];
				early_load_addr_valid_o <= valid_i;
				if (((valid_i && wb_wen_i) && (wb_rd_i != 5'd0)) && (wb_rd_i == id_data_i[221-:5])) begin
					id_ex_data_o[206-:32] <= wb_wdata_i;
					early_load_addr_o <= wb_wdata_i + id_data_i[253-:32];
					early_load_addr_valid_o <= valid_i;
				end
				if (((valid_i && wb_wen_i) && (wb_rd_i != 5'd0)) && (wb_rd_i == id_data_i[216-:5]))
					id_ex_data_o[174-:32] <= wb_wdata_i;
			end
			else if (((!ex1_allowin_i && valid_o) && wb_wen_i) && (wb_rd_i != 5'd0)) begin
				if (wb_rd_i == id_ex_data_o[221-:5]) begin
					id_ex_data_o[206-:32] <= wb_wdata_i;
					early_load_addr_o <= wb_wdata_i + id_ex_data_o[253-:32];
					early_load_addr_valid_o <= 1'b1;
				end
				if (wb_rd_i == id_ex_data_o[216-:5])
					id_ex_data_o[174-:32] <= wb_wdata_i;
			end
		end
endmodule
module id_stage (
	data_i,
	reg_rdata1_i,
	reg_rdata2_i,
	if_id_pred_taken_i,
	if_id_pred_target_i,
	rob_tag_i,
	current_priv_i,
	if_id_valid_i,
	ex1_ready_i,
	dispatch_ready_i,
	id_ex_valid_i,
	id_ex_rd_i,
	id_ex_rd_valid_i,
	id_ex_load_i,
	id_ex_mul_i,
	id_ex_div_i,
	id_ex_csr_i,
	ex1_ex2_valid_i,
	ex1_ex2_rd_i,
	ex1_ex2_rd_valid_i,
	ex1_ex2_load_i,
	ex1_ex2_mul_i,
	ex1_ex2_div_i,
	ex1_ex2_csr_i,
	ex1_ex2_load_bypassable_i,
	ex_mem_valid_i,
	ex_mem_rd_i,
	ex_mem_rd_valid_i,
	ex_mem_load_i,
	ex_mem_load_bypassable_i,
	id_data_o,
	id_ctrl_o,
	allowin_o,
	issue_valid_o,
	raw_stall_o,
	raw_stall_load_o,
	raw_stall_mul_o,
	raw_stall_div_o,
	raw_stall_csr_o,
	raw_stall_other_o,
	raw_stall_ex1_ex2_load_o
);
	reg _sv2v_0;
	input wire [125:0] data_i;
	input wire [31:0] reg_rdata1_i;
	input wire [31:0] reg_rdata2_i;
	input wire if_id_pred_taken_i;
	input wire [31:0] if_id_pred_target_i;
	localparam signed [31:0] cpu_rob_pkg_ROB_GENERATION_WIDTH = 8;
	localparam signed [31:0] cpu_rob_pkg_ROB_ENTRY_NUM = 16;
	localparam signed [31:0] cpu_rob_pkg_ROB_INDEX_WIDTH = 4;
	localparam signed [31:0] cpu_rob_pkg_ROB_TAG_WIDTH = cpu_rob_pkg_ROB_INDEX_WIDTH + cpu_rob_pkg_ROB_GENERATION_WIDTH;
	input wire [cpu_rob_pkg_ROB_TAG_WIDTH - 1:0] rob_tag_i;
	input wire [1:0] current_priv_i;
	input wire if_id_valid_i;
	input wire ex1_ready_i;
	input wire dispatch_ready_i;
	input wire id_ex_valid_i;
	input wire [4:0] id_ex_rd_i;
	input wire id_ex_rd_valid_i;
	input wire id_ex_load_i;
	input wire id_ex_mul_i;
	input wire id_ex_div_i;
	input wire id_ex_csr_i;
	input wire ex1_ex2_valid_i;
	input wire [4:0] ex1_ex2_rd_i;
	input wire ex1_ex2_rd_valid_i;
	input wire ex1_ex2_load_i;
	input wire ex1_ex2_mul_i;
	input wire ex1_ex2_div_i;
	input wire ex1_ex2_csr_i;
	input wire ex1_ex2_load_bypassable_i;
	input wire ex_mem_valid_i;
	input wire [4:0] ex_mem_rd_i;
	input wire ex_mem_rd_valid_i;
	input wire ex_mem_load_i;
	input wire ex_mem_load_bypassable_i;
	output wire [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 253:0] id_data_o;
	output reg [105:0] id_ctrl_o;
	output wire allowin_o;
	output wire issue_valid_o;
	output wire raw_stall_o;
	output wire raw_stall_load_o;
	output wire raw_stall_mul_o;
	output wire raw_stall_div_o;
	output wire raw_stall_csr_o;
	output wire raw_stall_other_o;
	output wire raw_stall_ex1_ex2_load_o;
	wire dec_exec;
	wire dec_load;
	wire dec_store;
	wire dec_branch;
	wire dec_rd_valid;
	wire dec_jump;
	wire dec_jump_base_rs1;
	wire dec_mul;
	wire dec_mul_rs1_sign;
	wire dec_mul_rs2_sign;
	wire dec_mul_sel_hign;
	wire dec_div;
	wire dec_div_signed;
	wire dec_div_rem;
	wire [1:0] dec_mem_size;
	wire dec_mem_unsigned;
	wire [3:0] dec_alu_op;
	wire [2:0] dec_wb_sel;
	wire dec_alu_rs1_sel;
	wire dec_alu_rs2_sel;
	wire dec_csr;
	wire [2:0] dec_csr_op;
	wire dec_csr_imm;
	wire dec_sys_ecall;
	wire dec_sys_ebreak;
	wire dec_sys_mret;
	wire dec_sys_wfi;
	wire dec_illegal_instr;
	wire dec_uses_rs1;
	wire dec_uses_rs2;
	reg dep_id_ex;
	reg dep_ex1_ex2_late;
	reg dep_ex_mem_load;
	wire [4:0] rs1;
	wire [4:0] rs2;
	assign rs1 = data_i[81:77];
	assign rs2 = data_i[86:82];
	always @(*) begin
		if (_sv2v_0)
			;
		dep_id_ex = (((if_id_valid_i && id_ex_valid_i) && id_ex_rd_valid_i) && (id_ex_rd_i != 5'd0)) && ((dec_uses_rs1 && (id_ex_rd_i == rs1)) || (dec_uses_rs2 && (id_ex_rd_i == rs2)));
		dep_ex1_ex2_late = ((((if_id_valid_i && ex1_ex2_valid_i) && ex1_ex2_rd_valid_i) && (((ex1_ex2_load_i || ex1_ex2_mul_i) || ex1_ex2_div_i) || ex1_ex2_csr_i)) && (ex1_ex2_rd_i != 5'd0)) && ((dec_uses_rs1 && (ex1_ex2_rd_i == rs1)) || (dec_uses_rs2 && (ex1_ex2_rd_i == rs2)));
		dep_ex_mem_load = ((((if_id_valid_i && ex_mem_valid_i) && ex_mem_rd_valid_i) && ex_mem_load_i) && (ex_mem_rd_i != 5'd0)) && ((dec_uses_rs1 && (ex_mem_rd_i == rs1)) || (dec_uses_rs2 && (ex_mem_rd_i == rs2)));
	end
	assign raw_stall_load_o = dep_id_ex && id_ex_load_i;
	assign raw_stall_mul_o = (dep_id_ex && !id_ex_load_i) && id_ex_mul_i;
	assign raw_stall_div_o = ((dep_id_ex && !id_ex_load_i) && !id_ex_mul_i) && id_ex_div_i;
	assign raw_stall_csr_o = (((dep_id_ex && !id_ex_load_i) && !id_ex_mul_i) && !id_ex_div_i) && id_ex_csr_i;
	assign raw_stall_other_o = (((dep_id_ex && !id_ex_load_i) && !id_ex_mul_i) && !id_ex_div_i) && !id_ex_csr_i;
	assign raw_stall_o = (raw_stall_mul_o || raw_stall_div_o) || raw_stall_csr_o;
	assign raw_stall_ex1_ex2_load_o = (dep_ex1_ex2_late && !ex1_ex2_load_i) && !ex1_ex2_load_bypassable_i;
	assign allowin_o = ((ex1_ready_i && dispatch_ready_i) && !raw_stall_o) && ((!dep_ex1_ex2_late || ex1_ex2_load_i) || ex1_ex2_load_bypassable_i);
	assign issue_valid_o = ((if_id_valid_i && dispatch_ready_i) && !raw_stall_o) && ((!dep_ex1_ex2_late || ex1_ex2_load_i) || ex1_ex2_load_bypassable_i);
	decoder u_decoder(
		.opcode_i(data_i[93-:32]),
		.exec_o(dec_exec),
		.load_o(dec_load),
		.store_o(dec_store),
		.branch_o(dec_branch),
		.rd_valid_o(dec_rd_valid),
		.jump_o(dec_jump),
		.jump_base_rs1_o(dec_jump_base_rs1),
		.mul_o(dec_mul),
		.mul_rs1_sign_o(dec_mul_rs1_sign),
		.mul_rs2_sign_o(dec_mul_rs2_sign),
		.mul_sel_hign_o(dec_mul_sel_hign),
		.div_o(dec_div),
		.div_signed_o(dec_div_signed),
		.div_rem_o(dec_div_rem),
		.mem_size_o(dec_mem_size),
		.mem_unsigned_o(dec_mem_unsigned),
		.alu_op_o(dec_alu_op),
		.wb_sel_o(dec_wb_sel),
		.alu_rs1_sel_o(dec_alu_rs1_sel),
		.alu_rs2_sel_o(dec_alu_rs2_sel),
		.uses_rs1_o(dec_uses_rs1),
		.uses_rs2_o(dec_uses_rs2),
		.csr_o(dec_csr),
		.csr_op_o(dec_csr_op),
		.csr_imm_o(dec_csr_imm),
		.sys_ecall_o(dec_sys_ecall),
		.sys_ebreak_o(dec_sys_ebreak),
		.sys_mret_o(dec_sys_mret),
		.sys_wfi_o(dec_sys_wfi),
		.illegal_instr_o(dec_illegal_instr)
	);
	imm_gen u_imm_gen(
		.instr_i(data_i[93-:32]),
		.imm_o(id_data_o[253-:32])
	);
	assign id_data_o[64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 253)-:((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 253)) >= (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 254)) ? ((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 253)) - (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 254))) + 1 : ((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 254)) - (64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 253))) + 1)] = data_i[125-:32];
	assign id_data_o[32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 253)-:((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 253)) >= (cpu_rob_pkg_ROB_TAG_WIDTH + 254) ? ((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 253)) - (cpu_rob_pkg_ROB_TAG_WIDTH + 254)) + 1 : ((cpu_rob_pkg_ROB_TAG_WIDTH + 254) - (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 253))) + 1)] = data_i[93-:32];
	assign id_data_o[cpu_rob_pkg_ROB_TAG_WIDTH + 253-:((cpu_rob_pkg_ROB_TAG_WIDTH + 253) >= 254 ? cpu_rob_pkg_ROB_TAG_WIDTH + 0 : 255 - (cpu_rob_pkg_ROB_TAG_WIDTH + 253))] = rob_tag_i;
	assign id_data_o[206-:32] = reg_rdata1_i;
	assign id_data_o[174-:32] = reg_rdata2_i;
	assign id_data_o[78-:32] = data_i[61-:32];
	assign id_data_o[142-:32] = data_i[125-:32] + id_data_o[253-:32];
	assign id_data_o[110-:32] = data_i[125-:32] + 32'd4;
	assign id_data_o[221-:5] = data_i[81:77];
	assign id_data_o[216-:5] = data_i[86:82];
	assign id_data_o[211-:5] = data_i[73:69];
	assign id_data_o[16-:12] = data_i[93:82];
	assign id_data_o[4-:5] = data_i[81:77];
	assign id_data_o[46-:2] = data_i[29-:2];
	assign id_data_o[44-:2] = data_i[27-:2];
	assign id_data_o[42-:2] = data_i[25-:2];
	assign id_data_o[40-:8] = data_i[23-:8];
	assign id_data_o[32-:8] = data_i[15-:8];
	assign id_data_o[24-:8] = data_i[7-:8];
	localparam [31:0] cpu_csr_pkg_CAUSE_BREAKPOINT = 32'd3;
	localparam [31:0] cpu_csr_pkg_CAUSE_ECALL_M = 32'd11;
	localparam [31:0] cpu_csr_pkg_CAUSE_ECALL_U = 32'd8;
	localparam [31:0] cpu_csr_pkg_CAUSE_ILLEGAL_INSN = 32'd2;
	localparam [1:0] cpu_csr_pkg_PRIV_U = 2'b00;
	always @(*) begin
		if (_sv2v_0)
			;
		id_ctrl_o = 1'sb0;
		id_ctrl_o[105] = dec_exec;
		id_ctrl_o[104] = dec_load;
		id_ctrl_o[103] = dec_store;
		id_ctrl_o[102] = dec_branch;
		id_ctrl_o[101] = dec_rd_valid;
		id_ctrl_o[100] = dec_uses_rs1;
		id_ctrl_o[99] = dec_uses_rs2;
		id_ctrl_o[98] = dec_jump;
		id_ctrl_o[97] = dec_jump_base_rs1;
		id_ctrl_o[80] = dec_mul;
		id_ctrl_o[79] = dec_mul_rs1_sign;
		id_ctrl_o[78] = dec_mul_rs2_sign;
		id_ctrl_o[77] = dec_mul_sel_hign;
		id_ctrl_o[76] = dec_div;
		id_ctrl_o[75] = dec_div_signed;
		id_ctrl_o[74] = dec_div_rem;
		id_ctrl_o[95-:2] = dec_mem_size;
		id_ctrl_o[96] = dec_mem_unsigned;
		id_ctrl_o[90-:4] = dec_alu_op;
		id_ctrl_o[86-:3] = dec_wb_sel;
		id_ctrl_o[83] = dec_alu_rs1_sel;
		id_ctrl_o[82] = dec_alu_rs2_sel;
		id_ctrl_o[93-:3] = data_i[76:74];
		id_ctrl_o[81] = if_id_pred_taken_i;
		id_ctrl_o[73] = dec_csr;
		id_ctrl_o[72-:3] = dec_csr_op;
		id_ctrl_o[69] = dec_csr_imm;
		id_ctrl_o[68] = dec_sys_ecall;
		id_ctrl_o[67] = dec_sys_ebreak;
		id_ctrl_o[66] = dec_sys_mret;
		id_ctrl_o[65] = dec_sys_wfi;
		id_ctrl_o[64] = 1'b0;
		id_ctrl_o[63-:32] = 32'b00000000000000000000000000000000;
		id_ctrl_o[31-:32] = 32'b00000000000000000000000000000000;
		if (dec_illegal_instr) begin
			id_ctrl_o[64] = 1'b1;
			id_ctrl_o[63-:32] = cpu_csr_pkg_CAUSE_ILLEGAL_INSN;
			id_ctrl_o[31-:32] = data_i[93-:32];
		end
		else if (dec_sys_ecall) begin
			id_ctrl_o[64] = 1'b1;
			id_ctrl_o[63-:32] = (current_priv_i == cpu_csr_pkg_PRIV_U ? cpu_csr_pkg_CAUSE_ECALL_U : cpu_csr_pkg_CAUSE_ECALL_M);
			id_ctrl_o[31-:32] = 32'b00000000000000000000000000000000;
		end
		else if (dec_sys_ebreak) begin
			id_ctrl_o[64] = 1'b1;
			id_ctrl_o[63-:32] = cpu_csr_pkg_CAUSE_BREAKPOINT;
			id_ctrl_o[31-:32] = 32'b00000000000000000000000000000000;
		end
	end
	initial _sv2v_0 = 0;
endmodule
module if_id_reg (
	clk,
	rst,
	consume_i,
	flush_i,
	if_data_i,
	if_pred_taken_i,
	if_lane1_valid_i,
	if_data_lane1_i,
	if_lane1_pred_taken_i,
	l1_lane0_valid_i,
	l1_lane0_pc_i,
	l1_lane0_pred_taken_i,
	l1_lane0_pred_target_i,
	l1_lane0_local_state_i,
	l1_lane0_global_state_i,
	l1_lane0_chooser_state_i,
	l1_lane0_local_idx_i,
	l1_lane0_global_idx_i,
	l1_lane0_chooser_idx_i,
	l1_lane1_valid_i,
	l1_lane1_pc_i,
	l1_lane1_pred_taken_i,
	l1_lane1_pred_target_i,
	l1_lane1_local_state_i,
	l1_lane1_global_state_i,
	l1_lane1_chooser_state_i,
	l1_lane1_local_idx_i,
	l1_lane1_global_idx_i,
	l1_lane1_chooser_idx_i,
	fetch_ready_o,
	if_id_valid_o,
	if_id_data_o,
	if_pred_taken_o,
	front_redirect_valid_o,
	front_redirect_target_o
);
	reg _sv2v_0;
	input wire clk;
	input wire rst;
	input wire consume_i;
	input wire flush_i;
	input wire [125:0] if_data_i;
	input wire if_pred_taken_i;
	input wire if_lane1_valid_i;
	input wire [125:0] if_data_lane1_i;
	input wire if_lane1_pred_taken_i;
	input wire l1_lane0_valid_i;
	input wire [31:0] l1_lane0_pc_i;
	input wire l1_lane0_pred_taken_i;
	input wire [31:0] l1_lane0_pred_target_i;
	input wire [1:0] l1_lane0_local_state_i;
	input wire [1:0] l1_lane0_global_state_i;
	input wire [1:0] l1_lane0_chooser_state_i;
	input wire [7:0] l1_lane0_local_idx_i;
	input wire [7:0] l1_lane0_global_idx_i;
	input wire [7:0] l1_lane0_chooser_idx_i;
	input wire l1_lane1_valid_i;
	input wire [31:0] l1_lane1_pc_i;
	input wire l1_lane1_pred_taken_i;
	input wire [31:0] l1_lane1_pred_target_i;
	input wire [1:0] l1_lane1_local_state_i;
	input wire [1:0] l1_lane1_global_state_i;
	input wire [1:0] l1_lane1_chooser_state_i;
	input wire [7:0] l1_lane1_local_idx_i;
	input wire [7:0] l1_lane1_global_idx_i;
	input wire [7:0] l1_lane1_chooser_idx_i;
	output reg fetch_ready_o;
	output reg if_id_valid_o;
	output reg [125:0] if_id_data_o;
	output reg if_pred_taken_o;
	output reg front_redirect_valid_o;
	output reg [31:0] front_redirect_target_o;
	reg [125:0] main_data_q;
	reg [125:0] main_data_d;
	reg [125:0] skid_data_q;
	reg [125:0] skid_data_d;
	reg [125:0] main_corrected;
	reg [125:0] skid_corrected;
	reg main_pred_q;
	reg main_pred_d;
	reg skid_pred_q;
	reg skid_pred_d;
	reg main_pred_corrected;
	reg skid_pred_corrected;
	reg [1:0] count_q;
	reg [1:0] count_d;
	reg [1:0] count_after_consume;
	reg [1:0] offer_count;
	reg main_l1_lane0_match;
	reg main_l1_lane1_match;
	reg skid_l1_lane0_match;
	reg skid_l1_lane1_match;
	reg main_prediction_changed;
	reg skid_prediction_changed;
	reg correction_found;
	reg correction_on_main;
	always @(*) begin
		if (_sv2v_0)
			;
		main_data_d = main_data_q;
		skid_data_d = skid_data_q;
		main_pred_d = main_pred_q;
		skid_pred_d = skid_pred_q;
		main_corrected = main_data_q;
		skid_corrected = skid_data_q;
		main_pred_corrected = main_pred_q;
		skid_pred_corrected = skid_pred_q;
		main_l1_lane0_match = ((count_q != 0) && l1_lane0_valid_i) && (main_data_q[125-:32] == l1_lane0_pc_i);
		main_l1_lane1_match = ((count_q != 0) && l1_lane1_valid_i) && (main_data_q[125-:32] == l1_lane1_pc_i);
		skid_l1_lane0_match = ((count_q == 2) && l1_lane0_valid_i) && (skid_data_q[125-:32] == l1_lane0_pc_i);
		skid_l1_lane1_match = ((count_q == 2) && l1_lane1_valid_i) && (skid_data_q[125-:32] == l1_lane1_pc_i);
		if (main_l1_lane0_match) begin
			main_corrected[61-:32] = l1_lane0_pred_target_i;
			main_corrected[29-:2] = l1_lane0_local_state_i;
			main_corrected[27-:2] = l1_lane0_global_state_i;
			main_corrected[25-:2] = l1_lane0_chooser_state_i;
			main_corrected[23-:8] = l1_lane0_local_idx_i;
			main_corrected[15-:8] = l1_lane0_global_idx_i;
			main_corrected[7-:8] = l1_lane0_chooser_idx_i;
			main_pred_corrected = l1_lane0_pred_taken_i;
		end
		else if (main_l1_lane1_match) begin
			main_corrected[61-:32] = l1_lane1_pred_target_i;
			main_corrected[29-:2] = l1_lane1_local_state_i;
			main_corrected[27-:2] = l1_lane1_global_state_i;
			main_corrected[25-:2] = l1_lane1_chooser_state_i;
			main_corrected[23-:8] = l1_lane1_local_idx_i;
			main_corrected[15-:8] = l1_lane1_global_idx_i;
			main_corrected[7-:8] = l1_lane1_chooser_idx_i;
			main_pred_corrected = l1_lane1_pred_taken_i;
		end
		if (skid_l1_lane0_match) begin
			skid_corrected[61-:32] = l1_lane0_pred_target_i;
			skid_corrected[29-:2] = l1_lane0_local_state_i;
			skid_corrected[27-:2] = l1_lane0_global_state_i;
			skid_corrected[25-:2] = l1_lane0_chooser_state_i;
			skid_corrected[23-:8] = l1_lane0_local_idx_i;
			skid_corrected[15-:8] = l1_lane0_global_idx_i;
			skid_corrected[7-:8] = l1_lane0_chooser_idx_i;
			skid_pred_corrected = l1_lane0_pred_taken_i;
		end
		else if (skid_l1_lane1_match) begin
			skid_corrected[61-:32] = l1_lane1_pred_target_i;
			skid_corrected[29-:2] = l1_lane1_local_state_i;
			skid_corrected[27-:2] = l1_lane1_global_state_i;
			skid_corrected[25-:2] = l1_lane1_chooser_state_i;
			skid_corrected[23-:8] = l1_lane1_local_idx_i;
			skid_corrected[15-:8] = l1_lane1_global_idx_i;
			skid_corrected[7-:8] = l1_lane1_chooser_idx_i;
			skid_pred_corrected = l1_lane1_pred_taken_i;
		end
		main_prediction_changed = (main_l1_lane0_match || main_l1_lane1_match) && ((main_pred_corrected != main_pred_q) || (main_pred_corrected && (main_corrected[61-:32] != main_data_q[61-:32])));
		skid_prediction_changed = (skid_l1_lane0_match || skid_l1_lane1_match) && ((skid_pred_corrected != skid_pred_q) || (skid_pred_corrected && (skid_corrected[61-:32] != skid_data_q[61-:32])));
		correction_found = main_prediction_changed || skid_prediction_changed;
		correction_on_main = main_prediction_changed;
		front_redirect_valid_o = correction_found && !flush_i;
		if (correction_on_main)
			front_redirect_target_o = (main_pred_corrected ? main_corrected[61-:32] : main_data_q[125-:32] + 32'd4);
		else
			front_redirect_target_o = (skid_pred_corrected ? skid_corrected[61-:32] : skid_data_q[125-:32] + 32'd4);
		count_after_consume = count_q - (consume_i && (count_q != 0) ? 2'd1 : 2'd0);
		offer_count = (if_lane1_valid_i ? 2'd2 : 2'd1);
		fetch_ready_o = (!flush_i && !correction_found) && ((count_after_consume + offer_count) <= 2);
		if_id_valid_o = count_q != 0;
		if_id_data_o = main_corrected;
		if_pred_taken_o = main_pred_corrected;
		main_data_d = main_corrected;
		skid_data_d = skid_corrected;
		main_pred_d = main_pred_corrected;
		skid_pred_d = skid_pred_corrected;
		count_d = (correction_found ? (correction_on_main ? 2'd1 : 2'd2) : count_q);
		if (flush_i)
			count_d = 2'd0;
		else begin
			if (consume_i && (count_d != 0)) begin
				if (count_d == 2) begin
					main_data_d = skid_data_d;
					main_pred_d = skid_pred_d;
				end
				count_d = count_d - 2'd1;
			end
			if (fetch_ready_o) begin
				if (count_d == 0) begin
					main_data_d = if_data_i;
					main_pred_d = if_pred_taken_i;
				end
				else begin
					skid_data_d = if_data_i;
					skid_pred_d = if_pred_taken_i;
				end
				count_d = count_d + 2'd1;
				if (if_lane1_valid_i) begin
					skid_data_d = if_data_lane1_i;
					skid_pred_d = if_lane1_pred_taken_i;
					count_d = count_d + 2'd1;
				end
			end
		end
	end
	always @(posedge clk or posedge rst)
		if (rst) begin
			count_q <= 2'd0;
			main_data_q <= 126'h0000000000000004c000000000000000;
			skid_data_q <= 126'h0000000000000004c000000000000000;
			main_pred_q <= 1'b0;
			skid_pred_q <= 1'b0;
		end
		else begin
			count_q <= count_d;
			main_data_q <= main_data_d;
			skid_data_q <= skid_data_d;
			main_pred_q <= main_pred_d;
			skid_pred_q <= skid_pred_d;
		end
	initial _sv2v_0 = 0;
endmodule
module if_stage (
	pc_from_reg_i,
	if_irom_data_i,
	if_irom_data_lane1_i,
	bp_pred_taken_i,
	bp_pred_target_i,
	bp_lane1_pred_taken_i,
	bp_lane1_pred_target_i,
	if_local_pht_state_i,
	if_global_pht_state_i,
	if_chooser_state_i,
	if_local_pht_idx_i,
	if_global_pht_idx_i,
	if_chooser_idx_i,
	if_lane1_local_pht_state_i,
	if_lane1_global_pht_state_i,
	if_lane1_chooser_state_i,
	if_lane1_local_pht_idx_i,
	if_lane1_global_pht_idx_i,
	if_lane1_chooser_idx_i,
	if_group_pred_taken_o,
	if_pred_target_o,
	if_lane0_pred_taken_o,
	if_lane1_pred_taken_o,
	if_lane1_valid_o,
	if_data_o,
	if_data_lane1_o
);
	reg _sv2v_0;
	input wire [31:0] pc_from_reg_i;
	input wire [31:0] if_irom_data_i;
	input wire [31:0] if_irom_data_lane1_i;
	input wire bp_pred_taken_i;
	input wire [31:0] bp_pred_target_i;
	input wire bp_lane1_pred_taken_i;
	input wire [31:0] bp_lane1_pred_target_i;
	input wire [1:0] if_local_pht_state_i;
	input wire [1:0] if_global_pht_state_i;
	input wire [1:0] if_chooser_state_i;
	input wire [7:0] if_local_pht_idx_i;
	input wire [7:0] if_global_pht_idx_i;
	input wire [7:0] if_chooser_idx_i;
	input wire [1:0] if_lane1_local_pht_state_i;
	input wire [1:0] if_lane1_global_pht_state_i;
	input wire [1:0] if_lane1_chooser_state_i;
	input wire [7:0] if_lane1_local_pht_idx_i;
	input wire [7:0] if_lane1_global_pht_idx_i;
	input wire [7:0] if_lane1_chooser_idx_i;
	output reg if_group_pred_taken_o;
	output reg [31:0] if_pred_target_o;
	output reg if_lane0_pred_taken_o;
	output reg if_lane1_pred_taken_o;
	output reg if_lane1_valid_o;
	output reg [125:0] if_data_o;
	output reg [125:0] if_data_lane1_o;
	reg [31:0] lane0_instr;
	reg [31:0] lane1_instr;
	reg lane0_direct_jal;
	reg lane1_direct_jal;
	reg [31:0] lane0_jal_imm;
	reg [31:0] lane1_jal_imm;
	reg [31:0] lane0_pred_target;
	reg [31:0] lane1_pred_target;
	function automatic [31:0] effective_instruction;
		input reg [31:0] instr_pc;
		input reg [31:0] raw_instr;
		(* full_case, parallel_case *)
		case (instr_pc)
			32'h80000b2c: effective_instruction = (raw_instr == 32'h714000ef ? 32'h00100513 : raw_instr);
			32'h80000b64: effective_instruction = (raw_instr == 32'hc81ff0ef ? 32'h00100513 : raw_instr);
			default: effective_instruction = raw_instr;
		endcase
	endfunction
	function automatic [31:0] jal_immediate;
		input reg [31:0] instr;
		jal_immediate = {{11 {instr[31]}}, instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		lane0_instr = effective_instruction(pc_from_reg_i, if_irom_data_i);
		lane1_instr = effective_instruction(pc_from_reg_i + 32'd4, if_irom_data_lane1_i);
		lane0_direct_jal = lane0_instr[6:0] == 7'b1101111;
		lane1_direct_jal = lane1_instr[6:0] == 7'b1101111;
		lane0_jal_imm = jal_immediate(lane0_instr);
		lane1_jal_imm = jal_immediate(lane1_instr);
		if_lane0_pred_taken_o = lane0_direct_jal || bp_pred_taken_i;
		lane0_pred_target = (lane0_direct_jal ? pc_from_reg_i + lane0_jal_imm : bp_pred_target_i);
		if_lane1_pred_taken_o = lane1_direct_jal || bp_lane1_pred_taken_i;
		lane1_pred_target = (lane1_direct_jal ? (pc_from_reg_i + 32'd4) + lane1_jal_imm : bp_lane1_pred_target_i);
		if_lane1_valid_o = !if_lane0_pred_taken_o;
		if_group_pred_taken_o = if_lane0_pred_taken_o || (!if_lane0_pred_taken_o && if_lane1_pred_taken_o);
		if_pred_target_o = (if_lane0_pred_taken_o ? lane0_pred_target : lane1_pred_target);
		if_data_o[125-:32] = pc_from_reg_i;
		if_data_o[93-:32] = lane0_instr;
		if_data_o[61-:32] = lane0_pred_target;
		if_data_o[29-:2] = if_local_pht_state_i;
		if_data_o[27-:2] = if_global_pht_state_i;
		if_data_o[25-:2] = if_chooser_state_i;
		if_data_o[23-:8] = if_local_pht_idx_i;
		if_data_o[15-:8] = if_global_pht_idx_i;
		if_data_o[7-:8] = if_chooser_idx_i;
		if_data_lane1_o[125-:32] = pc_from_reg_i + 32'd4;
		if_data_lane1_o[93-:32] = lane1_instr;
		if_data_lane1_o[61-:32] = lane1_pred_target;
		if_data_lane1_o[29-:2] = if_lane1_local_pht_state_i;
		if_data_lane1_o[27-:2] = if_lane1_global_pht_state_i;
		if_data_lane1_o[25-:2] = if_lane1_chooser_state_i;
		if_data_lane1_o[23-:8] = if_lane1_local_pht_idx_i;
		if_data_lane1_o[15-:8] = if_lane1_global_pht_idx_i;
		if_data_lane1_o[7-:8] = if_lane1_chooser_idx_i;
	end
	initial _sv2v_0 = 0;
endmodule
module imm_gen (
	instr_i,
	imm_o
);
	input wire [31:0] instr_i;
	output reg [31:0] imm_o;
	wire [6:0] opcode;
	assign opcode = instr_i[6:0];
	always @(*) begin
		imm_o = 32'h00000000;
		case (opcode)
			7'b0010011: imm_o = {{20 {instr_i[31]}}, instr_i[31:20]};
			7'b0000011: imm_o = {{20 {instr_i[31]}}, instr_i[31:20]};
			7'b1100111: imm_o = {{20 {instr_i[31]}}, instr_i[31:20]};
			7'b0100011: imm_o = {{20 {instr_i[31]}}, instr_i[31:25], instr_i[11:7]};
			7'b1100011: imm_o = {{20 {instr_i[31]}}, instr_i[7], instr_i[30:25], instr_i[11:8], 1'b0};
			7'b0110111: imm_o = {instr_i[31:12], 12'b000000000000};
			7'b0010111: imm_o = {instr_i[31:12], 12'b000000000000};
			7'b1101111: imm_o = {{12 {instr_i[31]}}, instr_i[19:12], instr_i[20], instr_i[30:21], 1'b0};
			default: imm_o = 32'h00000000;
		endcase
	end
endmodule
module jump_check (
	valid_i,
	data_i,
	ctrl_i,
	mispredict,
	recovery_pc,
	actual_taken,
	actual_target
);
	reg _sv2v_0;
	input wire valid_i;
	localparam signed [31:0] cpu_rob_pkg_ROB_GENERATION_WIDTH = 8;
	localparam signed [31:0] cpu_rob_pkg_ROB_ENTRY_NUM = 16;
	localparam signed [31:0] cpu_rob_pkg_ROB_INDEX_WIDTH = 4;
	localparam signed [31:0] cpu_rob_pkg_ROB_TAG_WIDTH = cpu_rob_pkg_ROB_INDEX_WIDTH + cpu_rob_pkg_ROB_GENERATION_WIDTH;
	input wire [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 367:0] data_i;
	input wire [100:0] ctrl_i;
	output wire mispredict;
	output wire [31:0] recovery_pc;
	output wire actual_taken;
	output wire [31:0] actual_target;
	reg condition_met;
	always @(*) begin
		if (_sv2v_0)
			;
		(* full_case, parallel_case *)
		case (ctrl_i[90-:3])
			3'b000: condition_met = data_i[330-:32] == data_i[298-:32];
			3'b001: condition_met = data_i[330-:32] != data_i[298-:32];
			3'b100: condition_met = $signed(data_i[330-:32]) < $signed(data_i[298-:32]);
			3'b101: condition_met = $signed(data_i[330-:32]) >= $signed(data_i[298-:32]);
			3'b110: condition_met = data_i[330-:32] < data_i[298-:32];
			3'b111: condition_met = data_i[330-:32] >= data_i[298-:32];
			default: condition_met = 1'b0;
		endcase
	end
	assign actual_taken = valid_i && ((ctrl_i[97] && condition_met) || ctrl_i[95]);
	assign actual_target = (ctrl_i[95] && ctrl_i[94] ? (data_i[330-:32] + data_i[362-:32]) & 32'hfffffffe : data_i[137-:32]);
	wire target_is_matched = actual_target == data_i[105-:32];
	assign mispredict = (valid_i && (ctrl_i[97] || ctrl_i[95])) && ((actual_taken != ctrl_i[80]) || (actual_taken && !target_is_matched));
	assign recovery_pc = (actual_taken ? actual_target : data_i[169-:32]);
	initial _sv2v_0 = 0;
endmodule
module mem_stage (
	clk,
	rst,
	ex_mem_valid_i,
	request_enable_i,
	store_enable_i,
	downstream_ready_i,
	early_probe_valid_i,
	early_probe_addr_i,
	early_probe_hit_o,
	early_probe_rdata_o,
	data_i,
	ctrl_i,
	data_o,
	ctrl_o,
	result_valid_o,
	result_forward_valid_o,
	perip_addr_o,
	perip_wdata_o,
	perip_wen_o,
	perip_wea_o,
	perip_rdata_i,
	dram_req_valid_o,
	dram_req_addr_o,
	dram_req_write_o,
	dram_req_wdata_o,
	dram_req_be_o,
	dram_req_ready_i,
	dram_rsp_valid_i,
	dram_rsp_rdata_i,
	dcache_load_hit_o,
	dcache_load_miss_o,
	dcache_store_hit_o,
	dcache_store_miss_o,
	dcache_refill_wait_o,
	mem_stall_o,
	allowin_o
);
	reg _sv2v_0;
	input wire clk;
	input wire rst;
	input wire ex_mem_valid_i;
	input wire request_enable_i;
	input wire store_enable_i;
	input wire downstream_ready_i;
	input wire early_probe_valid_i;
	input wire [31:0] early_probe_addr_i;
	output wire early_probe_hit_o;
	output wire [31:0] early_probe_rdata_o;
	localparam signed [31:0] cpu_rob_pkg_ROB_GENERATION_WIDTH = 8;
	localparam signed [31:0] cpu_rob_pkg_ROB_ENTRY_NUM = 16;
	localparam signed [31:0] cpu_rob_pkg_ROB_INDEX_WIDTH = 4;
	localparam signed [31:0] cpu_rob_pkg_ROB_TAG_WIDTH = cpu_rob_pkg_ROB_INDEX_WIDTH + cpu_rob_pkg_ROB_GENERATION_WIDTH;
	input wire [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 503:0] data_i;
	input wire [92:0] ctrl_i;
	output wire [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 306:0] data_o;
	output wire [80:0] ctrl_o;
	output wire result_valid_o;
	output wire result_forward_valid_o;
	output wire [31:0] perip_addr_o;
	output reg [31:0] perip_wdata_o;
	output wire perip_wen_o;
	output reg [3:0] perip_wea_o;
	input wire [31:0] perip_rdata_i;
	output wire dram_req_valid_o;
	output wire [31:0] dram_req_addr_o;
	output wire dram_req_write_o;
	output wire [31:0] dram_req_wdata_o;
	output wire [3:0] dram_req_be_o;
	input wire dram_req_ready_i;
	input wire dram_rsp_valid_i;
	input wire [31:0] dram_rsp_rdata_i;
	output wire dcache_load_hit_o;
	output wire dcache_load_miss_o;
	output wire dcache_store_hit_o;
	output wire dcache_store_miss_o;
	output wire dcache_refill_wait_o;
	output wire mem_stall_o;
	output wire allowin_o;
	wire dram_hit;
	wire dcache_req_valid;
	wire dcache_req_ready;
	wire dcache_rsp_valid;
	wire dcache_rsp_forwardable;
	wire [31:0] dcache_rsp_rdata;
	wire early_load_hit;
	wire cached_load;
	wire cached_store;
	wire active_cached_load;
	wire active_cached_store;
	wire memory_token_killed;
	reg mem_operation_complete;
	wire mem_result_fire;
	wire [1:0] addr_offset = data_i[336-:2];
	assign perip_addr_o = data_i[466-:32] & 32'hfffffffc;
	assign dram_hit = data_i[337];
	assign early_load_hit = (ex_mem_valid_i && ctrl_i[91]) && data_i[302];
	assign cached_load = ctrl_i[91] && dram_hit;
	assign cached_store = ctrl_i[90] && dram_hit;
	assign active_cached_load = (cached_load && !ctrl_i[64]) && request_enable_i;
	assign active_cached_store = (cached_store && !ctrl_i[64]) && store_enable_i;
	assign memory_token_killed = (ctrl_i[91] && !request_enable_i) || (ctrl_i[90] && !store_enable_i);
	assign dcache_req_valid = (((ex_mem_valid_i && !ctrl_i[64]) && ((ctrl_i[91] && request_enable_i) || (ctrl_i[90] && store_enable_i))) && dram_hit) && !early_load_hit;
	always @(*) begin
		if (_sv2v_0)
			;
		mem_operation_complete = 1'b1;
		if (active_cached_load && !early_load_hit)
			mem_operation_complete = dcache_rsp_valid;
		else if (active_cached_store)
			mem_operation_complete = dcache_req_ready;
	end
	assign result_valid_o = (ex_mem_valid_i && !memory_token_killed) && mem_operation_complete;
	assign result_forward_valid_o = result_valid_o && ((!active_cached_load || early_load_hit) || dcache_rsp_forwardable);
	assign mem_result_fire = result_valid_o && downstream_ready_i;
	assign mem_stall_o = ((ex_mem_valid_i && !memory_token_killed) && (active_cached_load || active_cached_store)) && !mem_operation_complete;
	assign allowin_o = (!ex_mem_valid_i || memory_token_killed) || mem_result_fire;
	assign perip_wen_o = ((((ctrl_i[90] && ex_mem_valid_i) && store_enable_i) && !ctrl_i[64]) && downstream_ready_i) && !dram_hit;
	always @(*) begin
		if (_sv2v_0)
			;
		perip_wea_o = 4'b0000;
		if ((ctrl_i[90] && ex_mem_valid_i) && !ctrl_i[64])
			case (ctrl_i[84-:2])
				2'b00: perip_wea_o = 4'b0001 << addr_offset;
				2'b01: perip_wea_o = 4'b0011 << {addr_offset[1], 1'b0};
				2'b10: perip_wea_o = 4'b1111;
				default: perip_wea_o = 4'b0000;
			endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		case (ctrl_i[84-:2])
			2'b00: perip_wdata_o = {4 {data_i[410:403]}};
			2'b01: perip_wdata_o = {2 {data_i[418:403]}};
			default: perip_wdata_o = data_i[434-:32];
		endcase
	end
	assign data_o[64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306)-:((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306)) >= (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 307)) ? ((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306)) - (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 307))) + 1 : ((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 307)) - (64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306))) + 1)] = data_i[64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503)-:((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503)) >= (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 504)) ? ((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503)) - (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 504))) + 1 : ((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 504)) - (64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503))) + 1)];
	assign data_o[32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306)-:((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306)) >= (cpu_rob_pkg_ROB_TAG_WIDTH + 307) ? ((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306)) - (cpu_rob_pkg_ROB_TAG_WIDTH + 307)) + 1 : ((cpu_rob_pkg_ROB_TAG_WIDTH + 307) - (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306))) + 1)] = data_i[32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503)-:((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503)) >= (cpu_rob_pkg_ROB_TAG_WIDTH + 504) ? ((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503)) - (cpu_rob_pkg_ROB_TAG_WIDTH + 504)) + 1 : ((cpu_rob_pkg_ROB_TAG_WIDTH + 504) - (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503))) + 1)];
	assign data_o[cpu_rob_pkg_ROB_TAG_WIDTH + 306-:((cpu_rob_pkg_ROB_TAG_WIDTH + 306) >= 307 ? cpu_rob_pkg_ROB_TAG_WIDTH + 0 : 308 - (cpu_rob_pkg_ROB_TAG_WIDTH + 306))] = data_i[cpu_rob_pkg_ROB_TAG_WIDTH + 503-:((cpu_rob_pkg_ROB_TAG_WIDTH + 503) >= 504 ? cpu_rob_pkg_ROB_TAG_WIDTH + 0 : 505 - (cpu_rob_pkg_ROB_TAG_WIDTH + 503))];
	assign data_o[306-:5] = data_i[503-:5];
	assign data_o[301-:32] = data_i[466-:32];
	assign data_o[205-:32] = data_i[171-:32];
	assign data_o[173-:32] = data_i[139-:32];
	assign data_o[77] = data_i[107];
	assign data_o[76] = data_i[106];
	assign data_o[237-:32] = (early_load_hit ? data_i[301-:32] : dcache_rsp_rdata);
	assign data_o[269-:32] = perip_rdata_i;
	assign data_o[141-:32] = data_i[269-:32];
	assign data_o[109-:32] = ((ctrl_i[89] || ctrl_i[87]) && data_i[237] ? data_i[236-:32] : data_i[269-:32]);
	assign data_o[75-:12] = data_i[75-:12];
	assign data_o[63-:32] = data_i[63-:32];
	assign data_o[31-:32] = data_i[31-:32];
	assign ctrl_o[71] = ctrl_i[85];
	assign ctrl_o[70-:2] = ctrl_i[84-:2];
	assign ctrl_o[80] = ctrl_i[88];
	assign ctrl_o[79-:3] = ctrl_i[75-:3];
	assign ctrl_o[76] = ctrl_i[91];
	assign ctrl_o[75] = ctrl_i[72];
	assign ctrl_o[74] = ctrl_i[71];
	assign ctrl_o[73] = ctrl_i[70];
	assign ctrl_o[72] = ctrl_i[69];
	assign ctrl_o[68] = ctrl_i[68];
	assign ctrl_o[67] = ctrl_i[67];
	assign ctrl_o[66] = ctrl_i[66];
	assign ctrl_o[65] = ctrl_i[65];
	assign ctrl_o[64] = ctrl_i[64];
	assign ctrl_o[63-:32] = ctrl_i[63-:32];
	assign ctrl_o[31-:32] = ctrl_i[31-:32];
	dcache u_dcache(
		.clk(clk),
		.rst(rst),
		.cpu_req_valid_i(dcache_req_valid),
		.cpu_req_addr_i(perip_addr_o),
		.cpu_req_index_i(data_i[334-:8]),
		.cpu_req_tag_i(data_i[326-:6]),
		.cpu_req_word_i(data_i[320-:2]),
		.cpu_req_l0_index_i(data_i[318-:6]),
		.cpu_req_l0_tag_i(data_i[312-:10]),
		.cpu_req_write_i(ctrl_i[90]),
		.cpu_req_wdata_i(perip_wdata_o),
		.cpu_req_be_i(perip_wea_o),
		.cpu_rsp_ready_i(downstream_ready_i),
		.cpu_req_ready_o(dcache_req_ready),
		.cpu_rsp_valid_o(dcache_rsp_valid),
		.cpu_rsp_rdata_o(dcache_rsp_rdata),
		.cpu_rsp_forwardable_o(dcache_rsp_forwardable),
		.busy_o(),
		.probe_valid_i(early_probe_valid_i),
		.probe_addr_i(early_probe_addr_i),
		.probe_hit_o(early_probe_hit_o),
		.probe_rdata_o(early_probe_rdata_o),
		.mem_req_valid_o(dram_req_valid_o),
		.mem_req_addr_o(dram_req_addr_o),
		.mem_req_write_o(dram_req_write_o),
		.mem_req_wdata_o(dram_req_wdata_o),
		.mem_req_be_o(dram_req_be_o),
		.mem_req_ready_i(dram_req_ready_i),
		.mem_rsp_valid_i(dram_rsp_valid_i),
		.mem_rsp_rdata_i(dram_rsp_rdata_i),
		.stat_load_hit_o(dcache_load_hit_o),
		.stat_load_miss_o(dcache_load_miss_o),
		.stat_store_hit_o(dcache_store_hit_o),
		.stat_store_miss_o(dcache_store_miss_o),
		.stat_refill_wait_o(dcache_refill_wait_o)
	);
	initial _sv2v_0 = 0;
endmodule
module mem_wb_reg (
	clk,
	rst,
	ex2_allowin_i,
	redirect_i,
	trap_flush_i,
	consume_i,
	valid_i,
	valid_o,
	commit_pending_o,
	data_i,
	ctrl_i,
	data_o,
	ctrl_o,
	shadow_mem_wb_rd_valid_o,
	shadow_mem_wb_rd_o
);
	input wire clk;
	input wire rst;
	input wire ex2_allowin_i;
	input wire redirect_i;
	input wire trap_flush_i;
	input wire consume_i;
	input wire valid_i;
	output reg valid_o;
	output wire commit_pending_o;
	localparam signed [31:0] cpu_rob_pkg_ROB_GENERATION_WIDTH = 8;
	localparam signed [31:0] cpu_rob_pkg_ROB_ENTRY_NUM = 16;
	localparam signed [31:0] cpu_rob_pkg_ROB_INDEX_WIDTH = 4;
	localparam signed [31:0] cpu_rob_pkg_ROB_TAG_WIDTH = cpu_rob_pkg_ROB_INDEX_WIDTH + cpu_rob_pkg_ROB_GENERATION_WIDTH;
	input wire [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 306:0] data_i;
	input wire [80:0] ctrl_i;
	output reg [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 306:0] data_o;
	output reg [80:0] ctrl_o;
	output wire shadow_mem_wb_rd_valid_o;
	output wire [4:0] shadow_mem_wb_rd_o;
	(* max_fanout = "4" *) reg [4:0] shadow_mem_wb_rd;
	(* max_fanout = "4" *) reg shadow_mem_wb_rd_valid;
	(* keep = "true", max_fanout = "32" *) wire metadata_update_en;
	(* keep = "true", max_fanout = "32" *) wire result_update_en;
	(* keep = "true", max_fanout = "32" *) wire control_update_en;
	(* keep = "true", max_fanout = "16" *) wire shadow_update_en;
	assign commit_pending_o = valid_o;
	assign metadata_update_en = ex2_allowin_i;
	assign result_update_en = ex2_allowin_i;
	assign control_update_en = ex2_allowin_i;
	assign shadow_update_en = ex2_allowin_i;
	always @(posedge clk)
		if (rst)
			valid_o <= 1'b0;
		else begin
			if (metadata_update_en) begin
				data_o[64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306)-:((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306)) >= (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 307)) ? ((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306)) - (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 307))) + 1 : ((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 307)) - (64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306))) + 1)] <= data_i[64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306)-:((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306)) >= (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 307)) ? ((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306)) - (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 307))) + 1 : ((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 307)) - (64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306))) + 1)];
				data_o[32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306)-:((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306)) >= (cpu_rob_pkg_ROB_TAG_WIDTH + 307) ? ((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306)) - (cpu_rob_pkg_ROB_TAG_WIDTH + 307)) + 1 : ((cpu_rob_pkg_ROB_TAG_WIDTH + 307) - (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306))) + 1)] <= data_i[32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306)-:((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306)) >= (cpu_rob_pkg_ROB_TAG_WIDTH + 307) ? ((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306)) - (cpu_rob_pkg_ROB_TAG_WIDTH + 307)) + 1 : ((cpu_rob_pkg_ROB_TAG_WIDTH + 307) - (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 306))) + 1)];
				data_o[cpu_rob_pkg_ROB_TAG_WIDTH + 306-:((cpu_rob_pkg_ROB_TAG_WIDTH + 306) >= 307 ? cpu_rob_pkg_ROB_TAG_WIDTH + 0 : 308 - (cpu_rob_pkg_ROB_TAG_WIDTH + 306))] <= data_i[cpu_rob_pkg_ROB_TAG_WIDTH + 306-:((cpu_rob_pkg_ROB_TAG_WIDTH + 306) >= 307 ? cpu_rob_pkg_ROB_TAG_WIDTH + 0 : 308 - (cpu_rob_pkg_ROB_TAG_WIDTH + 306))];
				data_o[306-:5] <= data_i[306-:5];
				data_o[141-:32] <= data_i[141-:32];
				data_o[109-:32] <= data_i[109-:32];
				data_o[75-:12] <= data_i[75-:12];
			end
			if (result_update_en) begin
				data_o[301-:32] <= data_i[301-:32];
				data_o[237-:32] <= data_i[237-:32];
				data_o[269-:32] <= data_i[269-:32];
				data_o[205-:32] <= data_i[205-:32];
				data_o[173-:32] <= data_i[173-:32];
				data_o[77] <= data_i[77];
				data_o[76] <= data_i[76];
				data_o[63-:32] <= data_i[63-:32];
				data_o[31-:32] <= data_i[31-:32];
			end
			if (control_update_en)
				ctrl_o <= ctrl_i;
			if (shadow_update_en) begin
				shadow_mem_wb_rd <= data_i[306-:5];
				shadow_mem_wb_rd_valid <= ctrl_i[80];
			end
			if (trap_flush_i)
				valid_o <= 1'b0;
			else if (ex2_allowin_i)
				valid_o <= valid_i;
		end
	assign shadow_mem_wb_rd_valid_o = shadow_mem_wb_rd_valid;
	assign shadow_mem_wb_rd_o = shadow_mem_wb_rd;
endmodule
module mul (
	clk,
	rst,
	cancel_i,
	valid_i,
	ready_i,
	rs1_val_i,
	rs2_val_i,
	rs1_signed_i,
	rs2_signed_i,
	sel_high_i,
	valid_o,
	ready_o,
	busy_o,
	result_o
);
	input clk;
	input rst;
	input cancel_i;
	input valid_i;
	input ready_i;
	input [31:0] rs1_val_i;
	input [31:0] rs2_val_i;
	input rs1_signed_i;
	input rs2_signed_i;
	input sel_high_i;
	output wire valid_o;
	output wire ready_o;
	output wire busy_o;
	output wire [31:0] result_o;
	localparam [1:0] S_IDLE = 2'd0;
	localparam [1:0] S_CALC1 = 2'd1;
	localparam [1:0] S_CALC2 = 2'd2;
	reg [1:0] state;
	wire signed [32:0] a_ext = {rs1_signed_i & rs1_val_i[31], rs1_val_i};
	wire signed [32:0] b_ext = {rs2_signed_i & rs2_val_i[31], rs2_val_i};
	reg signed [32:0] a_reg;
	reg signed [32:0] b_reg;
	reg sel_high_q;
	(* use_dsp = "yes" *) reg signed [65:0] mult_res_q;
	wire [31:0] result_sel = (sel_high_q ? mult_res_q[63:32] : mult_res_q[31:0]);
	assign ready_o = state == S_IDLE;
	assign valid_o = state == S_CALC2;
	assign busy_o = state != S_IDLE;
	assign result_o = result_sel;
	always @(posedge clk)
		if (rst || cancel_i) begin
			state <= S_IDLE;
			a_reg <= 33'd0;
			b_reg <= 33'd0;
			sel_high_q <= 1'b0;
			mult_res_q <= 66'd0;
		end
		else begin
			mult_res_q <= a_reg * b_reg;
			case (state)
				S_IDLE:
					if (valid_i) begin
						a_reg <= a_ext;
						b_reg <= b_ext;
						sel_high_q <= sel_high_i;
						state <= S_CALC1;
					end
				S_CALC1: state <= S_CALC2;
				S_CALC2:
					if (ready_i)
						state <= S_IDLE;
				2'd3:
					if (ready_i)
						state <= S_IDLE;
				default: state <= S_IDLE;
			endcase
		end
endmodule
module pc_reg (
	clk,
	rst,
	stall_i,
	redirect_valid_i,
	redirect_target_i,
	if_pred_taken_i,
	if_pred_target_i,
	if_sequential_step_i,
	pc_curr_o
);
	input wire clk;
	input wire rst;
	input wire stall_i;
	input wire redirect_valid_i;
	input wire [31:0] redirect_target_i;
	input wire if_pred_taken_i;
	input wire [31:0] if_pred_target_i;
	input wire [31:0] if_sequential_step_i;
	output reg [31:0] pc_curr_o;
	always @(posedge clk or posedge rst)
		if (rst)
			pc_curr_o <= 32'h80000000;
		else if (redirect_valid_i)
			pc_curr_o <= redirect_target_i;
		else if (!stall_i) begin
			if (if_pred_taken_i)
				pc_curr_o <= if_pred_target_i;
			else
				pc_curr_o <= pc_curr_o + if_sequential_step_i;
		end
endmodule
module regfile (
	clk,
	reg_rd0_wen,
	reg_rd0_addr,
	reg_rd0_wdata,
	reg_rd1_wen,
	reg_rd1_addr,
	reg_rd1_wdata,
	reg_rd2_wen,
	reg_rd2_addr,
	reg_rd2_wdata,
	reg_rs1_addr,
	reg_rs2_addr,
	reg_rs1_rdata,
	reg_rs2_rdata
);
	input clk;
	input reg_rd0_wen;
	input [4:0] reg_rd0_addr;
	input [31:0] reg_rd0_wdata;
	input reg_rd1_wen;
	input [4:0] reg_rd1_addr;
	input [31:0] reg_rd1_wdata;
	input reg_rd2_wen;
	input [4:0] reg_rd2_addr;
	input [31:0] reg_rd2_wdata;
	input [4:0] reg_rs1_addr;
	input [4:0] reg_rs2_addr;
	output wire [31:0] reg_rs1_rdata;
	output wire [31:0] reg_rs2_rdata;
	riscv_regfile u_regfile(
		.clk_i(clk),
		.reg_rd0_wen_i(reg_rd0_wen),
		.reg_rd0_addr_i(reg_rd0_addr),
		.reg_rd0_wdata_i(reg_rd0_wdata),
		.reg_rd1_wen_i(reg_rd1_wen),
		.reg_rd1_addr_i(reg_rd1_addr),
		.reg_rd1_wdata_i(reg_rd1_wdata),
		.reg_rd2_wen_i(reg_rd2_wen),
		.reg_rd2_addr_i(reg_rd2_addr),
		.reg_rd2_wdata_i(reg_rd2_wdata),
		.reg_rs1_addr_i(reg_rs1_addr),
		.reg_rs2_addr_i(reg_rs2_addr),
		.reg_rs1_rdata_o(reg_rs1_rdata),
		.reg_rs2_rdata_o(reg_rs2_rdata)
	);
endmodule
module riscv_regfile (
	clk_i,
	reg_rd0_wen_i,
	reg_rd0_addr_i,
	reg_rd0_wdata_i,
	reg_rd1_wen_i,
	reg_rd1_addr_i,
	reg_rd1_wdata_i,
	reg_rd2_wen_i,
	reg_rd2_addr_i,
	reg_rd2_wdata_i,
	reg_rs1_addr_i,
	reg_rs2_addr_i,
	reg_rs1_rdata_o,
	reg_rs2_rdata_o
);
	reg _sv2v_0;
	input clk_i;
	input reg_rd0_wen_i;
	input [4:0] reg_rd0_addr_i;
	input [31:0] reg_rd0_wdata_i;
	input reg_rd1_wen_i;
	input [4:0] reg_rd1_addr_i;
	input [31:0] reg_rd1_wdata_i;
	input reg_rd2_wen_i;
	input [4:0] reg_rd2_addr_i;
	input [31:0] reg_rd2_wdata_i;
	input [4:0] reg_rs1_addr_i;
	input [4:0] reg_rs2_addr_i;
	output reg [31:0] reg_rs1_rdata_o;
	output reg [31:0] reg_rs2_rdata_o;
	reg [31:0] rf [0:31];
	always @(posedge clk_i) begin
		if (reg_rd0_wen_i && (reg_rd0_addr_i != 5'b00000))
			rf[reg_rd0_addr_i] <= reg_rd0_wdata_i;
		if (reg_rd1_wen_i && (reg_rd1_addr_i != 5'b00000))
			rf[reg_rd1_addr_i] <= reg_rd1_wdata_i;
		if (reg_rd2_wen_i && (reg_rd2_addr_i != 5'b00000))
			rf[reg_rd2_addr_i] <= reg_rd2_wdata_i;
	end
	always @(*) begin
		if (_sv2v_0)
			;
		if (reg_rs1_addr_i == 5'b00000)
			reg_rs1_rdata_o = 32'b00000000000000000000000000000000;
		else if (reg_rd2_wen_i && (reg_rs1_addr_i == reg_rd2_addr_i))
			reg_rs1_rdata_o = reg_rd2_wdata_i;
		else if (reg_rd1_wen_i && (reg_rs1_addr_i == reg_rd1_addr_i))
			reg_rs1_rdata_o = reg_rd1_wdata_i;
		else if (reg_rd0_wen_i && (reg_rs1_addr_i == reg_rd0_addr_i))
			reg_rs1_rdata_o = reg_rd0_wdata_i;
		else
			reg_rs1_rdata_o = rf[reg_rs1_addr_i];
	end
	always @(*) begin
		if (_sv2v_0)
			;
		if (reg_rs2_addr_i == 5'b00000)
			reg_rs2_rdata_o = 32'b00000000000000000000000000000000;
		else if (reg_rd2_wen_i && (reg_rs2_addr_i == reg_rd2_addr_i))
			reg_rs2_rdata_o = reg_rd2_wdata_i;
		else if (reg_rd1_wen_i && (reg_rs2_addr_i == reg_rd1_addr_i))
			reg_rs2_rdata_o = reg_rd1_wdata_i;
		else if (reg_rd0_wen_i && (reg_rs2_addr_i == reg_rd0_addr_i))
			reg_rs2_rdata_o = reg_rd0_wdata_i;
		else
			reg_rs2_rdata_o = rf[reg_rs2_addr_i];
	end
	initial _sv2v_0 = 0;
endmodule
module rob (
	clk,
	rst,
	flush_i,
	alloc_i,
	alloc_ready_o,
	alloc_tag0_o,
	alloc_tag1_o,
	complete_i,
	complete_accept_o,
	recover_valid_i,
	recover_tag_i,
	recover_accept_o,
	retire_capacity_i,
	retire_accept_o,
	retire_o,
	retire_bundle_o,
	empty_o,
	full_o,
	entry_count_o,
	head_tag_o
);
	reg _sv2v_0;
	input wire clk;
	input wire rst;
	input wire flush_i;
	localparam signed [31:0] cpu_rob_pkg_PHY_REG_WIDTH = 6;
	input wire [175:0] alloc_i;
	output reg [1:0] alloc_ready_o;
	localparam signed [31:0] cpu_rob_pkg_ROB_GENERATION_WIDTH = 8;
	localparam signed [31:0] cpu_rob_pkg_ROB_ENTRY_NUM = 16;
	localparam signed [31:0] cpu_rob_pkg_ROB_INDEX_WIDTH = 4;
	localparam signed [31:0] cpu_rob_pkg_ROB_TAG_WIDTH = cpu_rob_pkg_ROB_INDEX_WIDTH + cpu_rob_pkg_ROB_GENERATION_WIDTH;
	output reg [cpu_rob_pkg_ROB_TAG_WIDTH - 1:0] alloc_tag0_o;
	output reg [cpu_rob_pkg_ROB_TAG_WIDTH - 1:0] alloc_tag1_o;
	input wire [((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242))) - 1:0] complete_i;
	output reg [1:0] complete_accept_o;
	input wire recover_valid_i;
	input wire [cpu_rob_pkg_ROB_TAG_WIDTH - 1:0] recover_tag_i;
	output reg recover_accept_o;
	input wire [1:0] retire_capacity_i;
	output reg [1:0] retire_accept_o;
	output reg [((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) + (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215))) - 1:0] retire_o;
	output reg [207:0] retire_bundle_o;
	output reg empty_o;
	output reg full_o;
	localparam signed [31:0] cpu_rob_pkg_ROB_COUNT_WIDTH = 5;
	output reg [4:0] entry_count_o;
	output reg [cpu_rob_pkg_ROB_TAG_WIDTH - 1:0] head_tag_o;
	reg [((((2 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215:0] entries_q [0:15];
	reg [7:0] slot_generation_q [0:15];
	reg [3:0] head_index_q;
	reg [3:0] tail_index_q;
	reg [4:0] entry_count_q;
	reg [1:0] retire_count_d;
	reg [1:0] alloc_count_d;
	reg retire_terminal_d;
	reg retire_fire_d;
	reg [4:0] recover_keep_count_d;
	reg [3:0] head_index_d;
	reg [3:0] next_head_index_d;
	reg [3:0] tail_index_d;
	reg [3:0] next_tail_index_d;
	reg [3:0] recover_distance_d;
	integer available_count_d;
	integer valid_entry_count_d;
	function automatic [((((2 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215:0] make_entry;
		input reg [87:0] lane;
		input reg [cpu_rob_pkg_ROB_TAG_WIDTH - 1:0] tag;
		reg [((((2 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215:0] entry;
		begin
			entry = 1'sb0;
			entry[2 + (cpu_rob_pkg_ROB_TAG_WIDTH + 329)] = lane[87];
			entry[1 + (cpu_rob_pkg_ROB_TAG_WIDTH + 329)] = 1'b0;
			entry[cpu_rob_pkg_ROB_TAG_WIDTH + 329-:((cpu_rob_pkg_ROB_TAG_WIDTH + 329) >= 330 ? cpu_rob_pkg_ROB_TAG_WIDTH : 331 - (cpu_rob_pkg_ROB_TAG_WIDTH + 329))] = tag;
			entry[329-:32] = lane[86-:32];
			entry[297-:32] = lane[54-:32];
			entry[265] = lane[22] && (lane[21-:5] != 5'd0);
			entry[264-:5] = lane[21-:5];
			entry[227-:6] = lane[16-:6];
			entry[221-:6] = lane[10-:6];
			entry[215] = lane[4];
			entry[214] = lane[3];
			entry[213] = lane[2];
			entry[212] = lane[1];
			entry[211] = lane[0];
			make_entry = entry;
		end
	endfunction
	function automatic [((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215:0] make_retire_lane;
		input reg [((((2 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215:0] entry;
		reg [((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215:0] lane;
		begin
			lane = 1'sb0;
			lane[1 + (cpu_rob_pkg_ROB_TAG_WIDTH + 329)] = entry[2 + (cpu_rob_pkg_ROB_TAG_WIDTH + 329)] && entry[1 + (cpu_rob_pkg_ROB_TAG_WIDTH + 329)];
			lane[cpu_rob_pkg_ROB_TAG_WIDTH + 329-:((cpu_rob_pkg_ROB_TAG_WIDTH + 329) >= 330 ? cpu_rob_pkg_ROB_TAG_WIDTH : 331 - (cpu_rob_pkg_ROB_TAG_WIDTH + 329))] = entry[cpu_rob_pkg_ROB_TAG_WIDTH + 329-:((cpu_rob_pkg_ROB_TAG_WIDTH + 329) >= 330 ? cpu_rob_pkg_ROB_TAG_WIDTH : 331 - (cpu_rob_pkg_ROB_TAG_WIDTH + 329))];
			lane[329-:32] = entry[329-:32];
			lane[297-:32] = entry[297-:32];
			lane[265] = (entry[265] && !entry[210]) && !entry[211];
			lane[264-:5] = entry[264-:5];
			lane[259-:32] = entry[259-:32];
			lane[227-:6] = entry[227-:6];
			lane[221-:6] = entry[221-:6];
			lane[215] = entry[215];
			lane[214] = entry[214];
			lane[213] = entry[213];
			lane[212] = entry[212];
			lane[211] = entry[211];
			lane[210] = entry[210];
			lane[209-:32] = entry[209-:32];
			lane[177-:32] = entry[177-:32];
			lane[145] = entry[145];
			lane[144-:32] = entry[144-:32];
			lane[112-:32] = entry[112-:32];
			lane[80-:32] = entry[80-:32];
			lane[48-:4] = entry[48-:4];
			lane[44] = entry[44];
			lane[43-:12] = entry[43-:12];
			lane[31-:32] = entry[31-:32];
			make_retire_lane = lane;
		end
	endfunction
	task automatic write_completion;
		input reg [(1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242:0] lane;
		if (lane[1 + (cpu_rob_pkg_ROB_TAG_WIDTH + 242)]) begin
			entries_q[lane[(cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 4):(cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 1)]][1 + (cpu_rob_pkg_ROB_TAG_WIDTH + 329)] <= 1'b1;
			entries_q[lane[(cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 4):(cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 1)]][259-:32] <= lane[242-:32];
			entries_q[lane[(cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 4):(cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 1)]][210] <= lane[210];
			entries_q[lane[(cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 4):(cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 1)]][209-:32] <= lane[209-:32];
			entries_q[lane[(cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 4):(cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 1)]][177-:32] <= lane[177-:32];
			entries_q[lane[(cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 4):(cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 1)]][145] <= lane[145];
			entries_q[lane[(cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 4):(cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 1)]][144-:32] <= lane[144-:32];
			entries_q[lane[(cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 4):(cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 1)]][112-:32] <= lane[112-:32];
			entries_q[lane[(cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 4):(cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 1)]][80-:32] <= lane[80-:32];
			entries_q[lane[(cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 4):(cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 1)]][48-:4] <= lane[48-:4];
			entries_q[lane[(cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 4):(cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 1)]][44] <= lane[44];
			entries_q[lane[(cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 4):(cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 1)]][43-:12] <= lane[43-:12];
			entries_q[lane[(cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 4):(cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 1)]][31-:32] <= lane[31-:32];
		end
	endtask
	function automatic signed [4:0] sv2v_cast_6C04D_signed;
		input reg signed [4:0] inp;
		sv2v_cast_6C04D_signed = inp;
	endfunction
	function automatic signed [31:0] sv2v_cast_32_signed;
		input reg signed [31:0] inp;
		sv2v_cast_32_signed = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		empty_o = entry_count_q == 0;
		full_o = entry_count_q == sv2v_cast_6C04D_signed(cpu_rob_pkg_ROB_ENTRY_NUM);
		entry_count_o = entry_count_q;
		head_tag_o = (empty_o ? {cpu_rob_pkg_ROB_TAG_WIDTH {1'sb0}} : entries_q[head_index_q][cpu_rob_pkg_ROB_TAG_WIDTH + 329-:((cpu_rob_pkg_ROB_TAG_WIDTH + 329) >= 330 ? cpu_rob_pkg_ROB_TAG_WIDTH : 331 - (cpu_rob_pkg_ROB_TAG_WIDTH + 329))]);
		head_index_d = head_index_q;
		next_head_index_d = head_index_q + {{3 {1'b0}}, 1'b1};
		tail_index_d = tail_index_q;
		next_tail_index_d = tail_index_q + {{3 {1'b0}}, 1'b1};
		alloc_tag0_o = {slot_generation_q[tail_index_d] + {{7 {1'b0}}, 1'b1}, tail_index_d};
		alloc_tag1_o = {slot_generation_q[next_tail_index_d] + {{7 {1'b0}}, 1'b1}, next_tail_index_d};
		complete_accept_o = 2'b00;
		if (complete_i[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1)) - (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) - (1 + (cpu_rob_pkg_ROB_TAG_WIDTH + 242))) : ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + 0) - (1 + (cpu_rob_pkg_ROB_TAG_WIDTH + 242)))])
			complete_accept_o[0] = (entries_q[complete_i[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1)) - (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) - ((cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 4))) : ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + 0) + ((cpu_rob_pkg_ROB_TAG_WIDTH - 4) - (cpu_rob_pkg_ROB_TAG_WIDTH + 242))):(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1)) - (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) - ((cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 1))) : ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + 0) + ((cpu_rob_pkg_ROB_TAG_WIDTH - 1) - (cpu_rob_pkg_ROB_TAG_WIDTH + 242)))]][2 + (cpu_rob_pkg_ROB_TAG_WIDTH + 329)] && !entries_q[complete_i[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1)) - (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) - ((cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 4))) : ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + 0) + ((cpu_rob_pkg_ROB_TAG_WIDTH - 4) - (cpu_rob_pkg_ROB_TAG_WIDTH + 242))):(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1)) - (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) - ((cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 1))) : ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + 0) + ((cpu_rob_pkg_ROB_TAG_WIDTH - 1) - (cpu_rob_pkg_ROB_TAG_WIDTH + 242)))]][1 + (cpu_rob_pkg_ROB_TAG_WIDTH + 329)]) && (entries_q[complete_i[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1)) - (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) - ((cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 4))) : ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + 0) + ((cpu_rob_pkg_ROB_TAG_WIDTH - 4) - (cpu_rob_pkg_ROB_TAG_WIDTH + 242))):(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1)) - (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) - ((cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 1))) : ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + 0) + ((cpu_rob_pkg_ROB_TAG_WIDTH - 1) - (cpu_rob_pkg_ROB_TAG_WIDTH + 242)))]][cpu_rob_pkg_ROB_TAG_WIDTH + 329-:((cpu_rob_pkg_ROB_TAG_WIDTH + 329) >= 330 ? cpu_rob_pkg_ROB_TAG_WIDTH : 331 - (cpu_rob_pkg_ROB_TAG_WIDTH + 329))] == complete_i[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1)) - (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH + 242)) : ((((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + 0) - (cpu_rob_pkg_ROB_TAG_WIDTH + 242)) + ((cpu_rob_pkg_ROB_TAG_WIDTH + 242) >= 243 ? cpu_rob_pkg_ROB_TAG_WIDTH + 0 : 244 - (cpu_rob_pkg_ROB_TAG_WIDTH + 242))) - 1)-:((cpu_rob_pkg_ROB_TAG_WIDTH + 242) >= 243 ? cpu_rob_pkg_ROB_TAG_WIDTH + 0 : 244 - (cpu_rob_pkg_ROB_TAG_WIDTH + 242))]);
		if (complete_i[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1) - (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) - (1 + (cpu_rob_pkg_ROB_TAG_WIDTH + 242))) : -(1 + (cpu_rob_pkg_ROB_TAG_WIDTH + 242)))])
			complete_accept_o[1] = (entries_q[complete_i[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1) - (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) - ((cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 4))) : 0 + ((cpu_rob_pkg_ROB_TAG_WIDTH - 4) - (cpu_rob_pkg_ROB_TAG_WIDTH + 242))):(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1) - (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) - ((cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 1))) : 0 + ((cpu_rob_pkg_ROB_TAG_WIDTH - 1) - (cpu_rob_pkg_ROB_TAG_WIDTH + 242)))]][2 + (cpu_rob_pkg_ROB_TAG_WIDTH + 329)] && !entries_q[complete_i[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1) - (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) - ((cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 4))) : 0 + ((cpu_rob_pkg_ROB_TAG_WIDTH - 4) - (cpu_rob_pkg_ROB_TAG_WIDTH + 242))):(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1) - (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) - ((cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 1))) : 0 + ((cpu_rob_pkg_ROB_TAG_WIDTH - 1) - (cpu_rob_pkg_ROB_TAG_WIDTH + 242)))]][1 + (cpu_rob_pkg_ROB_TAG_WIDTH + 329)]) && (entries_q[complete_i[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1) - (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) - ((cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 4))) : 0 + ((cpu_rob_pkg_ROB_TAG_WIDTH - 4) - (cpu_rob_pkg_ROB_TAG_WIDTH + 242))):(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1) - (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) - ((cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 1))) : 0 + ((cpu_rob_pkg_ROB_TAG_WIDTH - 1) - (cpu_rob_pkg_ROB_TAG_WIDTH + 242)))]][cpu_rob_pkg_ROB_TAG_WIDTH + 329-:((cpu_rob_pkg_ROB_TAG_WIDTH + 329) >= 330 ? cpu_rob_pkg_ROB_TAG_WIDTH : 331 - (cpu_rob_pkg_ROB_TAG_WIDTH + 329))] == complete_i[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1) - (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH + 242)) : (((cpu_rob_pkg_ROB_TAG_WIDTH + 242) >= 243 ? cpu_rob_pkg_ROB_TAG_WIDTH + 0 : 244 - (cpu_rob_pkg_ROB_TAG_WIDTH + 242)) - (cpu_rob_pkg_ROB_TAG_WIDTH + 242)) - 1)-:((cpu_rob_pkg_ROB_TAG_WIDTH + 242) >= 243 ? cpu_rob_pkg_ROB_TAG_WIDTH + 0 : 244 - (cpu_rob_pkg_ROB_TAG_WIDTH + 242))]);
		recover_accept_o = 1'b0;
		if (recover_valid_i && !flush_i)
			recover_accept_o = entries_q[recover_tag_i[3:0]][2 + (cpu_rob_pkg_ROB_TAG_WIDTH + 329)] && (entries_q[recover_tag_i[3:0]][cpu_rob_pkg_ROB_TAG_WIDTH + 329-:((cpu_rob_pkg_ROB_TAG_WIDTH + 329) >= 330 ? cpu_rob_pkg_ROB_TAG_WIDTH : 331 - (cpu_rob_pkg_ROB_TAG_WIDTH + 329))] == recover_tag_i);
		recover_distance_d = recover_tag_i[3:0] - head_index_q;
		recover_keep_count_d = {1'b0, recover_distance_d} + sv2v_cast_6C04D_signed(1);
		if (recover_valid_i && recover_accept_o) begin
			if ((complete_i[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1)) - (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) - ((cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 4))) : ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + 0) + ((cpu_rob_pkg_ROB_TAG_WIDTH - 4) - (cpu_rob_pkg_ROB_TAG_WIDTH + 242))):(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1)) - (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) - ((cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 1))) : ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + 0) + ((cpu_rob_pkg_ROB_TAG_WIDTH - 1) - (cpu_rob_pkg_ROB_TAG_WIDTH + 242)))] - head_index_q) > recover_distance_d)
				complete_accept_o[0] = 1'b0;
			if ((complete_i[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1) - (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) - ((cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 4))) : 0 + ((cpu_rob_pkg_ROB_TAG_WIDTH - 4) - (cpu_rob_pkg_ROB_TAG_WIDTH + 242))):(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1) - (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) - ((cpu_rob_pkg_ROB_TAG_WIDTH + 242) - (cpu_rob_pkg_ROB_TAG_WIDTH - 1))) : 0 + ((cpu_rob_pkg_ROB_TAG_WIDTH - 1) - (cpu_rob_pkg_ROB_TAG_WIDTH + 242)))] - head_index_q) > recover_distance_d)
				complete_accept_o[1] = 1'b0;
		end
		retire_o = 1'sb0;
		retire_bundle_o = 1'sb0;
		if (((!recover_valid_i && (entry_count_q != 0)) && entries_q[head_index_d][2 + (cpu_rob_pkg_ROB_TAG_WIDTH + 329)]) && entries_q[head_index_d][1 + (cpu_rob_pkg_ROB_TAG_WIDTH + 329)]) begin
			retire_o[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 1)-:(((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 330 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 330 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329)) - 1)) >= ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 330 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329)) + 0) ? (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 1)) - ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) + 0)) + 1 : (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) + 0) - ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 1))) + 1)] = make_retire_lane(entries_q[head_index_d]);
			if ((((!retire_o[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 1)) - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 5) : (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 210)] && !retire_o[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 1)) - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 4) : (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 211)]) && (entry_count_q > 1)) && entries_q[next_head_index_d][2 + (cpu_rob_pkg_ROB_TAG_WIDTH + 329)]) && entries_q[next_head_index_d][1 + (cpu_rob_pkg_ROB_TAG_WIDTH + 329)])
				retire_o[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 1-:(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215))] = make_retire_lane(entries_q[next_head_index_d]);
		end
		retire_accept_o = 2'b00;
		if ((retire_capacity_i >= 2'd1) && retire_o[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 1)) - ((((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215) - (1 + (cpu_rob_pkg_ROB_TAG_WIDTH + 329))) : ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) + 0) - (1 + (cpu_rob_pkg_ROB_TAG_WIDTH + 329)))]) begin
			retire_accept_o[0] = 1'b1;
			if ((retire_capacity_i >= 2'd2) && retire_o[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 1) - ((((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215) - (1 + (cpu_rob_pkg_ROB_TAG_WIDTH + 329))) : -(1 + (cpu_rob_pkg_ROB_TAG_WIDTH + 329)))])
				retire_accept_o[1] = 1'b1;
		end
		retire_bundle_o[207] = retire_accept_o[0];
		retire_bundle_o[206-:32] = retire_o[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 1)) - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) - 114) : (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 298)-:32];
		retire_bundle_o[174-:32] = retire_o[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 1)) - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) - 82) : (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 266)-:32];
		retire_bundle_o[142] = retire_o[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 1)) - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) - 50) : (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 265)];
		retire_bundle_o[141-:5] = retire_o[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 1)) - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) - 49) : (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 260)-:5];
		retire_bundle_o[136-:32] = retire_o[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 1)) - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) - 44) : (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 228)-:32];
		retire_bundle_o[104] = retire_o[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 1)) - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 5) : (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 210)] || retire_o[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 1)) - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 4) : (((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 211)];
		retire_bundle_o[103] = retire_accept_o[1];
		retire_bundle_o[102-:32] = retire_o[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 1) - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) - 114) : -298)-:32];
		retire_bundle_o[70-:32] = retire_o[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 1) - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) - 82) : -266)-:32];
		retire_bundle_o[38] = retire_o[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 1) - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) - 50) : -265)];
		retire_bundle_o[37-:5] = retire_o[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 1) - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) - 49) : -260)-:5];
		retire_bundle_o[32-:32] = retire_o[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 1) - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) - 44) : -228)-:32];
		retire_bundle_o[0] = retire_o[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 1) - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 5) : -210)] || retire_o[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 329) >= 0 ? ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 216 : 1 - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 215)) - 1) - (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 102) + cpu_rob_pkg_PHY_REG_WIDTH) + cpu_rob_pkg_PHY_REG_WIDTH) + 4) : -211)];
		retire_count_d = 2'd0;
		if (retire_accept_o[0])
			retire_count_d = (retire_accept_o[1] ? 2'd2 : 2'd1);
		retire_fire_d = retire_count_d != 0;
		retire_terminal_d = retire_fire_d && (retire_bundle_o[104] || retire_bundle_o[0]);
		if (flush_i || retire_terminal_d)
			complete_accept_o = 2'b00;
		available_count_d = (cpu_rob_pkg_ROB_ENTRY_NUM - sv2v_cast_32_signed(entry_count_q)) + sv2v_cast_32_signed(retire_count_d);
		alloc_count_d = 2'd0;
		if (alloc_i[175] && alloc_ready_o[0])
			alloc_count_d = 2'd1;
		if (alloc_i[87] && alloc_ready_o[1])
			alloc_count_d = 2'd2;
		valid_entry_count_d = 0;
		begin : sv2v_autoblock_1
			reg signed [31:0] entry_i;
			for (entry_i = 0; entry_i < cpu_rob_pkg_ROB_ENTRY_NUM; entry_i = entry_i + 1)
				if (entries_q[entry_i][2 + (cpu_rob_pkg_ROB_TAG_WIDTH + 329)])
					valid_entry_count_d = valid_entry_count_d + 1;
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		alloc_ready_o = 2'b00;
		if ((!flush_i && !recover_valid_i) && !retire_terminal_d) begin
			alloc_ready_o[0] = available_count_d >= 1;
			alloc_ready_o[1] = available_count_d >= 2;
		end
	end
	function automatic [3:0] sv2v_cast_8B0E7;
		input reg [3:0] inp;
		sv2v_cast_8B0E7 = inp;
	endfunction
	function automatic signed [3:0] sv2v_cast_8B0E7_signed;
		input reg signed [3:0] inp;
		sv2v_cast_8B0E7_signed = inp;
	endfunction
	function automatic [4:0] sv2v_cast_6C04D;
		input reg [4:0] inp;
		sv2v_cast_6C04D = inp;
	endfunction
	always @(posedge clk)
		if (rst) begin
			head_index_q <= 1'sb0;
			tail_index_q <= 1'sb0;
			entry_count_q <= 1'sb0;
			begin : sv2v_autoblock_2
				reg signed [31:0] entry_i;
				for (entry_i = 0; entry_i < cpu_rob_pkg_ROB_ENTRY_NUM; entry_i = entry_i + 1)
					begin
						entries_q[entry_i] <= 1'sb0;
						slot_generation_q[entry_i] <= 1'sb0;
					end
			end
		end
		else if (flush_i) begin
			head_index_q <= head_index_q + sv2v_cast_8B0E7(retire_count_d);
			tail_index_q <= head_index_q + sv2v_cast_8B0E7(retire_count_d);
			entry_count_q <= 1'sb0;
			begin : sv2v_autoblock_3
				reg signed [31:0] entry_i;
				for (entry_i = 0; entry_i < cpu_rob_pkg_ROB_ENTRY_NUM; entry_i = entry_i + 1)
					entries_q[entry_i] <= 1'sb0;
			end
		end
		else if (recover_valid_i) begin
			if (recover_accept_o) begin
				if (complete_accept_o[0])
					write_completion(complete_i[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1)-:(((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1)) >= ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + 0) ? (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1)) - ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + 0)) + 1 : (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + 0) - ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1))) + 1)]);
				if (complete_accept_o[1])
					write_completion(complete_i[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1-:(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242))]);
				begin : sv2v_autoblock_4
					reg signed [31:0] entry_i;
					for (entry_i = 0; entry_i < cpu_rob_pkg_ROB_ENTRY_NUM; entry_i = entry_i + 1)
						if (entries_q[entry_i][2 + (cpu_rob_pkg_ROB_TAG_WIDTH + 329)] && ((sv2v_cast_8B0E7_signed(entry_i) - head_index_q) > recover_distance_d))
							entries_q[entry_i] <= 1'sb0;
				end
				tail_index_q <= recover_tag_i[3:0] + sv2v_cast_8B0E7_signed(1);
				entry_count_q <= recover_keep_count_d;
			end
		end
		else if (retire_terminal_d) begin
			head_index_q <= head_index_q + sv2v_cast_8B0E7(retire_count_d);
			tail_index_q <= head_index_q + sv2v_cast_8B0E7(retire_count_d);
			entry_count_q <= 1'sb0;
			begin : sv2v_autoblock_5
				reg signed [31:0] entry_i;
				for (entry_i = 0; entry_i < cpu_rob_pkg_ROB_ENTRY_NUM; entry_i = entry_i + 1)
					entries_q[entry_i] <= 1'sb0;
			end
		end
		else begin
			if (complete_accept_o[0])
				write_completion(complete_i[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1)-:(((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1)) >= ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + 0) ? (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1)) - ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + 0)) + 1 : (((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + 0) - ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) + ((((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1))) + 1)]);
			if (complete_accept_o[1])
				write_completion(complete_i[(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242)) - 1-:(((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242) >= 0 ? (1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 243 : 1 - ((1 + cpu_rob_pkg_ROB_TAG_WIDTH) + 242))]);
			if (retire_count_d >= 1)
				entries_q[head_index_d] <= 1'sb0;
			if (retire_count_d == 2)
				entries_q[next_head_index_d] <= 1'sb0;
			if (alloc_count_d >= 1)
				entries_q[tail_index_d] <= make_entry(alloc_i[175-:88], alloc_tag0_o);
			if (alloc_count_d == 2)
				entries_q[next_tail_index_d] <= make_entry(alloc_i[87-:88], alloc_tag1_o);
			if (alloc_count_d >= 1)
				slot_generation_q[tail_index_d] <= alloc_tag0_o[cpu_rob_pkg_ROB_TAG_WIDTH - 1:cpu_rob_pkg_ROB_INDEX_WIDTH];
			if (alloc_count_d == 2)
				slot_generation_q[next_tail_index_d] <= alloc_tag1_o[cpu_rob_pkg_ROB_TAG_WIDTH - 1:cpu_rob_pkg_ROB_INDEX_WIDTH];
			head_index_q <= head_index_q + sv2v_cast_8B0E7(retire_count_d);
			tail_index_q <= tail_index_q + sv2v_cast_8B0E7(alloc_count_d);
			entry_count_q <= (entry_count_q - sv2v_cast_6C04D(retire_count_d)) + sv2v_cast_6C04D(alloc_count_d);
		end
	initial _sv2v_0 = 0;
endmodule
module trap_ctrl (
	commit_valid_i,
	commit_pc_i,
	commit_next_pc_i,
	exc_valid_i,
	exc_cause_i,
	exc_tval_i,
	sys_mret_i,
	irq_pending_i,
	irq_cause_i,
	mtvec_i,
	mepc_i,
	trap_enter_o,
	trap_is_irq_o,
	trap_pc_o,
	trap_cause_o,
	trap_tval_o,
	mret_o,
	redirect_valid_o,
	redirect_pc_o,
	flush_o
);
	reg _sv2v_0;
	input wire commit_valid_i;
	input wire [31:0] commit_pc_i;
	input wire [31:0] commit_next_pc_i;
	input wire exc_valid_i;
	input wire [31:0] exc_cause_i;
	input wire [31:0] exc_tval_i;
	input wire sys_mret_i;
	input wire irq_pending_i;
	input wire [31:0] irq_cause_i;
	input wire [31:0] mtvec_i;
	input wire [31:0] mepc_i;
	output reg trap_enter_o;
	output reg trap_is_irq_o;
	output reg [31:0] trap_pc_o;
	output reg [31:0] trap_cause_o;
	output reg [31:0] trap_tval_o;
	output reg mret_o;
	output reg redirect_valid_o;
	output reg [31:0] redirect_pc_o;
	output reg flush_o;
	wire [31:0] mtvec_base;
	wire [1:0] mtvec_mode;
	assign mtvec_base = {mtvec_i[31:2], 2'b00};
	assign mtvec_mode = mtvec_i[1:0];
	always @(*) begin
		if (_sv2v_0)
			;
		trap_enter_o = 1'b0;
		trap_is_irq_o = 1'b0;
		trap_pc_o = 32'b00000000000000000000000000000000;
		trap_cause_o = 32'b00000000000000000000000000000000;
		trap_tval_o = 32'b00000000000000000000000000000000;
		mret_o = 1'b0;
		redirect_valid_o = 1'b0;
		redirect_pc_o = 32'b00000000000000000000000000000000;
		flush_o = 1'b0;
		if (commit_valid_i && exc_valid_i) begin
			trap_enter_o = 1'b1;
			trap_is_irq_o = 1'b0;
			trap_pc_o = commit_pc_i;
			trap_cause_o = exc_cause_i;
			trap_tval_o = exc_tval_i;
			redirect_valid_o = 1'b1;
			redirect_pc_o = mtvec_base;
			flush_o = 1'b1;
		end
		else if (commit_valid_i && sys_mret_i) begin
			mret_o = 1'b1;
			redirect_valid_o = 1'b1;
			redirect_pc_o = mepc_i;
			flush_o = 1'b1;
		end
		else if (commit_valid_i && irq_pending_i) begin
			trap_enter_o = 1'b1;
			trap_is_irq_o = 1'b1;
			trap_pc_o = commit_next_pc_i;
			trap_cause_o = irq_cause_i;
			trap_tval_o = 32'b00000000000000000000000000000000;
			redirect_valid_o = 1'b1;
			if (mtvec_mode == 2'b01)
				redirect_pc_o = mtvec_base + {irq_cause_i[29:0], 2'b00};
			else
				redirect_pc_o = mtvec_base;
			flush_o = 1'b1;
		end
	end
	initial _sv2v_0 = 0;
endmodule
module wbu (
	wb_rd_i,
	wb_rd_valid_i,
	wb_alu_result_i,
	wb_dram_rdata_i,
	wb_mmio_rdata_prev_i,
	wb_mul_result_i,
	wb_div_result_i,
	wb_pc_plus4_i,
	wb_csr_result_i,
	wb_sel_i,
	mem_wb_valid_i,
	mem_size_i,
	mem_unsigned_i,
	reg_rd_addr_o,
	reg_rd_wen_o,
	reg_rd_wdata_o
);
	reg _sv2v_0;
	input wire [4:0] wb_rd_i;
	input wire wb_rd_valid_i;
	input wire [31:0] wb_alu_result_i;
	input wire [31:0] wb_dram_rdata_i;
	input wire [31:0] wb_mmio_rdata_prev_i;
	input wire [31:0] wb_mul_result_i;
	input wire [31:0] wb_div_result_i;
	input wire [31:0] wb_pc_plus4_i;
	input wire [31:0] wb_csr_result_i;
	input wire [2:0] wb_sel_i;
	input wire mem_wb_valid_i;
	input wire [1:0] mem_size_i;
	input wire mem_unsigned_i;
	output wire [4:0] reg_rd_addr_o;
	output wire reg_rd_wen_o;
	output wire [31:0] reg_rd_wdata_o;
	reg [31:0] wb_data;
	reg [31:0] load_result_w;
	wire [1:0] addr_offset;
	wire dram_load_hit;
	reg [7:0] byte_sel;
	wire [15:0] half_sel;
	wire [31:0] sb_ext;
	wire [31:0] sh_ext;
	localparam [13:0] DRAM_REGION = 14'h2004;
	assign addr_offset = wb_alu_result_i[1:0];
	assign dram_load_hit = wb_alu_result_i[31:18] == DRAM_REGION;
	assign half_sel = (addr_offset[1] ? (dram_load_hit ? wb_dram_rdata_i[31:16] : wb_mmio_rdata_prev_i[31:16]) : (dram_load_hit ? wb_dram_rdata_i[15:0] : wb_mmio_rdata_prev_i[15:0]));
	assign sb_ext = (mem_unsigned_i ? {24'b000000000000000000000000, byte_sel} : {{24 {byte_sel[7]}}, byte_sel});
	assign sh_ext = (mem_unsigned_i ? {16'b0000000000000000, half_sel} : {{16 {half_sel[15]}}, half_sel});
	always @(*) begin
		if (_sv2v_0)
			;
		case (addr_offset)
			2'b00: byte_sel = (dram_load_hit ? wb_dram_rdata_i[7:0] : wb_mmio_rdata_prev_i[7:0]);
			2'b01: byte_sel = (dram_load_hit ? wb_dram_rdata_i[15:8] : wb_mmio_rdata_prev_i[15:8]);
			2'b10: byte_sel = (dram_load_hit ? wb_dram_rdata_i[23:16] : wb_mmio_rdata_prev_i[23:16]);
			2'b11: byte_sel = (dram_load_hit ? wb_dram_rdata_i[31:24] : wb_mmio_rdata_prev_i[31:24]);
			default: byte_sel = 1'sb0;
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		(* full_case, parallel_case *)
		case (mem_size_i)
			2'b00: load_result_w = sb_ext;
			2'b01: load_result_w = sh_ext;
			2'b10: load_result_w = (dram_load_hit ? wb_dram_rdata_i : wb_mmio_rdata_prev_i);
			default: load_result_w = (dram_load_hit ? wb_dram_rdata_i : wb_mmio_rdata_prev_i);
		endcase
	end
	always @(*)
		case (wb_sel_i)
			3'b000: wb_data = wb_alu_result_i;
			3'b001: wb_data = load_result_w;
			3'b010: wb_data = wb_pc_plus4_i;
			3'b011: wb_data = wb_mul_result_i;
			3'b100: wb_data = wb_div_result_i;
			3'b101: wb_data = wb_csr_result_i;
			default: wb_data = wb_alu_result_i;
		endcase
	assign reg_rd_addr_o = wb_rd_i;
	assign reg_rd_wen_o = wb_rd_valid_i & mem_wb_valid_i;
	assign reg_rd_wdata_o = wb_data;
	initial _sv2v_0 = 0;
endmodule
module myCPU (
	cpu_clk,
	cpu_rst,
	pc,
	inst,
	pc_next,
	inst_next,
	perip_addr,
	perip_wen,
	perip_be,
	perip_wdata,
	perip_rdata,
	dram_req_valid,
	dram_req_addr,
	dram_req_write,
	dram_req_wdata,
	dram_req_be,
	dram_req_ready,
	dram_rsp_valid,
	dram_rsp_rdata,
	irq_soft_i,
	irq_timer_i,
	irq_ext_i
);
	input cpu_clk;
	input cpu_rst;
	output wire [31:0] pc;
	input [31:0] inst;
	output wire [31:0] pc_next;
	input [31:0] inst_next;
	output wire [31:0] perip_addr;
	output wire perip_wen;
	output wire [3:0] perip_be;
	output wire [31:0] perip_wdata;
	input [31:0] perip_rdata;
	output wire dram_req_valid;
	output wire [31:0] dram_req_addr;
	output wire dram_req_write;
	output wire [31:0] dram_req_wdata;
	output wire [3:0] dram_req_be;
	input dram_req_ready;
	input dram_rsp_valid;
	input [31:0] dram_rsp_rdata;
	input irq_soft_i;
	input irq_timer_i;
	input irq_ext_i;
	wire [31:0] pc_curr;
	assign pc = pc_curr;
	assign pc_next = pc_curr + 32'd4;
	wire [125:0] if_data;
	wire [125:0] if_data_lane1;
	wire [125:0] if_id_data;
	wire if_id_valid;
	wire [1:0] if_local_pht_state;
	wire [1:0] if_global_pht_state;
	wire [1:0] if_chooser_state;
	wire [7:0] if_local_pht_idx;
	wire [7:0] if_global_pht_idx;
	wire [7:0] if_chooser_idx;
	wire [1:0] if_lane1_local_pht_state;
	wire [1:0] if_lane1_global_pht_state;
	wire [1:0] if_lane1_chooser_state;
	wire [7:0] if_lane1_local_pht_idx;
	wire [7:0] if_lane1_global_pht_idx;
	wire [7:0] if_lane1_chooser_idx;
	localparam signed [31:0] cpu_rob_pkg_ROB_GENERATION_WIDTH = 8;
	localparam signed [31:0] cpu_rob_pkg_ROB_ENTRY_NUM = 16;
	localparam signed [31:0] cpu_rob_pkg_ROB_INDEX_WIDTH = 4;
	localparam signed [31:0] cpu_rob_pkg_ROB_TAG_WIDTH = cpu_rob_pkg_ROB_INDEX_WIDTH + cpu_rob_pkg_ROB_GENERATION_WIDTH;
	wire [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 253:0] id_ex_data;
	wire [105:0] id_ex_ctrl;
	wire [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 253:0] id_data;
	wire [105:0] id_ctrl;
	wire id_ex_valid;
	wire [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 367:0] ex1_data;
	wire [100:0] ex1_ctrl;
	wire [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 367:0] ex1_ex2_data;
	wire [100:0] ex1_ex2_ctrl;
	wire ex1_ex2_valid;
	wire [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 503:0] ex_data;
	wire [92:0] ex_ctrl;
	wire ex2_fast_bypass_valid;
	wire [31:0] ex2_fast_bypass_value;
	wire [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 503:0] ex_mem_data;
	wire [92:0] ex_mem_ctrl;
	wire ex_mem_valid;
	wire [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 306:0] mem_wb_data;
	wire [(64 + cpu_rob_pkg_ROB_TAG_WIDTH) + 306:0] mem_data;
	wire [80:0] mem_wb_ctrl;
	wire [80:0] mem_ctrl;
	wire mem_wb_valid;
	wire pc_hold;
	wire if_id_flush;
	wire mem_allowin;
	wire ex2_allowin;
	wire ex1_allowin;
	wire if_id_fetch_ready;
	wire ex2_result_valid;
	wire ex1_result_valid;
	wire mem_result_valid;
	wire mem_result_forward_valid;
	wire mem_result_fire;
	wire mem_wb_ready;
	wire id_allowin;
	wire id_issue_valid;
	wire bp_pred_taken;
	wire [31:0] bp_pred_target;
	wire bp_lane1_pred_taken;
	wire [31:0] bp_lane1_pred_target;
	wire if_pred_taken;
	wire if_lane0_pred_taken;
	wire if_lane1_pred_taken;
	wire if_lane1_valid;
	wire if_id_pred_taken;
	wire [31:0] if_pred_target;
	wire bp_l1_valid;
	wire [31:0] bp_l1_pc;
	wire bp_l1_pred_taken;
	wire [31:0] bp_l1_pred_target;
	wire [1:0] bp_l1_local_pht_state;
	wire [1:0] bp_l1_global_pht_state;
	wire [1:0] bp_l1_chooser_state;
	wire [7:0] bp_l1_local_pht_idx;
	wire [7:0] bp_l1_global_pht_idx;
	wire [7:0] bp_l1_chooser_idx;
	wire bp_l1_lane1_valid;
	wire [31:0] bp_l1_lane1_pc;
	wire bp_l1_lane1_pred_taken;
	wire [31:0] bp_l1_lane1_pred_target;
	wire [1:0] bp_l1_lane1_local_pht_state;
	wire [1:0] bp_l1_lane1_global_pht_state;
	wire [1:0] bp_l1_lane1_chooser_state;
	wire [7:0] bp_l1_lane1_local_pht_idx;
	wire [7:0] bp_l1_lane1_global_pht_idx;
	wire [7:0] bp_l1_lane1_chooser_idx;
	wire bp_l1_redirect_valid;
	wire [31:0] bp_l1_redirect_target;
	wire pc_redirect_valid;
	wire [31:0] pc_redirect_target;
	wire mem_stall_w;
	wire lsu_stall_w;
	wire mem_perip_wen;
	wire dcache_load_hit;
	wire dcache_load_miss;
	wire dcache_store_hit;
	wire dcache_store_miss;
	wire dcache_refill_wait;
	wire early_dcache_probe_hit;
	wire [31:0] early_dcache_probe_rdata;
	wire [31:0] early_dcache_probe_addr;
	(* keep = "true", max_fanout = "16" *) wire [31:0] id_ex_early_load_addr;
	wire id_ex_early_load_addr_valid;
	wire early_dcache_probe_valid;
	wire early_dcache_probe_safe;
	wire early_dcache_probe_candidate;
	wire early_dcache_probe_blocked_dependency;
	(* keep = "true" *) wire early_store_valid_q;
	(* keep = "true" *) wire [31:0] early_store_addr_q;
	(* keep = "true" *) wire [31:0] early_store_wdata_q;
	(* keep = "true" *) wire [3:0] early_store_be_q;
	wire if_stall_w;
	wire raw_stall_id_ex;
	wire raw_stall_id_ex_load;
	wire raw_stall_id_ex_mul;
	wire raw_stall_id_ex_div;
	wire raw_stall_id_ex_csr;
	wire raw_stall_id_ex_other;
	wire raw_stall_ex1_ex2_load;
	wire [4:0] wb_rd_addr;
	wire wb_rd_wen;
	wire [31:0] wb_rd_wdata;
	wire rob_dispatch_ready;
	wire [cpu_rob_pkg_ROB_TAG_WIDTH - 1:0] rob_alloc_tag0;
	wire gpr_commit0_wen;
	wire [4:0] gpr_commit0_rd;
	wire [31:0] gpr_commit0_wdata;
	wire gpr_commit1_wen;
	wire [4:0] gpr_commit1_rd;
	wire [31:0] gpr_commit1_wdata;
	wire gpr_irq_bridge_wen;
	wire [4:0] gpr_irq_bridge_rd;
	wire [31:0] gpr_irq_bridge_wdata;
	wire [1:0] rob_retire_count;
	wire [207:0] retire_bundle;
	wire [31:0] reg_rdata1;
	wire [31:0] reg_rdata2;
	wire [4:0] shadow_ex_mem_rd;
	wire shadow_ex_mem_rd_valid;
	wire [4:0] shadow_mem_wb_rd;
	wire shadow_mem_wb_rd_valid;
	wire mem_mispredict;
	wire [31:0] mem_recovery_pc;
	assign mem_result_fire = mem_result_valid && mem_wb_ready;
	wire trap_flush;
	assign mem_mispredict = ((mem_result_fire && (ex_mem_ctrl[89] || ex_mem_ctrl[87])) && ex_mem_data[204]) && !trap_flush;
	assign mem_recovery_pc = ex_mem_data[203-:32];
	wire mul_stall;
	wire div_stall;
	wire redirect_valid;
	wire [31:0] redirect_target;
	wire trap_redirect_valid;
	wire [31:0] trap_redirect_pc;
	cpu_redirect_ctrl u_cpu_redirect_ctrl(
		.trap_redirect_valid_i(trap_redirect_valid),
		.trap_redirect_pc_i(trap_redirect_pc),
		.trap_flush_i(trap_flush),
		.mem_mispredict_i(mem_mispredict),
		.mem_recovery_pc_i(mem_recovery_pc),
		.front_redirect_valid_i(bp_l1_redirect_valid),
		.front_redirect_target_i(bp_l1_redirect_target),
		.redirect_valid_o(redirect_valid),
		.redirect_target_o(redirect_target),
		.pc_redirect_valid_o(pc_redirect_valid),
		.pc_redirect_target_o(pc_redirect_target)
	);
	wire commit_en;
	wire mem_wb_commit_pending;
	assign commit_en = mem_wb_commit_pending;
	assign mem_wb_ready = 1'b1;
	assign lsu_stall_w = mem_stall_w;
	wire [31:0] csr_rdata_bypass;
	wire csr_illegal_raw;
	wire trap_kill_younger;
	wire trap_is_irq;
	wire [1:0] current_priv;
	cpu_privileged_ctrl u_cpu_privileged_ctrl(
		.clk_i(cpu_clk),
		.rst_i(cpu_rst),
		.ex1_ex2_valid_i(ex1_ex2_valid),
		.ex1_ex2_data_i(ex1_ex2_data),
		.ex1_ex2_ctrl_i(ex1_ex2_ctrl),
		.ex_mem_valid_i(ex_mem_valid),
		.ex_mem_data_i(ex_mem_data),
		.ex_mem_ctrl_i(ex_mem_ctrl),
		.mem_wb_valid_i(mem_wb_valid),
		.mem_wb_data_i(mem_wb_data),
		.mem_wb_ctrl_i(mem_wb_ctrl),
		.wb_complete_valid_i(commit_en),
		.retire_count_i(rob_retire_count),
		.irq_soft_i(irq_soft_i),
		.irq_timer_i(irq_timer_i),
		.irq_ext_i(irq_ext_i),
		.csr_rdata_o(csr_rdata_bypass),
		.csr_illegal_o(csr_illegal_raw),
		.current_priv_o(current_priv),
		.trap_kill_younger_o(trap_kill_younger),
		.trap_is_irq_o(trap_is_irq),
		.trap_redirect_valid_o(trap_redirect_valid),
		.trap_redirect_pc_o(trap_redirect_pc),
		.trap_flush_o(trap_flush)
	);
	cpu_retire_ctrl u_cpu_retire_ctrl(
		.clk_i(cpu_clk),
		.rst_i(cpu_rst),
		.id_issue_valid_i(id_issue_valid),
		.ex1_allowin_i(ex1_allowin),
		.id_data_i(id_data),
		.id_ctrl_i(id_ctrl),
		.redirect_valid_i(redirect_valid),
		.trap_flush_i(trap_flush),
		.wb_complete_valid_i(commit_en),
		.wb_data_i(mem_wb_data),
		.wb_ctrl_i(mem_wb_ctrl),
		.wb_rd_wen_i(wb_rd_wen),
		.wb_rd_i(wb_rd_addr),
		.wb_rd_wdata_i(wb_rd_wdata),
		.recover_valid_i(mem_mispredict),
		.recover_tag_i(ex_mem_data[cpu_rob_pkg_ROB_TAG_WIDTH + 503-:((cpu_rob_pkg_ROB_TAG_WIDTH + 503) >= 504 ? cpu_rob_pkg_ROB_TAG_WIDTH + 0 : 505 - (cpu_rob_pkg_ROB_TAG_WIDTH + 503))]),
		.trap_is_irq_i(trap_is_irq),
		.dispatch_ready_o(rob_dispatch_ready),
		.dispatch_tag_o(rob_alloc_tag0),
		.gpr_commit0_wen_o(gpr_commit0_wen),
		.gpr_commit0_rd_o(gpr_commit0_rd),
		.gpr_commit0_wdata_o(gpr_commit0_wdata),
		.gpr_commit1_wen_o(gpr_commit1_wen),
		.gpr_commit1_rd_o(gpr_commit1_rd),
		.gpr_commit1_wdata_o(gpr_commit1_wdata),
		.gpr_irq_bridge_wen_o(gpr_irq_bridge_wen),
		.gpr_irq_bridge_rd_o(gpr_irq_bridge_rd),
		.gpr_irq_bridge_wdata_o(gpr_irq_bridge_wdata),
		.retire_count_o(rob_retire_count),
		.external_retire_o(retire_bundle)
	);
	pc_reg u_pc_reg(
		.clk(cpu_clk),
		.rst(cpu_rst),
		.stall_i(pc_hold),
		.redirect_valid_i(pc_redirect_valid),
		.redirect_target_i(pc_redirect_target),
		.if_pred_taken_i(if_pred_taken),
		.if_pred_target_i(if_pred_target),
		.if_sequential_step_i(32'd8),
		.pc_curr_o(pc_curr)
	);
	if_stage u_if_stage(
		.pc_from_reg_i(pc_curr),
		.if_irom_data_i(inst),
		.if_irom_data_lane1_i(inst_next),
		.bp_pred_taken_i(bp_pred_taken),
		.bp_pred_target_i(bp_pred_target),
		.bp_lane1_pred_taken_i(bp_lane1_pred_taken),
		.bp_lane1_pred_target_i(bp_lane1_pred_target),
		.if_local_pht_state_i(if_local_pht_state),
		.if_global_pht_state_i(if_global_pht_state),
		.if_chooser_state_i(if_chooser_state),
		.if_local_pht_idx_i(if_local_pht_idx),
		.if_global_pht_idx_i(if_global_pht_idx),
		.if_chooser_idx_i(if_chooser_idx),
		.if_lane1_local_pht_state_i(if_lane1_local_pht_state),
		.if_lane1_global_pht_state_i(if_lane1_global_pht_state),
		.if_lane1_chooser_state_i(if_lane1_chooser_state),
		.if_lane1_local_pht_idx_i(if_lane1_local_pht_idx),
		.if_lane1_global_pht_idx_i(if_lane1_global_pht_idx),
		.if_lane1_chooser_idx_i(if_lane1_chooser_idx),
		.if_group_pred_taken_o(if_pred_taken),
		.if_pred_target_o(if_pred_target),
		.if_lane0_pred_taken_o(if_lane0_pred_taken),
		.if_lane1_pred_taken_o(if_lane1_pred_taken),
		.if_lane1_valid_o(if_lane1_valid),
		.if_data_o(if_data),
		.if_data_lane1_o(if_data_lane1)
	);
	if_id_reg u_if_id_reg(
		.clk(cpu_clk),
		.rst(cpu_rst),
		.consume_i(id_allowin),
		.flush_i(if_id_flush),
		.if_data_i(if_data),
		.if_pred_taken_i(if_lane0_pred_taken),
		.if_lane1_valid_i(if_lane1_valid),
		.if_data_lane1_i(if_data_lane1),
		.if_lane1_pred_taken_i(if_lane1_pred_taken),
		.l1_lane0_valid_i(bp_l1_valid),
		.l1_lane0_pc_i(bp_l1_pc),
		.l1_lane0_pred_taken_i(bp_l1_pred_taken),
		.l1_lane0_pred_target_i(bp_l1_pred_target),
		.l1_lane0_local_state_i(bp_l1_local_pht_state),
		.l1_lane0_global_state_i(bp_l1_global_pht_state),
		.l1_lane0_chooser_state_i(bp_l1_chooser_state),
		.l1_lane0_local_idx_i(bp_l1_local_pht_idx),
		.l1_lane0_global_idx_i(bp_l1_global_pht_idx),
		.l1_lane0_chooser_idx_i(bp_l1_chooser_idx),
		.l1_lane1_valid_i(bp_l1_lane1_valid),
		.l1_lane1_pc_i(bp_l1_lane1_pc),
		.l1_lane1_pred_taken_i(bp_l1_lane1_pred_taken),
		.l1_lane1_pred_target_i(bp_l1_lane1_pred_target),
		.l1_lane1_local_state_i(bp_l1_lane1_local_pht_state),
		.l1_lane1_global_state_i(bp_l1_lane1_global_pht_state),
		.l1_lane1_chooser_state_i(bp_l1_lane1_chooser_state),
		.l1_lane1_local_idx_i(bp_l1_lane1_local_pht_idx),
		.l1_lane1_global_idx_i(bp_l1_lane1_global_pht_idx),
		.l1_lane1_chooser_idx_i(bp_l1_lane1_chooser_idx),
		.fetch_ready_o(if_id_fetch_ready),
		.if_pred_taken_o(if_id_pred_taken),
		.if_id_valid_o(if_id_valid),
		.if_id_data_o(if_id_data),
		.front_redirect_valid_o(bp_l1_redirect_valid),
		.front_redirect_target_o(bp_l1_redirect_target)
	);
	id_stage u_id(
		.data_i(if_id_data),
		.reg_rdata1_i(reg_rdata1),
		.reg_rdata2_i(reg_rdata2),
		.if_id_pred_taken_i(if_id_pred_taken),
		.if_id_pred_target_i(if_id_data[61-:32]),
		.rob_tag_i(rob_alloc_tag0),
		.id_data_o(id_data),
		.id_ctrl_o(id_ctrl),
		.current_priv_i(current_priv),
		.if_id_valid_i(if_id_valid),
		.ex1_ready_i(ex1_allowin),
		.dispatch_ready_i(rob_dispatch_ready),
		.id_ex_valid_i(id_ex_valid),
		.id_ex_rd_i(id_ex_data[211-:5]),
		.id_ex_rd_valid_i(id_ex_ctrl[101]),
		.id_ex_load_i(id_ex_ctrl[104]),
		.id_ex_mul_i(id_ex_ctrl[80]),
		.id_ex_div_i(id_ex_ctrl[76]),
		.id_ex_csr_i(id_ex_ctrl[73]),
		.ex1_ex2_valid_i(ex1_ex2_valid),
		.ex1_ex2_rd_i(ex1_ex2_data[367-:5]),
		.ex1_ex2_rd_valid_i(ex1_ex2_ctrl[96]),
		.ex1_ex2_load_i(ex1_ex2_ctrl[99]),
		.ex1_ex2_mul_i(ex1_ex2_ctrl[79]),
		.ex1_ex2_div_i(ex1_ex2_ctrl[75]),
		.ex1_ex2_csr_i(ex1_ex2_ctrl[72]),
		.ex1_ex2_load_bypassable_i(ex2_allowin && ex2_result_valid),
		.ex_mem_valid_i(ex_mem_valid),
		.ex_mem_rd_i(ex_mem_data[503-:5]),
		.ex_mem_rd_valid_i(ex_mem_ctrl[88]),
		.ex_mem_load_i(ex_mem_ctrl[91]),
		.ex_mem_load_bypassable_i(ex_mem_data[302] || mem_result_forward_valid),
		.allowin_o(id_allowin),
		.issue_valid_o(id_issue_valid),
		.raw_stall_o(raw_stall_id_ex),
		.raw_stall_load_o(raw_stall_id_ex_load),
		.raw_stall_mul_o(raw_stall_id_ex_mul),
		.raw_stall_div_o(raw_stall_id_ex_div),
		.raw_stall_csr_o(raw_stall_id_ex_csr),
		.raw_stall_other_o(raw_stall_id_ex_other),
		.raw_stall_ex1_ex2_load_o(raw_stall_ex1_ex2_load)
	);
	id_ex_reg u_id_ex_reg(
		.clk(cpu_clk),
		.rst(cpu_rst),
		.ex1_allowin_i(ex1_allowin),
		.redirect_i(redirect_valid),
		.trap_flush_i(trap_flush),
		.valid_i(id_issue_valid),
		.wb_wen_i(wb_rd_wen),
		.wb_rd_i(wb_rd_addr),
		.wb_wdata_i(wb_rd_wdata),
		.id_data_i(id_data),
		.id_ctrl_i(id_ctrl),
		.valid_o(id_ex_valid),
		.id_ex_data_o(id_ex_data),
		.id_ex_ctrl_o(id_ex_ctrl),
		.early_load_addr_o(id_ex_early_load_addr),
		.early_load_addr_valid_o(id_ex_early_load_addr_valid)
	);
	ex1_stage u_ex1_stage(
		.valid_i(id_ex_valid),
		.data_i(id_ex_data),
		.ctrl_i(id_ex_ctrl),
		.fwd_ex2_data_i(ex_data),
		.fwd_ex2_ctrl_i(ex_ctrl),
		.fwd_ex2_valid_i(ex1_ex2_valid),
		.fwd_ex2_bypass_valid_i(ex2_fast_bypass_valid),
		.fwd_ex2_bypass_value_i(ex2_fast_bypass_value),
		.fwd_ex_mem_data_i(ex_mem_data),
		.fwd_ex_mem_ctrl_i(ex_mem_ctrl),
		.fwd_ex_mem_valid_i(ex_mem_valid),
		.fwd_ex_mem_result_valid_i(mem_result_forward_valid),
		.fwd_ex_mem_load_rdata_i(mem_data[237-:32]),
		.fwd_ex_mem_load_addr_offset_i(ex_mem_data[336-:2]),
		.fwd_mem_wb_rd_i(mem_wb_data[306-:5]),
		.fwd_mem_wb_rd_valid_i(mem_wb_ctrl[80]),
		.fwd_mem_wb_valid_i(mem_wb_valid),
		.wb_wdata_i(wb_rd_wdata),
		.early_load_hit_i(early_dcache_probe_hit),
		.early_load_rdata_i(early_dcache_probe_rdata),
		.early_load_addr_i(early_dcache_probe_addr),
		.early_load_probe_safe_i(early_dcache_probe_safe),
		.fwd_ex2_lsu_base_i(ex1_ex2_data[266-:32]),
		.fwd_ex2_lsu_offset_i(ex1_ex2_data[234-:32]),
		.early_store_valid_i(early_store_valid_q),
		.early_store_addr_i(early_store_addr_q),
		.early_store_wdata_i(early_store_wdata_q),
		.early_store_be_i(early_store_be_q),
		.ex2_allowin_i(ex2_allowin),
		.allowin_o(ex1_allowin),
		.result_valid_o(ex1_result_valid),
		.data_o(ex1_data),
		.ctrl_o(ex1_ctrl)
	);
	ex1_ex2_reg u_ex1_ex2_reg(
		.clk(cpu_clk),
		.rst(cpu_rst),
		.ex2_allowin_i(ex2_allowin),
		.redirect_i(redirect_valid),
		.trap_flush_i(trap_flush),
		.valid_i(ex1_result_valid),
		.data_i(ex1_data),
		.ctrl_i(ex1_ctrl),
		.valid_o(ex1_ex2_valid),
		.data_o(ex1_ex2_data),
		.ctrl_o(ex1_ex2_ctrl)
	);
	ex2_stage u_ex2_stage(
		.clk(cpu_clk),
		.rst(cpu_rst),
		.flush_i(redirect_valid),
		.data_i(ex1_ex2_data),
		.ctrl_i(ex1_ex2_ctrl),
		.valid_i(ex1_ex2_valid),
		.csr_rdata_i(csr_rdata_bypass),
		.csr_illegal_i(csr_illegal_raw),
		.fast_bypass_valid_o(ex2_fast_bypass_valid),
		.fast_bypass_value_o(ex2_fast_bypass_value),
		.downstream_allowin_i(mem_allowin),
		.allowin_o(ex2_allowin),
		.result_valid_o(ex2_result_valid),
		.mul_stall_o(mul_stall),
		.div_stall_o(div_stall),
		.data_o(ex_data),
		.ctrl_o(ex_ctrl)
	);
	ex_mem_reg u_ex_mem_reg(
		.clk(cpu_clk),
		.rst(cpu_rst),
		.ex2_allowin_i(mem_allowin),
		.redirect_i(redirect_valid),
		.trap_flush_i(trap_flush),
		.valid_i(ex2_result_valid),
		.data_i(ex_data),
		.ctrl_i(ex_ctrl),
		.valid_o(ex_mem_valid),
		.data_o(ex_mem_data),
		.ctrl_o(ex_mem_ctrl),
		.shadow_ex_mem_rd_o(shadow_ex_mem_rd),
		.shadow_ex_mem_rd_valid_o(shadow_ex_mem_rd_valid)
	);
	mem_stage u_mem(
		.clk(cpu_clk),
		.rst(cpu_rst),
		.ex_mem_valid_i(ex_mem_valid),
		.request_enable_i(!trap_kill_younger),
		.store_enable_i(!trap_kill_younger),
		.downstream_ready_i(mem_wb_ready),
		.early_probe_valid_i(early_dcache_probe_valid),
		.early_probe_addr_i(early_dcache_probe_addr),
		.early_probe_hit_o(early_dcache_probe_hit),
		.early_probe_rdata_o(early_dcache_probe_rdata),
		.data_i(ex_mem_data),
		.ctrl_i(ex_mem_ctrl),
		.data_o(mem_data),
		.ctrl_o(mem_ctrl),
		.result_valid_o(mem_result_valid),
		.result_forward_valid_o(mem_result_forward_valid),
		.perip_addr_o(perip_addr),
		.perip_wdata_o(perip_wdata),
		.perip_wen_o(mem_perip_wen),
		.perip_wea_o(perip_be),
		.perip_rdata_i(perip_rdata),
		.dram_req_valid_o(dram_req_valid),
		.dram_req_addr_o(dram_req_addr),
		.dram_req_write_o(dram_req_write),
		.dram_req_wdata_o(dram_req_wdata),
		.dram_req_be_o(dram_req_be),
		.dram_req_ready_i(dram_req_ready),
		.dram_rsp_valid_i(dram_rsp_valid),
		.dram_rsp_rdata_i(dram_rsp_rdata),
		.dcache_load_hit_o(dcache_load_hit),
		.dcache_load_miss_o(dcache_load_miss),
		.dcache_store_hit_o(dcache_store_hit),
		.dcache_store_miss_o(dcache_store_miss),
		.dcache_refill_wait_o(dcache_refill_wait),
		.mem_stall_o(mem_stall_w),
		.allowin_o(mem_allowin)
	);
	assign perip_wen = mem_perip_wen;
	cpu_early_dcache_ctrl u_cpu_early_dcache_ctrl(
		.clk_i(cpu_clk),
		.rst_i(cpu_rst),
		.redirect_valid_i(redirect_valid),
		.trap_flush_i(trap_flush),
		.mem_allowin_i(mem_allowin),
		.ex2_result_valid_i(ex2_result_valid),
		.ex_data_i(ex_data),
		.ex_ctrl_i(ex_ctrl),
		.id_ex_valid_i(id_ex_valid),
		.id_ex_data_i(id_ex_data),
		.id_ex_ctrl_i(id_ex_ctrl),
		.id_ex_early_load_addr_i(id_ex_early_load_addr),
		.id_ex_early_load_addr_valid_i(id_ex_early_load_addr_valid),
		.ex1_ex2_valid_i(ex1_ex2_valid),
		.ex1_ex2_data_i(ex1_ex2_data),
		.ex1_ex2_ctrl_i(ex1_ex2_ctrl),
		.ex2_bypass_valid_i(ex2_fast_bypass_valid),
		.ex2_bypass_value_i(ex2_fast_bypass_value),
		.ex_mem_valid_i(ex_mem_valid),
		.ex_mem_data_i(ex_mem_data),
		.ex_mem_ctrl_i(ex_mem_ctrl),
		.wb_wen_i(wb_rd_wen),
		.wb_rd_i(wb_rd_addr),
		.wb_wdata_i(wb_rd_wdata),
		.early_probe_safe_o(early_dcache_probe_safe),
		.early_probe_candidate_o(early_dcache_probe_candidate),
		.early_probe_blocked_dependency_o(early_dcache_probe_blocked_dependency),
		.early_probe_valid_o(early_dcache_probe_valid),
		.early_probe_addr_o(early_dcache_probe_addr),
		.early_store_valid_o(early_store_valid_q),
		.early_store_addr_o(early_store_addr_q),
		.early_store_wdata_o(early_store_wdata_q),
		.early_store_be_o(early_store_be_q)
	);
	mem_wb_reg u_mem_wb_reg(
		.clk(cpu_clk),
		.rst(cpu_rst),
		.ex2_allowin_i(mem_wb_ready),
		.redirect_i(redirect_valid),
		.trap_flush_i(trap_flush),
		.consume_i(commit_en),
		.valid_i(mem_result_valid),
		.valid_o(mem_wb_valid),
		.commit_pending_o(mem_wb_commit_pending),
		.data_i(mem_data),
		.ctrl_i(mem_ctrl),
		.data_o(mem_wb_data),
		.ctrl_o(mem_wb_ctrl),
		.shadow_mem_wb_rd_o(shadow_mem_wb_rd),
		.shadow_mem_wb_rd_valid_o(shadow_mem_wb_rd_valid)
	);
	wbu u_wbu(
		.wb_rd_i(mem_wb_data[306-:5]),
		.wb_rd_valid_i(mem_wb_ctrl[80]),
		.wb_alu_result_i(mem_wb_data[301-:32]),
		.wb_dram_rdata_i(mem_wb_data[237-:32]),
		.wb_mmio_rdata_prev_i(mem_wb_data[269-:32]),
		.wb_mul_result_i(mem_wb_data[205-:32]),
		.wb_div_result_i(mem_wb_data[173-:32]),
		.wb_pc_plus4_i(mem_wb_data[141-:32]),
		.wb_csr_result_i(mem_wb_data[63-:32]),
		.wb_sel_i(mem_wb_ctrl[79-:3]),
		.mem_unsigned_i(mem_wb_ctrl[71]),
		.mem_size_i(mem_wb_ctrl[70-:2]),
		.mem_wb_valid_i(commit_en && !mem_wb_ctrl[64]),
		.reg_rd_addr_o(wb_rd_addr),
		.reg_rd_wen_o(wb_rd_wen),
		.reg_rd_wdata_o(wb_rd_wdata)
	);
	regfile u_regfile(
		.clk(cpu_clk),
		.reg_rd0_wen(gpr_commit0_wen),
		.reg_rd0_addr(gpr_commit0_rd),
		.reg_rd0_wdata(gpr_commit0_wdata),
		.reg_rd1_wen(gpr_commit1_wen),
		.reg_rd1_addr(gpr_commit1_rd),
		.reg_rd1_wdata(gpr_commit1_wdata),
		.reg_rd2_wen(gpr_irq_bridge_wen),
		.reg_rd2_addr(gpr_irq_bridge_rd),
		.reg_rd2_wdata(gpr_irq_bridge_wdata),
		.reg_rs1_addr(id_data[221-:5]),
		.reg_rs2_addr(id_data[216-:5]),
		.reg_rs1_rdata(reg_rdata1),
		.reg_rs2_rdata(reg_rdata2)
	);
	branch_predictor u_bp(
		.clk(cpu_clk),
		.rst(cpu_rst),
		.if_pc_i(pc_curr),
		.pred_taken_o(bp_pred_taken),
		.pred_target_o(bp_pred_target),
		.if_lane1_pc_i(pc_curr + 32'd4),
		.lane1_pred_taken_o(bp_lane1_pred_taken),
		.lane1_pred_target_o(bp_lane1_pred_target),
		.l1_valid_o(bp_l1_valid),
		.l1_pc_o(bp_l1_pc),
		.l1_pred_taken_o(bp_l1_pred_taken),
		.l1_pred_target_o(bp_l1_pred_target),
		.l1_local_pht_state_o(bp_l1_local_pht_state),
		.l1_global_pht_state_o(bp_l1_global_pht_state),
		.l1_chooser_state_o(bp_l1_chooser_state),
		.l1_local_pht_idx_o(bp_l1_local_pht_idx),
		.l1_global_pht_idx_o(bp_l1_global_pht_idx),
		.l1_chooser_idx_o(bp_l1_chooser_idx),
		.l1_lane1_valid_o(bp_l1_lane1_valid),
		.l1_lane1_pc_o(bp_l1_lane1_pc),
		.l1_lane1_pred_taken_o(bp_l1_lane1_pred_taken),
		.l1_lane1_pred_target_o(bp_l1_lane1_pred_target),
		.l1_lane1_local_pht_state_o(bp_l1_lane1_local_pht_state),
		.l1_lane1_global_pht_state_o(bp_l1_lane1_global_pht_state),
		.l1_lane1_chooser_state_o(bp_l1_lane1_chooser_state),
		.l1_lane1_local_pht_idx_o(bp_l1_lane1_local_pht_idx),
		.l1_lane1_global_pht_idx_o(bp_l1_lane1_global_pht_idx),
		.l1_lane1_chooser_idx_o(bp_l1_lane1_chooser_idx),
		.mem_pc_i(ex_mem_data[64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503)-:((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503)) >= (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 504)) ? ((64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503)) - (32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 504))) + 1 : ((32 + (cpu_rob_pkg_ROB_TAG_WIDTH + 504)) - (64 + (cpu_rob_pkg_ROB_TAG_WIDTH + 503))) + 1)]),
		.mem_is_branch_i((mem_result_fire && (ex_mem_ctrl[89] || ex_mem_ctrl[87])) && !trap_flush),
		.mem_is_jump_i(ex_mem_ctrl[87]),
		.mem_actual_taken_i(ex_mem_data[237]),
		.mem_actual_target_i(ex_mem_data[236-:32]),
		.if_local_pht_state_o(if_local_pht_state),
		.if_global_pht_state_o(if_global_pht_state),
		.if_chooser_state_o(if_chooser_state),
		.if_local_pht_idx_o(if_local_pht_idx),
		.if_global_pht_idx_o(if_global_pht_idx),
		.if_chooser_idx_o(if_chooser_idx),
		.if_lane1_local_pht_state_o(if_lane1_local_pht_state),
		.if_lane1_global_pht_state_o(if_lane1_global_pht_state),
		.if_lane1_chooser_state_o(if_lane1_chooser_state),
		.if_lane1_local_pht_idx_o(if_lane1_local_pht_idx),
		.if_lane1_global_pht_idx_o(if_lane1_global_pht_idx),
		.if_lane1_chooser_idx_o(if_lane1_chooser_idx),
		.mem_old_local_pht_state_i(ex_mem_data[105-:2]),
		.mem_old_global_pht_state_i(ex_mem_data[103-:2]),
		.mem_old_chooser_state_i(ex_mem_data[101-:2]),
		.mem_old_local_pht_idx_i(ex_mem_data[99-:8]),
		.mem_old_global_pht_idx_i(ex_mem_data[91-:8]),
		.mem_old_chooser_idx_i(ex_mem_data[83-:8])
	);
	assign if_stall_w = 1'b0;
	assign pc_hold = !if_id_fetch_ready && !pc_redirect_valid;
	assign if_id_flush = redirect_valid || trap_flush;
	cpu_verification_monitor u_cpu_verification_monitor(
		.clk_i(cpu_clk),
		.rst_i(cpu_rst),
		.retire_i(retire_bundle),
		.commit_valid_i(commit_en),
		.mem_result_fire_i(mem_result_fire),
		.ex_mem_data_i(ex_mem_data),
		.ex_mem_ctrl_i(ex_mem_ctrl),
		.trap_flush_i(trap_flush),
		.lsu_stall_i(lsu_stall_w),
		.mul_stall_i(mul_stall),
		.div_stall_i(div_stall),
		.mem_mispredict_i(mem_mispredict),
		.if_id_valid_i(if_id_valid),
		.ex1_allowin_i(ex1_allowin),
		.raw_stall_id_ex_i(raw_stall_id_ex),
		.raw_stall_id_ex_load_i(raw_stall_id_ex_load),
		.raw_stall_id_ex_mul_i(raw_stall_id_ex_mul),
		.raw_stall_id_ex_div_i(raw_stall_id_ex_div),
		.raw_stall_id_ex_csr_i(raw_stall_id_ex_csr),
		.raw_stall_id_ex_other_i(raw_stall_id_ex_other),
		.raw_stall_ex1_ex2_load_i(raw_stall_ex1_ex2_load),
		.dcache_load_hit_i(dcache_load_hit),
		.dcache_load_miss_i(dcache_load_miss),
		.dcache_store_hit_i(dcache_store_hit),
		.dcache_store_miss_i(dcache_store_miss),
		.dcache_refill_wait_i(dcache_refill_wait),
		.early_probe_candidate_i(early_dcache_probe_candidate),
		.early_probe_blocked_i(early_dcache_probe_blocked_dependency),
		.early_probe_hit_i(early_dcache_probe_hit),
		.trap_kill_younger_i(trap_kill_younger),
		.dram_req_valid_i(dram_req_valid),
		.dram_req_write_i(dram_req_write),
		.perip_wen_i(perip_wen)
	);
endmodule