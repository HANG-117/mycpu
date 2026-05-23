    .option norvc
    .section .text
    .globl _start

_start:
    # ============================================================
    # Test 1: EX/MEM forwarding
    #
    # addi t0 生成结果后，下一条 addi 立刻使用 t0。
    # 如果 ForwardA 的 EX/MEM 路径坏了，这里会错。
    # ============================================================
    addi t0, x0, 5
    addi t1, t0, 7          # t1 = 12, 需要 t0 EX/MEM forward
    add  t2, t1, t0         # t2 = 17, t1 需要 EX/MEM forward
    addi t3, x0, 17
    bne  t2, t3, fail_1

    # ============================================================
    # Test 2: MEM/WB forwarding
    #
    # 中间插入一条无关指令，让 producer 到 MEM/WB。
    # 如果 MEM/WB -> EX 的 wb_wdata_i 路径坏了，这里会错。
    # ============================================================
    addi s0, x0, 11
    addi s1, x0, 1
    add  s2, s0, s1         # s2 = 12，s0 大概率来自 MEM/WB forward
    addi s3, x0, 12
    bne  s2, s3, fail_2

    # ============================================================
    # Test 3: store data forwarding
    #
    # 这个非常关键。
    # 如果 ex_stage 里忘了：
    #   data_o.rs2_val = ex_rs2_val;
    # 而仍然写成：
    #   data_o.rs2_val = ex_rs2_val_i;
    # 那么 sw 会写入旧值，load 回来会错。
    # ============================================================
    li   t4, 0x80100000
    li   t5, 0x12345678
    sw   t5, 0(t4)          # store data 需要 ForwardB
    lw   t6, 0(t4)
    bne  t6, t5, fail_3

    # ============================================================
    # Test 4: load-use stall + forward
    #
    # 虽然这次没有改 load-use，但它能检查控制逻辑有没有被误伤。
    # ============================================================
    lw   a1, 0(t4)
    addi a2, a1, 1
    li   a3, 0x12345679
    bne  a2, a3, fail_4

    # ============================================================
    # Test 5: branch compare forwarding
    #
    # branch/jump_check 使用的 rs1/rs2 必须是 forwarded 后的值。
    # 如果 jump_check 仍然吃旧值，会跳错。
    # ============================================================
    addi a4, x0, 9
    addi a5, a4, 0          # a5 依赖 a4
    beq  a5, a4, branch_ok
    j    fail_5

branch_ok:
    # ============================================================
    # Test 6: CSR rs1 forwarding
    #
    # csrw mscratch, a6 的 rs1 来源也必须是 forwarded 后的 ex_rs1_val。
    # 如果 csr_src 还用旧的 ex_rs1_val_i，可能写入旧值。
    # ============================================================
    li   a6, 0x5a5
    csrw mscratch, a6
    csrr a7, mscratch
    bne  a7, a6, fail_6

    # ============================================================
    # Test 7: MUL result forwarding
    #
    # mul 结果写入后，下一条 addi 立刻使用 s6。
    # 如果 wb_sel == MUL 的 EX/MEM forward 源接错，这里会错。
    # ============================================================
    addi s4, x0, 3
    addi s5, x0, 4
    mul  s6, s4, s5         # s6 = 12
    addi s7, s6, 1          # s7 = 13
    addi s8, x0, 13
    bne  s7, s8, fail_7

    # ============================================================
    # Test 8: JAL link value sanity
    #
    # JAL 的 rd = pc + 4 最终要能被后续指令看到。
    # 这不一定严格测 EX/MEM forwarding，但能顺手检查 wb_sel=pc_plus4。
    # ============================================================
    jal  ra, jal_target

jal_target:
    beq  ra, x0, fail_8

pass:
    li   a0, 0
    ecall

fail_1:
    li   a0, 1
    ecall

fail_2:
    li   a0, 2
    ecall

fail_3:
    li   a0, 3
    ecall

fail_4:
    li   a0, 4
    ecall

fail_5:
    li   a0, 5
    ecall

fail_6:
    li   a0, 6
    ecall

fail_7:
    li   a0, 7
    ecall

fail_8:
    li   a0, 8
    ecall

    .section .bss
    .align 4
data_area:
    .word 0