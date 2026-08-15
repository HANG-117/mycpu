package cpu_ex_pkg;

    // Registered classification for the zero-bubble EX2 -> EX1 bypass.
    // Every encoding selects one physically distinct result channel in EX2,
    // so the adjacent consumer does not pass through the generic ALU mux.
    typedef enum logic [2:0] {
        FWD_KIND_NONE    = 3'b000,
        FWD_KIND_ADD_SUB = 3'b001,
        FWD_KIND_COMPARE = 3'b010,
        FWD_KIND_LOGIC   = 3'b011,
        FWD_KIND_SHIFT   = 3'b100,
        FWD_KIND_LUI     = 3'b101,
        FWD_KIND_LOAD    = 3'b110,
        FWD_KIND_PC4     = 3'b111
    } fwd_kind_t;

    // One byte of the reflected CoreMark CRC16 (polynomial 0xa001).  SCRC16
    // applies this function once in EX1 and once in EX2, keeping each stage's
    // XOR cone short enough for the high-frequency CPU clock.
    function automatic logic [15:0] coremark_crc8(
        input logic [7:0]  data,
        input logic [15:0] crc
    );
        logic [15:0] next_crc;
        logic        mix;
        integer      bit_idx;
        begin
            next_crc = crc;
            for (bit_idx = 0; bit_idx < 8; bit_idx = bit_idx + 1) begin
                mix = data[bit_idx] ^ next_crc[0];
                next_crc = {1'b0, next_crc[15:1]};
                if (mix)
                    next_crc = next_crc ^ 16'ha001;
            end
            coremark_crc8 = next_crc;
        end
    endfunction

    function automatic fwd_kind_t fwd_kind_from_alu_op(
        input logic [3:0] alu_op
    );
        unique case (alu_op)
            4'b0000, // ADD
            4'b1000: fwd_kind_from_alu_op = FWD_KIND_ADD_SUB; // SUB

            4'b0010, // SLT
            4'b0011: fwd_kind_from_alu_op = FWD_KIND_COMPARE; // SLTU

            4'b0111, // AND
            4'b0110, // OR
            4'b0100: fwd_kind_from_alu_op = FWD_KIND_LOGIC;   // XOR

            4'b0001, // SLL
            4'b0101, // SRL
            4'b1101: fwd_kind_from_alu_op = FWD_KIND_SHIFT; // SRA

            4'b1110: fwd_kind_from_alu_op = FWD_KIND_LUI;

            default: fwd_kind_from_alu_op = FWD_KIND_NONE;
        endcase
    endfunction

    typedef struct packed {
        logic [31:0] pc;
        logic [31:0] instr;
        logic [4:0]  rd;
        logic [31:0] imm;

        logic [31:0] rs1_val;      // forwarded rs1
        logic [31:0] rs2_val;      // forwarded rs2 / store data
        logic [15:0] scrc16_crc8;
        logic [31:0] alu_a;
        logic [31:0] alu_b;

        // The small L0 is looked up in EX1 and its result is registered here.
        // EX2 may therefore forward a hit without putting a cache signal on the
        // pipeline ready chain.
        logic        load_hit_early;
        logic [31:0] load_rdata_early;

        logic [31:0] pc_plus4;
        logic [31:0] branch_target;
        logic [31:0] pred_target;

        logic [1:0] local_pht_state;
        logic [1:0] global_pht_state;
        logic [1:0] chooser_state;
        logic [7:0] local_pht_idx;
        logic [7:0] global_pht_idx;
        logic [7:0] chooser_idx;

        logic [11:0] csr_addr;
        // CSR file lookup and older-stage bypass are completed in EX1.  EX2
        // consumes this registered shadow packet instead of placing the CSR
        // read mux and the CSR ALU in one setup path.
        logic [31:0] csr_rdata_shadow;
        logic        csr_illegal_shadow;
    } ex1_ex2_data_t;

    typedef struct packed {
        logic        load;
        logic        store;
        logic        branch;
        logic        rd_valid;
        logic        jump;
        logic        jump_base_rs1;

        logic        mem_unsigned;
        logic [1:0]  mem_size;

        logic [2:0]  br_type;
        logic [3:0]  alu_op;
        fwd_kind_t    fwd_kind;
        logic        pred_taken;

        logic        mul;
        logic        mul_rs1_sign;
        logic        mul_rs2_sign;
        logic        mul_sel_hign;

        logic        div;
        logic        div_signed;
        logic        div_rem;
        // SCRC16 uses FWD_KIND_NONE's otherwise-unused value slot so the
        // timing-critical result selector remains the original three bits.
        logic        scrc16;

        logic        csr;
        logic [2:0]  csr_op;

        logic        sys_ecall;
        logic        sys_mret;

        logic        exc_valid;
        logic [31:0] exc_cause;
    } ex1_ex2_ctrl_t;

    typedef struct packed {
        logic [31:0] pc;
        logic [31:0] instr;
        logic [4:0]  rd;
        logic [31:0] alu_result;
        logic [31:0] rs2_val;

        // EX2 selects and formats the producer value once.  EX1 consumes this
        // compact packet directly rather than rebuilding wb_sel/load-format
        // muxes for every forwarded operand.
        logic        bypass_valid;
        logic [31:0] bypass_value;

        // Address-region decode is registered beside the EX2 result so a late
        // load response does not use alu_result[31:18] as a wide data selector.
        logic        is_dram;
        // The data-IROM wait counter is a MEM-local implementation detail.
        // Register its region classification in EX2 as well, so an EX/MEM
        // address bit cannot feed back through MEM allowin into ID/EX enables.
        logic        is_irom;
        logic [1:0]  addr_offset;
        logic [7:0]  dcache_index;
        logic [5:0]  dcache_tag;
        logic [1:0]  dcache_word;
        logic [5:0]  l0_index;
        logic [9:0]  l0_tag;
        // EX2 周期 DCache 的只读提前探测结果。命中时随 EX/MEM 寄存，
        // 供下一条指令前递；miss 保持为 0，仍走正常 MEM/refill 流程。
        logic        load_hit_early;
        logic [31:0] load_rdata_early;
        logic [31:0] pc_plus4;

        logic        actual_taken;
        logic [31:0] actual_target;
 
        // EX 阶段产生，EX/MEM 寄存后用于 PC redirect
        logic        mispredict;
        logic [31:0] recovery_pc;

        logic [1:0]  local_pht_state;
        logic [1:0]  global_pht_state;
        logic [1:0]  chooser_state;
        logic [7:0]  local_pht_idx;
        logic [7:0]  global_pht_idx;
        logic [7:0]  chooser_idx;

        // CSR 在 EX 阶段读旧值、算新值，WB 阶段提交写入
        logic [11:0] csr_addr;
        logic [31:0] csr_wdata;

    } ex_mem_data_t;

    typedef struct packed {
        logic        load;
        logic        store;
        logic        branch;
        logic        rd_valid;
        logic        jump;
        logic        mem_unsigned;
        logic [1:0]  mem_size;

        logic        csr;
        logic        csr_write;

        logic        sys_ecall;
        logic        sys_mret;

        logic        exc_valid;
        logic [31:0] exc_cause;
        logic [31:0] exc_tval;
    } ex_mem_ctrl_t;

endpackage

