import cpu_ex_pkg::*;
import cpu_mem_pkg::*;

module mem_stage (
    input  wire        clk,
    input  wire        rst,

    input  logic       ex_mem_valid_i,
    input  logic       request_enable_i,
    input  logic       store_enable_i,
    input  logic       downstream_ready_i,

    // 当前 EX2 指令的只读提前探测。命中时结果将在 EX/MEM 锁存。
    input  logic       early_probe_valid_i,
    input  logic [31:0] early_probe_addr_i,
    output logic       early_probe_hit_o,
    output logic [31:0] early_probe_rdata_o,

    // Diagnostic snapshots are held after MEM/WB in the top-level.  They are
    // inputs here only because the debug MMIO window exposes them for reads.
    input  logic        diag_r0_valid_i,
    input  logic        diag_r4_valid_i,
    input  logic [31:0] diag_r0_i,
    input  logic [31:0] diag_r4_i,

    input  ex_mem_data_t data_i,
    input  ex_mem_ctrl_t ctrl_i,
 
    output mem_wb_data_t data_o,
    output mem_wb_ctrl_t ctrl_o,
    output logic         result_valid_o,
    output logic         result_forward_valid_o,
    // Raw aligned DRAM word used only by the EX1 late-load forwarding path.
    // Keep it outside mem_wb_data_t so WB retains only the final result.
    output logic [31:0]  load_rdata_forward_o,

    output wire [31:0] perip_addr_o,
    output reg  [31:0] perip_wdata_o,
    output wire        perip_wen_o,
    output wire        perip_ren_o,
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
    logic dcache_req_ready;
    logic dcache_rsp_valid;
    logic dcache_rsp_forwardable;
    logic [31:0] dcache_rsp_rdata;
    logic early_load_hit;
    logic cached_load;
    logic cached_store;
    logic active_cached_load;
    logic active_cached_store;
    logic active_uncached_irom_load;
    logic active_uncached_load;
    logic [1:0] irom_load_wait_q;
    logic       uncached_load_data_valid_q;
    logic [31:0] uncached_load_data_q;
    logic mem_operation_complete;
    logic mem_result_fire;
    logic [31:0] load_raw_word;
    logic [31:0] load_result;
    logic [31:0] wb_value;
    logic [31:0] uncached_capture_data;
    logic [3:0]  diag_c_valid;
    logic [31:0] diag_c0;
    logic [31:0] diag_c1;
    logic [31:0] diag_c2;
    logic [31:0] diag_c3;

    wire [1:0] addr_offset = data_i.addr_offset;

    function automatic logic [31:0] format_load(
        input logic [31:0] raw_word,
        input logic [1:0]  offset,
        input logic [1:0]  mem_size,
        input logic        mem_unsigned
    );
        logic [7:0]  selected_byte;
        logic [15:0] selected_half;
        begin
            unique case (offset)
                2'd0: selected_byte = raw_word[7:0];
                2'd1: selected_byte = raw_word[15:8];
                2'd2: selected_byte = raw_word[23:16];
                default: selected_byte = raw_word[31:24];
            endcase
            selected_half = offset[1] ? raw_word[31:16]
                                      : raw_word[15:0];
            unique case (mem_size)
                2'b00: format_load = mem_unsigned
                                      ? {24'b0, selected_byte}
                                      : {{24{selected_byte[7]}}, selected_byte};
                2'b01: format_load = mem_unsigned
                                      ? {16'b0, selected_half}
                                      : {{16{selected_half[15]}}, selected_half};
                default: format_load = raw_word;
            endcase
        end
    endfunction


    // Address alone does not perform a transaction; wen/ren below remain the
    // authority for side effects.  Do not gate this bus with load/store: those
    // registered controls are otherwise pulled into the peripheral read-data
    // cone even when the MEM/WB value belongs to an unrelated instruction.
    assign perip_addr_o = data_i.alu_result & 32'hffff_fffc;
    // EX2 performs this region decode beside the address ALU and EX/MEM
    // registers the result.  Reusing that bit here keeps address high bits out
    // of the late response and forwarding data muxes.
    assign dram_hit = data_i.is_dram;
    assign early_load_hit = ex_mem_valid_i && ctrl_i.load &&
                            data_i.load_hit_early;
    assign cached_load  = ctrl_i.load  && dram_hit;
    assign cached_store = ctrl_i.store && dram_hit;
    // A killed younger transaction is inactive for both the external request
    // and local back-pressure.  Otherwise a request suppressed by an older WB
    // trap would wait forever for a response that can no longer be issued.
    assign active_cached_load = cached_load && !ctrl_i.exc_valid &&
                                request_enable_i;
    assign active_cached_store = cached_store && !ctrl_i.exc_valid &&
                                 store_enable_i;
    assign active_uncached_irom_load = ex_mem_valid_i && ctrl_i.load &&
                                       !ctrl_i.exc_valid && !dram_hit &&
                                       data_i.is_irom;
    // Board MMIO and CLINT used to be purely combinational all the way from
    // the peripheral bridge into MEM/WB.  Besides joining every peripheral
    // read mux to the load byte/halfword formatter, that also exposed the
    // CLINT 64-bit mtime adder on the same cycle.  An uncached transaction has
    // no architectural requirement to complete in zero cycles, so sample its
    // word once and complete on the following cycle.  request_enable_i keeps
    // a younger load killed by an older WB trap from creating back-pressure.
    assign active_uncached_load = ex_mem_valid_i && ctrl_i.load &&
                                  !ctrl_i.exc_valid && !dram_hit &&
                                  !data_i.is_irom && request_enable_i;
    assign dcache_req_valid = ex_mem_valid_i &&
                              !ctrl_i.exc_valid &&
                              ((ctrl_i.load && request_enable_i) ||
                               (ctrl_i.store && store_enable_i)) &&
                              dram_hit && !early_load_hit;

    always_comb begin
        mem_operation_complete = 1'b1;
        if (active_cached_load && !early_load_hit)
            mem_operation_complete = dcache_rsp_valid;
        else if (active_cached_store)
            mem_operation_complete = dcache_req_ready;
        else if (active_uncached_irom_load)
            mem_operation_complete = (irom_load_wait_q == 2'd2);
        else if (active_uncached_load)
            mem_operation_complete = uncached_load_data_valid_q;
    end

    // The data-side IROM has its BRAM output registered once more to isolate
    // BRAM clock-to-Q from MEM/WB timing.  Hold EX/MEM for the address-sample
    // cycle and the output-register cycle; consume douta only after both have
    // elapsed.  This is local to loads from 0x8000_0000..0x8000_ffff and does
    // not add latency to instruction fetch.
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            irom_load_wait_q <= 2'd0;
        end else if (!active_uncached_irom_load || mem_result_fire) begin
            irom_load_wait_q <= 2'd0;
        end else if (irom_load_wait_q != 2'd2) begin
            irom_load_wait_q <= irom_load_wait_q + 2'd1;
        end
    end

    // The EX/MEM token and its address remain stable while this valid bit is
    // clear.  Capturing only once is important for read-sensitive devices:
    // perip_ren_o below is still the single architectural consume pulse.
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            uncached_load_data_valid_q <= 1'b0;
        end else if (!active_uncached_load || mem_result_fire) begin
            uncached_load_data_valid_q <= 1'b0;
        end else if (!uncached_load_data_valid_q) begin
            uncached_load_data_valid_q <= 1'b1;
        end
    end

    // The valid token above masks this payload after reset.  Keeping the wide
    // data bank reset-free removes safe_cpu_rst from 32 asynchronous CLR pins
    // and eliminates their recovery-time path group.
    always_ff @(posedge clk) begin
        if (active_uncached_load && !uncached_load_data_valid_q)
            uncached_load_data_q <= uncached_capture_data;
    end

    // trap_flush has priority in MEM/WB, so a younger token may retain its
    // normal local ready/valid state while its request qualifiers are off.
    // This leaves no architectural result or side effect after the flush and
    // keeps trap control out of the pipeline back-pressure network.
    assign result_valid_o = ex_mem_valid_i && mem_operation_complete;
    // This qualifier is consumed exclusively by the EX1 late-load bypass.
    // Deliberately do not derive it from generic result_valid_o: generic
    // completion contains the cached-store handshake, while stores, ALU and
    // CSR instructions never supply load_rdata_forward_o.  After the controls
    // are registered, synthesis cannot assume load/store are mutually
    // exclusive and would retain a false store -> load-bypass path.
    assign result_forward_valid_o = ex_mem_valid_i && ctrl_i.load &&
                                    dram_hit && !ctrl_i.exc_valid &&
                                    (early_load_hit ||
                                     dcache_rsp_forwardable);
    assign mem_result_fire = result_valid_o && downstream_ready_i;
    assign mem_stall_o = ex_mem_valid_i &&
                         (active_cached_load || active_cached_store ||
                          active_uncached_irom_load || active_uncached_load) &&
                         !mem_operation_complete;
    assign allowin_o = !ex_mem_valid_i || mem_result_fire;

    // Fold the diagnostic overlays into the capture side of the uncached
    // timing boundary.  The completion cycle then sees only a local 32-bit
    // register, rather than reintroducing EX/MEM address decode and diagnostic
    // state into MEM/WB after the peripheral bus was already isolated.
    always_comb begin
        uncached_capture_data = perip_rdata_i;
        case (perip_addr_o)
            32'h8020_0070: uncached_capture_data = perip_rdata_i |
                                             {18'd0, diag_r4_valid_i,
                                              diag_r0_valid_i, diag_c_valid, 8'd0};
            32'h8020_0094: uncached_capture_data = diag_c0;
            32'h8020_0098: uncached_capture_data = diag_c1;
            32'h8020_009c: uncached_capture_data = diag_c2;
            32'h8020_00a0: uncached_capture_data = diag_c3;
            32'h8020_00a4: uncached_capture_data = diag_r0_i;
            32'h8020_00a8: uncached_capture_data = diag_r4_i;
            default: begin
            end
        endcase
    end

    assign load_raw_word = dram_hit
                         ? (early_load_hit ? data_i.load_rdata_early
                                            : dcache_rsp_rdata)
                         : (data_i.is_irom ? perip_rdata_i
                                           : uncached_load_data_q);
    assign load_rdata_forward_o = early_load_hit ? data_i.load_rdata_early
                                                  : dcache_rsp_rdata;
    assign load_result = format_load(load_raw_word,
                                     addr_offset,
                                     ctrl_i.mem_size,
                                     ctrl_i.mem_unsigned);

    // EX2 already selected the architecturally final value for every
    // non-load producer and registered it as bypass_value.  Rebuilding the
    // ALU/MUL/DIV/CSR/PC+4 mux here only joins unrelated controls and address
    // decode to all 32 MEM/WB result bits.  Loads are the sole MEM-local
    // producer because their response still needs byte/halfword formatting.
    assign wb_value = ctrl_i.load ? load_result : data_i.bypass_value;

    // DRAM writes are consumed by DCache.  The legacy peripheral bus only
    // carries uncached IROM/CLINT/board-MMIO accesses.
    assign perip_wen_o = ctrl_i.store &&
                         ex_mem_valid_i &&
                         store_enable_i &&
                         !ctrl_i.exc_valid && downstream_ready_i &&
                         !dram_hit;

    // Pulse only when an uncached load actually advances into MEM/WB.  MMIO
    // peripherals with read side effects (notably UART RXDATA) must use this
    // transaction qualifier instead of guessing a read from the address bus.
    assign perip_ren_o = mem_result_fire && ctrl_i.load && !dram_hit &&
                         request_enable_i;

    always_comb begin
        perip_wea_o = 4'b0000;
        if (ctrl_i.store && ex_mem_valid_i && !ctrl_i.exc_valid) begin
            case (ctrl_i.mem_size)
                2'b00: perip_wea_o = 4'b0001 << addr_offset;
                2'b01: perip_wea_o = 4'b0011 << {addr_offset[1], 1'b0};
                2'b10: perip_wea_o = 4'b1111;
                default: perip_wea_o = 4'b0000;
            endcase
        end
    end

    always_comb begin
        case (ctrl_i.mem_size)
            2'b00: perip_wdata_o = {4{data_i.rs2_val[7:0]}};
            2'b01: perip_wdata_o = {2{data_i.rs2_val[15:0]}};
            default: perip_wdata_o = data_i.rs2_val;
        endcase
    end

    assign data_o.pc         = data_i.pc;
    assign data_o.instr      = data_i.instr;
    assign data_o.rd         = data_i.rd;
    assign data_o.wb_value   = wb_value;
    assign data_o.next_pc =
            ((ctrl_i.branch || ctrl_i.jump) && data_i.actual_taken)
            ? data_i.actual_target
            : data_i.pc_plus4;

    assign data_o.csr_addr   = data_i.csr_addr;
    assign data_o.csr_wdata  = data_i.csr_wdata;
    // Decode the small diagnostic tag from the request address, not from
    // load_result.  The value itself is captured one cycle later from
    // MEM/WB.wb_value (see myCPU), after the IROM/DCache response is safely
    // registered.
    always_comb begin
        data_o.diag_capture_kind = 2'b00;
        if (mem_result_fire && ctrl_i.load && dram_hit && !ctrl_i.exc_valid) begin
            unique case (perip_addr_o)
                32'h8010_0000: data_o.diag_capture_kind = 2'b01;
                32'h8010_0010: data_o.diag_capture_kind = 2'b10;
                default: begin end
            endcase
        end
    end
    assign ctrl_o.rd_valid   = ctrl_i.rd_valid;

    assign ctrl_o.csr        = ctrl_i.csr;
    assign ctrl_o.csr_write  = ctrl_i.csr_write;

    assign ctrl_o.sys_ecall  = ctrl_i.sys_ecall;
    assign ctrl_o.sys_mret   = ctrl_i.sys_mret;

    assign ctrl_o.exc_valid  = ctrl_i.exc_valid;
    assign ctrl_o.exc_cause  = ctrl_i.exc_cause;
    assign ctrl_o.exc_tval   = ctrl_i.exc_tval;

    dcache u_dcache (
        .clk                (clk),
        .rst                (rst),
        .cpu_req_valid_i    (dcache_req_valid),
        .cpu_req_addr_i     (perip_addr_o),
        .cpu_req_index_i    (data_i.dcache_index),
        .cpu_req_tag_i      (data_i.dcache_tag),
        .cpu_req_word_i     (data_i.dcache_word),
        .cpu_req_l0_index_i (data_i.l0_index),
        .cpu_req_l0_tag_i   (data_i.l0_tag),
        .cpu_req_write_i    (ctrl_i.store),
        .cpu_req_wdata_i    (perip_wdata_o),
        .cpu_req_be_i       (perip_wea_o),
        .cpu_rsp_ready_i    (downstream_ready_i),
        .cpu_req_ready_o    (dcache_req_ready),
        .cpu_rsp_valid_o    (dcache_rsp_valid),
        .cpu_rsp_rdata_o    (dcache_rsp_rdata),
        .cpu_rsp_forwardable_o(dcache_rsp_forwardable),
        .busy_o             (),
        .probe_valid_i      (early_probe_valid_i),
        .probe_addr_i       (early_probe_addr_i),
        .probe_hit_o        (early_probe_hit_o),
        .probe_rdata_o      (early_probe_rdata_o),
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
        .stat_refill_wait_o (dcache_refill_wait_o),
        .diag_c_valid_o     (diag_c_valid),
        .diag_c0_o          (diag_c0),
        .diag_c1_o          (diag_c1),
        .diag_c2_o          (diag_c2),
        .diag_c3_o          (diag_c3)
    );

    `ifdef VERILATOR
    logic        mmio_load_pending;
    logic [31:0] mmio_load_pc;
    logic [31:0] mmio_load_inst;
    logic [31:0] mmio_load_raw_addr;
    logic [31:0] mmio_load_addr;
    logic [31:0] mmio_load_rdata;

    function automatic logic suppress_uart_mmio_trace(input logic [31:0] addr);
        begin
            suppress_uart_mmio_trace = $test$plusargs("quiet_uart_mmio") &&
                                       (addr >= 32'h8020_0060) &&
                                       (addr <= 32'h8020_0068);
        end
    endfunction

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            mmio_load_pending <= 1'b0;
        end else begin
            // ============================================================
            // MMIO store trace
            //
            // 注意：
            //   mem_stage 里的 byte enable 端口叫 perip_wea_o，
            //   不是 perip_be。
            // ============================================================
            if (perip_wen_o && perip_addr_o[31:12] == 20'h80200 &&
                !suppress_uart_mmio_trace(perip_addr_o)) begin



                // $display("[MMIO-WR] time=%0t pc=0x%08h inst=0x%08h raw_addr=0x%08h addr=0x%08h wdata=0x%08h be=%b",
                //         $time,
                //         data_i.pc,
                //         data_i.instr,
                //         data_i.alu_result,
                //         perip_addr_o,
                //         perip_wdata_o,
                //         perip_wea_o);
            end

            // ============================================================
            // MMIO load trace
            //
            // 这里记录的是请求与下一拍的返回值，不再通过停顿来等待。
            // ============================================================
            if (mmio_load_pending) begin
                
                mmio_load_pending <= 1'b0;
            end

            if (mem_result_fire && ctrl_i.load && !ctrl_i.exc_valid &&
                perip_addr_o[31:12] == 20'h80200) begin
                mmio_load_pending <= 1'b1;
                mmio_load_pc       <= data_i.pc;
                mmio_load_inst     <= data_i.instr;
                mmio_load_raw_addr <= data_i.alu_result;
                mmio_load_addr     <= perip_addr_o;
                mmio_load_rdata    <= uncached_load_data_q;
            end

        end
    end
    `endif


endmodule
