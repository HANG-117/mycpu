// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Tracing implementation internals

#include "verilated_vcd_c.h"
#include "VmyCPU__Syms.h"


VL_ATTR_COLD void VmyCPU___024root__trace_init_sub__TOP__0(VmyCPU___024root* vlSelf, VerilatedVcd* tracep) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root__trace_init_sub__TOP__0\n"); );
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    const int c = vlSymsp->__Vm_baseCode;
    tracep->pushPrefix("$rootio", VerilatedTracePrefixType::SCOPE_MODULE);
    tracep->declBit(c+182,0,"cpu_clk",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+183,0,"cpu_rst",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+184,0,"irom_addr",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+185,0,"irom_data",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+186,0,"perip_addr",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBit(c+187,0,"perip_wen",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+188,0,"perip_be",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 3,0);
    tracep->declBus(c+189,0,"perip_wdata",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+190,0,"perip_rdata",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+191,0,"dbg_pc",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+192,0,"dbg_wb_pc",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+193,0,"dbg_wb_addr",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 4,0);
    tracep->declBit(c+194,0,"dbg_wb_wen",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+195,0,"dbg_wb_wdata",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBit(c+196,0,"dbg_wb_valid",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->popPrefix();
    tracep->pushPrefix("myCPU", VerilatedTracePrefixType::SCOPE_MODULE);
    tracep->declBit(c+182,0,"cpu_clk",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+183,0,"cpu_rst",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+184,0,"irom_addr",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+185,0,"irom_data",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+186,0,"perip_addr",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBit(c+187,0,"perip_wen",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+188,0,"perip_be",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 3,0);
    tracep->declBus(c+189,0,"perip_wdata",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+190,0,"perip_rdata",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+191,0,"dbg_pc",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+192,0,"dbg_wb_pc",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+193,0,"dbg_wb_addr",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 4,0);
    tracep->declBit(c+194,0,"dbg_wb_wen",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+195,0,"dbg_wb_wdata",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBit(c+196,0,"dbg_wb_valid",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declArray(c+197,0,"if_data",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 95,0);
    tracep->declArray(c+138,0,"if_id_data",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 95,0);
    tracep->declBus(c+141,0,"pc_curr",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBit(c+142,0,"if_id_valid",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declArray(c+12,0,"id_ex_data",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 270,0);
    tracep->declBus(c+21,0,"id_ex_ctrl",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 21,0);
    tracep->declArray(c+127,0,"id_data",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 270,0);
    tracep->declBus(c+143,0,"id_ctrl",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 21,0);
    tracep->declBit(c+22,0,"id_ex_valid",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declArray(c+23,0,"ex_mem_data",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 261,0);
    tracep->declArray(c+32,0,"ex_data",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 261,0);
    tracep->declBus(c+41,0,"ex_mem_ctrl",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 18,0);
    tracep->declBus(c+42,0,"ex_ctrl",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 18,0);
    tracep->declBit(c+43,0,"ex_mem_valid",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declArray(c+44,0,"mem_wb_data",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 164,0);
    tracep->declArray(c+1,0,"mem_data",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 164,0);
    tracep->declBus(c+50,0,"mem_wb_ctrl",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 3,0);
    tracep->declBus(c+51,0,"mem_ctrl",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 3,0);
    tracep->declBit(c+52,0,"mem_wb_valid",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+173,0,"pc_hold",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+174,0,"if_id_hold",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+175,0,"id_ex_hold",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+176,0,"ex_mem_hold",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+200,0,"if_id_flush",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+201,0,"id_ex_flush",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+176,0,"mem_wb_flush",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+177,0,"if_pred_taken",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+9,0,"if_id_pred_taken",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+178,0,"if_pred_target",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBit(c+176,0,"mem_stall_w",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+206,0,"if_stall_w",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+53,0,"wb_rd_addr",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 4,0);
    tracep->declBit(c+54,0,"wb_rd_wen",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+55,0,"wb_rd_wdata",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+136,0,"reg_rdata1",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+137,0,"reg_rdata2",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+56,0,"shadow_ex_mem_rd",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 4,0);
    tracep->declBit(c+57,0,"shadow_ex_mem_rd_valid",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+58,0,"shadow_mem_wb_rd",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 4,0);
    tracep->declBit(c+59,0,"shadow_mem_wb_rd_valid",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+202,0,"ex_mispredict",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+60,0,"ex_recovery_pc",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+61,0,"fwd_rs1_val",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+62,0,"fwd_rs2_val",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->pushPrefix("u_bp", VerilatedTracePrefixType::SCOPE_MODULE);
    tracep->declBus(c+207,0,"BTB_AW",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::PARAMETER, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBit(c+182,0,"clk",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+183,0,"rst",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+141,0,"if_pc_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBit(c+177,0,"pred_taken_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+178,0,"pred_target_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+63,0,"mem_pc_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBit(c+179,0,"mem_is_branch_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+64,0,"mem_actual_taken_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+65,0,"mem_actual_target_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+208,0,"BTB_DEPTH",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::PARAMETER, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+209,0,"Not_Taken_Strongly",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::PARAMETER, VerilatedTraceSigType::LOGIC, false,-1, 1,0);
    tracep->declBus(c+210,0,"Not_Taken_Weakly",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::PARAMETER, VerilatedTraceSigType::LOGIC, false,-1, 1,0);
    tracep->declBus(c+211,0,"Taken_Weakly",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::PARAMETER, VerilatedTraceSigType::LOGIC, false,-1, 1,0);
    tracep->declBus(c+212,0,"Taken_Strongly",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::PARAMETER, VerilatedTraceSigType::LOGIC, false,-1, 1,0);
    tracep->declBus(c+144,0,"if_idx",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 5,0);
    tracep->declBus(c+145,0,"if_tag",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 7,0);
    tracep->declBus(c+66,0,"mem_idx",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 5,0);
    tracep->declBus(c+67,0,"mem_tag",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 7,0);
    tracep->pushPrefix("unnamedblk1", VerilatedTracePrefixType::SCOPE_MODULE);
    tracep->declBus(c+10,0,"i",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::INT, false,-1, 31,0);
    tracep->popPrefix();
    tracep->popPrefix();
    tracep->pushPrefix("u_control", VerilatedTracePrefixType::SCOPE_MODULE);
    tracep->declBus(c+146,0,"IF_ID_rs1",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 4,0);
    tracep->declBus(c+147,0,"IF_ID_rs2",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 4,0);
    tracep->declBus(c+68,0,"ID_EX_rs1",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 4,0);
    tracep->declBus(c+69,0,"ID_EX_rs2",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 4,0);
    tracep->declBus(c+70,0,"ID_EX_rd",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 4,0);
    tracep->declBus(c+56,0,"EX_MEM_rd",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 4,0);
    tracep->declBus(c+58,0,"MEM_WB_rd",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 4,0);
    tracep->declBit(c+71,0,"ID_EX_MemRead",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+57,0,"EX_MEM_RegWrite",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+59,0,"MEM_WB_RegWrite",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+202,0,"EX_Mispredict",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+176,0,"lsu_stall",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+206,0,"if_stall",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+142,0,"IF_ID_Valid",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+22,0,"ID_EX_Valid",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+43,0,"EX_MEM_Valid",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+52,0,"MEM_WB_Valid",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+72,0,"rs1_val",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+73,0,"rs2_val",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+55,0,"wb_wdata",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+74,0,"ex_mem_alu_result",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+75,0,"ex_mem_pc_plus4",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBit(c+76,0,"ex_mem_jump",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+173,0,"PC_hold",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+174,0,"IF_ID_hold",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+175,0,"ID_EX_hold",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+176,0,"EX_MEM_hold",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+200,0,"IF_ID_flush",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+201,0,"ID_EX_flush",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+176,0,"MEM_WB_flush",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+61,0,"fwd_rs1_val",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+62,0,"fwd_rs2_val",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+77,0,"fwd_ctrl",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 3,0);
    tracep->declBus(c+180,0,"stall_ctrl",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 3,0);
    tracep->declBus(c+181,0,"base_flush",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 2,0);
    tracep->declBus(c+203,0,"jump_flush",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 2,0);
    tracep->declBit(c+202,0,"jump_req",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+78,0,"ex_mem_jal_forward",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->pushPrefix("u_hfu", VerilatedTracePrefixType::SCOPE_MODULE);
    tracep->declBus(c+146,0,"IF_ID_rs1",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 4,0);
    tracep->declBus(c+147,0,"IF_ID_rs2",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 4,0);
    tracep->declBus(c+68,0,"ID_EX_rs1",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 4,0);
    tracep->declBus(c+69,0,"ID_EX_rs2",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 4,0);
    tracep->declBus(c+70,0,"ID_EX_rd",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 4,0);
    tracep->declBus(c+56,0,"EX_MEM_rd",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 4,0);
    tracep->declBus(c+58,0,"MEM_WB_rd",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 4,0);
    tracep->declBit(c+71,0,"ID_EX_MemRead",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+57,0,"EX_MEM_RegWrite",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+59,0,"MEM_WB_RegWrite",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+176,0,"lsu_stall",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+206,0,"if_stall",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+142,0,"IF_ID_Valid",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+22,0,"ID_EX_Valid",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+43,0,"EX_MEM_Valid",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+52,0,"MEM_WB_Valid",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+77,0,"fwd_ctrl_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 3,0);
    tracep->declBus(c+180,0,"stall_ctrl_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 3,0);
    tracep->declBus(c+181,0,"flush_ctrl_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 2,0);
    tracep->popPrefix();
    tracep->pushPrefix("u_ju", VerilatedTracePrefixType::SCOPE_MODULE);
    tracep->declBit(c+202,0,"EX_Mispredict_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+202,0,"jump_req_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+203,0,"jump_flush_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 2,0);
    tracep->popPrefix();
    tracep->popPrefix();
    tracep->pushPrefix("u_ex_mem_reg", VerilatedTracePrefixType::SCOPE_MODULE);
    tracep->declBit(c+182,0,"clk",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+183,0,"rst",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+176,0,"stall_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+206,0,"flush_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+22,0,"valid_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+43,0,"valid_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declArray(c+32,0,"data_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 261,0);
    tracep->declBus(c+42,0,"ctrl_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 18,0);
    tracep->declArray(c+23,0,"data_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 261,0);
    tracep->declBus(c+41,0,"ctrl_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 18,0);
    tracep->declBit(c+57,0,"shadow_ex_mem_rd_valid_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+56,0,"shadow_ex_mem_rd_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 4,0);
    tracep->declBus(c+56,0,"shadow_ex_mem_rd",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 4,0);
    tracep->declBit(c+57,0,"shadow_ex_mem_rd_valid",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->popPrefix();
    tracep->pushPrefix("u_ex_stage", VerilatedTracePrefixType::SCOPE_MODULE);
    tracep->declArray(c+12,0,"data_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 270,0);
    tracep->declBus(c+21,0,"ctrl_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 21,0);
    tracep->declBit(c+22,0,"valid_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+61,0,"ex_rs1_val_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+62,0,"ex_rs2_val_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declArray(c+32,0,"data_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 261,0);
    tracep->declBus(c+42,0,"ctrl_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 18,0);
    tracep->declBit(c+202,0,"ex_mispredict_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+60,0,"ex_recovery_pc_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+79,0,"ex_alu_rs1_o",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+80,0,"ex_alu_rs2_o",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBit(c+81,0,"ex_actual_taken",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+82,0,"ex_actual_target",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBit(c+83,0,"condition_met",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+84,0,"target_is_matched",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+85,0,"real_target_pc",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->pushPrefix("u_alu", VerilatedTracePrefixType::SCOPE_MODULE);
    tracep->declBus(c+86,0,"alu_op",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 3,0);
    tracep->declBus(c+79,0,"alu_a",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+80,0,"alu_b",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+87,0,"alu_result",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->popPrefix();
    tracep->popPrefix();
    tracep->pushPrefix("u_id", VerilatedTracePrefixType::SCOPE_MODULE);
    tracep->declBus(c+148,0,"id_pc_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+149,0,"id_instr_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+136,0,"reg_rdata1_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+137,0,"reg_rdata2_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBit(c+9,0,"if_id_pred_taken_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+150,0,"if_id_pred_target_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declArray(c+127,0,"id_data_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 270,0);
    tracep->declBus(c+143,0,"id_ctrl_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 21,0);
    tracep->pushPrefix("u_decoder", VerilatedTracePrefixType::SCOPE_MODULE);
    tracep->declBus(c+149,0,"opcode_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBit(c+151,0,"exec_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+152,0,"load_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+153,0,"store_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+154,0,"branch_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+155,0,"rd_valid_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+156,0,"jump_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+157,0,"jump_base_rs1_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+158,0,"mem_size_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 1,0);
    tracep->declBit(c+159,0,"mem_unsigned_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+160,0,"alu_op_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 3,0);
    tracep->declBus(c+161,0,"wb_sel_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 1,0);
    tracep->declBit(c+162,0,"alu_rs1_sel_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+163,0,"alu_rs2_sel_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+164,0,"opcode",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 6,0);
    tracep->declBus(c+165,0,"funct3",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 2,0);
    tracep->declBit(c+166,0,"funct7",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+167,0,"is_r_type_alu",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+168,0,"is_i_type_alu",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+169,0,"use_alt",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+170,0,"is_lsu",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+156,0,"is_jump",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->popPrefix();
    tracep->pushPrefix("u_imm_gen", VerilatedTracePrefixType::SCOPE_MODULE);
    tracep->declBus(c+149,0,"instr_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+171,0,"imm_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+164,0,"opcode",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 6,0);
    tracep->popPrefix();
    tracep->popPrefix();
    tracep->pushPrefix("u_id_ex_reg", VerilatedTracePrefixType::SCOPE_MODULE);
    tracep->declBit(c+182,0,"clk",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+183,0,"rst",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+175,0,"stall_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+201,0,"flush_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+142,0,"valid_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declArray(c+127,0,"id_data_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 270,0);
    tracep->declBus(c+143,0,"id_ctrl_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 21,0);
    tracep->declBit(c+22,0,"valid_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declArray(c+12,0,"id_ex_data_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 270,0);
    tracep->declBus(c+21,0,"id_ex_ctrl_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 21,0);
    tracep->popPrefix();
    tracep->pushPrefix("u_if_id_reg", VerilatedTracePrefixType::SCOPE_MODULE);
    tracep->declBit(c+182,0,"clk",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+183,0,"rst",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+174,0,"stall_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+200,0,"flush_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declArray(c+197,0,"if_data_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 95,0);
    tracep->declBit(c+177,0,"if_pred_taken_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+142,0,"if_id_valid_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declArray(c+138,0,"if_id_data_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 95,0);
    tracep->declBit(c+9,0,"if_pred_taken_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->popPrefix();
    tracep->pushPrefix("u_if_stage", VerilatedTracePrefixType::SCOPE_MODULE);
    tracep->declBus(c+141,0,"pc_from_reg_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+185,0,"if_irom_data_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+178,0,"if_pred_target_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+184,0,"if_irom_addr_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declArray(c+197,0,"if_data_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 95,0);
    tracep->popPrefix();
    tracep->pushPrefix("u_mem", VerilatedTracePrefixType::SCOPE_MODULE);
    tracep->declBit(c+182,0,"clk",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+183,0,"rst",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+43,0,"ex_mem_valid_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declArray(c+23,0,"data_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 261,0);
    tracep->declBus(c+41,0,"ctrl_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 18,0);
    tracep->declArray(c+1,0,"data_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 164,0);
    tracep->declBus(c+51,0,"ctrl_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 3,0);
    tracep->declBus(c+186,0,"perip_addr_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+189,0,"perip_wdata_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBit(c+187,0,"perip_wen_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+188,0,"perip_wea_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 3,0);
    tracep->declBus(c+190,0,"perip_rdata_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBit(c+176,0,"mem_stall_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+88,0,"addr_offset",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 1,0);
    tracep->declBit(c+11,0,"mem_wait_q",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+7,0,"selected_byte",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 7,0);
    tracep->declBus(c+8,0,"selected_half",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 15,0);
    tracep->declBus(c+204,0,"load_result_w",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->popPrefix();
    tracep->pushPrefix("u_mem_wb_reg", VerilatedTracePrefixType::SCOPE_MODULE);
    tracep->declBit(c+182,0,"clk",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+183,0,"rst",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+176,0,"stall_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+176,0,"flush_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+43,0,"valid_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+52,0,"valid_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declArray(c+1,0,"data_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 164,0);
    tracep->declBus(c+51,0,"ctrl_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 3,0);
    tracep->declArray(c+44,0,"data_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 164,0);
    tracep->declBus(c+50,0,"ctrl_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 3,0);
    tracep->declBit(c+59,0,"shadow_mem_wb_rd_valid_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+58,0,"shadow_mem_wb_rd_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 4,0);
    tracep->declBus(c+58,0,"shadow_mem_wb_rd",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 4,0);
    tracep->declBit(c+59,0,"shadow_mem_wb_rd_valid",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->popPrefix();
    tracep->pushPrefix("u_pc_reg", VerilatedTracePrefixType::SCOPE_MODULE);
    tracep->declBit(c+182,0,"clk",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+183,0,"rst",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+173,0,"stall_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+202,0,"ex_mispredict_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+60,0,"ex_recovery_target_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBit(c+177,0,"if_pred_taken_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+178,0,"if_pred_target_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+141,0,"pc_curr_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBit(c+172,0,"rst_done",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+205,0,"next_pc_val",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->popPrefix();
    tracep->pushPrefix("u_regfile", VerilatedTracePrefixType::SCOPE_MODULE);
    tracep->declBit(c+182,0,"clk",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+54,0,"reg_rd_wen",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+53,0,"reg_rd_addr",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 4,0);
    tracep->declBus(c+146,0,"reg_rs1_addr",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 4,0);
    tracep->declBus(c+147,0,"reg_rs2_addr",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 4,0);
    tracep->declBus(c+55,0,"reg_rd_wdata",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+136,0,"reg_rs1_rdata",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+137,0,"reg_rs2_rdata",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->pushPrefix("u_regfile", VerilatedTracePrefixType::SCOPE_MODULE);
    tracep->declBit(c+182,0,"clk_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBit(c+54,0,"reg_rd_wen_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+146,0,"reg_rs1_addr_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 4,0);
    tracep->declBus(c+147,0,"reg_rs2_addr_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 4,0);
    tracep->declBus(c+53,0,"reg_rd_addr_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 4,0);
    tracep->declBus(c+55,0,"reg_rd_wdata_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+136,0,"reg_rs1_rdata_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+137,0,"reg_rs2_rdata_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBit(c+89,0,"we",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->pushPrefix("rf", VerilatedTracePrefixType::ARRAY_UNPACKED);
    for (int i = 0; i < 32; ++i) {
        tracep->declBus(c+90+i*1,0,"",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, true,(i+0), 31,0);
    }
    tracep->popPrefix();
    tracep->popPrefix();
    tracep->popPrefix();
    tracep->pushPrefix("u_wbu", VerilatedTracePrefixType::SCOPE_MODULE);
    tracep->declBus(c+53,0,"wb_rd_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 4,0);
    tracep->declBit(c+122,0,"wb_rd_valid_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+123,0,"wb_alu_result_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+124,0,"wb_mem_result_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+125,0,"wb_pc_plus4_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+126,0,"wb_sel_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 1,0);
    tracep->declBit(c+52,0,"mem_wb_valid_i",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+53,0,"reg_rd_addr_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 4,0);
    tracep->declBit(c+54,0,"reg_rd_wen_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1);
    tracep->declBus(c+55,0,"reg_rd_wdata_o",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->declBus(c+55,0,"wb_data",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, false,-1, 31,0);
    tracep->popPrefix();
    tracep->popPrefix();
}

VL_ATTR_COLD void VmyCPU___024root__trace_init_top(VmyCPU___024root* vlSelf, VerilatedVcd* tracep) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root__trace_init_top\n"); );
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    VmyCPU___024root__trace_init_sub__TOP__0(vlSelf, tracep);
}

VL_ATTR_COLD void VmyCPU___024root__trace_const_0(void* voidSelf, VerilatedVcd::Buffer* bufp);
VL_ATTR_COLD void VmyCPU___024root__trace_full_0(void* voidSelf, VerilatedVcd::Buffer* bufp);
void VmyCPU___024root__trace_chg_0(void* voidSelf, VerilatedVcd::Buffer* bufp);
void VmyCPU___024root__trace_cleanup(void* voidSelf, VerilatedVcd* /*unused*/);

VL_ATTR_COLD void VmyCPU___024root__trace_register(VmyCPU___024root* vlSelf, VerilatedVcd* tracep) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root__trace_register\n"); );
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    tracep->addConstCb(&VmyCPU___024root__trace_const_0, 0, vlSelf);
    tracep->addFullCb(&VmyCPU___024root__trace_full_0, 0, vlSelf);
    tracep->addChgCb(&VmyCPU___024root__trace_chg_0, 0, vlSelf);
    tracep->addCleanupCb(&VmyCPU___024root__trace_cleanup, vlSelf);
}

VL_ATTR_COLD void VmyCPU___024root__trace_const_0_sub_0(VmyCPU___024root* vlSelf, VerilatedVcd::Buffer* bufp);

VL_ATTR_COLD void VmyCPU___024root__trace_const_0(void* voidSelf, VerilatedVcd::Buffer* bufp) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root__trace_const_0\n"); );
    // Body
    VmyCPU___024root* const __restrict vlSelf VL_ATTR_UNUSED = static_cast<VmyCPU___024root*>(voidSelf);
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VmyCPU___024root__trace_const_0_sub_0((&vlSymsp->TOP), bufp);
}

VL_ATTR_COLD void VmyCPU___024root__trace_const_0_sub_0(VmyCPU___024root* vlSelf, VerilatedVcd::Buffer* bufp) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root__trace_const_0_sub_0\n"); );
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    uint32_t* const oldp VL_ATTR_UNUSED = bufp->oldp(vlSymsp->__Vm_baseCode);
    bufp->fullBit(oldp+206,(0U));
    bufp->fullIData(oldp+207,(6U),32);
    bufp->fullIData(oldp+208,(0x00000040U),32);
    bufp->fullCData(oldp+209,(0U),2);
    bufp->fullCData(oldp+210,(1U),2);
    bufp->fullCData(oldp+211,(2U),2);
    bufp->fullCData(oldp+212,(3U),2);
}

VL_ATTR_COLD void VmyCPU___024root__trace_full_0_sub_0(VmyCPU___024root* vlSelf, VerilatedVcd::Buffer* bufp);

VL_ATTR_COLD void VmyCPU___024root__trace_full_0(void* voidSelf, VerilatedVcd::Buffer* bufp) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root__trace_full_0\n"); );
    // Body
    VmyCPU___024root* const __restrict vlSelf VL_ATTR_UNUSED = static_cast<VmyCPU___024root*>(voidSelf);
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VmyCPU___024root__trace_full_0_sub_0((&vlSymsp->TOP), bufp);
}

VL_ATTR_COLD void VmyCPU___024root__trace_full_0_sub_0(VmyCPU___024root* vlSelf, VerilatedVcd::Buffer* bufp) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root__trace_full_0_sub_0\n"); );
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    VlWide<3>/*95:0*/ __Vtemp_3;
    VlWide<9>/*287:0*/ __Vtemp_6;
    VlWide<3>/*95:0*/ __Vtemp_7;
    // Body
    uint32_t* const oldp VL_ATTR_UNUSED = bufp->oldp(vlSymsp->__Vm_baseCode);
    bufp->fullWData(oldp+1,(vlSelfRef.myCPU__DOT__u_mem__DOT__data_o),165);
    bufp->fullCData(oldp+7,(vlSelfRef.myCPU__DOT__u_mem__DOT__selected_byte),8);
    bufp->fullSData(oldp+8,(vlSelfRef.myCPU__DOT__u_mem__DOT__selected_half),16);
    bufp->fullBit(oldp+9,(vlSelfRef.myCPU__DOT__if_id_pred_taken));
    bufp->fullIData(oldp+10,(vlSelfRef.myCPU__DOT__u_bp__DOT__unnamedblk1__DOT__i),32);
    bufp->fullBit(oldp+11,(vlSelfRef.myCPU__DOT__u_mem__DOT__mem_wait_q));
    bufp->fullWData(oldp+12,(vlSelfRef.myCPU__DOT__id_ex_data),271);
    bufp->fullIData(oldp+21,(vlSelfRef.myCPU__DOT__id_ex_ctrl),22);
    bufp->fullBit(oldp+22,(vlSelfRef.myCPU__DOT__id_ex_valid));
    bufp->fullWData(oldp+23,(vlSelfRef.myCPU__DOT__ex_mem_data),262);
    bufp->fullWData(oldp+32,(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__data_o),262);
    bufp->fullIData(oldp+41,(vlSelfRef.myCPU__DOT__ex_mem_ctrl),19);
    bufp->fullIData(oldp+42,((0x0007ffffU & (vlSelfRef.myCPU__DOT__id_ex_ctrl 
                                             >> 3U))),19);
    bufp->fullBit(oldp+43,(vlSelfRef.myCPU__DOT__ex_mem_valid));
    bufp->fullWData(oldp+44,(vlSelfRef.myCPU__DOT__mem_wb_data),165);
    bufp->fullCData(oldp+50,(vlSelfRef.myCPU__DOT__mem_wb_ctrl),4);
    bufp->fullCData(oldp+51,(vlSelfRef.myCPU__DOT__u_mem__DOT__ctrl_o),4);
    bufp->fullBit(oldp+52,(vlSelfRef.myCPU__DOT__mem_wb_valid));
    bufp->fullCData(oldp+53,((0x0000001fU & vlSelfRef.myCPU__DOT__mem_wb_data[3U])),5);
    bufp->fullBit(oldp+54,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__reg_rd_wen_i));
    bufp->fullIData(oldp+55,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__reg_rd_wdata_i),32);
    bufp->fullCData(oldp+56,(vlSelfRef.myCPU__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd),5);
    bufp->fullBit(oldp+57,(vlSelfRef.myCPU__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd_valid));
    bufp->fullCData(oldp+58,(vlSelfRef.myCPU__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd),5);
    bufp->fullBit(oldp+59,(vlSelfRef.myCPU__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd_valid));
    bufp->fullIData(oldp+60,(((IData)(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_actual_taken)
                               ? ((IData)(vlSelfRef.myCPU__DOT__u_ex_stage__DOT____VdfgRegularize_h20fff292_0_0)
                                   ? vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_actual_target
                                   : vlSelfRef.myCPU__DOT__id_ex_data[2U])
                               : vlSelfRef.myCPU__DOT__id_ex_data[1U])),32);
    bufp->fullIData(oldp+61,(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs1_val_i),32);
    bufp->fullIData(oldp+62,(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs2_val_i),32);
    bufp->fullIData(oldp+63,(((vlSelfRef.myCPU__DOT__ex_mem_data[8U] 
                               << 0x0000001aU) | (vlSelfRef.myCPU__DOT__ex_mem_data[7U] 
                                                  >> 6U))),32);
    bufp->fullBit(oldp+64,((1U & vlSelfRef.myCPU__DOT__ex_mem_data[1U])));
    bufp->fullIData(oldp+65,(vlSelfRef.myCPU__DOT__ex_mem_data[0U]),32);
    bufp->fullCData(oldp+66,((0x0000003fU & (vlSelfRef.myCPU__DOT__ex_mem_data[7U] 
                                             >> 8U))),6);
    bufp->fullCData(oldp+67,((0x000000ffU & (vlSelfRef.myCPU__DOT__ex_mem_data[7U] 
                                             >> 0x0000000eU))),8);
    bufp->fullCData(oldp+68,((0x0000001fU & (vlSelfRef.myCPU__DOT__id_ex_data[5U] 
                                             >> 0x0000000aU))),5);
    bufp->fullCData(oldp+69,((0x0000001fU & (vlSelfRef.myCPU__DOT__id_ex_data[5U] 
                                             >> 5U))),5);
    bufp->fullCData(oldp+70,((0x0000001fU & vlSelfRef.myCPU__DOT__id_ex_data[5U])),5);
    bufp->fullBit(oldp+71,((1U & (vlSelfRef.myCPU__DOT__id_ex_ctrl 
                                  >> 0x00000014U))));
    bufp->fullIData(oldp+72,(vlSelfRef.myCPU__DOT__id_ex_data[4U]),32);
    bufp->fullIData(oldp+73,(vlSelfRef.myCPU__DOT__id_ex_data[3U]),32);
    bufp->fullIData(oldp+74,(((vlSelfRef.myCPU__DOT__ex_mem_data[5U] 
                               << 0x0000001fU) | (vlSelfRef.myCPU__DOT__ex_mem_data[4U] 
                                                  >> 1U))),32);
    bufp->fullIData(oldp+75,(((vlSelfRef.myCPU__DOT__ex_mem_data[2U] 
                               << 0x0000001fU) | (vlSelfRef.myCPU__DOT__ex_mem_data[1U] 
                                                  >> 1U))),32);
    bufp->fullBit(oldp+76,((1U & (vlSelfRef.myCPU__DOT__ex_mem_ctrl 
                                  >> 0x0000000dU))));
    bufp->fullCData(oldp+77,(vlSelfRef.myCPU__DOT__u_control__DOT__fwd_ctrl),4);
    bufp->fullBit(oldp+78,(((IData)(vlSelfRef.myCPU__DOT__ex_mem_valid) 
                            & (vlSelfRef.myCPU__DOT__ex_mem_ctrl 
                               >> 0x0000000dU))));
    bufp->fullIData(oldp+79,(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a),32);
    bufp->fullIData(oldp+80,(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b),32);
    bufp->fullBit(oldp+81,(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_actual_taken));
    bufp->fullIData(oldp+82,(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_actual_target),32);
    bufp->fullBit(oldp+83,(((0x00000800U & vlSelfRef.myCPU__DOT__id_ex_ctrl)
                             ? ((0x00000400U & vlSelfRef.myCPU__DOT__id_ex_ctrl)
                                 ? ((0x00000200U & vlSelfRef.myCPU__DOT__id_ex_ctrl)
                                     ? (vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs1_val_i 
                                        >= vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs2_val_i)
                                     : (vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs1_val_i 
                                        < vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs2_val_i))
                                 : ((0x00000200U & vlSelfRef.myCPU__DOT__id_ex_ctrl)
                                     ? VL_GTES_III(32, vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs1_val_i, vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs2_val_i)
                                     : VL_LTS_III(32, vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs1_val_i, vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs2_val_i)))
                             : ((~ (vlSelfRef.myCPU__DOT__id_ex_ctrl 
                                    >> 0x0000000aU)) 
                                & ((0x00000200U & vlSelfRef.myCPU__DOT__id_ex_ctrl)
                                    ? (vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs1_val_i 
                                       != vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs2_val_i)
                                    : (vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs1_val_i 
                                       == vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs2_val_i))))));
    bufp->fullBit(oldp+84,((vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_actual_target 
                            == vlSelfRef.myCPU__DOT__id_ex_data[0U])));
    bufp->fullIData(oldp+85,(((IData)(vlSelfRef.myCPU__DOT__u_ex_stage__DOT____VdfgRegularize_h20fff292_0_0)
                               ? vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_actual_target
                               : vlSelfRef.myCPU__DOT__id_ex_data[2U])),32);
    bufp->fullCData(oldp+86,((0x0000000fU & (vlSelfRef.myCPU__DOT__id_ex_ctrl 
                                             >> 5U))),4);
    bufp->fullIData(oldp+87,(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_result),32);
    bufp->fullCData(oldp+88,((3U & (vlSelfRef.myCPU__DOT__ex_mem_data[4U] 
                                    >> 1U))),2);
    bufp->fullBit(oldp+89,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__we));
    bufp->fullIData(oldp+90,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[0]),32);
    bufp->fullIData(oldp+91,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[1]),32);
    bufp->fullIData(oldp+92,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[2]),32);
    bufp->fullIData(oldp+93,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[3]),32);
    bufp->fullIData(oldp+94,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[4]),32);
    bufp->fullIData(oldp+95,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[5]),32);
    bufp->fullIData(oldp+96,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[6]),32);
    bufp->fullIData(oldp+97,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[7]),32);
    bufp->fullIData(oldp+98,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[8]),32);
    bufp->fullIData(oldp+99,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[9]),32);
    bufp->fullIData(oldp+100,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[10]),32);
    bufp->fullIData(oldp+101,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[11]),32);
    bufp->fullIData(oldp+102,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[12]),32);
    bufp->fullIData(oldp+103,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[13]),32);
    bufp->fullIData(oldp+104,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[14]),32);
    bufp->fullIData(oldp+105,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[15]),32);
    bufp->fullIData(oldp+106,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[16]),32);
    bufp->fullIData(oldp+107,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[17]),32);
    bufp->fullIData(oldp+108,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[18]),32);
    bufp->fullIData(oldp+109,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[19]),32);
    bufp->fullIData(oldp+110,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[20]),32);
    bufp->fullIData(oldp+111,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[21]),32);
    bufp->fullIData(oldp+112,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[22]),32);
    bufp->fullIData(oldp+113,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[23]),32);
    bufp->fullIData(oldp+114,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[24]),32);
    bufp->fullIData(oldp+115,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[25]),32);
    bufp->fullIData(oldp+116,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[26]),32);
    bufp->fullIData(oldp+117,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[27]),32);
    bufp->fullIData(oldp+118,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[28]),32);
    bufp->fullIData(oldp+119,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[29]),32);
    bufp->fullIData(oldp+120,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[30]),32);
    bufp->fullIData(oldp+121,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[31]),32);
    bufp->fullBit(oldp+122,((1U & ((IData)(vlSelfRef.myCPU__DOT__mem_wb_ctrl) 
                                   >> 3U))));
    bufp->fullIData(oldp+123,(vlSelfRef.myCPU__DOT__mem_wb_data[2U]),32);
    bufp->fullIData(oldp+124,(vlSelfRef.myCPU__DOT__mem_wb_data[1U]),32);
    bufp->fullIData(oldp+125,(vlSelfRef.myCPU__DOT__mem_wb_data[0U]),32);
    bufp->fullCData(oldp+126,((3U & ((IData)(vlSelfRef.myCPU__DOT__mem_wb_ctrl) 
                                     >> 1U))),2);
    __Vtemp_3[1U] = (IData)((((QData)((IData)(((0U 
                                                == 
                                                (0x0000001fU 
                                                 & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                    >> 0x0000000fU)))
                                                ? 0U
                                                : (
                                                   (((0x0000001fU 
                                                      & vlSelfRef.myCPU__DOT__mem_wb_data[3U]) 
                                                     == 
                                                     (0x0000001fU 
                                                      & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                         >> 0x0000000fU))) 
                                                    & (IData)(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__we))
                                                    ? vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__reg_rd_wdata_i
                                                    : 
                                                   vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf
                                                   [
                                                   (0x0000001fU 
                                                    & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                       >> 0x0000000fU))])))) 
                              << 0x00000020U) | (QData)((IData)(
                                                                ((0U 
                                                                  == 
                                                                  (0x0000001fU 
                                                                   & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                                      >> 0x00000014U)))
                                                                  ? 0U
                                                                  : 
                                                                 ((((0x0000001fU 
                                                                     & vlSelfRef.myCPU__DOT__mem_wb_data[3U]) 
                                                                    == 
                                                                    (0x0000001fU 
                                                                     & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                                        >> 0x00000014U))) 
                                                                   & (IData)(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__we))
                                                                   ? vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__reg_rd_wdata_i
                                                                   : 
                                                                  vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf
                                                                  [
                                                                  (0x0000001fU 
                                                                   & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                                      >> 0x00000014U))]))))));
    __Vtemp_3[2U] = (IData)(((((QData)((IData)(((0U 
                                                 == 
                                                 (0x0000001fU 
                                                  & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                     >> 0x0000000fU)))
                                                 ? 0U
                                                 : 
                                                ((((0x0000001fU 
                                                    & vlSelfRef.myCPU__DOT__mem_wb_data[3U]) 
                                                   == 
                                                   (0x0000001fU 
                                                    & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                       >> 0x0000000fU))) 
                                                  & (IData)(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__we))
                                                  ? vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__reg_rd_wdata_i
                                                  : 
                                                 vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf
                                                 [(0x0000001fU 
                                                   & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                      >> 0x0000000fU))])))) 
                               << 0x00000020U) | (QData)((IData)(
                                                                 ((0U 
                                                                   == 
                                                                   (0x0000001fU 
                                                                    & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                                       >> 0x00000014U)))
                                                                   ? 0U
                                                                   : 
                                                                  ((((0x0000001fU 
                                                                      & vlSelfRef.myCPU__DOT__mem_wb_data[3U]) 
                                                                     == 
                                                                     (0x0000001fU 
                                                                      & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                                         >> 0x00000014U))) 
                                                                    & (IData)(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__we))
                                                                    ? vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__reg_rd_wdata_i
                                                                    : 
                                                                   vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf
                                                                   [
                                                                   (0x0000001fU 
                                                                    & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                                       >> 0x00000014U))]))))) 
                             >> 0x00000020U));
    __Vtemp_6[0U] = vlSelfRef.myCPU__DOT__if_id_data[0U];
    __Vtemp_6[1U] = ((IData)(4U) + vlSelfRef.myCPU__DOT__if_id_data[2U]);
    __Vtemp_6[2U] = (vlSelfRef.myCPU__DOT__u_id__DOT__u_imm_gen__DOT__imm_o 
                     + vlSelfRef.myCPU__DOT__if_id_data[2U]);
    __Vtemp_6[3U] = __Vtemp_3[1U];
    __Vtemp_6[4U] = __Vtemp_3[2U];
    __Vtemp_6[5U] = ((vlSelfRef.myCPU__DOT__u_id__DOT__u_imm_gen__DOT__imm_o 
                      << 0x0000000fU) | ((0x00007c00U 
                                          & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                             >> 5U)) 
                                         | ((0x000003e0U 
                                             & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                >> 0x0000000fU)) 
                                            | (0x0000001fU 
                                               & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                  >> 7U)))));
    __Vtemp_6[6U] = ((vlSelfRef.myCPU__DOT__u_id__DOT__u_imm_gen__DOT__imm_o 
                      >> 0x00000011U) | ((IData)((((QData)((IData)(
                                                                   vlSelfRef.myCPU__DOT__if_id_data[2U])) 
                                                   << 0x00000020U) 
                                                  | (QData)((IData)(
                                                                    vlSelfRef.myCPU__DOT__if_id_data[1U])))) 
                                         << 0x0000000fU));
    __Vtemp_6[7U] = (((IData)((((QData)((IData)(vlSelfRef.myCPU__DOT__if_id_data[2U])) 
                                << 0x00000020U) | (QData)((IData)(
                                                                  vlSelfRef.myCPU__DOT__if_id_data[1U])))) 
                      >> 0x00000011U) | ((IData)(((
                                                   ((QData)((IData)(
                                                                    vlSelfRef.myCPU__DOT__if_id_data[2U])) 
                                                    << 0x00000020U) 
                                                   | (QData)((IData)(
                                                                     vlSelfRef.myCPU__DOT__if_id_data[1U]))) 
                                                  >> 0x00000020U)) 
                                         << 0x0000000fU));
    __Vtemp_6[8U] = ((IData)(((((QData)((IData)(vlSelfRef.myCPU__DOT__if_id_data[2U])) 
                                << 0x00000020U) | (QData)((IData)(
                                                                  vlSelfRef.myCPU__DOT__if_id_data[1U]))) 
                              >> 0x00000020U)) >> 0x00000011U);
    bufp->fullWData(oldp+127,(__Vtemp_6),271);
    bufp->fullIData(oldp+136,(((0U == (0x0000001fU 
                                       & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                          >> 0x0000000fU)))
                                ? 0U : ((((0x0000001fU 
                                           & vlSelfRef.myCPU__DOT__mem_wb_data[3U]) 
                                          == (0x0000001fU 
                                              & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                 >> 0x0000000fU))) 
                                         & (IData)(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__we))
                                         ? vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__reg_rd_wdata_i
                                         : vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf
                                        [(0x0000001fU 
                                          & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                             >> 0x0000000fU))]))),32);
    bufp->fullIData(oldp+137,(((0U == (0x0000001fU 
                                       & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                          >> 0x00000014U)))
                                ? 0U : ((((0x0000001fU 
                                           & vlSelfRef.myCPU__DOT__mem_wb_data[3U]) 
                                          == (0x0000001fU 
                                              & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                 >> 0x00000014U))) 
                                         & (IData)(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__we))
                                         ? vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__reg_rd_wdata_i
                                         : vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf
                                        [(0x0000001fU 
                                          & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                             >> 0x00000014U))]))),32);
    bufp->fullWData(oldp+138,(vlSelfRef.myCPU__DOT__if_id_data),96);
    bufp->fullIData(oldp+141,(vlSelfRef.myCPU__DOT__pc_curr),32);
    bufp->fullBit(oldp+142,(vlSelfRef.myCPU__DOT__if_id_valid));
    bufp->fullIData(oldp+143,(vlSelfRef.myCPU__DOT__u_id__DOT__id_ctrl_o),22);
    bufp->fullCData(oldp+144,((0x0000003fU & (vlSelfRef.myCPU__DOT__pc_curr 
                                              >> 2U))),6);
    bufp->fullCData(oldp+145,((0x000000ffU & (vlSelfRef.myCPU__DOT__pc_curr 
                                              >> 8U))),8);
    bufp->fullCData(oldp+146,((0x0000001fU & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                              >> 0x0000000fU))),5);
    bufp->fullCData(oldp+147,((0x0000001fU & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                              >> 0x00000014U))),5);
    bufp->fullIData(oldp+148,(vlSelfRef.myCPU__DOT__if_id_data[2U]),32);
    bufp->fullIData(oldp+149,(vlSelfRef.myCPU__DOT__if_id_data[1U]),32);
    bufp->fullIData(oldp+150,(vlSelfRef.myCPU__DOT__if_id_data[0U]),32);
    bufp->fullBit(oldp+151,(vlSelfRef.myCPU__DOT__u_id__DOT__u_decoder__DOT__exec_o));
    bufp->fullBit(oldp+152,(vlSelfRef.myCPU__DOT__u_id__DOT__u_decoder__DOT__load_o));
    bufp->fullBit(oldp+153,(((0x00000023U == (0x0000707fU 
                                              & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                             | ((0x00001023U == (0x0000707fU 
                                                 & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                | (0x00002023U == (0x0000707fU 
                                                   & vlSelfRef.myCPU__DOT__if_id_data[1U]))))));
    bufp->fullBit(oldp+154,(((0x00000063U == (0x0000707fU 
                                              & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                             | ((0x00001063U == (0x0000707fU 
                                                 & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                | ((0x00004063U == 
                                    (0x0000707fU & 
                                     vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                   | ((0x00005063U 
                                       == (0x0000707fU 
                                           & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                      | ((0x00006063U 
                                          == (0x0000707fU 
                                              & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                         | (0x00007063U 
                                            == (0x0000707fU 
                                                & vlSelfRef.myCPU__DOT__if_id_data[1U])))))))));
    bufp->fullBit(oldp+155,(vlSelfRef.myCPU__DOT__u_id__DOT__u_decoder__DOT__rd_valid_o));
    bufp->fullBit(oldp+156,(vlSelfRef.myCPU__DOT__u_id__DOT__u_decoder__DOT__jump_o));
    bufp->fullBit(oldp+157,((0x00000067U == (0x0000707fU 
                                             & vlSelfRef.myCPU__DOT__if_id_data[1U]))));
    bufp->fullCData(oldp+158,((((3U == (0x0000007fU 
                                        & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                | (0x23U == (0x0000007fU 
                                             & vlSelfRef.myCPU__DOT__if_id_data[1U])))
                                ? (3U & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                         >> 0x0000000cU))
                                : 2U)),2);
    bufp->fullBit(oldp+159,((IData)((0x00004003U == 
                                     (0x0000407fU & 
                                      vlSelfRef.myCPU__DOT__if_id_data[1U])))));
    bufp->fullCData(oldp+160,(((0x37U == (0x0000007fU 
                                          & vlSelfRef.myCPU__DOT__if_id_data[1U]))
                                ? 0x0eU : (((0x33U 
                                             == (0x0000007fU 
                                                 & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                            | (0x13U 
                                               == (0x0000007fU 
                                                   & vlSelfRef.myCPU__DOT__if_id_data[1U])))
                                            ? (((IData)(vlSelfRef.myCPU__DOT__u_id__DOT__u_decoder__DOT__use_alt) 
                                                << 3U) 
                                               | (7U 
                                                  & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                     >> 0x0000000cU)))
                                            : ((0x63U 
                                                == 
                                                (0x0000007fU 
                                                 & vlSelfRef.myCPU__DOT__if_id_data[1U]))
                                                ? 8U
                                                : 0U)))),4);
    bufp->fullCData(oldp+161,(((IData)(vlSelfRef.myCPU__DOT__u_id__DOT__u_decoder__DOT__jump_o)
                                ? 2U : ((IData)(vlSelfRef.myCPU__DOT__u_id__DOT__u_decoder__DOT__load_o)
                                         ? 1U : 0U))),2);
    bufp->fullBit(oldp+162,(vlSelfRef.myCPU__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs1_sel_o));
    bufp->fullBit(oldp+163,(vlSelfRef.myCPU__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs2_sel_o));
    bufp->fullCData(oldp+164,((0x0000007fU & vlSelfRef.myCPU__DOT__if_id_data[1U])),7);
    bufp->fullCData(oldp+165,((7U & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                     >> 0x0000000cU))),3);
    bufp->fullBit(oldp+166,((1U & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                   >> 0x0000001eU))));
    bufp->fullBit(oldp+167,((0x33U == (0x0000007fU 
                                       & vlSelfRef.myCPU__DOT__if_id_data[1U]))));
    bufp->fullBit(oldp+168,((0x13U == (0x0000007fU 
                                       & vlSelfRef.myCPU__DOT__if_id_data[1U]))));
    bufp->fullBit(oldp+169,(vlSelfRef.myCPU__DOT__u_id__DOT__u_decoder__DOT__use_alt));
    bufp->fullBit(oldp+170,(((3U == (0x0000007fU & 
                                     vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                             | (0x23U == (0x0000007fU 
                                          & vlSelfRef.myCPU__DOT__if_id_data[1U])))));
    bufp->fullIData(oldp+171,(vlSelfRef.myCPU__DOT__u_id__DOT__u_imm_gen__DOT__imm_o),32);
    bufp->fullBit(oldp+172,(vlSelfRef.myCPU__DOT__u_pc_reg__DOT__rst_done));
    bufp->fullBit(oldp+173,(((IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__mem_stall_o) 
                             || ((1U & (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_6)
                                          ? 0x0cU : 0U) 
                                        >> 3U)) && 
                                 (1U & (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_6)
                                          ? 0x0cU : 0U) 
                                        >> 3U))))));
    bufp->fullBit(oldp+174,(vlSelfRef.myCPU__DOT__if_id_hold));
    bufp->fullBit(oldp+175,(vlSelfRef.myCPU__DOT__id_ex_hold));
    bufp->fullBit(oldp+176,(vlSelfRef.myCPU__DOT__u_mem__DOT__mem_stall_o));
    bufp->fullBit(oldp+177,(vlSelfRef.myCPU__DOT__u_pc_reg__DOT__if_pred_taken_i));
    bufp->fullIData(oldp+178,(vlSelfRef.myCPU__DOT__u_pc_reg__DOT__if_pred_target_i),32);
    bufp->fullBit(oldp+179,(vlSelfRef.myCPU__DOT____Vcellinp__u_bp__mem_is_branch_i));
    bufp->fullCData(oldp+180,(((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_6)
                                ? 0x0cU : 0U)),4);
    bufp->fullCData(oldp+181,(((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_6)
                                ? 2U : 0U)),3);
    bufp->fullBit(oldp+182,(vlSelfRef.cpu_clk));
    bufp->fullBit(oldp+183,(vlSelfRef.cpu_rst));
    bufp->fullIData(oldp+184,(vlSelfRef.irom_addr),32);
    bufp->fullIData(oldp+185,(vlSelfRef.irom_data),32);
    bufp->fullIData(oldp+186,(vlSelfRef.perip_addr),32);
    bufp->fullBit(oldp+187,(vlSelfRef.perip_wen));
    bufp->fullCData(oldp+188,(vlSelfRef.perip_be),4);
    bufp->fullIData(oldp+189,(vlSelfRef.perip_wdata),32);
    bufp->fullIData(oldp+190,(vlSelfRef.perip_rdata),32);
    bufp->fullIData(oldp+191,(vlSelfRef.dbg_pc),32);
    bufp->fullIData(oldp+192,(vlSelfRef.dbg_wb_pc),32);
    bufp->fullCData(oldp+193,(vlSelfRef.dbg_wb_addr),5);
    bufp->fullBit(oldp+194,(vlSelfRef.dbg_wb_wen));
    bufp->fullIData(oldp+195,(vlSelfRef.dbg_wb_wdata),32);
    bufp->fullBit(oldp+196,(vlSelfRef.dbg_wb_valid));
    __Vtemp_7[0U] = vlSelfRef.myCPU__DOT__u_pc_reg__DOT__if_pred_target_i;
    __Vtemp_7[1U] = (IData)((((QData)((IData)(vlSelfRef.myCPU__DOT__pc_curr)) 
                              << 0x00000020U) | (QData)((IData)(vlSelfRef.irom_data))));
    __Vtemp_7[2U] = (IData)(((((QData)((IData)(vlSelfRef.myCPU__DOT__pc_curr)) 
                               << 0x00000020U) | (QData)((IData)(vlSelfRef.irom_data))) 
                             >> 0x00000020U));
    bufp->fullWData(oldp+197,(__Vtemp_7),96);
    bufp->fullBit(oldp+200,(((1U & (~ (IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__mem_stall_o))) 
                             && ((IData)(vlSelfRef.myCPU__DOT__u_pc_reg__DOT__ex_mispredict_i)
                                  ? (IData)(vlSelfRef.myCPU__DOT__u_pc_reg__DOT__ex_mispredict_i)
                                  : ((1U & (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_6)
                                              ? 0x0cU
                                              : 0U) 
                                            >> 3U)) 
                                     && (1U & (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_6)
                                                 ? 2U
                                                 : 0U) 
                                               >> 2U)))))));
    bufp->fullBit(oldp+201,(((1U & (~ (IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__mem_stall_o))) 
                             && ((IData)(vlSelfRef.myCPU__DOT__u_pc_reg__DOT__ex_mispredict_i)
                                  ? (IData)(vlSelfRef.myCPU__DOT__u_pc_reg__DOT__ex_mispredict_i)
                                  : ((1U & (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_6)
                                              ? 0x0cU
                                              : 0U) 
                                            >> 3U)) 
                                     && (1U & (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_6)
                                                 ? 2U
                                                 : 0U) 
                                               >> 1U)))))));
    bufp->fullBit(oldp+202,(vlSelfRef.myCPU__DOT__u_pc_reg__DOT__ex_mispredict_i));
    bufp->fullCData(oldp+203,((6U & ((- (IData)((IData)(vlSelfRef.myCPU__DOT__u_pc_reg__DOT__ex_mispredict_i))) 
                                     << 1U))),3);
    bufp->fullIData(oldp+204,(((0U == (3U & (vlSelfRef.myCPU__DOT__ex_mem_ctrl 
                                             >> 9U)))
                                ? ((0x00000800U & vlSelfRef.myCPU__DOT__ex_mem_ctrl)
                                    ? (IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__selected_byte)
                                    : (((- (IData)(
                                                   (1U 
                                                    & ((IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__selected_byte) 
                                                       >> 7U)))) 
                                        << 8U) | (IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__selected_byte)))
                                : ((1U == (3U & (vlSelfRef.myCPU__DOT__ex_mem_ctrl 
                                                 >> 9U)))
                                    ? ((0x00000800U 
                                        & vlSelfRef.myCPU__DOT__ex_mem_ctrl)
                                        ? (IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__selected_half)
                                        : (((- (IData)(
                                                       (1U 
                                                        & ((IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__selected_half) 
                                                           >> 0x0000000fU)))) 
                                            << 0x00000010U) 
                                           | (IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__selected_half)))
                                    : vlSelfRef.perip_rdata))),32);
    bufp->fullIData(oldp+205,(((IData)(vlSelfRef.myCPU__DOT__u_pc_reg__DOT__ex_mispredict_i)
                                ? ((IData)(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_actual_taken)
                                    ? ((IData)(vlSelfRef.myCPU__DOT__u_ex_stage__DOT____VdfgRegularize_h20fff292_0_0)
                                        ? vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_actual_target
                                        : vlSelfRef.myCPU__DOT__id_ex_data[2U])
                                    : vlSelfRef.myCPU__DOT__id_ex_data[1U])
                                : ((IData)(vlSelfRef.myCPU__DOT__u_pc_reg__DOT__if_pred_taken_i)
                                    ? vlSelfRef.myCPU__DOT__u_pc_reg__DOT__if_pred_target_i
                                    : ((IData)(4U) 
                                       + vlSelfRef.myCPU__DOT__pc_curr)))),32);
}
