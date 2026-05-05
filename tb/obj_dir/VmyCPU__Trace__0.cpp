// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Tracing implementation internals

#include "verilated_vcd_c.h"
#include "VmyCPU__Syms.h"


void VmyCPU___024root__trace_chg_0_sub_0(VmyCPU___024root* vlSelf, VerilatedVcd::Buffer* bufp);

void VmyCPU___024root__trace_chg_0(void* voidSelf, VerilatedVcd::Buffer* bufp) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root__trace_chg_0\n"); );
    // Body
    VmyCPU___024root* const __restrict vlSelf VL_ATTR_UNUSED = static_cast<VmyCPU___024root*>(voidSelf);
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    if (VL_UNLIKELY(!vlSymsp->__Vm_activity)) return;
    VmyCPU___024root__trace_chg_0_sub_0((&vlSymsp->TOP), bufp);
}

void VmyCPU___024root__trace_chg_0_sub_0(VmyCPU___024root* vlSelf, VerilatedVcd::Buffer* bufp) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root__trace_chg_0_sub_0\n"); );
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    VlWide<3>/*95:0*/ __Vtemp_3;
    VlWide<9>/*287:0*/ __Vtemp_6;
    VlWide<3>/*95:0*/ __Vtemp_7;
    // Body
    uint32_t* const oldp VL_ATTR_UNUSED = bufp->oldp(vlSymsp->__Vm_baseCode + 1);
    if (VL_UNLIKELY(((vlSelfRef.__Vm_traceActivity[1U] 
                      | vlSelfRef.__Vm_traceActivity
                      [3U])))) {
        bufp->chgWData(oldp+0,(vlSelfRef.myCPU__DOT__u_mem__DOT__data_o),165);
        bufp->chgCData(oldp+6,(vlSelfRef.myCPU__DOT__u_mem__DOT__selected_byte),8);
        bufp->chgSData(oldp+7,(vlSelfRef.myCPU__DOT__u_mem__DOT__selected_half),16);
    }
    if (VL_UNLIKELY((vlSelfRef.__Vm_traceActivity[2U]))) {
        bufp->chgBit(oldp+8,(vlSelfRef.myCPU__DOT__if_id_pred_taken));
        bufp->chgIData(oldp+9,(vlSelfRef.myCPU__DOT__u_bp__DOT__unnamedblk1__DOT__i),32);
        bufp->chgBit(oldp+10,(vlSelfRef.myCPU__DOT__u_mem__DOT__mem_wait_q));
    }
    if (VL_UNLIKELY((vlSelfRef.__Vm_traceActivity[3U]))) {
        bufp->chgWData(oldp+11,(vlSelfRef.myCPU__DOT__id_ex_data),271);
        bufp->chgIData(oldp+20,(vlSelfRef.myCPU__DOT__id_ex_ctrl),22);
        bufp->chgBit(oldp+21,(vlSelfRef.myCPU__DOT__id_ex_valid));
        bufp->chgWData(oldp+22,(vlSelfRef.myCPU__DOT__ex_mem_data),262);
        bufp->chgWData(oldp+31,(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__data_o),262);
        bufp->chgIData(oldp+40,(vlSelfRef.myCPU__DOT__ex_mem_ctrl),19);
        bufp->chgIData(oldp+41,((0x0007ffffU & (vlSelfRef.myCPU__DOT__id_ex_ctrl 
                                                >> 3U))),19);
        bufp->chgBit(oldp+42,(vlSelfRef.myCPU__DOT__ex_mem_valid));
        bufp->chgWData(oldp+43,(vlSelfRef.myCPU__DOT__mem_wb_data),165);
        bufp->chgCData(oldp+49,(vlSelfRef.myCPU__DOT__mem_wb_ctrl),4);
        bufp->chgCData(oldp+50,(vlSelfRef.myCPU__DOT__u_mem__DOT__ctrl_o),4);
        bufp->chgBit(oldp+51,(vlSelfRef.myCPU__DOT__mem_wb_valid));
        bufp->chgCData(oldp+52,((0x0000001fU & vlSelfRef.myCPU__DOT__mem_wb_data[3U])),5);
        bufp->chgBit(oldp+53,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__reg_rd_wen_i));
        bufp->chgIData(oldp+54,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__reg_rd_wdata_i),32);
        bufp->chgCData(oldp+55,(vlSelfRef.myCPU__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd),5);
        bufp->chgBit(oldp+56,(vlSelfRef.myCPU__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd_valid));
        bufp->chgCData(oldp+57,(vlSelfRef.myCPU__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd),5);
        bufp->chgBit(oldp+58,(vlSelfRef.myCPU__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd_valid));
        bufp->chgIData(oldp+59,(((IData)(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_actual_taken)
                                  ? ((IData)(vlSelfRef.myCPU__DOT__u_ex_stage__DOT____VdfgRegularize_h20fff292_0_0)
                                      ? vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_actual_target
                                      : vlSelfRef.myCPU__DOT__id_ex_data[2U])
                                  : vlSelfRef.myCPU__DOT__id_ex_data[1U])),32);
        bufp->chgIData(oldp+60,(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs1_val_i),32);
        bufp->chgIData(oldp+61,(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs2_val_i),32);
        bufp->chgIData(oldp+62,(((vlSelfRef.myCPU__DOT__ex_mem_data[8U] 
                                  << 0x0000001aU) | 
                                 (vlSelfRef.myCPU__DOT__ex_mem_data[7U] 
                                  >> 6U))),32);
        bufp->chgBit(oldp+63,((1U & vlSelfRef.myCPU__DOT__ex_mem_data[1U])));
        bufp->chgIData(oldp+64,(vlSelfRef.myCPU__DOT__ex_mem_data[0U]),32);
        bufp->chgCData(oldp+65,((0x0000003fU & (vlSelfRef.myCPU__DOT__ex_mem_data[7U] 
                                                >> 8U))),6);
        bufp->chgCData(oldp+66,((0x000000ffU & (vlSelfRef.myCPU__DOT__ex_mem_data[7U] 
                                                >> 0x0000000eU))),8);
        bufp->chgCData(oldp+67,((0x0000001fU & (vlSelfRef.myCPU__DOT__id_ex_data[5U] 
                                                >> 0x0000000aU))),5);
        bufp->chgCData(oldp+68,((0x0000001fU & (vlSelfRef.myCPU__DOT__id_ex_data[5U] 
                                                >> 5U))),5);
        bufp->chgCData(oldp+69,((0x0000001fU & vlSelfRef.myCPU__DOT__id_ex_data[5U])),5);
        bufp->chgBit(oldp+70,((1U & (vlSelfRef.myCPU__DOT__id_ex_ctrl 
                                     >> 0x00000014U))));
        bufp->chgIData(oldp+71,(vlSelfRef.myCPU__DOT__id_ex_data[4U]),32);
        bufp->chgIData(oldp+72,(vlSelfRef.myCPU__DOT__id_ex_data[3U]),32);
        bufp->chgIData(oldp+73,(((vlSelfRef.myCPU__DOT__ex_mem_data[5U] 
                                  << 0x0000001fU) | 
                                 (vlSelfRef.myCPU__DOT__ex_mem_data[4U] 
                                  >> 1U))),32);
        bufp->chgIData(oldp+74,(((vlSelfRef.myCPU__DOT__ex_mem_data[2U] 
                                  << 0x0000001fU) | 
                                 (vlSelfRef.myCPU__DOT__ex_mem_data[1U] 
                                  >> 1U))),32);
        bufp->chgBit(oldp+75,((1U & (vlSelfRef.myCPU__DOT__ex_mem_ctrl 
                                     >> 0x0000000dU))));
        bufp->chgCData(oldp+76,(vlSelfRef.myCPU__DOT__u_control__DOT__fwd_ctrl),4);
        bufp->chgBit(oldp+77,(((IData)(vlSelfRef.myCPU__DOT__ex_mem_valid) 
                               & (vlSelfRef.myCPU__DOT__ex_mem_ctrl 
                                  >> 0x0000000dU))));
        bufp->chgIData(oldp+78,(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a),32);
        bufp->chgIData(oldp+79,(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b),32);
        bufp->chgBit(oldp+80,(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_actual_taken));
        bufp->chgIData(oldp+81,(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_actual_target),32);
        bufp->chgBit(oldp+82,(((0x00000800U & vlSelfRef.myCPU__DOT__id_ex_ctrl)
                                ? ((0x00000400U & vlSelfRef.myCPU__DOT__id_ex_ctrl)
                                    ? ((0x00000200U 
                                        & vlSelfRef.myCPU__DOT__id_ex_ctrl)
                                        ? (vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs1_val_i 
                                           >= vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs2_val_i)
                                        : (vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs1_val_i 
                                           < vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs2_val_i))
                                    : ((0x00000200U 
                                        & vlSelfRef.myCPU__DOT__id_ex_ctrl)
                                        ? VL_GTES_III(32, vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs1_val_i, vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs2_val_i)
                                        : VL_LTS_III(32, vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs1_val_i, vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs2_val_i)))
                                : ((~ (vlSelfRef.myCPU__DOT__id_ex_ctrl 
                                       >> 0x0000000aU)) 
                                   & ((0x00000200U 
                                       & vlSelfRef.myCPU__DOT__id_ex_ctrl)
                                       ? (vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs1_val_i 
                                          != vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs2_val_i)
                                       : (vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs1_val_i 
                                          == vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs2_val_i))))));
        bufp->chgBit(oldp+83,((vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_actual_target 
                               == vlSelfRef.myCPU__DOT__id_ex_data[0U])));
        bufp->chgIData(oldp+84,(((IData)(vlSelfRef.myCPU__DOT__u_ex_stage__DOT____VdfgRegularize_h20fff292_0_0)
                                  ? vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_actual_target
                                  : vlSelfRef.myCPU__DOT__id_ex_data[2U])),32);
        bufp->chgCData(oldp+85,((0x0000000fU & (vlSelfRef.myCPU__DOT__id_ex_ctrl 
                                                >> 5U))),4);
        bufp->chgIData(oldp+86,(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_result),32);
        bufp->chgCData(oldp+87,((3U & (vlSelfRef.myCPU__DOT__ex_mem_data[4U] 
                                       >> 1U))),2);
        bufp->chgBit(oldp+88,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__we));
        bufp->chgIData(oldp+89,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[0]),32);
        bufp->chgIData(oldp+90,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[1]),32);
        bufp->chgIData(oldp+91,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[2]),32);
        bufp->chgIData(oldp+92,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[3]),32);
        bufp->chgIData(oldp+93,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[4]),32);
        bufp->chgIData(oldp+94,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[5]),32);
        bufp->chgIData(oldp+95,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[6]),32);
        bufp->chgIData(oldp+96,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[7]),32);
        bufp->chgIData(oldp+97,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[8]),32);
        bufp->chgIData(oldp+98,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[9]),32);
        bufp->chgIData(oldp+99,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[10]),32);
        bufp->chgIData(oldp+100,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[11]),32);
        bufp->chgIData(oldp+101,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[12]),32);
        bufp->chgIData(oldp+102,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[13]),32);
        bufp->chgIData(oldp+103,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[14]),32);
        bufp->chgIData(oldp+104,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[15]),32);
        bufp->chgIData(oldp+105,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[16]),32);
        bufp->chgIData(oldp+106,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[17]),32);
        bufp->chgIData(oldp+107,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[18]),32);
        bufp->chgIData(oldp+108,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[19]),32);
        bufp->chgIData(oldp+109,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[20]),32);
        bufp->chgIData(oldp+110,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[21]),32);
        bufp->chgIData(oldp+111,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[22]),32);
        bufp->chgIData(oldp+112,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[23]),32);
        bufp->chgIData(oldp+113,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[24]),32);
        bufp->chgIData(oldp+114,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[25]),32);
        bufp->chgIData(oldp+115,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[26]),32);
        bufp->chgIData(oldp+116,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[27]),32);
        bufp->chgIData(oldp+117,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[28]),32);
        bufp->chgIData(oldp+118,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[29]),32);
        bufp->chgIData(oldp+119,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[30]),32);
        bufp->chgIData(oldp+120,(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[31]),32);
        bufp->chgBit(oldp+121,((1U & ((IData)(vlSelfRef.myCPU__DOT__mem_wb_ctrl) 
                                      >> 3U))));
        bufp->chgIData(oldp+122,(vlSelfRef.myCPU__DOT__mem_wb_data[2U]),32);
        bufp->chgIData(oldp+123,(vlSelfRef.myCPU__DOT__mem_wb_data[1U]),32);
        bufp->chgIData(oldp+124,(vlSelfRef.myCPU__DOT__mem_wb_data[0U]),32);
        bufp->chgCData(oldp+125,((3U & ((IData)(vlSelfRef.myCPU__DOT__mem_wb_ctrl) 
                                        >> 1U))),2);
    }
    if (VL_UNLIKELY(((vlSelfRef.__Vm_traceActivity[3U] 
                      | vlSelfRef.__Vm_traceActivity
                      [4U])))) {
        __Vtemp_3[1U] = (IData)((((QData)((IData)((
                                                   (0U 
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
        __Vtemp_3[2U] = (IData)(((((QData)((IData)(
                                                   ((0U 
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
                                                     [
                                                     (0x0000001fU 
                                                      & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                         >> 0x0000000fU))])))) 
                                   << 0x00000020U) 
                                  | (QData)((IData)(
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
                          >> 0x00000011U) | ((IData)(
                                                     (((QData)((IData)(
                                                                       vlSelfRef.myCPU__DOT__if_id_data[2U])) 
                                                       << 0x00000020U) 
                                                      | (QData)((IData)(
                                                                        vlSelfRef.myCPU__DOT__if_id_data[1U])))) 
                                             << 0x0000000fU));
        __Vtemp_6[7U] = (((IData)((((QData)((IData)(
                                                    vlSelfRef.myCPU__DOT__if_id_data[2U])) 
                                    << 0x00000020U) 
                                   | (QData)((IData)(
                                                     vlSelfRef.myCPU__DOT__if_id_data[1U])))) 
                          >> 0x00000011U) | ((IData)(
                                                     ((((QData)((IData)(
                                                                        vlSelfRef.myCPU__DOT__if_id_data[2U])) 
                                                        << 0x00000020U) 
                                                       | (QData)((IData)(
                                                                         vlSelfRef.myCPU__DOT__if_id_data[1U]))) 
                                                      >> 0x00000020U)) 
                                             << 0x0000000fU));
        __Vtemp_6[8U] = ((IData)(((((QData)((IData)(
                                                    vlSelfRef.myCPU__DOT__if_id_data[2U])) 
                                    << 0x00000020U) 
                                   | (QData)((IData)(
                                                     vlSelfRef.myCPU__DOT__if_id_data[1U]))) 
                                  >> 0x00000020U)) 
                         >> 0x00000011U);
        bufp->chgWData(oldp+126,(__Vtemp_6),271);
        bufp->chgIData(oldp+135,(((0U == (0x0000001fU 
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
        bufp->chgIData(oldp+136,(((0U == (0x0000001fU 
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
    }
    if (VL_UNLIKELY((vlSelfRef.__Vm_traceActivity[4U]))) {
        bufp->chgWData(oldp+137,(vlSelfRef.myCPU__DOT__if_id_data),96);
        bufp->chgIData(oldp+140,(vlSelfRef.myCPU__DOT__pc_curr),32);
        bufp->chgBit(oldp+141,(vlSelfRef.myCPU__DOT__if_id_valid));
        bufp->chgIData(oldp+142,(vlSelfRef.myCPU__DOT__u_id__DOT__id_ctrl_o),22);
        bufp->chgCData(oldp+143,((0x0000003fU & (vlSelfRef.myCPU__DOT__pc_curr 
                                                 >> 2U))),6);
        bufp->chgCData(oldp+144,((0x000000ffU & (vlSelfRef.myCPU__DOT__pc_curr 
                                                 >> 8U))),8);
        bufp->chgCData(oldp+145,((0x0000001fU & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                 >> 0x0000000fU))),5);
        bufp->chgCData(oldp+146,((0x0000001fU & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                 >> 0x00000014U))),5);
        bufp->chgIData(oldp+147,(vlSelfRef.myCPU__DOT__if_id_data[2U]),32);
        bufp->chgIData(oldp+148,(vlSelfRef.myCPU__DOT__if_id_data[1U]),32);
        bufp->chgIData(oldp+149,(vlSelfRef.myCPU__DOT__if_id_data[0U]),32);
        bufp->chgBit(oldp+150,(vlSelfRef.myCPU__DOT__u_id__DOT__u_decoder__DOT__exec_o));
        bufp->chgBit(oldp+151,(vlSelfRef.myCPU__DOT__u_id__DOT__u_decoder__DOT__load_o));
        bufp->chgBit(oldp+152,(((0x00000023U == (0x0000707fU 
                                                 & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                | ((0x00001023U == 
                                    (0x0000707fU & 
                                     vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                   | (0x00002023U == 
                                      (0x0000707fU 
                                       & vlSelfRef.myCPU__DOT__if_id_data[1U]))))));
        bufp->chgBit(oldp+153,(((0x00000063U == (0x0000707fU 
                                                 & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                | ((0x00001063U == 
                                    (0x0000707fU & 
                                     vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                   | ((0x00004063U 
                                       == (0x0000707fU 
                                           & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                      | ((0x00005063U 
                                          == (0x0000707fU 
                                              & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                         | ((0x00006063U 
                                             == (0x0000707fU 
                                                 & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                            | (0x00007063U 
                                               == (0x0000707fU 
                                                   & vlSelfRef.myCPU__DOT__if_id_data[1U])))))))));
        bufp->chgBit(oldp+154,(vlSelfRef.myCPU__DOT__u_id__DOT__u_decoder__DOT__rd_valid_o));
        bufp->chgBit(oldp+155,(vlSelfRef.myCPU__DOT__u_id__DOT__u_decoder__DOT__jump_o));
        bufp->chgBit(oldp+156,((0x00000067U == (0x0000707fU 
                                                & vlSelfRef.myCPU__DOT__if_id_data[1U]))));
        bufp->chgCData(oldp+157,((((3U == (0x0000007fU 
                                           & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                   | (0x23U == (0x0000007fU 
                                                & vlSelfRef.myCPU__DOT__if_id_data[1U])))
                                   ? (3U & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                            >> 0x0000000cU))
                                   : 2U)),2);
        bufp->chgBit(oldp+158,((IData)((0x00004003U 
                                        == (0x0000407fU 
                                            & vlSelfRef.myCPU__DOT__if_id_data[1U])))));
        bufp->chgCData(oldp+159,(((0x37U == (0x0000007fU 
                                             & vlSelfRef.myCPU__DOT__if_id_data[1U]))
                                   ? 0x0eU : (((0x33U 
                                                == 
                                                (0x0000007fU 
                                                 & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                               | (0x13U 
                                                  == 
                                                  (0x0000007fU 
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
        bufp->chgCData(oldp+160,(((IData)(vlSelfRef.myCPU__DOT__u_id__DOT__u_decoder__DOT__jump_o)
                                   ? 2U : ((IData)(vlSelfRef.myCPU__DOT__u_id__DOT__u_decoder__DOT__load_o)
                                            ? 1U : 0U))),2);
        bufp->chgBit(oldp+161,(vlSelfRef.myCPU__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs1_sel_o));
        bufp->chgBit(oldp+162,(vlSelfRef.myCPU__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs2_sel_o));
        bufp->chgCData(oldp+163,((0x0000007fU & vlSelfRef.myCPU__DOT__if_id_data[1U])),7);
        bufp->chgCData(oldp+164,((7U & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                        >> 0x0000000cU))),3);
        bufp->chgBit(oldp+165,((1U & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                      >> 0x0000001eU))));
        bufp->chgBit(oldp+166,((0x33U == (0x0000007fU 
                                          & vlSelfRef.myCPU__DOT__if_id_data[1U]))));
        bufp->chgBit(oldp+167,((0x13U == (0x0000007fU 
                                          & vlSelfRef.myCPU__DOT__if_id_data[1U]))));
        bufp->chgBit(oldp+168,(vlSelfRef.myCPU__DOT__u_id__DOT__u_decoder__DOT__use_alt));
        bufp->chgBit(oldp+169,(((3U == (0x0000007fU 
                                        & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                | (0x23U == (0x0000007fU 
                                             & vlSelfRef.myCPU__DOT__if_id_data[1U])))));
        bufp->chgIData(oldp+170,(vlSelfRef.myCPU__DOT__u_id__DOT__u_imm_gen__DOT__imm_o),32);
        bufp->chgBit(oldp+171,(vlSelfRef.myCPU__DOT__u_pc_reg__DOT__rst_done));
    }
    if (VL_UNLIKELY((vlSelfRef.__Vm_traceActivity[5U]))) {
        bufp->chgBit(oldp+172,(((IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__mem_stall_o) 
                                || ((1U & (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_6)
                                             ? 0x0cU
                                             : 0U) 
                                           >> 3U)) 
                                    && (1U & (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_6)
                                                ? 0x0cU
                                                : 0U) 
                                              >> 3U))))));
        bufp->chgBit(oldp+173,(vlSelfRef.myCPU__DOT__if_id_hold));
        bufp->chgBit(oldp+174,(vlSelfRef.myCPU__DOT__id_ex_hold));
        bufp->chgBit(oldp+175,(vlSelfRef.myCPU__DOT__u_mem__DOT__mem_stall_o));
        bufp->chgBit(oldp+176,(vlSelfRef.myCPU__DOT__u_pc_reg__DOT__if_pred_taken_i));
        bufp->chgIData(oldp+177,(vlSelfRef.myCPU__DOT__u_pc_reg__DOT__if_pred_target_i),32);
        bufp->chgBit(oldp+178,(vlSelfRef.myCPU__DOT____Vcellinp__u_bp__mem_is_branch_i));
        bufp->chgCData(oldp+179,(((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_6)
                                   ? 0x0cU : 0U)),4);
        bufp->chgCData(oldp+180,(((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_6)
                                   ? 2U : 0U)),3);
    }
    bufp->chgBit(oldp+181,(vlSelfRef.cpu_clk));
    bufp->chgBit(oldp+182,(vlSelfRef.cpu_rst));
    bufp->chgIData(oldp+183,(vlSelfRef.irom_addr),32);
    bufp->chgIData(oldp+184,(vlSelfRef.irom_data),32);
    bufp->chgIData(oldp+185,(vlSelfRef.perip_addr),32);
    bufp->chgBit(oldp+186,(vlSelfRef.perip_wen));
    bufp->chgCData(oldp+187,(vlSelfRef.perip_be),4);
    bufp->chgIData(oldp+188,(vlSelfRef.perip_wdata),32);
    bufp->chgIData(oldp+189,(vlSelfRef.perip_rdata),32);
    bufp->chgIData(oldp+190,(vlSelfRef.dbg_pc),32);
    bufp->chgIData(oldp+191,(vlSelfRef.dbg_wb_pc),32);
    bufp->chgCData(oldp+192,(vlSelfRef.dbg_wb_addr),5);
    bufp->chgBit(oldp+193,(vlSelfRef.dbg_wb_wen));
    bufp->chgIData(oldp+194,(vlSelfRef.dbg_wb_wdata),32);
    bufp->chgBit(oldp+195,(vlSelfRef.dbg_wb_valid));
    __Vtemp_7[0U] = vlSelfRef.myCPU__DOT__u_pc_reg__DOT__if_pred_target_i;
    __Vtemp_7[1U] = (IData)((((QData)((IData)(vlSelfRef.myCPU__DOT__pc_curr)) 
                              << 0x00000020U) | (QData)((IData)(vlSelfRef.irom_data))));
    __Vtemp_7[2U] = (IData)(((((QData)((IData)(vlSelfRef.myCPU__DOT__pc_curr)) 
                               << 0x00000020U) | (QData)((IData)(vlSelfRef.irom_data))) 
                             >> 0x00000020U));
    bufp->chgWData(oldp+196,(__Vtemp_7),96);
    bufp->chgBit(oldp+199,(((1U & (~ (IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__mem_stall_o))) 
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
    bufp->chgBit(oldp+200,(((1U & (~ (IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__mem_stall_o))) 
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
    bufp->chgBit(oldp+201,(vlSelfRef.myCPU__DOT__u_pc_reg__DOT__ex_mispredict_i));
    bufp->chgCData(oldp+202,((6U & ((- (IData)((IData)(vlSelfRef.myCPU__DOT__u_pc_reg__DOT__ex_mispredict_i))) 
                                    << 1U))),3);
    bufp->chgIData(oldp+203,(((0U == (3U & (vlSelfRef.myCPU__DOT__ex_mem_ctrl 
                                            >> 9U)))
                               ? ((0x00000800U & vlSelfRef.myCPU__DOT__ex_mem_ctrl)
                                   ? (IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__selected_byte)
                                   : (((- (IData)((1U 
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
    bufp->chgIData(oldp+204,(((IData)(vlSelfRef.myCPU__DOT__u_pc_reg__DOT__ex_mispredict_i)
                               ? ((IData)(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_actual_taken)
                                   ? ((IData)(vlSelfRef.myCPU__DOT__u_ex_stage__DOT____VdfgRegularize_h20fff292_0_0)
                                       ? vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_actual_target
                                       : vlSelfRef.myCPU__DOT__id_ex_data[2U])
                                   : vlSelfRef.myCPU__DOT__id_ex_data[1U])
                               : ((IData)(vlSelfRef.myCPU__DOT__u_pc_reg__DOT__if_pred_taken_i)
                                   ? vlSelfRef.myCPU__DOT__u_pc_reg__DOT__if_pred_target_i
                                   : ((IData)(4U) + vlSelfRef.myCPU__DOT__pc_curr)))),32);
}

void VmyCPU___024root__trace_cleanup(void* voidSelf, VerilatedVcd* /*unused*/) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root__trace_cleanup\n"); );
    // Body
    VmyCPU___024root* const __restrict vlSelf VL_ATTR_UNUSED = static_cast<VmyCPU___024root*>(voidSelf);
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    vlSymsp->__Vm_activity = false;
    vlSymsp->TOP.__Vm_traceActivity[0U] = 0U;
    vlSymsp->TOP.__Vm_traceActivity[1U] = 0U;
    vlSymsp->TOP.__Vm_traceActivity[2U] = 0U;
    vlSymsp->TOP.__Vm_traceActivity[3U] = 0U;
    vlSymsp->TOP.__Vm_traceActivity[4U] = 0U;
    vlSymsp->TOP.__Vm_traceActivity[5U] = 0U;
}
