// ============================================================
// clint_timer.sv
// Core Local Interruptor subset for RV32 M-mode timer/software IRQ
//
// Address map, compatible with common RISC-V CLINT convention:
//   MSIP      0x0200_0000  32-bit, bit0 valid
//   MTIMECMP  0x0200_4000  64-bit, low word at +0, high word at +4
//   MTIME     0x0200_BFF8  64-bit, low word at +0, high word at +4
//
// Notes:
// - mtime is derived from an external fixed-frequency platform time source.
// - mtip_o stays high while mtime >= mtimecmp.
// - Software clears timer interrupt by writing mtimecmp to a future value.
// ============================================================

module clint_timer #(
    parameter logic [31:0] MSIP_ADDR      = 32'h0200_0000,
    parameter logic [31:0] MTIMECMP_ADDR  = 32'h0200_4000,
    parameter logic [31:0] MTIME_ADDR     = 32'h0200_BFF8
)(
    input  logic        clk,
    input  logic        rst,
    input  logic [63:0] time_counter_i,

    input  logic [31:0] bus_addr_i,
    input  logic [31:0] bus_wdata_i,
    input  logic        bus_we_i,
    input  logic [3:0]  bus_be_i,
    output logic [31:0] bus_rdata_o,
    output logic        bus_hit_o,

    output logic        msip_o,
    output logic        mtip_o
);

    // Preserve this architectural snapshot as a hard timing boundary.  The
    // MEM stage already gives uncached reads a registered response cycle; if
    // synthesis retimes/removes mtime, the 64-bit offset adder is pulled back
    // through the peripheral mux and into MEM/WB (16 CARRY4s in one path).
    (* DONT_TOUCH = "yes", KEEP = "yes",
       equivalent_register_removal = "no" *) logic [63:0] mtime;
    logic [63:0] mtime_offset;
    logic [63:0] mtimecmp;
    logic        msip;
    logic        mtip;

    logic [63:0] mtimecmp_next;
    logic        msip_next;
    logic [63:0] mtime_write_value;
    logic        mtime_write_en;
    logic        mtime_write_pending_q;
    logic [63:0] mtime_write_data_q;

    logic hit_msip;
    logic hit_mtimecmp_lo;
    logic hit_mtimecmp_hi;
    logic hit_mtime_lo;
    logic hit_mtime_hi;

    assign hit_msip        = (bus_addr_i == MSIP_ADDR);
    assign hit_mtimecmp_lo = (bus_addr_i == MTIMECMP_ADDR);
    assign hit_mtimecmp_hi = (bus_addr_i == MTIMECMP_ADDR + 32'd4);
    assign hit_mtime_lo    = (bus_addr_i == MTIME_ADDR);
    assign hit_mtime_hi    = (bus_addr_i == MTIME_ADDR + 32'd4);

    assign bus_hit_o = hit_msip || hit_mtimecmp_lo || hit_mtimecmp_hi || hit_mtime_lo || hit_mtime_hi;

    assign msip_o = msip;
    assign mtip_o = mtip;

    function automatic [31:0] apply_wstrb32(
        input [31:0] old_value,
        input [31:0] new_value,
        input [3:0]  byte_en
    );
        begin
            apply_wstrb32[7:0]   = byte_en[0] ? new_value[7:0]   : old_value[7:0];
            apply_wstrb32[15:8]  = byte_en[1] ? new_value[15:8]  : old_value[15:8];
            apply_wstrb32[23:16] = byte_en[2] ? new_value[23:16] : old_value[23:16];
            apply_wstrb32[31:24] = byte_en[3] ? new_value[31:24] : old_value[31:24];
        end
    endfunction

    always_comb begin
        mtimecmp_next = mtimecmp;
        msip_next     = msip;
        // Preserve a preceding queued half-word write when software updates
        // MTIME_LO and MTIME_HI in consecutive cycles.
        mtime_write_value = mtime_write_pending_q
                          ? mtime_write_data_q
                          : mtime;
        mtime_write_en = 1'b0;

        if (bus_we_i && bus_hit_o) begin
            if (hit_msip) begin
                msip_next = bus_wdata_i[0];
            end else if (hit_mtimecmp_lo) begin
                mtimecmp_next[31:0] = apply_wstrb32(mtimecmp[31:0], bus_wdata_i, bus_be_i);
            end else if (hit_mtimecmp_hi) begin
                mtimecmp_next[63:32] = apply_wstrb32(mtimecmp[63:32], bus_wdata_i, bus_be_i);
            end else if (hit_mtime_lo) begin
                mtime_write_value[31:0] = apply_wstrb32(
                    mtime_write_value[31:0], bus_wdata_i, bus_be_i);
                mtime_write_en = 1'b1;
            end else if (hit_mtime_hi) begin
                mtime_write_value[63:32] = apply_wstrb32(
                    mtime_write_value[63:32], bus_wdata_i, bus_be_i);
                mtime_write_en = 1'b1;
            end
        end
    end

    // The wide write payload deliberately has no reset.  Its one-bit pending
    // token masks it until a real MMIO write has filled the register, avoiding
    // another high-fanout asynchronous reset bank.
    always_ff @(posedge clk) begin
        if (mtime_write_en)
            mtime_write_data_q <= mtime_write_value;
    end

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            mtime_offset <= 64'd0;
            mtime <= 64'd0;
            mtimecmp <= 64'hFFFF_FFFF_FFFF_FFFF;
            msip     <= 1'b0;
            mtip     <= 1'b0;
            mtime_write_pending_q <= 1'b0;
        end else begin
            // MMIO decode/byte merging ends at mtime_write_data_q.  One cycle
            // later, only local registers feed the 64-bit offset subtraction
            // and MTIME update, cutting the former bus-address -> CARRY4 path.
            mtime_write_pending_q <= mtime_write_en;
            if (mtime_write_pending_q) begin
                mtime_offset <= mtime_write_data_q - time_counter_i;
                mtime        <= mtime_write_data_q;
            end else begin
                mtime <= time_counter_i + mtime_offset;
            end
            mtimecmp <= mtimecmp_next;
            msip     <= msip_next;

            // 时序优化：
            // mtip 只依赖已经寄存的 mtime / mtimecmp，
            // 不再依赖当前周期 bus_addr_i / bus_wdata_i / bus_we_i 形成的 next-state。
            // 这样会让 mtimecmp 写入对 mtip 的影响晚 1 拍，但功能上可接受。
            mtip <= (mtime >= mtimecmp);
        end
    end

    always_comb begin
        unique case (1'b1)
            hit_msip:        bus_rdata_o = {31'd0, msip};
            hit_mtimecmp_lo: bus_rdata_o = mtimecmp[31:0];
            hit_mtimecmp_hi: bus_rdata_o = mtimecmp[63:32];
            hit_mtime_lo:    bus_rdata_o = mtime[31:0];
            hit_mtime_hi:    bus_rdata_o = mtime[63:32];
            default:         bus_rdata_o = 32'd0;
        endcase
    end

endmodule
