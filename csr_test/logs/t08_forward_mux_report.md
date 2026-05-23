# t08_forward_mux Report

LOG: csr_test/logs/t08_forward_mux.log
FINAL_A0: 0x00000000
VERDICT: PASS
DETAIL: all forwarding smoke tests passed

## Important
14905:[TRAPDBG] PC=0x00000038 INST=0x000eaf83 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
14907:[Commit 3700] PC: 0x00000038 | Inst: 0x000eaf83  ==>  Write x31 = 0x12345678
14908:[RTL-ONLY] Observe x31 = 0x12345678, continue...
14910:[TRAPDBG] PC=0x0000003c INST=0x07ef9863 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
14914:[TRAPDBG] PC=0x00000040 INST=0x000ea583 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
14918:[TRAPDBG] PC=0x00000044 INST=0x00158613 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
14922:[TRAPDBG] PC=0x00000048 INST=0x123456b7 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
14926:[TRAPDBG] PC=0x0000004c INST=0x67968693 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
14930:[TRAPDBG] PC=0x00000050 INST=0x06d61263 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
14934:[TRAPDBG] PC=0x00000054 INST=0x00900713 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
14938:[TRAPDBG] PC=0x00000058 INST=0x00070793 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
14942:[TRAPDBG] PC=0x0000005c INST=0x00e78463 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
14946:[TRAPDBG] PC=0x00000064 INST=0x5a500813 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
14950:[TRAPDBG] PC=0x00000068 INST=0x34081073 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
14954:[TRAPDBG] PC=0x0000006c INST=0x340028f3 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
14958:[TRAPDBG] PC=0x00000070 INST=0x05089a63 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
14962:[TRAPDBG] PC=0x00000074 INST=0x00300a13 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
14966:[TRAPDBG] PC=0x00000078 INST=0x00400a93 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
14970:[TRAPDBG] PC=0x0000007c INST=0x035a0b33 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
14974:[TRAPDBG] PC=0x00000080 INST=0x001b0b93 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
14978:[TRAPDBG] PC=0x00000084 INST=0x00d00c13 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
14982:[TRAPDBG] PC=0x00000088 INST=0x058b9263 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
14986:[TRAPDBG] PC=0x0000008c INST=0x004000ef exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
14990:[TRAPDBG] PC=0x00000090 INST=0x04008263 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
14994:[TRAPDBG] PC=0x00000094 INST=0x00000513 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
14996:[Commit 3722] PC: 0x00000094 | Inst: 0x00000513  ==>  Write x10 = 0x00000000
14998:[TRAPDBG] PC=0x00000098 INST=0x00000073 exc_valid=1 exc_cause=0x0000000b sys_ecall=1 sys_mret=0 trap_enter=1 trap_redirect_valid=1 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15002:[TRAPDBG] PC=0x00000000 INST=0x00500293 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15006:[TRAPDBG] PC=0x00000004 INST=0x00728313 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15010:[TRAPDBG] PC=0x00000008 INST=0x005303b3 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15014:[TRAPDBG] PC=0x0000000c INST=0x01100e13 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15018:[TRAPDBG] PC=0x00000010 INST=0x09c39663 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15022:[TRAPDBG] PC=0x00000014 INST=0x00b00413 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15026:[TRAPDBG] PC=0x00000018 INST=0x00100493 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15030:[TRAPDBG] PC=0x0000001c INST=0x00940933 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15034:[TRAPDBG] PC=0x00000020 INST=0x00c00993 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15038:[TRAPDBG] PC=0x00000024 INST=0x09391063 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15042:[TRAPDBG] PC=0x00000028 INST=0x80100eb7 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15046:[TRAPDBG] PC=0x0000002c INST=0x12345f37 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15050:[TRAPDBG] PC=0x00000030 INST=0x678f0f13 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15054:[TRAPDBG] PC=0x00000034 INST=0x01eea023 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15058:[TRAPDBG] PC=0x00000038 INST=0x000eaf83 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15060:[Commit 3738] PC: 0x00000038 | Inst: 0x000eaf83  ==>  Write x31 = 0x12345678
15061:[RTL-ONLY] Observe x31 = 0x12345678, continue...
15063:[TRAPDBG] PC=0x0000003c INST=0x07ef9863 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15067:[TRAPDBG] PC=0x00000040 INST=0x000ea583 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15071:[TRAPDBG] PC=0x00000044 INST=0x00158613 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15075:[TRAPDBG] PC=0x00000048 INST=0x123456b7 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15079:[TRAPDBG] PC=0x0000004c INST=0x67968693 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15083:[TRAPDBG] PC=0x00000050 INST=0x06d61263 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15087:[TRAPDBG] PC=0x00000054 INST=0x00900713 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15091:[TRAPDBG] PC=0x00000058 INST=0x00070793 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15095:[TRAPDBG] PC=0x0000005c INST=0x00e78463 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15099:[TRAPDBG] PC=0x00000064 INST=0x5a500813 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15103:[TRAPDBG] PC=0x00000068 INST=0x34081073 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15107:[TRAPDBG] PC=0x0000006c INST=0x340028f3 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15111:[TRAPDBG] PC=0x00000070 INST=0x05089a63 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15115:[TRAPDBG] PC=0x00000074 INST=0x00300a13 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15119:[TRAPDBG] PC=0x00000078 INST=0x00400a93 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15123:[TRAPDBG] PC=0x0000007c INST=0x035a0b33 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15127:[TRAPDBG] PC=0x00000080 INST=0x001b0b93 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15131:[TRAPDBG] PC=0x00000084 INST=0x00d00c13 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15135:[TRAPDBG] PC=0x00000088 INST=0x058b9263 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15139:[TRAPDBG] PC=0x0000008c INST=0x004000ef exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15143:[TRAPDBG] PC=0x00000090 INST=0x04008263 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15147:[TRAPDBG] PC=0x00000094 INST=0x00000513 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15149:[Commit 3760] PC: 0x00000094 | Inst: 0x00000513  ==>  Write x10 = 0x00000000
15151:[TRAPDBG] PC=0x00000098 INST=0x00000073 exc_valid=1 exc_cause=0x0000000b sys_ecall=1 sys_mret=0 trap_enter=1 trap_redirect_valid=1 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15155:[TRAPDBG] PC=0x00000000 INST=0x00500293 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15159:[TRAPDBG] PC=0x00000004 INST=0x00728313 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15163:[TRAPDBG] PC=0x00000008 INST=0x005303b3 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15167:[TRAPDBG] PC=0x0000000c INST=0x01100e13 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15171:[TRAPDBG] PC=0x00000010 INST=0x09c39663 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15175:[TRAPDBG] PC=0x00000014 INST=0x00b00413 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15179:[TRAPDBG] PC=0x00000018 INST=0x00100493 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15183:[TRAPDBG] PC=0x0000001c INST=0x00940933 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15187:[TRAPDBG] PC=0x00000020 INST=0x00c00993 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15191:[TRAPDBG] PC=0x00000024 INST=0x09391063 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15195:[TRAPDBG] PC=0x00000028 INST=0x80100eb7 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
15199:[TRAPDBG] PC=0x0000002c INST=0x12345f37 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098

## Tail
[TRAPDBG] PC=0x00000090 INST=0x04008263 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
[Retirement] PC: 0x00000090
[Commit 3759] PC: 0x00000090 | Inst: 0x04008263  ==>  (No Reg Write)
[Commit] PC=0x00000094 INST=0x00000513 rd_wen=1 rd=10 wdata=0x00000000
[TRAPDBG] PC=0x00000094 INST=0x00000513 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
[Retirement] PC: 0x00000094
[Commit 3760] PC: 0x00000094 | Inst: 0x00000513  ==>  Write x10 = 0x00000000
[Commit] PC=0x00000098 INST=0x00000073 rd_wen=0 rd=0 wdata=0x00000000
[TRAPDBG] PC=0x00000098 INST=0x00000073 exc_valid=1 exc_cause=0x0000000b sys_ecall=1 sys_mret=0 trap_enter=1 trap_redirect_valid=1 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
[Retirement] PC: 0x00000098
[Commit 3761] PC: 0x00000098 | Inst: 0x00000073  ==>  (No Reg Write)
[Commit] PC=0x00000000 INST=0x00500293 rd_wen=1 rd=5 wdata=0x00000005
[TRAPDBG] PC=0x00000000 INST=0x00500293 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
[Retirement] PC: 0x00000000
[Commit 3762] PC: 0x00000000 | Inst: 0x00500293  ==>  Write x5 = 0x00000005
[Commit] PC=0x00000004 INST=0x00728313 rd_wen=1 rd=6 wdata=0x0000000c
[TRAPDBG] PC=0x00000004 INST=0x00728313 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
[Retirement] PC: 0x00000004
[Commit 3763] PC: 0x00000004 | Inst: 0x00728313  ==>  Write x6 = 0x0000000c
[Commit] PC=0x00000008 INST=0x005303b3 rd_wen=1 rd=7 wdata=0x00000011
[TRAPDBG] PC=0x00000008 INST=0x005303b3 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
[Retirement] PC: 0x00000008
[Commit 3764] PC: 0x00000008 | Inst: 0x005303b3  ==>  Write x7 = 0x00000011
[Commit] PC=0x0000000c INST=0x01100e13 rd_wen=1 rd=28 wdata=0x00000011
[TRAPDBG] PC=0x0000000c INST=0x01100e13 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
[Retirement] PC: 0x0000000c
[Commit 3765] PC: 0x0000000c | Inst: 0x01100e13  ==>  Write x28 = 0x00000011
[Commit] PC=0x00000010 INST=0x09c39663 rd_wen=0 rd=12 wdata=0x00000000
[TRAPDBG] PC=0x00000010 INST=0x09c39663 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
[Retirement] PC: 0x00000010
[Commit 3766] PC: 0x00000010 | Inst: 0x09c39663  ==>  (No Reg Write)
[Commit] PC=0x00000014 INST=0x00b00413 rd_wen=1 rd=8 wdata=0x0000000b
[TRAPDBG] PC=0x00000014 INST=0x00b00413 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
[Retirement] PC: 0x00000014
[Commit 3767] PC: 0x00000014 | Inst: 0x00b00413  ==>  Write x8 = 0x0000000b
[Commit] PC=0x00000018 INST=0x00100493 rd_wen=1 rd=9 wdata=0x00000001
[TRAPDBG] PC=0x00000018 INST=0x00100493 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
[Retirement] PC: 0x00000018
[Commit 3768] PC: 0x00000018 | Inst: 0x00100493  ==>  Write x9 = 0x00000001
[Commit] PC=0x0000001c INST=0x00940933 rd_wen=1 rd=18 wdata=0x0000000c
[TRAPDBG] PC=0x0000001c INST=0x00940933 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
[Retirement] PC: 0x0000001c
[Commit 3769] PC: 0x0000001c | Inst: 0x00940933  ==>  Write x18 = 0x0000000c
[Commit] PC=0x00000020 INST=0x00c00993 rd_wen=1 rd=19 wdata=0x0000000c
[TRAPDBG] PC=0x00000020 INST=0x00c00993 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
[Retirement] PC: 0x00000020
[Commit 3770] PC: 0x00000020 | Inst: 0x00c00993  ==>  Write x19 = 0x0000000c
[Commit] PC=0x00000024 INST=0x09391063 rd_wen=0 rd=0 wdata=0x00000000
[TRAPDBG] PC=0x00000024 INST=0x09391063 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
[Retirement] PC: 0x00000024
[Commit 3771] PC: 0x00000024 | Inst: 0x09391063  ==>  (No Reg Write)
[Commit] PC=0x00000028 INST=0x80100eb7 rd_wen=1 rd=29 wdata=0x80100000
[TRAPDBG] PC=0x00000028 INST=0x80100eb7 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
[Retirement] PC: 0x00000028
[Commit 3772] PC: 0x00000028 | Inst: 0x80100eb7  ==>  Write x29 = 0x80100000
[Commit] PC=0x0000002c INST=0x12345f37 rd_wen=1 rd=30 wdata=0x12345000
[TRAPDBG] PC=0x0000002c INST=0x12345f37 exc_valid=0 exc_cause=0x00000000 sys_ecall=0 sys_mret=0 trap_enter=0 trap_redirect_valid=0 trap_redirect_pc=0x00000000 mtvec=0x00000000 mepc=0x00000098
[Retirement] PC: 0x0000002c
[Commit 3773] PC: 0x0000002c | Inst: 0x12345f37  ==>  Write x30 = 0x12345000
Simulation Finished. Total committed instructions: 3774
