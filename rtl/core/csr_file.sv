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

    // 中断源，第一轮可在 myCPU 里全部 tie 0
    input  logic        msip_i,
    input  logic        mtip_i,
    input  logic        meip_i,

    output logic [31:0] mtvec_o,
    output logic [31:0] mepc_o,
    output logic        irq_pending_o,
    output logic [31:0] irq_cause_o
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

    assign misa_const = 32'h4000_1100; // RV32 + I + M
    assign mtvec_o = mtvec;
    assign mepc_o  = {mepc[31:2], 2'b00};

    always_comb begin
        mip_comb = 32'b0;
        mip_comb[IRQ_MSIP] = msip_i;
        mip_comb[IRQ_MTIP] = mtip_i;
        mip_comb[IRQ_MEIP] = meip_i;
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
            CSR_MCYCLE:    csr_rdata_o = mcycle[31:0];
            CSR_MCYCLEH:   csr_rdata_o = mcycle[63:32];
            CSR_MINSTRET:  csr_rdata_o = minstret[31:0];
            CSR_MINSTRETH: csr_rdata_o = minstret[63:32];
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
        end else begin
            mcycle <= mcycle + 64'd1;
            if (commit_i) begin
                minstret <= minstret + 64'd1;
            end

            if (csr_we_i) begin
                unique case (csr_waddr_i)
                    CSR_MSTATUS: begin
                        mstatus[MSTATUS_MIE]  <= csr_wdata_i[MSTATUS_MIE];
                        mstatus[MSTATUS_MPIE] <= csr_wdata_i[MSTATUS_MPIE];
                        mstatus[MSTATUS_MPP_H:MSTATUS_MPP_L] <= 2'b11; // 只支持 M-mode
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
                    CSR_MCYCLE:   mcycle[31:0]    <= csr_wdata_i;
                    CSR_MCYCLEH:  mcycle[63:32]   <= csr_wdata_i;
                    CSR_MINSTRET: minstret[31:0]  <= csr_wdata_i;
                    CSR_MINSTRETH:minstret[63:32] <= csr_wdata_i;
                    default: ;
                endcase
            end

            // trap side effect 放在 CSR 普通写之后，避免异常入口状态被覆盖。
            if (trap_enter_i) begin
                mepc   <= {trap_pc_i[31:2], 2'b00};
                mcause <= {trap_is_irq_i, trap_cause_i[30:0]};
                mtval  <= trap_tval_i;

                mstatus[MSTATUS_MPIE] <= mstatus[MSTATUS_MIE];
                mstatus[MSTATUS_MIE]  <= 1'b0;
                mstatus[MSTATUS_MPP_H:MSTATUS_MPP_L] <= 2'b11;
            end 
            else if (mret_i) begin
                mstatus[MSTATUS_MIE]  <= mstatus[MSTATUS_MPIE];
                mstatus[MSTATUS_MPIE] <= 1'b1;

                // 与 Spike/RISC-V 标准行为对齐：
                // mret 后清 MPP，避免 mstatus 读出 0x1888，而 Spike 为 0x0088。
                mstatus[MSTATUS_MPP_H:MSTATUS_MPP_L] <= 2'b00;
            end
        end
    end

endmodule
