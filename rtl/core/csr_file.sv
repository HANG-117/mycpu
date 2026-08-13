module csr_file import cpu_csr_pkg::*; (
    input  logic        clk,
    input  logic        rst,

    // EX 阶段 CSR 读
    input  logic [11:0] csr_raddr_i,
    output logic [31:0] csr_rdata_o,
    output logic        csr_illegal_o,

    // WB/commit 阶段 CSR 写
    input  logic        csr_we_i,
    input  logic [11:0] csr_waddr_i,
    input  logic [31:0] csr_wdata_i,

    // trap 进入。trap = exception 或 interrupt 导致 CPU 跳去处理入口。
    input  logic        trap_enter_i,
    input  logic        trap_is_irq_i,
    input  logic [31:0] trap_pc_i,
    input  logic [31:0] trap_cause_i,
    input  logic [31:0] trap_tval_i,

    // mret。mret = 从 machine trap handler 返回。
    input  logic        mret_i,

    // 退休计数
    input  logic        commit_i,

    // 中断源
    input  logic        msip_i,
    input  logic        mtip_i,
    input  logic        meip_i,
    input  logic [63:0] time_counter_i,

    output logic [31:0] mtvec_o,
    output logic [31:0] mepc_o,
    output logic        irq_pending_o,
    output logic [31:0] irq_cause_o,

    // 当前特权级输出给 id_stage，用于决定 ecall cause
    output logic [1:0]  current_priv_o
);

    logic [31:0] mstatus;
    logic [31:0] mie;
    logic [31:0] mtvec;
    logic [31:0] mscratch;
    logic [31:0] mepc;
    logic [31:0] mcause;
    logic [31:0] mtval;

    logic [63:0] mcycle;
    logic [63:0] minstret;

    logic [31:0] mip_comb;
    logic [31:0] misa_const;
    logic        msip_q;
    logic        mtip_q;
    logic        meip_q;

    // Compatibility CSR stubs.
    // 这些 CSR 先只保证读写合法，不真正启用分页/PMP/扩展状态。
    // 当前 rv32ui-v 测试期望 satp 读回 0，因此这里保持为只读 0、写忽略。
    logic [31:0] satp;
    logic [31:0] mnstatus;

    logic [31:0] pmpcfg0;
    logic [31:0] pmpcfg1;
    logic [31:0] pmpcfg2;
    logic [31:0] pmpcfg3;

    logic [31:0] pmpaddr0;
    logic [31:0] pmpaddr1;
    logic [31:0] pmpaddr2;
    logic [31:0] pmpaddr3;
    logic [31:0] pmpaddr4;
    logic [31:0] pmpaddr5;
    logic [31:0] pmpaddr6;
    logic [31:0] pmpaddr7;
    logic [31:0] pmpaddr8;
    logic [31:0] pmpaddr9;
    logic [31:0] pmpaddr10;
    logic [31:0] pmpaddr11;
    logic [31:0] pmpaddr12;
    logic [31:0] pmpaddr13;
    logic [31:0] pmpaddr14;
    logic [31:0] pmpaddr15;

    logic [31:0] medeleg;
    logic [31:0] mideleg;
    logic [31:0] mcounteren;

    // 当前特权级。当前先只做最小 U/M 兼容：
    // reset 在 M-mode；
    // mret 根据 mstatus.MPP 返回；
    // trap 进入 M-mode；
    // ecall cause 由 id_stage 根据 current_priv 决定。
    logic [1:0] current_priv;

    assign misa_const = 32'h4000_1100; // RV32 + I + M
    assign mtvec_o = mtvec;
    assign mepc_o  = {mepc[31:2], 2'b00};
    assign current_priv_o = current_priv;

    always_comb begin
        mip_comb = 32'b0;
        mip_comb[IRQ_MSIP] = msip_q;
        mip_comb[IRQ_MTIP] = mtip_q;
        mip_comb[IRQ_MEIP] = meip_q;
    end

    always_comb begin
        csr_illegal_o = 1'b0;
        unique case (csr_raddr_i)
            CSR_MSTATUS:   csr_rdata_o = mstatus;
            CSR_MISA:      csr_rdata_o = misa_const;
            CSR_MIE:       csr_rdata_o = mie;
            CSR_MTVEC:     csr_rdata_o = mtvec;
            CSR_MSCRATCH:  csr_rdata_o = mscratch;
            CSR_MEPC:      csr_rdata_o = {mepc[31:2], 2'b00};
            CSR_MCAUSE:    csr_rdata_o = mcause;
            CSR_MTVAL:     csr_rdata_o = mtval;
            CSR_MIP:       csr_rdata_o = mip_comb;

            CSR_SATP:      csr_rdata_o = 32'b0;

            CSR_PMPCFG0:   csr_rdata_o = pmpcfg0;
            CSR_PMPCFG1:   csr_rdata_o = pmpcfg1;
            CSR_PMPCFG2:   csr_rdata_o = pmpcfg2;
            CSR_PMPCFG3:   csr_rdata_o = pmpcfg3;

            CSR_PMPADDR0:  csr_rdata_o = pmpaddr0;
            CSR_PMPADDR1:  csr_rdata_o = pmpaddr1;
            CSR_PMPADDR2:  csr_rdata_o = pmpaddr2;
            CSR_PMPADDR3:  csr_rdata_o = pmpaddr3;
            CSR_PMPADDR4:  csr_rdata_o = pmpaddr4;
            CSR_PMPADDR5:  csr_rdata_o = pmpaddr5;
            CSR_PMPADDR6:  csr_rdata_o = pmpaddr6;
            CSR_PMPADDR7:  csr_rdata_o = pmpaddr7;
            CSR_PMPADDR8:  csr_rdata_o = pmpaddr8;
            CSR_PMPADDR9:  csr_rdata_o = pmpaddr9;
            CSR_PMPADDR10: csr_rdata_o = pmpaddr10;
            CSR_PMPADDR11: csr_rdata_o = pmpaddr11;
            CSR_PMPADDR12: csr_rdata_o = pmpaddr12;
            CSR_PMPADDR13: csr_rdata_o = pmpaddr13;
            CSR_PMPADDR14: csr_rdata_o = pmpaddr14;
            CSR_PMPADDR15: csr_rdata_o = pmpaddr15;

            CSR_MEDELEG:    csr_rdata_o = medeleg;
            CSR_MIDELEG:    csr_rdata_o = mideleg;
            CSR_MCOUNTEREN: csr_rdata_o = mcounteren;

            CSR_MNSTATUS:  csr_rdata_o = mnstatus;

            CSR_MVENDORID: csr_rdata_o = 32'b0;
            CSR_MARCHID:   csr_rdata_o = 32'b0;
            CSR_MIMPID:    csr_rdata_o = 32'b0;

            CSR_MCYCLE:    csr_rdata_o = mcycle[31:0];
            CSR_MCYCLEH:   csr_rdata_o = mcycle[63:32];
            CSR_MINSTRET:  csr_rdata_o = minstret[31:0];
            CSR_MINSTRETH: csr_rdata_o = minstret[63:32];
            CSR_CYCLE:     csr_rdata_o = mcycle[31:0];
            CSR_CYCLEH:    csr_rdata_o = mcycle[63:32];
            CSR_TIME:      csr_rdata_o = time_counter_i[31:0];
            CSR_TIMEH:     csr_rdata_o = time_counter_i[63:32];
            CSR_INSTRET:   csr_rdata_o = minstret[31:0];
            CSR_INSTRETH:  csr_rdata_o = minstret[63:32];
            CSR_MHARTID:   csr_rdata_o = 32'b0;

            default: begin
                csr_rdata_o   = 32'b0;
                csr_illegal_o = 1'b1;
            end
        endcase
    end

    logic [31:0] enabled_irq;
    assign enabled_irq = mie & mip_comb;

    always_comb begin
        irq_pending_o = 1'b0;
        irq_cause_o   = 32'b0;

        if (mstatus[MSTATUS_MIE]) begin
            // 简化优先级：外部 > 软件 > 定时器
            if (enabled_irq[IRQ_MEIP]) begin
                irq_pending_o = 1'b1;
                irq_cause_o   = CAUSE_MEI;
            end else if (enabled_irq[IRQ_MSIP]) begin
                irq_pending_o = 1'b1;
                irq_cause_o   = CAUSE_MSI;
            end else if (enabled_irq[IRQ_MTIP]) begin
                irq_pending_o = 1'b1;
                irq_cause_o   = CAUSE_MTI;
            end
        end
    end

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            mstatus  <= 32'b0;
            mie      <= 32'b0;
            mtvec    <= 32'b0;
            mscratch <= 32'b0;
            mepc     <= 32'b0;
            mcause   <= 32'b0;
            mtval    <= 32'b0;
            mcycle   <= 64'b0;
            minstret <= 64'b0;

            satp     <= 32'b0;
            mnstatus <= 32'b0;

            pmpcfg0  <= 32'b0;
            pmpcfg1  <= 32'b0;
            pmpcfg2  <= 32'b0;
            pmpcfg3  <= 32'b0;

            pmpaddr0  <= 32'b0;
            pmpaddr1  <= 32'b0;
            pmpaddr2  <= 32'b0;
            pmpaddr3  <= 32'b0;
            pmpaddr4  <= 32'b0;
            pmpaddr5  <= 32'b0;
            pmpaddr6  <= 32'b0;
            pmpaddr7  <= 32'b0;
            pmpaddr8  <= 32'b0;
            pmpaddr9  <= 32'b0;
            pmpaddr10 <= 32'b0;
            pmpaddr11 <= 32'b0;
            pmpaddr12 <= 32'b0;
            pmpaddr13 <= 32'b0;
            pmpaddr14 <= 32'b0;
            pmpaddr15 <= 32'b0;

            medeleg    <= 32'b0;
            mideleg    <= 32'b0;
            mcounteren <= 32'b0;

            current_priv <= PRIV_M;
            msip_q <= 1'b0;
            mtip_q <= 1'b0;
            meip_q <= 1'b0;
        end else begin
            // Interrupt sources are asynchronous architectural events, not a
            // same-cycle pipeline control result.  Sample them at the CSR
            // boundary so CLINT/board routing cannot feed combinationally
            // through irq_pending, trap-kill and every pipeline ready/CE net.
            // Level-triggered sources remain pending until software clears
            // the source; the only visible change is one cycle of latency.
            msip_q <= msip_i;
            mtip_q <= mtip_i;
            meip_q <= meip_i;
            mcycle <= mcycle + 64'd1;

            if (commit_i) begin
                minstret <= minstret + 64'd1;
            end

            if (csr_we_i) begin
                unique case (csr_waddr_i)
                    CSR_MSTATUS: begin
                        mstatus[MSTATUS_MIE]  <= csr_wdata_i[MSTATUS_MIE];
                        mstatus[MSTATUS_MPIE] <= csr_wdata_i[MSTATUS_MPIE];

                        // 允许软件写 MPP。
                        // riscv-tests 会配置 MPP=U，然后 mret 进入 U-mode 测试主体。
                        mstatus[MSTATUS_MPP_H:MSTATUS_MPP_L]
                            <= csr_wdata_i[MSTATUS_MPP_H:MSTATUS_MPP_L];
                    end

                    CSR_MIE: begin
                        mie[IRQ_MSIP] <= csr_wdata_i[IRQ_MSIP];
                        mie[IRQ_MTIP] <= csr_wdata_i[IRQ_MTIP];
                        mie[IRQ_MEIP] <= csr_wdata_i[IRQ_MEIP];
                    end

                    CSR_MTVEC:    mtvec    <= {csr_wdata_i[31:2], csr_wdata_i[1:0]};
                    CSR_MSCRATCH: mscratch <= csr_wdata_i;
                    CSR_MEPC:     mepc     <= {csr_wdata_i[31:2], 2'b00};
                    CSR_MCAUSE:   mcause   <= csr_wdata_i;
                    CSR_MTVAL:    mtval    <= csr_wdata_i;

                    CSR_MCYCLE:    mcycle[31:0]     <= csr_wdata_i;
                    CSR_MCYCLEH:   mcycle[63:32]    <= csr_wdata_i;
                    CSR_MINSTRET:  minstret[31:0]   <= csr_wdata_i;
                    CSR_MINSTRETH: minstret[63:32]  <= csr_wdata_i;

                    CSR_SATP: begin
                        // 保持兼容但不启用分页：读回固定为 0，写入忽略。
                        satp <= 32'b0;
                    end

                    CSR_PMPCFG0: pmpcfg0 <= csr_wdata_i;
                    CSR_PMPCFG1: pmpcfg1 <= csr_wdata_i;
                    CSR_PMPCFG2: pmpcfg2 <= csr_wdata_i;
                    CSR_PMPCFG3: pmpcfg3 <= csr_wdata_i;

                    CSR_PMPADDR0:  pmpaddr0  <= csr_wdata_i;
                    CSR_PMPADDR1:  pmpaddr1  <= csr_wdata_i;
                    CSR_PMPADDR2:  pmpaddr2  <= csr_wdata_i;
                    CSR_PMPADDR3:  pmpaddr3  <= csr_wdata_i;
                    CSR_PMPADDR4:  pmpaddr4  <= csr_wdata_i;
                    CSR_PMPADDR5:  pmpaddr5  <= csr_wdata_i;
                    CSR_PMPADDR6:  pmpaddr6  <= csr_wdata_i;
                    CSR_PMPADDR7:  pmpaddr7  <= csr_wdata_i;
                    CSR_PMPADDR8:  pmpaddr8  <= csr_wdata_i;
                    CSR_PMPADDR9:  pmpaddr9  <= csr_wdata_i;
                    CSR_PMPADDR10: pmpaddr10 <= csr_wdata_i;
                    CSR_PMPADDR11: pmpaddr11 <= csr_wdata_i;
                    CSR_PMPADDR12: pmpaddr12 <= csr_wdata_i;
                    CSR_PMPADDR13: pmpaddr13 <= csr_wdata_i;
                    CSR_PMPADDR14: pmpaddr14 <= csr_wdata_i;
                    CSR_PMPADDR15: pmpaddr15 <= csr_wdata_i;

                    CSR_MEDELEG: begin
                        // 兼容 stub：只保存值，不真正做异常委托。
                        medeleg <= csr_wdata_i;
                    end

                    CSR_MIDELEG: begin
                        // 兼容 stub：只保存值，不真正做中断委托。
                        mideleg <= csr_wdata_i;
                    end

                    CSR_MCOUNTEREN: begin
                        // 兼容 stub：只保存值，不真正限制低特权级访问 counter。
                        mcounteren <= csr_wdata_i;
                    end

                    CSR_MNSTATUS: begin
                        // 兼容 stub：允许写，暂不实现实际语义。
                        mnstatus <= csr_wdata_i;
                    end

                    CSR_MVENDORID,
                    CSR_MARCHID,
                    CSR_MIMPID: begin
                        // read-only information CSR，写忽略。
                    end

                    default: begin
                    end
                endcase
            end

            // trap side effect 放在 CSR 普通写之后，避免异常入口状态被覆盖。
            if (trap_enter_i) begin
                mepc   <= {trap_pc_i[31:2], 2'b00};
                mcause <= {trap_is_irq_i, trap_cause_i[30:0]};
                mtval  <= trap_tval_i;

                // 进入 trap：
                // MPIE <= MIE
                // MIE  <= 0
                // MPP  <= trap 前的 current_priv
                // current_priv <= M
                mstatus[MSTATUS_MPIE] <= mstatus[MSTATUS_MIE];
                mstatus[MSTATUS_MIE]  <= 1'b0;
                mstatus[MSTATUS_MPP_H:MSTATUS_MPP_L] <= current_priv;

                current_priv <= PRIV_M;
            end else if (mret_i) begin
                // mret：
                // MIE <= MPIE
                // MPIE <= 1
                // current_priv <= MPP
                // MPP <= U
                mstatus[MSTATUS_MIE]  <= mstatus[MSTATUS_MPIE];
                mstatus[MSTATUS_MPIE] <= 1'b1;

                current_priv <= mstatus[MSTATUS_MPP_H:MSTATUS_MPP_L];

                // 与 Spike/RISC-V 标准行为对齐：mret 后 MPP 清为 U。
                mstatus[MSTATUS_MPP_H:MSTATUS_MPP_L] <= PRIV_U;
            end
        end
    end

endmodule
