module myCPU(
    input cpu_clk,
    input cpu_rst,
    
    output [31:0] irom_addr,
    input  [31:0] irom_data,
    output [31:0] perip_addr,
    output        perip_wen,
    output [1:0]  perip_mask,
    output [31:0] perip_wdata,
    input  [31:0] perip_rdata
);

// ============================================================
// 鎺у埗淇�?�彿锛堟潵锟?? control 妯�?�潡�???
// ============================================================
logic [1:0] fwd_a, fwd_b;        // 鏁版嵁鍓嶏拷?锟斤�??锟芥�?
logic pc_hold;                    // PC 鏆傚�?
logic if_id_hold, id_ex_hold, ex_mem_hold;
logic if_id_flush, id_ex_flush, mem_wb_flush;

// ============================================================
// IF 闃舵淇″彿
// ============================================================
logic [31:0] pc_curr;
logic [31:0] pc_target_w;
logic        pc_sel_w;            // 1 = 璺宠�?/鍒嗘�?

logic [31:0] if_pc;
logic [31:0] if_instr;

logic [31:0] if_id_pc;
logic [31:0] if_id_instr;

// ============================================================
// ID 闃舵淇″彿锛坕d_stage 杈撳�? �??? id_ex_reg 杈撳叆绔級
// ============================================================
logic [31:0] id_pc;
logic [31:0] id_instr;
logic [4:0]  id_rs1,   id_rs2,   id_rd;
logic [31:0] id_imm;
logic        id_exec,  id_load,  id_store, id_branch;
logic        id_rd_valid;
logic        id_jump,  id_jump_base_rs1;
logic        id_mem_unsigned;
logic [1:0]  id_mem_size;
logic [2:0]  id_br_type;
logic [3:0]  id_alu_op;
logic        id_alu_rs1_sel, id_alu_rs2_sel;
logic [1:0]  id_wb_sel;

// ============================================================
// ID/EX 瀵勫瓨鍣ㄨ緭鍑猴紙锟?? EX 闃舵杈撳叆�???
// ============================================================
logic [31:0] id_ex_pc,   id_ex_instr;
logic [4:0]  id_ex_rs1,  id_ex_rs2,   id_ex_rd;
logic [31:0] id_ex_imm;
logic        id_ex_exec, id_ex_load,  id_ex_store, id_ex_branch;
logic        id_ex_rd_valid;
logic        id_ex_jump, id_ex_jump_base_rs1;
logic        id_ex_mem_unsigned;
logic [1:0]  id_ex_mem_size;
logic [2:0]  id_ex_br_type;
logic [3:0]  id_ex_alu_op;
logic [1:0]  id_ex_wb_sel;
logic [31:0] id_ex_rs1_val, id_ex_rs2_val;
logic        id_ex_alu_rs1_sel, id_ex_alu_rs2_sel;

// ============================================================
// EX 闃舵淇″彿锛坋x_stage 杈撳嚭锟??
// ============================================================
logic [31:0] ex_pc,   ex_instr;
logic [4:0]  ex_rd;
logic [31:0] ex_imm;
logic        ex_exec,  ex_load,   ex_store,  ex_branch;
logic        ex_rd_valid;
logic        ex_jump,  ex_jump_base_rs1;
logic        ex_mem_unsigned;
logic [1:0]  ex_mem_size;
logic [2:0]  ex_br_type;
logic [3:0]  ex_alu_op;
logic [1:0]  ex_wb_sel;
logic [31:0] ex_alu_rs1,   ex_alu_rs2;
logic [31:0] ex_rs2_val;       // Store 浣跨�?
logic [31:0] ex_fwd_rs1_val;   // 鍓嶏�??锟藉悗锟?? rs1 鍊硷紙鐢ㄤ簬鍒嗘敮鏃犵鍙锋瘮杈冿級
logic [31:0] ex_alu_result;
logic        ex_alu_zero;

// ============================================================
// EX/MEM 瀵勫瓨鍣ㄨ緭鍑猴紙锟?? MEM 闃舵杈撳叆�???
// ============================================================
logic [31:0] ex_mem_pc,   ex_mem_instr;
logic [31:0] ex_mem_alu_result;
logic [31:0] ex_mem_rs2_val;
logic [31:0] ex_mem_fwd_rs1;   // 鍓嶏�??锟藉悗锟?? rs1 鍊硷紙鐢ㄤ簬鍒嗘敮鏃犵鍙锋瘮杈冿級
logic [4:0]  ex_mem_rd;
logic [31:0] ex_mem_imm;
logic        ex_mem_exec, ex_mem_load, ex_mem_store, ex_mem_branch;
logic        ex_mem_rd_valid;
logic        ex_mem_jump, ex_mem_jump_base_rs1;
logic        ex_mem_mem_unsigned;
logic [1:0]  ex_mem_mem_size;
logic [2:0]  ex_mem_br_type;
logic [3:0]  ex_mem_alu_op;
logic [1:0]  ex_mem_wb_sel;

// ============================================================
// MEM 闃舵淇″彿锛坢em_stage 杈撳嚭锟??
// ============================================================
logic [31:0] mem_result_w;        // Load 鏁版�?
logic        mem_stall_w;         // LSU 鍋滈】璇锋眰
logic        mem_addr_exc_w;      // 鍦板潃寮傚父鏍囧�?

// ============================================================
// MEM/WB 瀵勫瓨鍣ㄨ緭鍑猴紙锟?? WBU 杈撳叆锟??
// ============================================================
logic [31:0] mem_wb_pc;
logic [31:0] mem_wb_instr;
logic [4:0]  mem_wb_rd;
logic        mem_wb_rd_valid;
logic [31:0] mem_wb_alu_result;
logic [31:0] mem_wb_mem_result;
logic [31:0] mem_wb_pc_plus4;
logic [1:0]  mem_wb_wb_sel;
logic        mem_wb_load;

// ============================================================
// WBU 杈撳嚭锛堚啋 瀵勫瓨鍣ㄥ爢�???
// ============================================================
logic [4:0]  wb_rd_addr;
logic        wb_rd_wen;
logic [31:0] wb_rd_wdata;

// ============================================================
// 瀵勫瓨鍣ㄥ爢璇荤锟??
// ============================================================
logic [31:0] reg_rdata1, reg_rdata2;

// ============================================================
// 鍒嗘�?/璺宠浆鐩爣鍦板潃璁＄畻锛堝�? EX/MEM 绾у垽鏂槸鍚﹁烦杞�?
// ============================================================
// 浣跨�? ex_mem 绾у垽鏂紙ALU 宸茶绠�?畬姣曪級
// Branch_Taken锛氬垎鏀疄闄呰烦锟?? or 璺宠浆鎸囦护鍙戠�?
logic branch_taken_w;

// 鍒嗘敮鏉′欢鍒ゆ柇锛欰LU 瀵瑰垎鏀寚浠ゆ墽锟?? SUB(rs1-rs2)
// 棰勫厛鎻愬彇鍏抽敭浣嶏紝瑙勯�? iverilog always_comb bit-select 闄愬�?
wire        br_result_msb  = ex_mem_alu_result[31];    // SUB 绗﹀彿锟??
wire        br_result_zero = (ex_mem_alu_result == 32'b0); // BEQ/BNE 鍒ゆ�?
// BLTU/BGEU 鏃犵鍙锋瘮杈冿細rs1_us < rs2_us
// 浣跨�? ex_mem_fwd_rs1锛堝墠閫掑悗�??? rs1锛夊�? ex_mem_rs2_val 鍋氭棤绗�?彿姣旇緝
// 娉ㄦ剰锛氬垎�?殑 alu_rs2_sel=0锛屾墍锟?? ex_rs2_val_i 灏辨槸鍓嶏拷?锟藉悗锟?? rs2 �???
// �??? ex_mem_rs2_val 淇濆瓨鐨勫氨�??? ex_rs2_val_o = ex_rs2_val_i锛堣�? ex_stage�???
wire        br_result_ltu  = ($unsigned(ex_mem_fwd_rs1) < $unsigned(ex_mem_rs2_val)); // rs1 < rs2 (unsigned)

assign pc_sel_w = branch_taken_w;

always_comb begin
    branch_taken_w = 1'b0;
    if (ex_jump) begin
        branch_taken_w = 1'b1;                              // JAL / JALR 鏃犳潯浠惰烦�???
    end else if (ex_branch) begin
        case (ex_br_type)
            3'b000: branch_taken_w = br_result_zero;        // BEQ锛歳s1 == rs2
            3'b001: branch_taken_w = !br_result_zero;       // BNE锛歳s1 != rs2
            3'b100: branch_taken_w = br_result_msb;         // BLT 鏈夌鍙凤細result[31]=1 �??? rs1 < rs2
            3'b101: branch_taken_w = !br_result_msb;        // BGE 鏈夌鍙凤細rs1 >= rs2
            3'b110: branch_taken_w = br_result_ltu;         // BLTU 鏃犵鍙凤細rs1 < rs2
            3'b111: branch_taken_w = !br_result_ltu;        // BGEU 鏃犵鍙凤細rs1 >= rs2
            default: branch_taken_w = 1'b0;
        endcase
    end
end
// 璺宠浆鐩爣鍦板潃璁＄畻�???
//   JAL/JALR锛欰LU 宸茶绠�?ソ锛圥C+imm �??? rs1+imm锛夛紝鏀惧湪 ex_mem_alu_result
//   Branch  锛氱洰锟?? = PC + imm锛圓LU 鍋氱殑锟?? rs1-rs2 鐢ㄤ簬鏉′欢鍒ゆ柇锟??
wire [31:0] branch_target = ex_mem_pc + ex_mem_imm;
assign pc_target_w = ex_mem_jump ? ex_mem_alu_result : branch_target;

// ============================================================
// 鏁版嵁鍓嶏拷?锟斤細EX 闃舵�? rs1/rs2 瀹為檯浣跨敤�???
// ============================================================
// wb_rd_wdata 鏉ヨ�? WBU锛圡EM/WB 绾у啓鍥炴暟鎹級
// ex_mem_alu_result 鏉ヨ�? EX/MEM �???
logic [31:0] fwd_rs1_val, fwd_rs2_val;

always_comb begin
    case (fwd_a)
        2'b10:   fwd_rs1_val = ex_mem_alu_result; // EX/MEM 鍓嶏�??锟斤紙鏇磋繎鐨勬暟鎹紭鍏堬�?
        2'b01:   fwd_rs1_val = wb_rd_wdata;        // MEM/WB 鍓嶏�???
        default: fwd_rs1_val = id_ex_rs1_val;      // 浣跨敤�?�勫瓨鍣ㄥ爢璇诲嚭锟??
    endcase
    case (fwd_b)
        2'b10:   fwd_rs2_val = ex_mem_alu_result;
        2'b01:   fwd_rs2_val = wb_rd_wdata;
        default: fwd_rs2_val = id_ex_rs2_val;
    endcase
end

// ============================================================
// 妯�?�潡渚嬪�?
// ============================================================

// --- PC 瀵勫瓨锟?? ---
pc_reg u_pc_reg(
    .clk        (cpu_clk),
    .rst        (cpu_rst),
    .stall_i    (pc_hold),
    .pc_sel_i   (pc_sel_w),
    .pc_target_i(pc_target_w),
    .pc_curr_o  (pc_curr)
);

// --- IF 鍙栨寚闃舵 ---
if_stage u_if_stage(
    .pc_from_reg_i  (pc_curr),
    .if_pc_o        (if_pc),
    .if_irom_addr_o (irom_addr),
    .if_irom_data_i (irom_data),
    .if_instr_o     (if_instr)
);

// --- IF/ID 娴佹按绾垮瘎瀛樺�? ---
if_id_reg u_if_id_reg(
    .clk          (cpu_clk),
    .rst          (cpu_rst),
    .stall_i      (if_id_hold),
    .flush_i      (if_id_flush),
    .if_pc_i      (if_pc),
    .if_id_pc_o   (if_id_pc),
    .if_instr_i   (if_instr),
    .if_id_instr_o(if_id_instr)
);

// --- ID 璇戠爜闃舵 ---
id_stage u_id_stage(
    .id_pc_i            (if_id_pc),
    .id_instr_i         (if_id_instr),
    .id_pc_o            (id_pc),
    .id_instr_o         (id_instr),
    .id_rs1_o           (id_rs1),
    .id_rs2_o           (id_rs2),
    .id_rd_o            (id_rd),
    .id_imm_o           (id_imm),
    .id_exec_o          (id_exec),
    .id_load_o          (id_load),
    .id_store_o         (id_store),
    .id_branch_o        (id_branch),
    .id_rd_valid_o      (id_rd_valid),
    .id_jump_o          (id_jump),
    .id_jump_base_rs1_o (id_jump_base_rs1),
    .id_mem_unsigned_o  (id_mem_unsigned),
    .id_mem_size_o      (id_mem_size),
    .id_br_type_o       (id_br_type),
    .id_alu_op_o        (id_alu_op),
    .id_wb_sel_o        (id_wb_sel),
    .id_alu_rs1_sel_o   (id_alu_rs1_sel),
    .id_alu_rs2_sel_o   (id_alu_rs2_sel)
);

// --- ID/EX 娴佹按绾垮瘎瀛樺�? ---
id_ex_reg u_id_ex_reg(
    .clk                    (cpu_clk),
    .rst                    (cpu_rst),
    .stall_i                (id_ex_hold),
    .flush_i                (id_ex_flush),
    .id_ex_pc_i             (id_pc),
    .id_ex_instr_i          (id_instr),
    .id_ex_rs1_i            (id_rs1),
    .id_ex_rs2_i            (id_rs2),
    .id_ex_rd_i             (id_rd),
    .id_ex_imm_i            (id_imm),
    .id_ex_exec_i           (id_exec),
    .id_ex_load_i           (id_load),
    .id_ex_store_i          (id_store),
    .id_ex_branch_i         (id_branch),
    .id_ex_rd_valid_i       (id_rd_valid),
    .id_ex_jump_i           (id_jump),
    .id_ex_jump_base_rs1_i  (id_jump_base_rs1),
    .id_ex_mem_unsigned_i   (id_mem_unsigned),
    .id_ex_mem_size_i       (id_mem_size),
    .id_ex_br_type_i        (id_br_type),
    .id_ex_alu_op_i         (id_alu_op),
    .id_ex_wb_sel_i         (id_wb_sel),
    .id_ex_rs1_val_i        (reg_rdata1),
    .id_ex_rs2_val_i        (reg_rdata2),
    .id_ex_alu_rs1_sel_i    (id_alu_rs1_sel),
    .id_ex_alu_rs2_sel_i    (id_alu_rs2_sel),

    .id_ex_pc_o             (id_ex_pc),
    .id_ex_instr_o          (id_ex_instr),
    .id_ex_rs1_o            (id_ex_rs1),
    .id_ex_rs2_o            (id_ex_rs2),
    .id_ex_rd_o             (id_ex_rd),
    .id_ex_imm_o            (id_ex_imm),
    .id_ex_exec_o           (id_ex_exec),
    .id_ex_load_o           (id_ex_load),
    .id_ex_store_o          (id_ex_store),
    .id_ex_branch_o         (id_ex_branch),
    .id_ex_rd_valid_o       (id_ex_rd_valid),
    .id_ex_jump_o           (id_ex_jump),
    .id_ex_jump_base_rs1_o  (id_ex_jump_base_rs1),
    .id_ex_mem_unsigned_o   (id_ex_mem_unsigned),
    .id_ex_mem_size_o       (id_ex_mem_size),
    .id_ex_br_type_o        (id_ex_br_type),
    .id_ex_alu_op_o         (id_ex_alu_op),
    .id_ex_wb_sel_o         (id_ex_wb_sel),
    .id_ex_rs1_val_o        (id_ex_rs1_val),
    .id_ex_rs2_val_o        (id_ex_rs2_val),
    .id_ex_alu_rs1_sel_o    (id_ex_alu_rs1_sel),
    .id_ex_alu_rs2_sel_o    (id_ex_alu_rs2_sel)
);

// --- EX 鎵ц闃舵�? ---
ex_stage u_ex_stage(
    .ex_pc_i            (id_ex_pc),
    .ex_instr_i         (id_ex_instr),
    .ex_rs1_i           (id_ex_rs1),
    .ex_rs2_i           (id_ex_rs2),
    .ex_rd_i            (id_ex_rd),
    .ex_imm_i           (id_ex_imm),
    .ex_exec_i          (id_ex_exec),
    .ex_load_i          (id_ex_load),
    .ex_store_i         (id_ex_store),
    .ex_branch_i        (id_ex_branch),
    .ex_rd_valid_i      (id_ex_rd_valid),
    .ex_jump_i          (id_ex_jump),
    .ex_jump_base_rs1_i (id_ex_jump_base_rs1),
    .ex_mem_unsigned_i  (id_ex_mem_unsigned),
    .ex_mem_size_i      (id_ex_mem_size),
    .ex_br_type_i       (id_ex_br_type),
    .ex_alu_op_i        (id_ex_alu_op),
    .ex_wb_sel_i        (id_ex_wb_sel),
    .ex_alu_rs1_sel_i   (id_ex_alu_rs1_sel),
    .ex_alu_rs2_sel_i   (id_ex_alu_rs2_sel),
    // 鍓嶏�??锟藉悗锟?? rs1/rs2 瀹為檯锟??
    .ex_rs1_val_i       (fwd_rs1_val),
    .ex_rs2_val_i       (fwd_rs2_val),

    .ex_pc_o            (ex_pc),
    .ex_instr_o         (ex_instr),
    .ex_rd_o            (ex_rd),
    .ex_imm_o           (ex_imm),
    .ex_exec_o          (ex_exec),
    .ex_load_o          (ex_load),
    .ex_store_o         (ex_store),
    .ex_branch_o        (ex_branch),
    .ex_rd_valid_o      (ex_rd_valid),
    .ex_jump_o          (ex_jump),
    .ex_jump_base_rs1_o (ex_jump_base_rs1),
    .ex_mem_unsigned_o  (ex_mem_unsigned),
    .ex_mem_size_o      (ex_mem_size),
    .ex_br_type_o       (ex_br_type),
    .ex_alu_op_o        (ex_alu_op),
    .ex_wb_sel_o        (ex_wb_sel),
    .ex_alu_rs1_o       (ex_alu_rs1),
    .ex_alu_rs2_o       (ex_alu_rs2),
    .ex_rs2_val_o       (ex_rs2_val),
    .ex_fwd_rs1_val_o   (ex_fwd_rs1_val),
    .ex_alu_result_o    (ex_alu_result),
    .ex_alu_zero_o      (ex_alu_zero)
);

// --- EX/MEM 娴佹按绾垮瘎瀛樺�? ---
ex_mem_reg u_ex_mem_reg(
    .clk                    (cpu_clk),
    .rst                    (cpu_rst),
    .stall_i                (ex_mem_hold),
    .flush_i                (1'b0),          // EX/MEM 涓嶉渶锟?? flush锛堝垎鏀湪 MEM 绾у垽鏂�?
    .ex_mem_pc_i            (ex_pc),
    .ex_mem_instr_i         (ex_instr),
    .ex_mem_alu_result_i    (ex_alu_result),
    .ex_mem_rs2_val_i       (ex_rs2_val),
    .ex_mem_fwd_rs1_i       (ex_fwd_rs1_val),
    .ex_mem_rd_i            (ex_rd),
    .ex_mem_imm_i           (ex_imm),
    .ex_mem_exec_i          (ex_exec),
    .ex_mem_load_i          (ex_load),
    .ex_mem_store_i         (ex_store),
    .ex_mem_branch_i        (ex_branch),
    .ex_mem_rd_valid_i      (ex_rd_valid),
    .ex_mem_jump_i          (ex_jump),
    .ex_mem_jump_base_rs1_i (ex_jump_base_rs1),
    .ex_mem_mem_unsigned_i  (ex_mem_unsigned),
    .ex_mem_mem_size_i      (ex_mem_size),
    .ex_mem_br_type_i       (ex_br_type),
    .ex_mem_alu_op_i        (ex_alu_op),
    .ex_mem_wb_sel_o_i      (ex_wb_sel),

    .ex_mem_pc_o            (ex_mem_pc),
    .ex_mem_instr_o         (ex_mem_instr),
    .ex_mem_alu_result_o    (ex_mem_alu_result),
    .ex_mem_rs2_val_o       (ex_mem_rs2_val),
    .ex_mem_fwd_rs1_o       (ex_mem_fwd_rs1),
    .ex_mem_rd_o            (ex_mem_rd),
    .ex_mem_imm_o           (ex_mem_imm),
    .ex_mem_exec_o          (ex_mem_exec),
    .ex_mem_load_o          (ex_mem_load),
    .ex_mem_store_o         (ex_mem_store),
    .ex_mem_branch_o        (ex_mem_branch),
    .ex_mem_rd_valid_o      (ex_mem_rd_valid),
    .ex_mem_jump_o          (ex_mem_jump),
    .ex_mem_jump_base_rs1_o (ex_mem_jump_base_rs1),
    .ex_mem_mem_unsigned_o  (ex_mem_mem_unsigned),
    .ex_mem_mem_size_o      (ex_mem_mem_size),
    .ex_mem_br_type_o       (ex_mem_br_type),
    .ex_mem_alu_op_o        (ex_mem_alu_op),
    .ex_mem_wb_sel_o        (ex_mem_wb_sel)
);

// --- MEM 璁垮瓨闃舵 ---
mem_stage u_mem_stage(
    .clk            (cpu_clk),
    .rst            (cpu_rst),
    .mem_pc_i       (ex_mem_pc),
    .mem_instr_i    (ex_mem_instr),
    .alu_result_i   (ex_mem_alu_result),
    .mem_rs2_val_i  (ex_mem_rs2_val),
    .mem_rd_i       (ex_mem_rd),
    .mem_imm_i      (ex_mem_imm),
    .mem_exec_i     (ex_mem_exec),
    .mem_load_i     (ex_mem_load),
    .mem_store_i    (ex_mem_store),
    .mem_branch_i   (ex_mem_branch),
    .mem_rd_valid_i (ex_mem_rd_valid),
    .mem_unsigned_i (ex_mem_mem_unsigned),
    .mem_size_i     (ex_mem_mem_size),
    .mem_read_i     (ex_mem_load),
    .mem_write_i    (ex_mem_store),

    .perip_addr_o   (perip_addr),
    .perip_wdata_o  (perip_wdata),
    .perip_wen_o    (perip_wen),
    .perip_mask_o   (perip_mask),
    .perip_rdata_i  (perip_rdata),

    .mem_result_o   (mem_result_w),
    .addr_exception_o (mem_addr_exc_w),
    .mem_stall_o    (mem_stall_w)
);

// --- MEM/WB 娴佹按绾垮瘎瀛樺�? ---
mem_wb_reg u_mem_wb_reg(
    .clk                (cpu_clk),
    .rst                (cpu_rst),
    .stall_i            (mem_stall_w),
    .flush_i            (mem_wb_flush),
    .mem_wb_pc_i        (ex_mem_pc),
    .mem_wb_instr_i     (ex_mem_instr),
    .mem_wb_rd_i        (ex_mem_rd),
    .mem_wb_rd_valid_i  (ex_mem_rd_valid),
    .mem_wb_alu_result_i(ex_mem_alu_result),
    .mem_wb_mem_result_i(mem_result_w),
    .mem_wb_pc_plus4_i  (ex_mem_pc + 32'd4),
    .mem_wb_wb_sel_i    (ex_mem_wb_sel),
    .mem_wb_load_i      (ex_mem_load),

    .mem_wb_pc_o        (mem_wb_pc),
    .mem_wb_instr_o     (mem_wb_instr),
    .mem_wb_rd_o        (mem_wb_rd),
    .mem_wb_rd_valid_o  (mem_wb_rd_valid),
    .mem_wb_alu_result_o(mem_wb_alu_result),
    .mem_wb_mem_result_o(mem_wb_mem_result),
    .mem_wb_pc_plus4_o  (mem_wb_pc_plus4),
    .mem_wb_wb_sel_o    (mem_wb_wb_sel),
    .mem_wb_load_o      (mem_wb_load)
);

// --- WBU 鍐欏洖鍗曞厓 ---
wbu u_wbu(
    .wb_rd_i         (mem_wb_rd),
    .wb_rd_valid_i   (mem_wb_rd_valid),
    .wb_alu_result_i (mem_wb_alu_result),
    .wb_mem_result_i (mem_wb_mem_result),
    .wb_pc_plus4_i   (mem_wb_pc_plus4),
    .wb_sel_i        (mem_wb_wb_sel),

    .reg_rd_addr_o   (wb_rd_addr),
    .reg_rd_wen_o    (wb_rd_wen),
    .reg_rd_wdata_o  (wb_rd_wdata)
);

// --- 瀵勫瓨鍣ㄥ爢 ---
regfile u_regfile(
    .clk           (cpu_clk),
    .reg_rd_wen    (wb_rd_wen),
    .reg_rd_addr   (wb_rd_addr),
    .reg_rs1_addr  (id_rs1),
    .reg_rs2_addr  (id_rs2),
    .reg_rd_wdata  (wb_rd_wdata),
    .reg_rs1_rdata (reg_rdata1),
    .reg_rs2_rdata (reg_rdata2)
);

// --- 娴佹按绾挎帶鍒跺櫒锛堝啋闄╂锟?? + 鏁版嵁鍓嶏拷?锟斤�?---
control u_control(
    // IF/ID 绾у瘎瀛樺櫒婧愭搷浣滄暟锛堢敤�??? load-use 鍐掗櫓锟??娴嬶�?
    .IF_ID_rs1      (id_rs1),
    .IF_ID_rs2      (id_rs2),
    // ID/EX �???
    .ID_EX_rs1      (id_ex_rs1),
    .ID_EX_rs2      (id_ex_rs2),
    .ID_EX_rd       (id_ex_rd),
    // EX/MEM �???
    .EX_MEM_rd      (ex_mem_rd),
    // MEM/WB �???
    .MEM_WB_rd      (mem_wb_rd),

    .ID_EX_MemRead  (id_ex_load),
    .EX_MEM_RegWrite(ex_mem_rd_valid),
    .MEM_WB_RegWrite(mem_wb_rd_valid),
    .Branch_Taken   (branch_taken_w),
    .lsu_stall      (mem_stall_w),

    .ForwardA        (fwd_a),
    .ForwardB        (fwd_b),

    .PC_hold         (pc_hold),
    .IF_ID_hold      (if_id_hold),
    .ID_EX_hold      (id_ex_hold),
    .EX_MEM_hold     (ex_mem_hold),
    .ID_EX_flush     (id_ex_flush),
    .IF_ID_flush     (if_id_flush),
    .MEM_WB_flush    (mem_wb_flush)
);


endmodule
