import cpu_ex_pkg::*;
import cpu_mem_pkg::*;

module mem_stage (
    input  wire        clk,
    input  wire        rst,

    input  logic       ex_mem_valid_i,
    input  logic       request_enable_i,
    input  logic       store_enable_i,
    input  logic       load_blocked_by_store_i,
    input  logic       load_forward_valid_i,
    input  logic [31:0] load_forward_data_i,
    input  logic       downstream_ready_i,
    // Detach a miss only when the pipeline already has useful younger work
    // that can consume the released EX/MEM slot.  Otherwise the pending
    // response arbitration costs a cycle without hiding any latency.
    input  logic       miss_detach_enable_i,

    // Stores execute address/data generation in the pipeline but leave their
    // irreversible request until a ready ROB head presents this commit port.
    input  logic       commit_store_valid_i,
    input  cpu_rob_pkg::rob_tag_t commit_store_tag_i,
    input  logic [31:0] commit_store_addr_i,
    input  logic [31:0] commit_store_wdata_i,
    input  logic [3:0]  commit_store_be_i,
    input  logic       commit_store_is_mmio_i,
    output logic       commit_store_ready_o,
    output cpu_rob_pkg::rob_tag_t commit_store_done_tag_o,
    output logic [7:0] commit_store_epoch_o,

    // ROB liveness of the detached load.  A killed tag keeps its tombstone
    // until DCache returns, then the response is consumed and discarded.
    input  logic       pending_load_tag_live_i,
    output logic       pending_load_tag_query_valid_o,
    output cpu_rob_pkg::rob_tag_t pending_load_tag_query_o,

    // 当前 EX2 指令的只读提前探测。命中时结果将在 EX/MEM 锁存。
    input  logic       early_probe_valid_i,
    input  logic [31:0] early_probe_addr_i,
    output logic       early_probe_hit_o,
    output logic [31:0] early_probe_rdata_o,

    input  ex_mem_data_t data_i,
    input  ex_mem_ctrl_t ctrl_i,
 
    output mem_wb_data_t data_o,
    output mem_wb_ctrl_t ctrl_o,
    output logic         result_valid_o,
    output logic         result_forward_valid_o,
    // Ordinary current-token completion, excluding miss detachment.  Control
    // recovery uses this narrower event so DCache request acceptance cannot
    // become part of the branch-recovery combinational cone.
    output logic         current_result_fire_o,
    // Branch/jump tokens are structurally non-memory operations. Export their
    // transfer event without the memory kill cone so retirement trap priority
    // cannot form a combinational recovery loop.
    output logic         branch_result_fire_o,
    // Current EX/MEM token left MEM either through the ordinary result path
    // or by detaching an accepted cache miss into the tagged completion slot.
    output logic         current_token_fire_o,

    output wire [31:0] perip_addr_o,
    output reg  [31:0] perip_wdata_o,
    output wire        perip_wen_o,
    output logic [3:0] perip_wea_o,
    input  wire [31:0] perip_rdata_i,

    output logic        dram_req_valid_o,
    output logic [31:0] dram_req_addr_o,
    output logic        dram_req_write_o,
    output logic [31:0] dram_req_wdata_o,
    output logic [3:0]  dram_req_be_o,
    input  logic        dram_req_ready_i,
    input  logic        dram_rsp_valid_i,
    input  logic [31:0] dram_rsp_rdata_i,

    output logic        dcache_load_hit_o,
    output logic        dcache_load_miss_o,
    output logic        dcache_store_hit_o,
    output logic        dcache_store_miss_o,
    output logic        dcache_refill_wait_o,

    output wire        mem_stall_o,
    // MEM 自己拥有对 EX/MEM 的反压：未收到 DCache 响应时不接收新包。
    output logic       allowin_o
);
    logic dram_hit;
    logic dcache_req_valid;
    logic pipeline_load_req_valid;
    logic dcache_req_ready;
    logic dcache_rsp_valid;
    logic dcache_rsp_forwardable;
    logic dcache_busy;
    logic [31:0] dcache_rsp_rdata;
    cpu_rob_pkg::rob_tag_t dcache_rsp_tag;
    logic dcache_rsp_matches_token;
    logic dcache_rsp_ready;
    logic early_load_hit;
    logic store_forwarded_load;
    logic concurrent_load_hit;
    logic [31:0] concurrent_load_rdata;
    logic concurrent_load_probe_valid;
    logic cached_load;
    logic active_cached_load;
    logic active_load;
    logic load_replay_required_q;
    logic memory_token_killed;
    logic current_mem_operation_complete;
    logic current_result_valid;
    logic current_result_forward_valid;
    logic current_result_fire;
    logic load_miss_detach_fire;
    logic load_pending_rsp_valid;
    logic load_pending_rsp_selected;
    logic load_pending_rsp_fire;
    logic load_pending_rsp_drop;
    logic load_pending_rsp_matches;
    logic load_pending_valid_q;
    logic control_transfer_priority;
    mem_wb_data_t load_pending_data_q;
    mem_wb_ctrl_t load_pending_ctrl_q;
    mem_wb_data_t current_data;
    mem_wb_ctrl_t current_ctrl;
    logic commit_store_issue;
    logic commit_store_issue_fire;
    logic commit_store_done_valid_q;
    cpu_rob_pkg::rob_tag_t commit_store_done_tag_q;
    logic [7:0] commit_store_epoch_q;
    logic [31:0] pipeline_addr;
    logic [31:0] pipeline_store_wdata;
    logic [3:0] pipeline_store_be;
    logic [31:0] dcache_req_addr;
    logic [7:0] dcache_req_index;
    logic [5:0] dcache_req_tag;
    logic [1:0] dcache_req_word;
    logic [5:0] dcache_req_l0_index;
    logic [9:0] dcache_req_l0_tag;

    wire [1:0] addr_offset = data_i.addr_offset;


    assign pipeline_addr = data_i.lsu_addr & 32'hffff_fffc;
    assign perip_addr_o = commit_store_valid_i ? commit_store_addr_i :
                                                 pipeline_addr;
    // EX2 performs this region decode beside the address ALU and EX/MEM
    // registers the result.  Reusing that bit here keeps address high bits out
    // of the late response and forwarding data muxes.
    assign dram_hit = data_i.is_dram;
    assign early_load_hit = ex_mem_valid_i && ctrl_i.load &&
                            data_i.load_hit_early &&
                            !load_pending_valid_q &&
                            !dcache_busy &&
                            (data_i.load_store_epoch ==
                             commit_store_epoch_q) &&
                            !load_replay_required_q &&
                            !load_blocked_by_store_i &&
                            !load_forward_valid_i;
    assign cached_load  = ctrl_i.load  && dram_hit;
    assign active_cached_load = cached_load && !ctrl_i.exc_valid &&
                                request_enable_i;
    assign active_load = ctrl_i.load && !ctrl_i.exc_valid &&
                         request_enable_i;
    assign store_forwarded_load = active_cached_load &&
                                  load_forward_valid_i;
    assign dcache_rsp_matches_token = (dcache_rsp_tag == data_i.rob_tag);
    assign load_pending_rsp_matches =
        (dcache_rsp_tag == load_pending_data_q.rob_tag);
    assign control_transfer_priority = ex_mem_valid_i &&
        (ctrl_i.branch || ctrl_i.jump);
    assign dcache_rsp_ready = load_pending_rsp_drop ||
        (downstream_ready_i && (dcache_rsp_valid
            ? ((load_pending_valid_q && load_pending_rsp_matches &&
                !control_transfer_priority) ||
               (!load_pending_valid_q && ex_mem_valid_i &&
                active_cached_load && !store_forwarded_load &&
                !early_load_hit && dcache_rsp_matches_token))
            : (commit_store_issue || pipeline_load_req_valid)));
    assign concurrent_load_probe_valid = ex_mem_valid_i &&
        active_cached_load && commit_store_valid_i &&
        !commit_store_is_mmio_i && !store_forwarded_load &&
        !early_load_hit && !load_blocked_by_store_i;
    assign memory_token_killed = (ctrl_i.load && !request_enable_i) ||
                                 (ctrl_i.store && !store_enable_i);
    // The ROB-head store owns the cache request port.  Pipeline stores only
    // generate completion metadata.  Loads remain behind any completed but
    // uncommitted store in this in-order transition design; LSQ forwarding
    // will replace this conservative barrier later.
    assign commit_store_issue = commit_store_valid_i &&
                                !commit_store_done_valid_q;

    assign pipeline_load_req_valid =
        ex_mem_valid_i && active_cached_load && !early_load_hit &&
        !store_forwarded_load && !commit_store_valid_i &&
        !load_blocked_by_store_i;
    assign dcache_req_valid =
        (commit_store_issue && !commit_store_is_mmio_i) ||
        pipeline_load_req_valid;

    assign dcache_req_addr = commit_store_valid_i ? commit_store_addr_i :
                                                    pipeline_addr;
    assign dcache_req_index = dcache_req_addr[11:4];
    assign dcache_req_tag = dcache_req_addr[17:12];
    assign dcache_req_word = dcache_req_addr[3:2];
    assign dcache_req_l0_index = dcache_req_addr[7:2] ^ dcache_req_addr[13:8];
    assign dcache_req_l0_tag = dcache_req_addr[17:8];

    // Capture the exact sink fire, then acknowledge it to the ROB on the next
    // cycle.  The registered acknowledgement keeps the head-store offer from
    // becoming a combinational retirement path and prevents the same store
    // token from being accepted or completed twice.
    assign commit_store_issue_fire = commit_store_issue &&
        (commit_store_is_mmio_i || dcache_req_ready);
    // Ready is the registered sink acknowledgement and is independent of the
    // ROB's current valid offer. The ROB compares commit_store_done_tag_o with
    // its head tag before accepting retirement.
    assign commit_store_ready_o = commit_store_done_valid_q;
    assign commit_store_done_tag_o = commit_store_done_tag_q;
    assign commit_store_epoch_o = commit_store_epoch_q;

    assign load_pending_rsp_valid = load_pending_valid_q &&
                                    dcache_rsp_valid &&
                                    load_pending_rsp_matches &&
                                    pending_load_tag_live_i;
    // A resolving control transfer must reach MEM/WB on the same cycle as its
    // redirect. A detached load response may wait one cycle; DCache ready is
    // held low above so the response remains available.
    assign load_pending_rsp_selected = load_pending_rsp_valid &&
                                       !control_transfer_priority;
    assign load_pending_rsp_drop = load_pending_valid_q &&
                                   dcache_rsp_valid &&
                                   load_pending_rsp_matches &&
                                   !pending_load_tag_live_i;
    assign pending_load_tag_query_valid_o = load_pending_valid_q;
    assign pending_load_tag_query_o = load_pending_data_q.rob_tag;

    always_comb begin
        current_mem_operation_complete = 1'b1;
        if (store_forwarded_load || early_load_hit || concurrent_load_hit)
            current_mem_operation_complete = 1'b1;
        // Once DCache presents the response of an already accepted load, that
        // transaction wins over a newly visible ROB-head store.  The store
        // has not been acknowledged while DCache is busy and can retry from
        // S_IDLE on the following cycle.  Consuming the response first avoids
        // dropping it and needlessly reissuing the load.
        else if (!load_pending_valid_q && active_cached_load &&
                 dcache_rsp_valid &&
                 dcache_rsp_matches_token)
            current_mem_operation_complete = 1'b1;
        else if (active_load &&
                 (commit_store_valid_i || load_blocked_by_store_i))
            current_mem_operation_complete = 1'b0;
        else if (active_cached_load)
            current_mem_operation_complete = 1'b0;
    end

    // A cold miss is accepted into one tagged completion slot and releases
    // EX/MEM without fabricating a WB result.  Independent younger tokens may
    // continue through MEM while DCache refills; the response later arbitrates
    // onto the ordinary single completion path using the saved ROB tag.
    assign load_miss_detach_fire = pipeline_load_req_valid &&
                                   miss_detach_enable_i &&
                                   !memory_token_killed &&
                                   !load_pending_valid_q &&
                                   dcache_req_ready &&
                                   !dcache_rsp_valid;

    // A killed younger memory token must not become a WB result.  A pending
    // response wins the single MEM/WB input for one cycle; the resident current
    // token remains stable and retries on the following cycle.
    assign current_result_valid = ex_mem_valid_i &&
                                  !memory_token_killed &&
                                  current_mem_operation_complete &&
                                  !load_miss_detach_fire;
    assign result_valid_o = load_pending_rsp_selected ||
                            (!load_pending_rsp_selected && current_result_valid);
    assign current_result_forward_valid = current_result_valid &&
                             (!active_cached_load ||
                              store_forwarded_load ||
                              concurrent_load_hit ||
                              early_load_hit ||
                              dcache_rsp_forwardable);
    // Pending-load data is deliberately not advertised as an EX/MEM forward:
    // EX/MEM may already contain a different younger tag.  The dependent token
    // wakes from the ROB completion port after MEM/WB captures this response.
    assign result_forward_valid_o = !load_pending_rsp_selected &&
                                    current_result_forward_valid;
    assign current_result_fire = current_result_valid &&
                                 !load_pending_rsp_selected &&
                                 downstream_ready_i;
    assign load_pending_rsp_fire = load_pending_rsp_selected &&
                                   downstream_ready_i;
    assign current_result_fire_o = current_result_fire;
    assign branch_result_fire_o = control_transfer_priority &&
                                  downstream_ready_i;
    assign current_token_fire_o = current_result_fire ||
                                  load_miss_detach_fire;
    assign mem_stall_o = ex_mem_valid_i && !memory_token_killed &&
                         active_load &&
                         !current_mem_operation_complete &&
                         !load_miss_detach_fire;
    assign allowin_o = !ex_mem_valid_i || memory_token_killed ||
                       current_result_fire || load_miss_detach_fire;

    // DRAM writes are consumed by DCache.  The legacy peripheral bus only
    // carries uncached IROM/CLINT/board-MMIO accesses.
    assign perip_wen_o = commit_store_issue_fire && commit_store_is_mmio_i;

    always_comb begin
        pipeline_store_be = 4'b0000;
        if (ctrl_i.store && ex_mem_valid_i && !ctrl_i.exc_valid) begin
            case (ctrl_i.mem_size)
                2'b00: pipeline_store_be = 4'b0001 << addr_offset;
                2'b01: pipeline_store_be = 4'b0011 << {addr_offset[1], 1'b0};
                2'b10: pipeline_store_be = 4'b1111;
                default: pipeline_store_be = 4'b0000;
            endcase
        end
        perip_wea_o = commit_store_valid_i ? commit_store_be_i :
                                             pipeline_store_be;
    end

    always_comb begin
        case (ctrl_i.mem_size)
            2'b00: pipeline_store_wdata = {4{data_i.rs2_val[7:0]}};
            2'b01: pipeline_store_wdata = {2{data_i.rs2_val[15:0]}};
            default: pipeline_store_wdata = data_i.rs2_val;
        endcase
        perip_wdata_o = commit_store_valid_i ? commit_store_wdata_i :
                                               pipeline_store_wdata;
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            commit_store_epoch_q <= 8'd0;
            commit_store_done_valid_q <= 1'b0;
            commit_store_done_tag_q <= '0;
        end else begin
            if (commit_store_issue_fire) begin
                commit_store_epoch_q <= commit_store_epoch_q + 8'd1;
                commit_store_done_valid_q <= 1'b1;
                commit_store_done_tag_q <= commit_store_tag_i;
            end else if (commit_store_done_valid_q) begin
                commit_store_done_valid_q <= 1'b0;
            end
        end
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            load_pending_valid_q <= 1'b0;
            load_pending_data_q <= '0;
            load_pending_ctrl_q <= '0;
        end else begin
            if (load_miss_detach_fire) begin
                load_pending_valid_q <= 1'b1;
                load_pending_data_q <= current_data;
                load_pending_ctrl_q <= current_ctrl;
            end else if (load_pending_rsp_fire || load_pending_rsp_drop) begin
                load_pending_valid_q <= 1'b0;
            end
        end
    end

    // An early L0 value is only a snapshot.  If this load ever waits behind
    // an older ROB store, that store may update the same word before the load
    // is allowed to complete.  Replay through the main DCache after unblock.
    always_ff @(posedge clk) begin
        if (rst || allowin_o)
            load_replay_required_q <= 1'b0;
        else if (ex_mem_valid_i && active_load &&
                 load_blocked_by_store_i)
            load_replay_required_q <= 1'b1;
    end

    assign current_data.pc         = data_i.pc;
    assign current_data.instr      = data_i.instr;
    assign current_data.rob_tag    = data_i.rob_tag;
    assign current_data.rd         = data_i.rd;
    assign current_data.dst_phy    = data_i.dst_phy;
    assign current_data.alu_result = data_i.alu_result;
    assign current_data.store_addr = pipeline_addr;
    assign current_data.store_wdata = pipeline_store_wdata;
    assign current_data.store_be = pipeline_store_be;
    assign current_data.store_is_mmio = ctrl_i.store && !dram_hit;
    assign current_data.mul_result = data_i.mul_result;
    assign current_data.div_result = data_i.div_result;
    assign current_data.mul_valid  = data_i.mul_valid;
    assign current_data.div_valid  = data_i.div_valid;
    assign current_data.dram_rdata  = store_forwarded_load ? load_forward_data_i :
                                concurrent_load_hit ? concurrent_load_rdata :
                                early_load_hit ? data_i.load_rdata_early :
                                                 dcache_rsp_rdata;
    assign current_data.perip_rdata  = perip_rdata_i;
    assign current_data.pc_plus4   = data_i.pc_plus4;
    assign current_data.next_pc =
            ((ctrl_i.branch || ctrl_i.jump) && data_i.actual_taken)
            ? data_i.actual_target
            : data_i.pc_plus4;

    assign current_data.csr_addr   = data_i.csr_addr;
    assign current_data.csr_rdata  = data_i.csr_rdata;
    assign current_data.csr_wdata  = data_i.csr_wdata;
    assign current_ctrl.mem_unsigned = ctrl_i.mem_unsigned;
    assign current_ctrl.mem_size = ctrl_i.mem_size;
    assign current_ctrl.rd_valid   = ctrl_i.rd_valid;
    assign current_ctrl.wb_sel     = ctrl_i.wb_sel;
    assign current_ctrl.load       = ctrl_i.load;
    assign current_ctrl.mul        = ctrl_i.mul;
    assign current_ctrl.div        = ctrl_i.div;

    assign current_ctrl.csr        = ctrl_i.csr;
    assign current_ctrl.csr_write  = ctrl_i.csr_write;

    assign current_ctrl.sys_ecall  = ctrl_i.sys_ecall;
    assign current_ctrl.sys_ebreak = ctrl_i.sys_ebreak;
    assign current_ctrl.sys_mret   = ctrl_i.sys_mret;
    assign current_ctrl.sys_wfi    = ctrl_i.sys_wfi;

    assign current_ctrl.exc_valid  = ctrl_i.exc_valid;
    assign current_ctrl.exc_cause  = ctrl_i.exc_cause;
    assign current_ctrl.exc_tval   = ctrl_i.exc_tval;

    always_comb begin
        data_o = current_data;
        ctrl_o = current_ctrl;
        if (load_pending_rsp_selected) begin
            data_o = load_pending_data_q;
            data_o.dram_rdata = dcache_rsp_rdata;
            ctrl_o = load_pending_ctrl_q;
        end
    end

    dcache #(
        .CPU_REQ_ID_WIDTH(cpu_rob_pkg::ROB_TAG_WIDTH)
    ) u_dcache (
        .clk                (clk),
        .rst                (rst),
        .cpu_req_valid_i    (dcache_req_valid),
        .cpu_req_addr_i     (dcache_req_addr),
        .cpu_req_index_i    (dcache_req_index),
        .cpu_req_tag_i      (dcache_req_tag),
        .cpu_req_word_i     (dcache_req_word),
        .cpu_req_l0_index_i (dcache_req_l0_index),
        .cpu_req_l0_tag_i   (dcache_req_l0_tag),
        .cpu_req_id_i       (commit_store_valid_i ? commit_store_tag_i :
                                                    data_i.rob_tag),
        .cpu_req_write_i    (commit_store_issue &&
                             !commit_store_is_mmio_i),
        .cpu_req_wdata_i    (perip_wdata_o),
        .cpu_req_be_i       (perip_wea_o),
        .cpu_rsp_ready_i    (dcache_rsp_ready),
        .cpu_req_ready_o    (dcache_req_ready),
        .cpu_rsp_valid_o    (dcache_rsp_valid),
        .cpu_rsp_rdata_o    (dcache_rsp_rdata),
        .cpu_rsp_id_o       (dcache_rsp_tag),
        .cpu_rsp_forwardable_o(dcache_rsp_forwardable),
        .busy_o             (dcache_busy),
        .probe_valid_i      (early_probe_valid_i),
        .probe_addr_i       (early_probe_addr_i),
        .probe_hit_o        (early_probe_hit_o),
        .probe_rdata_o      (early_probe_rdata_o),
        .concurrent_probe_valid_i(concurrent_load_probe_valid),
        .concurrent_probe_addr_i (pipeline_addr),
        .concurrent_probe_hit_o  (concurrent_load_hit),
        .concurrent_probe_rdata_o(concurrent_load_rdata),
        .mem_req_valid_o    (dram_req_valid_o),
        .mem_req_addr_o     (dram_req_addr_o),
        .mem_req_write_o    (dram_req_write_o),
        .mem_req_wdata_o    (dram_req_wdata_o),
        .mem_req_be_o       (dram_req_be_o),
        .mem_req_ready_i    (dram_req_ready_i),
        .mem_rsp_valid_i    (dram_rsp_valid_i),
        .mem_rsp_rdata_i    (dram_rsp_rdata_i),
        .stat_load_hit_o    (dcache_load_hit_o),
        .stat_load_miss_o   (dcache_load_miss_o),
        .stat_store_hit_o   (dcache_store_hit_o),
        .stat_store_miss_o  (dcache_store_miss_o),
        .stat_refill_wait_o (dcache_refill_wait_o)
    );

    `ifdef VERILATOR
    logic        mmio_load_pending;
    logic [31:0] mmio_load_pc;
    logic [31:0] mmio_load_inst;
    logic [31:0] mmio_load_raw_addr;
    logic [31:0] mmio_load_addr;
    logic [31:0] mmio_load_rdata;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            mmio_load_pending <= 1'b0;
        end else begin
            if (dcache_rsp_valid) begin
                assert ((load_pending_valid_q && load_pending_rsp_matches) ||
                        (!load_pending_valid_q && ex_mem_valid_i &&
                         active_cached_load && dcache_rsp_matches_token))
                    else $fatal(1,
                        "DCache response has no matching load rsp=0x%0h current=0x%0h pending=0x%0h",
                        dcache_rsp_tag, data_i.rob_tag,
                        load_pending_data_q.rob_tag);
            end
            if ($test$plusargs("store_debug")) begin
                if (current_result_fire && ctrl_i.store && !ctrl_i.exc_valid)
                    $display("[STORE-META] pc=0x%08h tag=0x%0h addr=0x%08h wdata=0x%08h be=%b mmio=%0b",
                             data_i.pc, data_i.rob_tag, pipeline_addr,
                             pipeline_store_wdata, pipeline_store_be,
                             !dram_hit);
                if (commit_store_issue_fire)
                    $display("[STORE-COMMIT] addr=0x%08h wdata=0x%08h be=%b mmio=%0b",
                             commit_store_addr_i, commit_store_wdata_i,
                             commit_store_be_i, commit_store_is_mmio_i);
                if ((current_result_fire || load_miss_detach_fire) &&
                    ctrl_i.load && !ctrl_i.exc_valid)
                    $display("[LOAD-RESULT] pc=0x%08h tag=0x%0h addr=0x%08h dram=0x%08h early=%0b",
                             data_i.pc, data_i.rob_tag, pipeline_addr,
                             data_o.dram_rdata, early_load_hit);
            end
            if ($test$plusargs("lsu_debug") && mem_stall_o) begin
                if (load_blocked_by_store_i)
                    $display("[LSU-STALL-OLDER-STORE]");
                else if (commit_store_valid_i)
                    $display("[LSU-STALL-COMMIT-PORT]");
                else
                    $display("[LSU-STALL-DCACHE-WAIT]");
            end
            // ============================================================
            // MMIO store trace
            //
            // 注意：
            //   mem_stage 里的 byte enable 端口叫 perip_wea_o，
            //   不是 perip_be。
            // ============================================================
            if (perip_wen_o && perip_addr_o[31:12] == 20'h80200) begin
                $display("[MMIO-WR] time=%0t pc=0x%08h inst=0x%08h raw_addr=0x%08h addr=0x%08h wdata=0x%08h be=%b",
                        $time,
                        data_i.pc,
                        data_i.instr,
                        data_i.lsu_addr,
                        perip_addr_o,
                        perip_wdata_o,
                        perip_wea_o);
            end

            // ============================================================
            // MMIO load trace
            //
            // 这里记录的是请求与下一拍的返回值，不再通过停顿来等待。
            // ============================================================
            if (mmio_load_pending) begin
                $display("[MMIO-RD] time=%0t pc=0x%08h inst=0x%08h raw_addr=0x%08h addr=0x%08h rdata=0x%08h",
                        $time,
                        mmio_load_pc,
                        mmio_load_inst,
                        mmio_load_raw_addr,
                        mmio_load_addr,
                        mmio_load_rdata);
                mmio_load_pending <= 1'b0;
            end

            if (current_result_fire && ctrl_i.load && !ctrl_i.exc_valid &&
                perip_addr_o[31:12] == 20'h80200) begin
                mmio_load_pending <= 1'b1;
                mmio_load_pc       <= data_i.pc;
                mmio_load_inst     <= data_i.instr;
                mmio_load_raw_addr <= data_i.lsu_addr;
                mmio_load_addr     <= perip_addr_o;
                mmio_load_rdata    <= perip_rdata_i;
            end

        end
    end
    `endif


endmodule
