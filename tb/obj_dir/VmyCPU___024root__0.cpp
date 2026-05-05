// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See VmyCPU.h for the primary calling header

#include "VmyCPU__pch.h"

#ifdef VL_DEBUG
VL_ATTR_COLD void VmyCPU___024root___dump_triggers__ico(const VlUnpacked<QData/*63:0*/, 1> &triggers, const std::string &tag);
#endif  // VL_DEBUG

void VmyCPU___024root___eval_triggers__ico(VmyCPU___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___eval_triggers__ico\n"); );
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.__VicoTriggered[0U] = ((0xfffffffffffffffeULL 
                                      & vlSelfRef.__VicoTriggered
                                      [0U]) | (IData)((IData)(vlSelfRef.__VicoFirstIteration)));
#ifdef VL_DEBUG
    if (VL_UNLIKELY(vlSymsp->_vm_contextp__->debug())) {
        VmyCPU___024root___dump_triggers__ico(vlSelfRef.__VicoTriggered, "ico"s);
    }
#endif
}

bool VmyCPU___024root___trigger_anySet__ico(const VlUnpacked<QData/*63:0*/, 1> &in) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___trigger_anySet__ico\n"); );
    // Locals
    IData/*31:0*/ n;
    // Body
    n = 0U;
    do {
        if (in[n]) {
            return (1U);
        }
        n = ((IData)(1U) + n);
    } while ((1U > n));
    return (0U);
}

void VmyCPU___024root___ico_sequent__TOP__0(VmyCPU___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___ico_sequent__TOP__0\n"); );
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((4U & vlSelfRef.myCPU__DOT__ex_mem_data[4U])) {
        vlSelfRef.myCPU__DOT__u_mem__DOT__selected_byte 
            = (0x000000ffU & ((2U & vlSelfRef.myCPU__DOT__ex_mem_data[4U])
                               ? (vlSelfRef.perip_rdata 
                                  >> 0x00000018U) : 
                              (vlSelfRef.perip_rdata 
                               >> 0x00000010U)));
        vlSelfRef.myCPU__DOT__u_mem__DOT__selected_half 
            = (0x0000ffffU & (vlSelfRef.perip_rdata 
                              >> 0x00000010U));
    } else {
        vlSelfRef.myCPU__DOT__u_mem__DOT__selected_byte 
            = (0x000000ffU & ((2U & vlSelfRef.myCPU__DOT__ex_mem_data[4U])
                               ? (vlSelfRef.perip_rdata 
                                  >> 8U) : vlSelfRef.perip_rdata));
        vlSelfRef.myCPU__DOT__u_mem__DOT__selected_half 
            = (0x0000ffffU & vlSelfRef.perip_rdata);
    }
    vlSelfRef.myCPU__DOT__u_mem__DOT__data_o[0U] = 
        ((vlSelfRef.myCPU__DOT__ex_mem_data[2U] << 0x0000001fU) 
         | (vlSelfRef.myCPU__DOT__ex_mem_data[1U] >> 1U));
    vlSelfRef.myCPU__DOT__u_mem__DOT__data_o[1U] = 
        ((0U == (3U & (vlSelfRef.myCPU__DOT__ex_mem_ctrl 
                       >> 9U))) ? ((0x00000800U & vlSelfRef.myCPU__DOT__ex_mem_ctrl)
                                    ? (IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__selected_byte)
                                    : (((- (IData)(
                                                   (1U 
                                                    & ((IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__selected_byte) 
                                                       >> 7U)))) 
                                        << 8U) | (IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__selected_byte)))
          : ((1U == (3U & (vlSelfRef.myCPU__DOT__ex_mem_ctrl 
                           >> 9U))) ? ((0x00000800U 
                                        & vlSelfRef.myCPU__DOT__ex_mem_ctrl)
                                        ? (IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__selected_half)
                                        : (((- (IData)(
                                                       (1U 
                                                        & ((IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__selected_half) 
                                                           >> 0x0000000fU)))) 
                                            << 0x00000010U) 
                                           | (IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__selected_half)))
              : vlSelfRef.perip_rdata));
    vlSelfRef.myCPU__DOT__u_mem__DOT__data_o[2U] = 
        ((vlSelfRef.myCPU__DOT__ex_mem_data[5U] << 0x0000001fU) 
         | (vlSelfRef.myCPU__DOT__ex_mem_data[4U] >> 1U));
    vlSelfRef.myCPU__DOT__u_mem__DOT__data_o[3U] = 
        ((vlSelfRef.myCPU__DOT__ex_mem_data[7U] << 0x0000001fU) 
         | (vlSelfRef.myCPU__DOT__ex_mem_data[6U] >> 1U));
    vlSelfRef.myCPU__DOT__u_mem__DOT__data_o[4U] = 
        ((vlSelfRef.myCPU__DOT__ex_mem_data[8U] << 0x0000001fU) 
         | (vlSelfRef.myCPU__DOT__ex_mem_data[7U] >> 1U));
    vlSelfRef.myCPU__DOT__u_mem__DOT__data_o[5U] = 
        (0x0000001fU & (vlSelfRef.myCPU__DOT__ex_mem_data[8U] 
                        >> 1U));
}

void VmyCPU___024root___eval_ico(VmyCPU___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___eval_ico\n"); );
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((1ULL & vlSelfRef.__VicoTriggered[0U])) {
        VmyCPU___024root___ico_sequent__TOP__0(vlSelf);
        vlSelfRef.__Vm_traceActivity[1U] = 1U;
    }
}

bool VmyCPU___024root___eval_phase__ico(VmyCPU___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___eval_phase__ico\n"); );
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*0:0*/ __VicoExecute;
    // Body
    VmyCPU___024root___eval_triggers__ico(vlSelf);
    __VicoExecute = VmyCPU___024root___trigger_anySet__ico(vlSelfRef.__VicoTriggered);
    if (__VicoExecute) {
        VmyCPU___024root___eval_ico(vlSelf);
    }
    return (__VicoExecute);
}

#ifdef VL_DEBUG
VL_ATTR_COLD void VmyCPU___024root___dump_triggers__act(const VlUnpacked<QData/*63:0*/, 1> &triggers, const std::string &tag);
#endif  // VL_DEBUG

void VmyCPU___024root___eval_triggers__act(VmyCPU___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___eval_triggers__act\n"); );
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.__VactTriggered[0U] = (QData)((IData)(
                                                    ((((IData)(vlSelfRef.cpu_rst) 
                                                       & (~ (IData)(vlSelfRef.__Vtrigprevexpr___TOP__cpu_rst__0))) 
                                                      << 1U) 
                                                     | ((IData)(vlSelfRef.cpu_clk) 
                                                        & (~ (IData)(vlSelfRef.__Vtrigprevexpr___TOP__cpu_clk__0))))));
    vlSelfRef.__Vtrigprevexpr___TOP__cpu_clk__0 = vlSelfRef.cpu_clk;
    vlSelfRef.__Vtrigprevexpr___TOP__cpu_rst__0 = vlSelfRef.cpu_rst;
#ifdef VL_DEBUG
    if (VL_UNLIKELY(vlSymsp->_vm_contextp__->debug())) {
        VmyCPU___024root___dump_triggers__act(vlSelfRef.__VactTriggered, "act"s);
    }
#endif
}

bool VmyCPU___024root___trigger_anySet__act(const VlUnpacked<QData/*63:0*/, 1> &in) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___trigger_anySet__act\n"); );
    // Locals
    IData/*31:0*/ n;
    // Body
    n = 0U;
    do {
        if (in[n]) {
            return (1U);
        }
        n = ((IData)(1U) + n);
    } while ((1U > n));
    return (0U);
}

void VmyCPU___024root___nba_sequent__TOP__0(VmyCPU___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___nba_sequent__TOP__0\n"); );
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*0:0*/ __VdlySet__myCPU__DOT__u_bp__DOT__btb_valid__v0;
    __VdlySet__myCPU__DOT__u_bp__DOT__btb_valid__v0 = 0;
    CData/*5:0*/ __VdlyDim0__myCPU__DOT__u_bp__DOT__btb_valid__v64;
    __VdlyDim0__myCPU__DOT__u_bp__DOT__btb_valid__v64 = 0;
    CData/*0:0*/ __VdlySet__myCPU__DOT__u_bp__DOT__btb_valid__v64;
    __VdlySet__myCPU__DOT__u_bp__DOT__btb_valid__v64 = 0;
    CData/*0:0*/ __VdlySet__myCPU__DOT__u_bp__DOT__bht_state__v0;
    __VdlySet__myCPU__DOT__u_bp__DOT__bht_state__v0 = 0;
    CData/*1:0*/ __VdlyVal__myCPU__DOT__u_bp__DOT__bht_state__v64;
    __VdlyVal__myCPU__DOT__u_bp__DOT__bht_state__v64 = 0;
    CData/*5:0*/ __VdlyDim0__myCPU__DOT__u_bp__DOT__bht_state__v64;
    __VdlyDim0__myCPU__DOT__u_bp__DOT__bht_state__v64 = 0;
    CData/*0:0*/ __VdlySet__myCPU__DOT__u_bp__DOT__bht_state__v64;
    __VdlySet__myCPU__DOT__u_bp__DOT__bht_state__v64 = 0;
    // Body
    vlSelfRef.__Vdly__myCPU__DOT__u_pc_reg__DOT__rst_done 
        = vlSelfRef.myCPU__DOT__u_pc_reg__DOT__rst_done;
    __VdlySet__myCPU__DOT__u_bp__DOT__btb_valid__v0 = 0U;
    __VdlySet__myCPU__DOT__u_bp__DOT__btb_valid__v64 = 0U;
    __VdlySet__myCPU__DOT__u_bp__DOT__bht_state__v0 = 0U;
    __VdlySet__myCPU__DOT__u_bp__DOT__bht_state__v64 = 0U;
    if (vlSelfRef.cpu_rst) {
        vlSelfRef.myCPU__DOT__u_bp__DOT__unnamedblk1__DOT__i = 0x00000040U;
        __VdlySet__myCPU__DOT__u_bp__DOT__btb_valid__v0 = 1U;
        __VdlySet__myCPU__DOT__u_bp__DOT__bht_state__v0 = 1U;
        vlSelfRef.myCPU__DOT__if_id_pred_taken = 0U;
    } else {
        if (vlSelfRef.myCPU__DOT____Vcellinp__u_bp__mem_is_branch_i) {
            __VdlyDim0__myCPU__DOT__u_bp__DOT__btb_valid__v64 
                = (0x0000003fU & (vlSelfRef.myCPU__DOT__ex_mem_data[7U] 
                                  >> 8U));
            __VdlySet__myCPU__DOT__u_bp__DOT__btb_valid__v64 = 1U;
            __VdlyVal__myCPU__DOT__u_bp__DOT__bht_state__v64 
                = ((2U & vlSelfRef.myCPU__DOT__u_bp__DOT__bht_state
                    [(0x0000003fU & (vlSelfRef.myCPU__DOT__ex_mem_data[7U] 
                                     >> 8U))]) ? ((1U 
                                                   & vlSelfRef.myCPU__DOT__u_bp__DOT__bht_state
                                                   [
                                                   (0x0000003fU 
                                                    & (vlSelfRef.myCPU__DOT__ex_mem_data[7U] 
                                                       >> 8U))])
                                                   ? 
                                                  ((1U 
                                                    & vlSelfRef.myCPU__DOT__ex_mem_data[1U])
                                                    ? 3U
                                                    : 2U)
                                                   : 
                                                  ((1U 
                                                    & vlSelfRef.myCPU__DOT__ex_mem_data[1U])
                                                    ? 3U
                                                    : 1U))
                    : ((1U & vlSelfRef.myCPU__DOT__u_bp__DOT__bht_state
                        [(0x0000003fU & (vlSelfRef.myCPU__DOT__ex_mem_data[7U] 
                                         >> 8U))]) ? 
                       ((1U & vlSelfRef.myCPU__DOT__ex_mem_data[1U])
                         ? 2U : 0U) : ((1U & vlSelfRef.myCPU__DOT__ex_mem_data[1U])
                                        ? 1U : 0U)));
            __VdlyDim0__myCPU__DOT__u_bp__DOT__bht_state__v64 
                = (0x0000003fU & (vlSelfRef.myCPU__DOT__ex_mem_data[7U] 
                                  >> 8U));
            __VdlySet__myCPU__DOT__u_bp__DOT__bht_state__v64 = 1U;
        }
        if ((1U & (~ (IData)(vlSelfRef.myCPU__DOT__if_id_hold)))) {
            vlSelfRef.myCPU__DOT__if_id_pred_taken 
                = vlSelfRef.myCPU__DOT__u_pc_reg__DOT__if_pred_taken_i;
        }
    }
    vlSelfRef.myCPU__DOT__u_mem__DOT__mem_wait_q = 
        ((~ (IData)(vlSelfRef.cpu_rst)) & (((vlSelfRef.myCPU__DOT__ex_mem_ctrl 
                                             >> 0x00000011U) 
                                            & (IData)(vlSelfRef.myCPU__DOT__ex_mem_valid)) 
                                           & (~ (IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__mem_wait_q))));
    if (__VdlySet__myCPU__DOT__u_bp__DOT__btb_valid__v0) {
        IData/*31:0*/ __Vilp1;
        __Vilp1 = 0U;
        while ((__Vilp1 <= 0x0000003fU)) {
            vlSelfRef.myCPU__DOT__u_bp__DOT__btb_valid[__Vilp1] = 0U;
            __Vilp1 = ((IData)(1U) + __Vilp1);
        }
    }
    if (__VdlySet__myCPU__DOT__u_bp__DOT__btb_valid__v64) {
        vlSelfRef.myCPU__DOT__u_bp__DOT__btb_valid[__VdlyDim0__myCPU__DOT__u_bp__DOT__btb_valid__v64] = 1U;
    }
    if (__VdlySet__myCPU__DOT__u_bp__DOT__bht_state__v0) {
        IData/*31:0*/ __Vilp2;
        __Vilp2 = 0U;
        while ((__Vilp2 <= 0x0000003fU)) {
            vlSelfRef.myCPU__DOT__u_bp__DOT__bht_state[__Vilp2] = 1U;
            __Vilp2 = ((IData)(1U) + __Vilp2);
        }
    }
    if (__VdlySet__myCPU__DOT__u_bp__DOT__bht_state__v64) {
        vlSelfRef.myCPU__DOT__u_bp__DOT__bht_state[__VdlyDim0__myCPU__DOT__u_bp__DOT__bht_state__v64] 
            = __VdlyVal__myCPU__DOT__u_bp__DOT__bht_state__v64;
    }
}

void VmyCPU___024root___nba_sequent__TOP__1(VmyCPU___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___nba_sequent__TOP__1\n"); );
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    IData/*31:0*/ __VdfgRegularize_h6e95ff9d_0_5;
    __VdfgRegularize_h6e95ff9d_0_5 = 0;
    IData/*31:0*/ __VdlyVal__myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0;
    __VdlyVal__myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0 = 0;
    CData/*4:0*/ __VdlyDim0__myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0;
    __VdlyDim0__myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0 = 0;
    CData/*0:0*/ __VdlySet__myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0;
    __VdlySet__myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0 = 0;
    CData/*7:0*/ __VdlyVal__myCPU__DOT__u_bp__DOT__btb_tag__v0;
    __VdlyVal__myCPU__DOT__u_bp__DOT__btb_tag__v0 = 0;
    CData/*5:0*/ __VdlyDim0__myCPU__DOT__u_bp__DOT__btb_tag__v0;
    __VdlyDim0__myCPU__DOT__u_bp__DOT__btb_tag__v0 = 0;
    CData/*0:0*/ __VdlySet__myCPU__DOT__u_bp__DOT__btb_tag__v0;
    __VdlySet__myCPU__DOT__u_bp__DOT__btb_tag__v0 = 0;
    IData/*31:0*/ __VdlyVal__myCPU__DOT__u_bp__DOT__btb_target__v0;
    __VdlyVal__myCPU__DOT__u_bp__DOT__btb_target__v0 = 0;
    CData/*5:0*/ __VdlyDim0__myCPU__DOT__u_bp__DOT__btb_target__v0;
    __VdlyDim0__myCPU__DOT__u_bp__DOT__btb_target__v0 = 0;
    CData/*0:0*/ __VdlySet__myCPU__DOT__u_bp__DOT__btb_target__v0;
    __VdlySet__myCPU__DOT__u_bp__DOT__btb_target__v0 = 0;
    // Body
    __VdlySet__myCPU__DOT__u_bp__DOT__btb_target__v0 = 0U;
    __VdlySet__myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0 = 0U;
    __VdlySet__myCPU__DOT__u_bp__DOT__btb_tag__v0 = 0U;
    if (vlSelfRef.myCPU__DOT____Vcellinp__u_bp__mem_is_branch_i) {
        if ((1U & vlSelfRef.myCPU__DOT__ex_mem_data[1U])) {
            __VdlyVal__myCPU__DOT__u_bp__DOT__btb_target__v0 
                = vlSelfRef.myCPU__DOT__ex_mem_data[0U];
            __VdlyDim0__myCPU__DOT__u_bp__DOT__btb_target__v0 
                = (0x0000003fU & (vlSelfRef.myCPU__DOT__ex_mem_data[7U] 
                                  >> 8U));
            __VdlySet__myCPU__DOT__u_bp__DOT__btb_target__v0 = 1U;
        }
        __VdlyVal__myCPU__DOT__u_bp__DOT__btb_tag__v0 
            = (0x000000ffU & (vlSelfRef.myCPU__DOT__ex_mem_data[7U] 
                              >> 0x0000000eU));
        __VdlyDim0__myCPU__DOT__u_bp__DOT__btb_tag__v0 
            = (0x0000003fU & (vlSelfRef.myCPU__DOT__ex_mem_data[7U] 
                              >> 8U));
        __VdlySet__myCPU__DOT__u_bp__DOT__btb_tag__v0 = 1U;
    }
    if (vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__we) {
        __VdlyVal__myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0 
            = vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__reg_rd_wdata_i;
        __VdlyDim0__myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0 
            = (0x0000001fU & vlSelfRef.myCPU__DOT__mem_wb_data[3U]);
        __VdlySet__myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0 = 1U;
    }
    if ((1U & (~ (IData)(vlSelfRef.cpu_rst)))) {
        if ((1U & (~ (IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__mem_stall_o)))) {
            vlSelfRef.myCPU__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd_valid 
                = (1U & ((IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__ctrl_o) 
                         >> 3U));
            vlSelfRef.myCPU__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd 
                = (0x0000001fU & vlSelfRef.myCPU__DOT__u_mem__DOT__data_o[3U]);
            vlSelfRef.myCPU__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd 
                = (0x0000001fU & (vlSelfRef.myCPU__DOT__u_ex_stage__DOT__data_o[6U] 
                                  >> 1U));
            vlSelfRef.myCPU__DOT__mem_wb_ctrl = vlSelfRef.myCPU__DOT__u_mem__DOT__ctrl_o;
            vlSelfRef.myCPU__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd_valid 
                = (1U & (vlSelfRef.myCPU__DOT__id_ex_ctrl 
                         >> 0x00000011U));
            vlSelfRef.myCPU__DOT__ex_mem_ctrl = (0x0007ffffU 
                                                 & (vlSelfRef.myCPU__DOT__id_ex_ctrl 
                                                    >> 3U));
        }
        if ((1U & (~ (IData)(vlSelfRef.myCPU__DOT__id_ex_hold)))) {
            vlSelfRef.myCPU__DOT__id_ex_data[0U] = (IData)(
                                                           (((QData)((IData)(
                                                                             ((IData)(4U) 
                                                                              + 
                                                                              vlSelfRef.myCPU__DOT__if_id_data[2U]))) 
                                                             << 0x00000020U) 
                                                            | (QData)((IData)(
                                                                              vlSelfRef.myCPU__DOT__if_id_data[0U]))));
            vlSelfRef.myCPU__DOT__id_ex_data[1U] = (IData)(
                                                           ((((QData)((IData)(
                                                                              ((IData)(4U) 
                                                                               + 
                                                                               vlSelfRef.myCPU__DOT__if_id_data[2U]))) 
                                                              << 0x00000020U) 
                                                             | (QData)((IData)(
                                                                               vlSelfRef.myCPU__DOT__if_id_data[0U]))) 
                                                            >> 0x00000020U));
            vlSelfRef.myCPU__DOT__id_ex_data[2U] = 
                (vlSelfRef.myCPU__DOT__u_id__DOT__u_imm_gen__DOT__imm_o 
                 + vlSelfRef.myCPU__DOT__if_id_data[2U]);
            vlSelfRef.myCPU__DOT__id_ex_data[3U] = 
                ((0U == (0x0000001fU & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                        >> 0x00000014U)))
                  ? 0U : ((((0x0000001fU & vlSelfRef.myCPU__DOT__mem_wb_data[3U]) 
                            == (0x0000001fU & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                               >> 0x00000014U))) 
                           & (IData)(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__we))
                           ? vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__reg_rd_wdata_i
                           : vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf
                          [(0x0000001fU & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                           >> 0x00000014U))]));
            vlSelfRef.myCPU__DOT__id_ex_data[4U] = 
                ((0U == (0x0000001fU & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                        >> 0x0000000fU)))
                  ? 0U : ((((0x0000001fU & vlSelfRef.myCPU__DOT__mem_wb_data[3U]) 
                            == (0x0000001fU & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                               >> 0x0000000fU))) 
                           & (IData)(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__we))
                           ? vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__reg_rd_wdata_i
                           : vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf
                          [(0x0000001fU & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                           >> 0x0000000fU))]));
            vlSelfRef.myCPU__DOT__id_ex_data[5U] = 
                ((0xffff8000U & vlSelfRef.myCPU__DOT__id_ex_data[5U]) 
                 | ((0x00007c00U & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                    >> 5U)) | ((0x000003e0U 
                                                & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                   >> 0x0000000fU)) 
                                               | (0x0000001fU 
                                                  & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                     >> 7U)))));
            vlSelfRef.myCPU__DOT__id_ex_data[5U] = 
                ((0x00007fffU & vlSelfRef.myCPU__DOT__id_ex_data[5U]) 
                 | (vlSelfRef.myCPU__DOT__u_id__DOT__u_imm_gen__DOT__imm_o 
                    << 0x0000000fU));
            vlSelfRef.myCPU__DOT__id_ex_data[6U] = 
                ((vlSelfRef.myCPU__DOT__u_id__DOT__u_imm_gen__DOT__imm_o 
                  >> 0x00000011U) | ((IData)((((QData)((IData)(
                                                               vlSelfRef.myCPU__DOT__if_id_data[2U])) 
                                               << 0x00000020U) 
                                              | (QData)((IData)(
                                                                vlSelfRef.myCPU__DOT__if_id_data[1U])))) 
                                     << 0x0000000fU));
            vlSelfRef.myCPU__DOT__id_ex_data[7U] = 
                (((IData)((((QData)((IData)(vlSelfRef.myCPU__DOT__if_id_data[2U])) 
                            << 0x00000020U) | (QData)((IData)(
                                                              vlSelfRef.myCPU__DOT__if_id_data[1U])))) 
                  >> 0x00000011U) | ((IData)(((((QData)((IData)(
                                                                vlSelfRef.myCPU__DOT__if_id_data[2U])) 
                                                << 0x00000020U) 
                                               | (QData)((IData)(
                                                                 vlSelfRef.myCPU__DOT__if_id_data[1U]))) 
                                              >> 0x00000020U)) 
                                     << 0x0000000fU));
            vlSelfRef.myCPU__DOT__id_ex_data[8U] = 
                ((IData)(((((QData)((IData)(vlSelfRef.myCPU__DOT__if_id_data[2U])) 
                            << 0x00000020U) | (QData)((IData)(
                                                              vlSelfRef.myCPU__DOT__if_id_data[1U]))) 
                          >> 0x00000020U)) >> 0x00000011U);
            vlSelfRef.myCPU__DOT__id_ex_ctrl = vlSelfRef.myCPU__DOT__u_id__DOT__id_ctrl_o;
        }
        if ((1U & (~ (IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__mem_stall_o)))) {
            vlSelfRef.myCPU__DOT__ex_mem_data[0U] = 
                vlSelfRef.myCPU__DOT__u_ex_stage__DOT__data_o[0U];
            vlSelfRef.myCPU__DOT__ex_mem_data[1U] = 
                vlSelfRef.myCPU__DOT__u_ex_stage__DOT__data_o[1U];
            vlSelfRef.myCPU__DOT__ex_mem_data[2U] = 
                vlSelfRef.myCPU__DOT__u_ex_stage__DOT__data_o[2U];
            vlSelfRef.myCPU__DOT__ex_mem_data[3U] = 
                vlSelfRef.myCPU__DOT__u_ex_stage__DOT__data_o[3U];
            vlSelfRef.myCPU__DOT__ex_mem_data[4U] = 
                vlSelfRef.myCPU__DOT__u_ex_stage__DOT__data_o[4U];
            vlSelfRef.myCPU__DOT__ex_mem_data[5U] = 
                vlSelfRef.myCPU__DOT__u_ex_stage__DOT__data_o[5U];
            vlSelfRef.myCPU__DOT__ex_mem_data[6U] = 
                vlSelfRef.myCPU__DOT__u_ex_stage__DOT__data_o[6U];
            vlSelfRef.myCPU__DOT__ex_mem_data[7U] = 
                vlSelfRef.myCPU__DOT__u_ex_stage__DOT__data_o[7U];
            vlSelfRef.myCPU__DOT__ex_mem_data[8U] = 
                vlSelfRef.myCPU__DOT__u_ex_stage__DOT__data_o[8U];
            vlSelfRef.myCPU__DOT__mem_wb_data[0U] = 
                vlSelfRef.myCPU__DOT__u_mem__DOT__data_o[0U];
            vlSelfRef.myCPU__DOT__mem_wb_data[1U] = 
                vlSelfRef.myCPU__DOT__u_mem__DOT__data_o[1U];
            vlSelfRef.myCPU__DOT__mem_wb_data[2U] = 
                vlSelfRef.myCPU__DOT__u_mem__DOT__data_o[2U];
            vlSelfRef.myCPU__DOT__mem_wb_data[3U] = 
                vlSelfRef.myCPU__DOT__u_mem__DOT__data_o[3U];
            vlSelfRef.myCPU__DOT__mem_wb_data[4U] = 
                vlSelfRef.myCPU__DOT__u_mem__DOT__data_o[4U];
            vlSelfRef.myCPU__DOT__mem_wb_data[5U] = 
                vlSelfRef.myCPU__DOT__u_mem__DOT__data_o[5U];
        }
    }
    if (vlSelfRef.cpu_rst) {
        vlSelfRef.myCPU__DOT__mem_wb_valid = 0U;
        vlSelfRef.myCPU__DOT__ex_mem_valid = 0U;
        vlSelfRef.myCPU__DOT__id_ex_valid = 0U;
    } else {
        if (vlSelfRef.myCPU__DOT__u_mem__DOT__mem_stall_o) {
            vlSelfRef.myCPU__DOT__mem_wb_valid = 0U;
        } else if ((1U & (~ (IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__mem_stall_o)))) {
            vlSelfRef.myCPU__DOT__mem_wb_valid = vlSelfRef.myCPU__DOT__ex_mem_valid;
        }
        if ((1U & (~ (IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__mem_stall_o)))) {
            vlSelfRef.myCPU__DOT__ex_mem_valid = vlSelfRef.myCPU__DOT__id_ex_valid;
        }
        if (((1U & (~ (IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__mem_stall_o))) 
             && ((IData)(vlSelfRef.myCPU__DOT__u_pc_reg__DOT__ex_mispredict_i)
                  ? (IData)(vlSelfRef.myCPU__DOT__u_pc_reg__DOT__ex_mispredict_i)
                  : ((1U & (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_6)
                              ? 0x0cU : 0U) >> 3U)) 
                     && (1U & (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_6)
                                 ? 2U : 0U) >> 1U)))))) {
            vlSelfRef.myCPU__DOT__id_ex_valid = 0U;
        } else if ((1U & (~ (IData)(vlSelfRef.myCPU__DOT__id_ex_hold)))) {
            vlSelfRef.myCPU__DOT__id_ex_valid = vlSelfRef.myCPU__DOT__if_id_valid;
        }
    }
    if (__VdlySet__myCPU__DOT__u_bp__DOT__btb_target__v0) {
        vlSelfRef.myCPU__DOT__u_bp__DOT__btb_target[__VdlyDim0__myCPU__DOT__u_bp__DOT__btb_target__v0] 
            = __VdlyVal__myCPU__DOT__u_bp__DOT__btb_target__v0;
    }
    if (__VdlySet__myCPU__DOT__u_bp__DOT__btb_tag__v0) {
        vlSelfRef.myCPU__DOT__u_bp__DOT__btb_tag[__VdlyDim0__myCPU__DOT__u_bp__DOT__btb_tag__v0] 
            = __VdlyVal__myCPU__DOT__u_bp__DOT__btb_tag__v0;
    }
    if (__VdlySet__myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0) {
        vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[__VdlyDim0__myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0] 
            = __VdlyVal__myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0;
    }
    vlSelfRef.dbg_wb_valid = vlSelfRef.myCPU__DOT__mem_wb_valid;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__reg_rd_wen_i 
        = ((IData)(vlSelfRef.myCPU__DOT__mem_wb_valid) 
           & ((IData)(vlSelfRef.myCPU__DOT__mem_wb_ctrl) 
              >> 3U));
    vlSelfRef.myCPU__DOT__u_mem__DOT__ctrl_o = ((8U 
                                                 & (vlSelfRef.myCPU__DOT__ex_mem_ctrl 
                                                    >> 0x0000000bU)) 
                                                | ((6U 
                                                    & (vlSelfRef.myCPU__DOT__ex_mem_ctrl 
                                                       << 1U)) 
                                                   | (1U 
                                                      & (vlSelfRef.myCPU__DOT__ex_mem_ctrl 
                                                         >> 0x00000011U))));
    vlSelfRef.dbg_wb_wen = vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__reg_rd_wen_i;
    vlSelfRef.perip_addr = (0xfffffffcU & ((vlSelfRef.myCPU__DOT__ex_mem_data[5U] 
                                            << 0x0000001fU) 
                                           | (vlSelfRef.myCPU__DOT__ex_mem_data[4U] 
                                              >> 1U)));
    if ((4U & vlSelfRef.myCPU__DOT__ex_mem_data[4U])) {
        vlSelfRef.myCPU__DOT__u_mem__DOT__selected_byte 
            = (0x000000ffU & ((2U & vlSelfRef.myCPU__DOT__ex_mem_data[4U])
                               ? (vlSelfRef.perip_rdata 
                                  >> 0x00000018U) : 
                              (vlSelfRef.perip_rdata 
                               >> 0x00000010U)));
        vlSelfRef.myCPU__DOT__u_mem__DOT__selected_half 
            = (0x0000ffffU & (vlSelfRef.perip_rdata 
                              >> 0x00000010U));
    } else {
        vlSelfRef.myCPU__DOT__u_mem__DOT__selected_byte 
            = (0x000000ffU & ((2U & vlSelfRef.myCPU__DOT__ex_mem_data[4U])
                               ? (vlSelfRef.perip_rdata 
                                  >> 8U) : vlSelfRef.perip_rdata));
        vlSelfRef.myCPU__DOT__u_mem__DOT__selected_half 
            = (0x0000ffffU & vlSelfRef.perip_rdata);
    }
    vlSelfRef.dbg_wb_pc = ((vlSelfRef.myCPU__DOT__mem_wb_data[5U] 
                            << 0x0000001bU) | (vlSelfRef.myCPU__DOT__mem_wb_data[4U] 
                                               >> 5U));
    vlSelfRef.dbg_wb_addr = (0x0000001fU & vlSelfRef.myCPU__DOT__mem_wb_data[3U]);
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__we 
        = ((IData)(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__reg_rd_wen_i) 
           & (0U != (0x0000001fU & vlSelfRef.myCPU__DOT__mem_wb_data[3U])));
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__reg_rd_wdata_i 
        = ((1U == (3U & ((IData)(vlSelfRef.myCPU__DOT__mem_wb_ctrl) 
                         >> 1U))) ? vlSelfRef.myCPU__DOT__mem_wb_data[1U]
            : ((2U == (3U & ((IData)(vlSelfRef.myCPU__DOT__mem_wb_ctrl) 
                             >> 1U))) ? vlSelfRef.myCPU__DOT__mem_wb_data[0U]
                : vlSelfRef.myCPU__DOT__mem_wb_data[2U]));
    vlSelfRef.perip_be = 0U;
    if (((vlSelfRef.myCPU__DOT__ex_mem_ctrl >> 0x00000010U) 
         & (IData)(vlSelfRef.myCPU__DOT__ex_mem_valid))) {
        vlSelfRef.perip_be = (0x0000000fU & ((0U == 
                                              (3U & 
                                               (vlSelfRef.myCPU__DOT__ex_mem_ctrl 
                                                >> 9U)))
                                              ? ((IData)(1U) 
                                                 << 
                                                 (3U 
                                                  & (vlSelfRef.myCPU__DOT__ex_mem_data[4U] 
                                                     >> 1U)))
                                              : ((1U 
                                                  == 
                                                  (3U 
                                                   & (vlSelfRef.myCPU__DOT__ex_mem_ctrl 
                                                      >> 9U)))
                                                  ? 
                                                 ((IData)(3U) 
                                                  << 
                                                  (2U 
                                                   & (vlSelfRef.myCPU__DOT__ex_mem_data[4U] 
                                                      >> 1U)))
                                                  : 
                                                 ((2U 
                                                   == 
                                                   (3U 
                                                    & (vlSelfRef.myCPU__DOT__ex_mem_ctrl 
                                                       >> 9U)))
                                                   ? 0x0fU
                                                   : 0U))));
    }
    __VdfgRegularize_h6e95ff9d_0_5 = (((IData)(vlSelfRef.myCPU__DOT__ex_mem_valid) 
                                       & (vlSelfRef.myCPU__DOT__ex_mem_ctrl 
                                          >> 0x0000000dU))
                                       ? ((vlSelfRef.myCPU__DOT__ex_mem_data[2U] 
                                           << 0x0000001fU) 
                                          | (vlSelfRef.myCPU__DOT__ex_mem_data[1U] 
                                             >> 1U))
                                       : ((vlSelfRef.myCPU__DOT__ex_mem_data[5U] 
                                           << 0x0000001fU) 
                                          | (vlSelfRef.myCPU__DOT__ex_mem_data[4U] 
                                             >> 1U)));
    vlSelfRef.myCPU__DOT__u_ex_stage__DOT____VdfgRegularize_h20fff292_0_0 
        = (IData)((0x00018000U == (0x00018000U & vlSelfRef.myCPU__DOT__id_ex_ctrl)));
    vlSelfRef.myCPU__DOT__u_mem__DOT__data_o[0U] = 
        ((vlSelfRef.myCPU__DOT__ex_mem_data[2U] << 0x0000001fU) 
         | (vlSelfRef.myCPU__DOT__ex_mem_data[1U] >> 1U));
    if ((0U == (3U & (vlSelfRef.myCPU__DOT__ex_mem_ctrl 
                      >> 9U)))) {
        vlSelfRef.perip_wdata = ((0xff000000U & (vlSelfRef.myCPU__DOT__ex_mem_data[3U] 
                                                 << 0x00000017U)) 
                                 | ((0x00ff0000U & 
                                     (vlSelfRef.myCPU__DOT__ex_mem_data[3U] 
                                      << 0x0000000fU)) 
                                    | ((0x0000ff00U 
                                        & (vlSelfRef.myCPU__DOT__ex_mem_data[3U] 
                                           << 7U)) 
                                       | (0x000000ffU 
                                          & (vlSelfRef.myCPU__DOT__ex_mem_data[3U] 
                                             >> 1U)))));
        vlSelfRef.myCPU__DOT__u_mem__DOT__data_o[1U] 
            = ((0x00000800U & vlSelfRef.myCPU__DOT__ex_mem_ctrl)
                ? (IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__selected_byte)
                : (((- (IData)((1U & ((IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__selected_byte) 
                                      >> 7U)))) << 8U) 
                   | (IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__selected_byte)));
    } else if ((1U == (3U & (vlSelfRef.myCPU__DOT__ex_mem_ctrl 
                             >> 9U)))) {
        vlSelfRef.perip_wdata = ((0xffff0000U & (vlSelfRef.myCPU__DOT__ex_mem_data[3U] 
                                                 << 0x0000000fU)) 
                                 | (0x0000ffffU & (
                                                   vlSelfRef.myCPU__DOT__ex_mem_data[3U] 
                                                   >> 1U)));
        vlSelfRef.myCPU__DOT__u_mem__DOT__data_o[1U] 
            = ((0x00000800U & vlSelfRef.myCPU__DOT__ex_mem_ctrl)
                ? (IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__selected_half)
                : (((- (IData)((1U & ((IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__selected_half) 
                                      >> 0x0000000fU)))) 
                    << 0x00000010U) | (IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__selected_half)));
    } else {
        vlSelfRef.perip_wdata = ((vlSelfRef.myCPU__DOT__ex_mem_data[4U] 
                                  << 0x0000001fU) | 
                                 (vlSelfRef.myCPU__DOT__ex_mem_data[3U] 
                                  >> 1U));
        vlSelfRef.myCPU__DOT__u_mem__DOT__data_o[1U] 
            = vlSelfRef.perip_rdata;
    }
    vlSelfRef.myCPU__DOT__u_mem__DOT__data_o[2U] = 
        ((vlSelfRef.myCPU__DOT__ex_mem_data[5U] << 0x0000001fU) 
         | (vlSelfRef.myCPU__DOT__ex_mem_data[4U] >> 1U));
    vlSelfRef.myCPU__DOT__u_mem__DOT__data_o[3U] = 
        ((vlSelfRef.myCPU__DOT__ex_mem_data[7U] << 0x0000001fU) 
         | (vlSelfRef.myCPU__DOT__ex_mem_data[6U] >> 1U));
    vlSelfRef.myCPU__DOT__u_mem__DOT__data_o[4U] = 
        ((vlSelfRef.myCPU__DOT__ex_mem_data[8U] << 0x0000001fU) 
         | (vlSelfRef.myCPU__DOT__ex_mem_data[7U] >> 1U));
    vlSelfRef.myCPU__DOT__u_mem__DOT__data_o[5U] = 
        (0x0000001fU & (vlSelfRef.myCPU__DOT__ex_mem_data[8U] 
                        >> 1U));
    vlSelfRef.dbg_wb_wdata = vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__reg_rd_wdata_i;
    vlSelfRef.myCPU__DOT__u_control__DOT__fwd_ctrl = 0U;
    if ((((((IData)(vlSelfRef.myCPU__DOT__ex_mem_valid) 
            & (IData)(vlSelfRef.myCPU__DOT__id_ex_valid)) 
           & (IData)(vlSelfRef.myCPU__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd_valid)) 
          & (0U != (IData)(vlSelfRef.myCPU__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd))) 
         & ((IData)(vlSelfRef.myCPU__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd) 
            == (0x0000001fU & (vlSelfRef.myCPU__DOT__id_ex_data[5U] 
                               >> 0x0000000aU))))) {
        vlSelfRef.myCPU__DOT__u_control__DOT__fwd_ctrl 
            = (8U | (3U & (IData)(vlSelfRef.myCPU__DOT__u_control__DOT__fwd_ctrl)));
    } else if ((((((IData)(vlSelfRef.myCPU__DOT__mem_wb_valid) 
                   & (IData)(vlSelfRef.myCPU__DOT__id_ex_valid)) 
                  & (IData)(vlSelfRef.myCPU__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd_valid)) 
                 & (0U != (IData)(vlSelfRef.myCPU__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd))) 
                & ((IData)(vlSelfRef.myCPU__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd) 
                   == (0x0000001fU & (vlSelfRef.myCPU__DOT__id_ex_data[5U] 
                                      >> 0x0000000aU))))) {
        vlSelfRef.myCPU__DOT__u_control__DOT__fwd_ctrl 
            = (4U | (3U & (IData)(vlSelfRef.myCPU__DOT__u_control__DOT__fwd_ctrl)));
    }
    if ((((((IData)(vlSelfRef.myCPU__DOT__ex_mem_valid) 
            & (IData)(vlSelfRef.myCPU__DOT__id_ex_valid)) 
           & (IData)(vlSelfRef.myCPU__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd_valid)) 
          & (0U != (IData)(vlSelfRef.myCPU__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd))) 
         & ((IData)(vlSelfRef.myCPU__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd) 
            == (0x0000001fU & (vlSelfRef.myCPU__DOT__id_ex_data[5U] 
                               >> 5U))))) {
        vlSelfRef.myCPU__DOT__u_control__DOT__fwd_ctrl 
            = (2U | (0x0cU & (IData)(vlSelfRef.myCPU__DOT__u_control__DOT__fwd_ctrl)));
    } else if ((((((IData)(vlSelfRef.myCPU__DOT__mem_wb_valid) 
                   & (IData)(vlSelfRef.myCPU__DOT__id_ex_valid)) 
                  & (IData)(vlSelfRef.myCPU__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd_valid)) 
                 & (0U != (IData)(vlSelfRef.myCPU__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd))) 
                & ((IData)(vlSelfRef.myCPU__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd) 
                   == (0x0000001fU & (vlSelfRef.myCPU__DOT__id_ex_data[5U] 
                                      >> 5U))))) {
        vlSelfRef.myCPU__DOT__u_control__DOT__fwd_ctrl 
            = (1U | (0x0cU & (IData)(vlSelfRef.myCPU__DOT__u_control__DOT__fwd_ctrl)));
    }
    vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs2_val_i 
        = ((2U == (3U & (IData)(vlSelfRef.myCPU__DOT__u_control__DOT__fwd_ctrl)))
            ? __VdfgRegularize_h6e95ff9d_0_5 : ((1U 
                                                 == 
                                                 (3U 
                                                  & (IData)(vlSelfRef.myCPU__DOT__u_control__DOT__fwd_ctrl)))
                                                 ? vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__reg_rd_wdata_i
                                                 : 
                                                vlSelfRef.myCPU__DOT__id_ex_data[3U]));
    vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs1_val_i 
        = ((2U == (3U & ((IData)(vlSelfRef.myCPU__DOT__u_control__DOT__fwd_ctrl) 
                         >> 2U))) ? __VdfgRegularize_h6e95ff9d_0_5
            : ((1U == (3U & ((IData)(vlSelfRef.myCPU__DOT__u_control__DOT__fwd_ctrl) 
                             >> 2U))) ? vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__reg_rd_wdata_i
                : vlSelfRef.myCPU__DOT__id_ex_data[4U]));
    vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b 
        = ((2U & vlSelfRef.myCPU__DOT__id_ex_ctrl) ? 
           ((vlSelfRef.myCPU__DOT__id_ex_data[6U] << 0x00000011U) 
            | (vlSelfRef.myCPU__DOT__id_ex_data[5U] 
               >> 0x0000000fU)) : vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs2_val_i);
    vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a 
        = ((4U & vlSelfRef.myCPU__DOT__id_ex_ctrl) ? 
           ((vlSelfRef.myCPU__DOT__id_ex_data[8U] << 0x00000011U) 
            | (vlSelfRef.myCPU__DOT__id_ex_data[7U] 
               >> 0x0000000fU)) : vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs1_val_i);
    vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_actual_target 
        = ((IData)(vlSelfRef.myCPU__DOT__u_ex_stage__DOT____VdfgRegularize_h20fff292_0_0)
            ? (0xfffffffeU & (vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs1_val_i 
                              + ((vlSelfRef.myCPU__DOT__id_ex_data[6U] 
                                  << 0x00000011U) | 
                                 (vlSelfRef.myCPU__DOT__id_ex_data[5U] 
                                  >> 0x0000000fU))))
            : vlSelfRef.myCPU__DOT__id_ex_data[2U]);
    vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_actual_taken 
        = ((IData)(vlSelfRef.myCPU__DOT__id_ex_valid) 
           & (((vlSelfRef.myCPU__DOT__id_ex_ctrl >> 0x00000012U) 
               & ((0x00000800U & vlSelfRef.myCPU__DOT__id_ex_ctrl)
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
                          >> 0x0000000aU)) & ((0x00000200U 
                                               & vlSelfRef.myCPU__DOT__id_ex_ctrl)
                                               ? (vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs1_val_i 
                                                  != vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs2_val_i)
                                               : (vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs1_val_i 
                                                  == vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs2_val_i))))) 
              | (vlSelfRef.myCPU__DOT__id_ex_ctrl >> 0x00000010U)));
    vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_result 
        = ((0x00000100U & vlSelfRef.myCPU__DOT__id_ex_ctrl)
            ? ((0x00000080U & vlSelfRef.myCPU__DOT__id_ex_ctrl)
                ? ((0x00000040U & vlSelfRef.myCPU__DOT__id_ex_ctrl)
                    ? ((0x00000020U & vlSelfRef.myCPU__DOT__id_ex_ctrl)
                        ? 0U : vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b)
                    : ((0x00000020U & vlSelfRef.myCPU__DOT__id_ex_ctrl)
                        ? VL_SHIFTRS_III(32,32,5, vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a, 
                                         (0x0000001fU 
                                          & vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b))
                        : 0U)) : ((0x00000040U & vlSelfRef.myCPU__DOT__id_ex_ctrl)
                                   ? 0U : ((0x00000020U 
                                            & vlSelfRef.myCPU__DOT__id_ex_ctrl)
                                            ? 0U : 
                                           (vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a 
                                            - vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b))))
            : ((0x00000080U & vlSelfRef.myCPU__DOT__id_ex_ctrl)
                ? ((0x00000040U & vlSelfRef.myCPU__DOT__id_ex_ctrl)
                    ? ((0x00000020U & vlSelfRef.myCPU__DOT__id_ex_ctrl)
                        ? (vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a 
                           & vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b)
                        : (vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a 
                           | vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b))
                    : ((0x00000020U & vlSelfRef.myCPU__DOT__id_ex_ctrl)
                        ? (vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a 
                           >> (0x0000001fU & vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b))
                        : (vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a 
                           ^ vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b)))
                : ((0x00000040U & vlSelfRef.myCPU__DOT__id_ex_ctrl)
                    ? ((0x00000020U & vlSelfRef.myCPU__DOT__id_ex_ctrl)
                        ? ((vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a 
                            < vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b)
                            ? 1U : 0U) : (VL_LTS_III(32, vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a, vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b)
                                           ? 1U : 0U))
                    : ((0x00000020U & vlSelfRef.myCPU__DOT__id_ex_ctrl)
                        ? (vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a 
                           << (0x0000001fU & vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b))
                        : (vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a 
                           + vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b)))));
    vlSelfRef.myCPU__DOT__u_ex_stage__DOT__data_o[0U] 
        = (IData)((((QData)((IData)(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_actual_taken)) 
                    << 0x00000020U) | (QData)((IData)(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_actual_target))));
    vlSelfRef.myCPU__DOT__u_ex_stage__DOT__data_o[1U] 
        = (((IData)((((QData)((IData)(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs1_val_i)) 
                      << 0x00000020U) | (QData)((IData)(
                                                        vlSelfRef.myCPU__DOT__id_ex_data[1U])))) 
            << 1U) | (IData)(((((QData)((IData)(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_actual_taken)) 
                                << 0x00000020U) | (QData)((IData)(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_actual_target))) 
                              >> 0x00000020U)));
    vlSelfRef.myCPU__DOT__u_ex_stage__DOT__data_o[2U] 
        = (((IData)((((QData)((IData)(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs1_val_i)) 
                      << 0x00000020U) | (QData)((IData)(
                                                        vlSelfRef.myCPU__DOT__id_ex_data[1U])))) 
            >> 0x0000001fU) | ((IData)(((((QData)((IData)(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs1_val_i)) 
                                          << 0x00000020U) 
                                         | (QData)((IData)(
                                                           vlSelfRef.myCPU__DOT__id_ex_data[1U]))) 
                                        >> 0x00000020U)) 
                               << 1U));
    vlSelfRef.myCPU__DOT__u_ex_stage__DOT__data_o[3U] 
        = ((0xfffffffeU & vlSelfRef.myCPU__DOT__u_ex_stage__DOT__data_o[3U]) 
           | ((IData)(((((QData)((IData)(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs1_val_i)) 
                         << 0x00000020U) | (QData)((IData)(
                                                           vlSelfRef.myCPU__DOT__id_ex_data[1U]))) 
                       >> 0x00000020U)) >> 0x0000001fU));
    vlSelfRef.myCPU__DOT__u_ex_stage__DOT__data_o[3U] 
        = ((1U & vlSelfRef.myCPU__DOT__u_ex_stage__DOT__data_o[3U]) 
           | (vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs2_val_i 
              << 1U));
    vlSelfRef.myCPU__DOT__u_ex_stage__DOT__data_o[4U] 
        = ((vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_rs2_val_i 
            >> 0x0000001fU) | ((IData)((((QData)((IData)(
                                                         ((vlSelfRef.myCPU__DOT__id_ex_data[6U] 
                                                           << 0x00000011U) 
                                                          | (vlSelfRef.myCPU__DOT__id_ex_data[5U] 
                                                             >> 0x0000000fU)))) 
                                         << 0x00000020U) 
                                        | (QData)((IData)(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_result)))) 
                               << 1U));
    vlSelfRef.myCPU__DOT__u_ex_stage__DOT__data_o[5U] 
        = (((IData)((((QData)((IData)(((vlSelfRef.myCPU__DOT__id_ex_data[6U] 
                                        << 0x00000011U) 
                                       | (vlSelfRef.myCPU__DOT__id_ex_data[5U] 
                                          >> 0x0000000fU)))) 
                      << 0x00000020U) | (QData)((IData)(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_result)))) 
            >> 0x0000001fU) | ((IData)(((((QData)((IData)(
                                                          ((vlSelfRef.myCPU__DOT__id_ex_data[6U] 
                                                            << 0x00000011U) 
                                                           | (vlSelfRef.myCPU__DOT__id_ex_data[5U] 
                                                              >> 0x0000000fU)))) 
                                          << 0x00000020U) 
                                         | (QData)((IData)(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_result))) 
                                        >> 0x00000020U)) 
                               << 1U));
    vlSelfRef.myCPU__DOT__u_ex_stage__DOT__data_o[6U] 
        = ((0xfffffffeU & vlSelfRef.myCPU__DOT__u_ex_stage__DOT__data_o[6U]) 
           | ((IData)(((((QData)((IData)(((vlSelfRef.myCPU__DOT__id_ex_data[6U] 
                                           << 0x00000011U) 
                                          | (vlSelfRef.myCPU__DOT__id_ex_data[5U] 
                                             >> 0x0000000fU)))) 
                         << 0x00000020U) | (QData)((IData)(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_result))) 
                       >> 0x00000020U)) >> 0x0000001fU));
    vlSelfRef.myCPU__DOT__u_ex_stage__DOT__data_o[6U] 
        = ((1U & vlSelfRef.myCPU__DOT__u_ex_stage__DOT__data_o[6U]) 
           | (((IData)((((QData)((IData)(vlSelfRef.myCPU__DOT__id_ex_data[8U])) 
                         << 0x00000031U) | (((QData)((IData)(
                                                             vlSelfRef.myCPU__DOT__id_ex_data[7U])) 
                                             << 0x00000011U) 
                                            | ((QData)((IData)(
                                                               vlSelfRef.myCPU__DOT__id_ex_data[6U])) 
                                               >> 0x0000000fU)))) 
               << 6U) | (0x0000003eU & (vlSelfRef.myCPU__DOT__id_ex_data[5U] 
                                        << 1U))));
    vlSelfRef.myCPU__DOT__u_ex_stage__DOT__data_o[7U] 
        = ((1U & ((IData)((((QData)((IData)(vlSelfRef.myCPU__DOT__id_ex_data[8U])) 
                            << 0x00000031U) | (((QData)((IData)(
                                                                vlSelfRef.myCPU__DOT__id_ex_data[7U])) 
                                                << 0x00000011U) 
                                               | ((QData)((IData)(
                                                                  vlSelfRef.myCPU__DOT__id_ex_data[6U])) 
                                                  >> 0x0000000fU)))) 
                  >> 0x0000001aU)) | ((0x0000003eU 
                                       & ((IData)((
                                                   ((QData)((IData)(
                                                                    vlSelfRef.myCPU__DOT__id_ex_data[8U])) 
                                                    << 0x00000031U) 
                                                   | (((QData)((IData)(
                                                                       vlSelfRef.myCPU__DOT__id_ex_data[7U])) 
                                                       << 0x00000011U) 
                                                      | ((QData)((IData)(
                                                                         vlSelfRef.myCPU__DOT__id_ex_data[6U])) 
                                                         >> 0x0000000fU)))) 
                                          >> 0x0000001aU)) 
                                      | ((IData)(((
                                                   ((QData)((IData)(
                                                                    vlSelfRef.myCPU__DOT__id_ex_data[8U])) 
                                                    << 0x00000031U) 
                                                   | (((QData)((IData)(
                                                                       vlSelfRef.myCPU__DOT__id_ex_data[7U])) 
                                                       << 0x00000011U) 
                                                      | ((QData)((IData)(
                                                                         vlSelfRef.myCPU__DOT__id_ex_data[6U])) 
                                                         >> 0x0000000fU))) 
                                                  >> 0x00000020U)) 
                                         << 6U)));
    vlSelfRef.myCPU__DOT__u_ex_stage__DOT__data_o[8U] 
        = (0x0000003fU & ((1U & ((IData)(((((QData)((IData)(
                                                            vlSelfRef.myCPU__DOT__id_ex_data[8U])) 
                                            << 0x00000031U) 
                                           | (((QData)((IData)(
                                                               vlSelfRef.myCPU__DOT__id_ex_data[7U])) 
                                               << 0x00000011U) 
                                              | ((QData)((IData)(
                                                                 vlSelfRef.myCPU__DOT__id_ex_data[6U])) 
                                                 >> 0x0000000fU))) 
                                          >> 0x00000020U)) 
                                 >> 0x0000001aU)) | 
                          (0x0000003eU & ((IData)((
                                                   (((QData)((IData)(
                                                                     vlSelfRef.myCPU__DOT__id_ex_data[8U])) 
                                                     << 0x00000031U) 
                                                    | (((QData)((IData)(
                                                                        vlSelfRef.myCPU__DOT__id_ex_data[7U])) 
                                                        << 0x00000011U) 
                                                       | ((QData)((IData)(
                                                                          vlSelfRef.myCPU__DOT__id_ex_data[6U])) 
                                                          >> 0x0000000fU))) 
                                                   >> 0x00000020U)) 
                                          >> 0x0000001aU))));
}

extern const VlUnpacked<CData/*0:0*/, 128> VmyCPU__ConstPool__TABLE_hc04ce6df_0;
extern const VlUnpacked<CData/*0:0*/, 128> VmyCPU__ConstPool__TABLE_h76db6639_0;

void VmyCPU___024root___nba_sequent__TOP__2(VmyCPU___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___nba_sequent__TOP__2\n"); );
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*6:0*/ __Vtableidx1;
    __Vtableidx1 = 0;
    IData/*31:0*/ __VdfgRegularize_h6e95ff9d_0_1;
    __VdfgRegularize_h6e95ff9d_0_1 = 0;
    IData/*31:0*/ __VdfgRegularize_h6e95ff9d_0_2;
    __VdfgRegularize_h6e95ff9d_0_2 = 0;
    // Body
    if (vlSelfRef.cpu_rst) {
        vlSelfRef.myCPU__DOT__if_id_data[0U] = 0U;
        vlSelfRef.myCPU__DOT__if_id_data[1U] = 0x00000013U;
        vlSelfRef.myCPU__DOT__if_id_data[2U] = 0U;
        vlSelfRef.myCPU__DOT__if_id_valid = 0U;
        vlSelfRef.myCPU__DOT__pc_curr = 0x80000000U;
        vlSelfRef.__Vdly__myCPU__DOT__u_pc_reg__DOT__rst_done = 0U;
    } else {
        if ((1U & (~ (IData)(vlSelfRef.myCPU__DOT__if_id_hold)))) {
            vlSelfRef.myCPU__DOT__if_id_data[0U] = vlSelfRef.myCPU__DOT__u_pc_reg__DOT__if_pred_target_i;
            vlSelfRef.myCPU__DOT__if_id_data[1U] = (IData)(
                                                           (((QData)((IData)(vlSelfRef.myCPU__DOT__pc_curr)) 
                                                             << 0x00000020U) 
                                                            | (QData)((IData)(vlSelfRef.irom_data))));
            vlSelfRef.myCPU__DOT__if_id_data[2U] = (IData)(
                                                           ((((QData)((IData)(vlSelfRef.myCPU__DOT__pc_curr)) 
                                                              << 0x00000020U) 
                                                             | (QData)((IData)(vlSelfRef.irom_data))) 
                                                            >> 0x00000020U));
        }
        if (((1U & (~ (IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__mem_stall_o))) 
             && ((IData)(vlSelfRef.myCPU__DOT__u_pc_reg__DOT__ex_mispredict_i)
                  ? (IData)(vlSelfRef.myCPU__DOT__u_pc_reg__DOT__ex_mispredict_i)
                  : ((1U & (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_6)
                              ? 0x0cU : 0U) >> 3U)) 
                     && (1U & (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_6)
                                 ? 2U : 0U) >> 2U)))))) {
            vlSelfRef.myCPU__DOT__if_id_valid = 0U;
        } else if ((1U & (~ (IData)(vlSelfRef.myCPU__DOT__if_id_hold)))) {
            vlSelfRef.myCPU__DOT__if_id_valid = 1U;
        }
        if ((1U & (~ ((IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__mem_stall_o) 
                      || ((1U & (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_6)
                                   ? 0x0cU : 0U) >> 3U)) 
                          && (1U & (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_6)
                                      ? 0x0cU : 0U) 
                                    >> 3U))))))) {
            if (vlSelfRef.myCPU__DOT__u_pc_reg__DOT__rst_done) {
                vlSelfRef.myCPU__DOT__pc_curr = vlSelfRef.myCPU__DOT__u_pc_reg__DOT__next_pc_val;
            } else {
                vlSelfRef.myCPU__DOT__pc_curr = 0x80000000U;
                vlSelfRef.__Vdly__myCPU__DOT__u_pc_reg__DOT__rst_done = 1U;
            }
        }
    }
    if ((2U & vlSelfRef.myCPU__DOT__if_id_data[1U])) {
        if ((1U & vlSelfRef.myCPU__DOT__if_id_data[1U])) {
            __VdfgRegularize_h6e95ff9d_0_1 = (((- (IData)(
                                                          (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                           >> 0x0000001fU))) 
                                               << 0x0000000cU) 
                                              | (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                 >> 0x00000014U));
            __VdfgRegularize_h6e95ff9d_0_2 = (0xfffff000U 
                                              & vlSelfRef.myCPU__DOT__if_id_data[1U]);
        } else {
            __VdfgRegularize_h6e95ff9d_0_1 = 0U;
            __VdfgRegularize_h6e95ff9d_0_2 = 0U;
        }
    } else {
        __VdfgRegularize_h6e95ff9d_0_1 = 0U;
        __VdfgRegularize_h6e95ff9d_0_2 = 0U;
    }
    vlSelfRef.myCPU__DOT__u_id__DOT__u_decoder__DOT__use_alt = 0U;
    if ((IData)((0x00000033U == (0x0000707fU & vlSelfRef.myCPU__DOT__if_id_data[1U])))) {
        vlSelfRef.myCPU__DOT__u_id__DOT__u_decoder__DOT__use_alt 
            = (1U & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                     >> 0x0000001eU));
    } else if ((IData)(((0x00005000U == (0x00007000U 
                                         & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                        & ((0x13U == (0x0000007fU & 
                                      vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                           | (0x33U == (0x0000007fU 
                                        & vlSelfRef.myCPU__DOT__if_id_data[1U])))))) {
        vlSelfRef.myCPU__DOT__u_id__DOT__u_decoder__DOT__use_alt 
            = (1U & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                     >> 0x0000001eU));
    }
    vlSelfRef.myCPU__DOT__u_id__DOT__u_decoder__DOT__exec_o 
        = ((0x00007013U == (0x0000707fU & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
           | ((0x00000013U == (0x0000707fU & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
              | ((0x00002013U == (0x0000707fU & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                 | ((0x00003013U == (0x0000707fU & 
                                     vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                    | ((0x00006013U == (0x0000707fU 
                                        & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                       | ((0x00004013U == (0x0000707fU 
                                           & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                          | ((0x00001013U == (0xfc00707fU 
                                              & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                             | ((0x00005013U == (0xfc00707fU 
                                                 & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                | ((0x40005013U == 
                                    (0xfc00707fU & 
                                     vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                   | ((0x00000037U 
                                       == (0x0000007fU 
                                           & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                      | ((0x00000017U 
                                          == (0x0000007fU 
                                              & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                         | ((0x00000033U 
                                             == (0xfe00707fU 
                                                 & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                            | ((0x40000033U 
                                                == 
                                                (0xfe00707fU 
                                                 & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                               | ((0x00002033U 
                                                   == 
                                                   (0xfe00707fU 
                                                    & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                                  | ((0x00003033U 
                                                      == 
                                                      (0xfe00707fU 
                                                       & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                                     | ((0x00004033U 
                                                         == 
                                                         (0xfe00707fU 
                                                          & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                                        | ((0x00006033U 
                                                            == 
                                                            (0xfe00707fU 
                                                             & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                                           | ((0x00007033U 
                                                               == 
                                                               (0xfe00707fU 
                                                                & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                                              | ((0x00001033U 
                                                                  == 
                                                                  (0xfe00707fU 
                                                                   & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                                                 | ((0x00005033U 
                                                                     == 
                                                                     (0xfe00707fU 
                                                                      & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                                                    | (0x40005033U 
                                                                       == 
                                                                       (0xfe00707fU 
                                                                        & vlSelfRef.myCPU__DOT__if_id_data[1U]))))))))))))))))))))));
    vlSelfRef.myCPU__DOT__u_id__DOT__u_decoder__DOT__jump_o 
        = ((0x0000006fU == (0x0000007fU & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
           | (0x00000067U == (0x0000707fU & vlSelfRef.myCPU__DOT__if_id_data[1U])));
    vlSelfRef.myCPU__DOT__u_id__DOT__u_decoder__DOT__load_o 
        = ((3U == (0x0000707fU & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
           | ((0x00001003U == (0x0000707fU & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
              | ((0x00002003U == (0x0000707fU & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                 | ((0x00004003U == (0x0000707fU & 
                                     vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                    | (0x00005003U == (0x0000707fU 
                                       & vlSelfRef.myCPU__DOT__if_id_data[1U]))))));
    __Vtableidx1 = (0x0000007fU & vlSelfRef.myCPU__DOT__if_id_data[1U]);
    vlSelfRef.myCPU__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs1_sel_o 
        = VmyCPU__ConstPool__TABLE_hc04ce6df_0[__Vtableidx1];
    vlSelfRef.myCPU__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs2_sel_o 
        = VmyCPU__ConstPool__TABLE_h76db6639_0[__Vtableidx1];
    vlSelfRef.myCPU__DOT__u_id__DOT__u_imm_gen__DOT__imm_o 
        = ((0x00000040U & vlSelfRef.myCPU__DOT__if_id_data[1U])
            ? ((0x00000020U & vlSelfRef.myCPU__DOT__if_id_data[1U])
                ? ((0x00000010U & vlSelfRef.myCPU__DOT__if_id_data[1U])
                    ? 0U : ((8U & vlSelfRef.myCPU__DOT__if_id_data[1U])
                             ? ((4U & vlSelfRef.myCPU__DOT__if_id_data[1U])
                                 ? ((2U & vlSelfRef.myCPU__DOT__if_id_data[1U])
                                     ? ((1U & vlSelfRef.myCPU__DOT__if_id_data[1U])
                                         ? (((- (IData)(
                                                        (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                         >> 0x0000001fU))) 
                                             << 0x00000014U) 
                                            | ((((0x000001feU 
                                                  & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                     >> 0x0000000bU)) 
                                                 | (1U 
                                                    & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                       >> 0x00000014U))) 
                                                << 0x0000000bU) 
                                               | (0x000007feU 
                                                  & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                     >> 0x00000014U))))
                                         : 0U) : 0U)
                                 : 0U) : ((4U & vlSelfRef.myCPU__DOT__if_id_data[1U])
                                           ? __VdfgRegularize_h6e95ff9d_0_1
                                           : ((2U & 
                                               vlSelfRef.myCPU__DOT__if_id_data[1U])
                                               ? ((1U 
                                                   & vlSelfRef.myCPU__DOT__if_id_data[1U])
                                                   ? 
                                                  (((- (IData)(
                                                               (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                                >> 0x0000001fU))) 
                                                    << 0x0000000cU) 
                                                   | ((0x00000800U 
                                                       & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                          << 4U)) 
                                                      | ((0x000007e0U 
                                                          & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                             >> 0x00000014U)) 
                                                         | (0x0000001eU 
                                                            & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                               >> 7U)))))
                                                   : 0U)
                                               : 0U))))
                : 0U) : ((0x00000020U & vlSelfRef.myCPU__DOT__if_id_data[1U])
                          ? ((0x00000010U & vlSelfRef.myCPU__DOT__if_id_data[1U])
                              ? ((8U & vlSelfRef.myCPU__DOT__if_id_data[1U])
                                  ? 0U : ((4U & vlSelfRef.myCPU__DOT__if_id_data[1U])
                                           ? __VdfgRegularize_h6e95ff9d_0_2
                                           : 0U)) : 
                             ((8U & vlSelfRef.myCPU__DOT__if_id_data[1U])
                               ? 0U : ((4U & vlSelfRef.myCPU__DOT__if_id_data[1U])
                                        ? 0U : ((2U 
                                                 & vlSelfRef.myCPU__DOT__if_id_data[1U])
                                                 ? 
                                                ((1U 
                                                  & vlSelfRef.myCPU__DOT__if_id_data[1U])
                                                  ? 
                                                 (((- (IData)(
                                                              (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                               >> 0x0000001fU))) 
                                                   << 0x0000000cU) 
                                                  | ((0x00000fe0U 
                                                      & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                         >> 0x00000014U)) 
                                                     | (0x0000001fU 
                                                        & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                           >> 7U))))
                                                  : 0U)
                                                 : 0U))))
                          : ((0x00000010U & vlSelfRef.myCPU__DOT__if_id_data[1U])
                              ? ((8U & vlSelfRef.myCPU__DOT__if_id_data[1U])
                                  ? 0U : ((4U & vlSelfRef.myCPU__DOT__if_id_data[1U])
                                           ? __VdfgRegularize_h6e95ff9d_0_2
                                           : __VdfgRegularize_h6e95ff9d_0_1))
                              : ((8U & vlSelfRef.myCPU__DOT__if_id_data[1U])
                                  ? 0U : ((4U & vlSelfRef.myCPU__DOT__if_id_data[1U])
                                           ? 0U : __VdfgRegularize_h6e95ff9d_0_1)))));
    vlSelfRef.myCPU__DOT__u_id__DOT__u_decoder__DOT__rd_valid_o 
        = ((0x00000067U == (0x0000707fU & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
           | ((0x0000006fU == (0x0000007fU & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
              | ((0x00000037U == (0x0000007fU & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                 | ((0x00000017U == (0x0000007fU & 
                                     vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                    | ((0x00000013U == (0x0000707fU 
                                        & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                       | ((0x00001013U == (0xfc00707fU 
                                           & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                          | ((0x00002013U == (0x0000707fU 
                                              & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                             | ((0x00003013U == (0x0000707fU 
                                                 & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                | ((0x00004013U == 
                                    (0x0000707fU & 
                                     vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                   | ((0x00005013U 
                                       == (0xfc00707fU 
                                           & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                      | ((0x40005013U 
                                          == (0xfc00707fU 
                                              & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                         | ((0x00006013U 
                                             == (0x0000707fU 
                                                 & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                            | ((0x00007013U 
                                                == 
                                                (0x0000707fU 
                                                 & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                               | ((0x00000033U 
                                                   == 
                                                   (0xfe00707fU 
                                                    & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                                  | ((0x40000033U 
                                                      == 
                                                      (0xfe00707fU 
                                                       & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                                     | ((0x00001033U 
                                                         == 
                                                         (0xfe00707fU 
                                                          & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                                        | ((0x00002033U 
                                                            == 
                                                            (0xfe00707fU 
                                                             & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                                           | ((0x00003033U 
                                                               == 
                                                               (0xfe00707fU 
                                                                & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                                              | ((0x00004033U 
                                                                  == 
                                                                  (0xfe00707fU 
                                                                   & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                                                 | ((0x00005033U 
                                                                     == 
                                                                     (0xfe00707fU 
                                                                      & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                                                    | ((0x40005033U 
                                                                        == 
                                                                        (0xfe00707fU 
                                                                         & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                                                       | ((0x00006033U 
                                                                           == 
                                                                           (0xfe00707fU 
                                                                            & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                                                          | ((0x00007033U 
                                                                              == 
                                                                              (0xfe00707fU 
                                                                               & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                                                             | (IData)(vlSelfRef.myCPU__DOT__u_id__DOT__u_decoder__DOT__load_o))))))))))))))))))))))));
    vlSelfRef.myCPU__DOT__u_pc_reg__DOT__rst_done = vlSelfRef.__Vdly__myCPU__DOT__u_pc_reg__DOT__rst_done;
    vlSelfRef.myCPU__DOT__u_id__DOT__id_ctrl_o = ((
                                                   (((((IData)(vlSelfRef.myCPU__DOT__u_id__DOT__u_decoder__DOT__exec_o) 
                                                       << 4U) 
                                                      | (((IData)(vlSelfRef.myCPU__DOT__u_id__DOT__u_decoder__DOT__load_o) 
                                                          << 3U) 
                                                         | (((0x00000023U 
                                                              == 
                                                              (0x0000707fU 
                                                               & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                                             | ((0x00001023U 
                                                                 == 
                                                                 (0x0000707fU 
                                                                  & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                                                | (0x00002023U 
                                                                   == 
                                                                   (0x0000707fU 
                                                                    & vlSelfRef.myCPU__DOT__if_id_data[1U])))) 
                                                            << 2U))) 
                                                     | ((((0x00000063U 
                                                           == 
                                                           (0x0000707fU 
                                                            & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                                          | ((0x00001063U 
                                                              == 
                                                              (0x0000707fU 
                                                               & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                                             | ((0x00004063U 
                                                                 == 
                                                                 (0x0000707fU 
                                                                  & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                                                | ((0x00005063U 
                                                                    == 
                                                                    (0x0000707fU 
                                                                     & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                                                   | ((0x00006063U 
                                                                       == 
                                                                       (0x0000707fU 
                                                                        & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                                                      | (0x00007063U 
                                                                         == 
                                                                         (0x0000707fU 
                                                                          & vlSelfRef.myCPU__DOT__if_id_data[1U]))))))) 
                                                         << 1U) 
                                                        | (IData)(vlSelfRef.myCPU__DOT__u_id__DOT__u_decoder__DOT__rd_valid_o))) 
                                                    << 0x00000011U) 
                                                   | (((IData)(vlSelfRef.myCPU__DOT__u_id__DOT__u_decoder__DOT__jump_o) 
                                                       << 0x00000010U) 
                                                      | (((0x00000067U 
                                                           == 
                                                           (0x0000707fU 
                                                            & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                                          << 0x0000000fU) 
                                                         | (((IData)(
                                                                     (0x00004003U 
                                                                      == 
                                                                      (0x0000407fU 
                                                                       & vlSelfRef.myCPU__DOT__if_id_data[1U]))) 
                                                             << 0x0000000eU) 
                                                            | ((((3U 
                                                                  == 
                                                                  (0x0000007fU 
                                                                   & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                                                 | (0x23U 
                                                                    == 
                                                                    (0x0000007fU 
                                                                     & vlSelfRef.myCPU__DOT__if_id_data[1U])))
                                                                 ? 
                                                                (3U 
                                                                 & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                                    >> 0x0000000cU))
                                                                 : 2U) 
                                                               << 0x0000000cU))))) 
                                                  | ((0x00000e00U 
                                                      & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                         >> 3U)) 
                                                     | ((((0x37U 
                                                           == 
                                                           (0x0000007fU 
                                                            & vlSelfRef.myCPU__DOT__if_id_data[1U]))
                                                           ? 0x0eU
                                                           : 
                                                          (((0x33U 
                                                             == 
                                                             (0x0000007fU 
                                                              & vlSelfRef.myCPU__DOT__if_id_data[1U])) 
                                                            | (0x13U 
                                                               == 
                                                               (0x0000007fU 
                                                                & vlSelfRef.myCPU__DOT__if_id_data[1U])))
                                                            ? 
                                                           (((IData)(vlSelfRef.myCPU__DOT__u_id__DOT__u_decoder__DOT__use_alt) 
                                                             << 3U) 
                                                            | (7U 
                                                               & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                                  >> 0x0000000cU)))
                                                            : 
                                                           ((0x63U 
                                                             == 
                                                             (0x0000007fU 
                                                              & vlSelfRef.myCPU__DOT__if_id_data[1U]))
                                                             ? 8U
                                                             : 0U))) 
                                                         << 5U) 
                                                        | (((((IData)(vlSelfRef.myCPU__DOT__u_id__DOT__u_decoder__DOT__jump_o)
                                                               ? 2U
                                                               : 
                                                              ((IData)(vlSelfRef.myCPU__DOT__u_id__DOT__u_decoder__DOT__load_o)
                                                                ? 1U
                                                                : 0U)) 
                                                             << 3U) 
                                                            | ((IData)(vlSelfRef.myCPU__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs1_sel_o) 
                                                               << 2U)) 
                                                           | (((IData)(vlSelfRef.myCPU__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs2_sel_o) 
                                                               << 1U) 
                                                              | (IData)(vlSelfRef.myCPU__DOT__if_id_pred_taken))))));
    vlSelfRef.irom_addr = vlSelfRef.myCPU__DOT__pc_curr;
    vlSelfRef.dbg_pc = vlSelfRef.myCPU__DOT__pc_curr;
}

void VmyCPU___024root___nba_sequent__TOP__3(VmyCPU___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___nba_sequent__TOP__3\n"); );
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.myCPU__DOT__u_pc_reg__DOT__ex_mispredict_i 
        = ((IData)(vlSelfRef.myCPU__DOT__id_ex_valid) 
           & ((IData)((0U != (0x00050000U & vlSelfRef.myCPU__DOT__id_ex_ctrl))) 
              & (((IData)(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_actual_taken) 
                  != (1U & vlSelfRef.myCPU__DOT__id_ex_ctrl)) 
                 | ((vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_actual_target 
                     != vlSelfRef.myCPU__DOT__id_ex_data[0U]) 
                    & (IData)(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_actual_taken)))));
}

void VmyCPU___024root___nba_comb__TOP__0(VmyCPU___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___nba_comb__TOP__0\n"); );
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.__VdfgRegularize_h6e95ff9d_0_6 = ((IData)(vlSelfRef.myCPU__DOT__if_id_valid) 
                                                & (((IData)(vlSelfRef.myCPU__DOT__id_ex_valid) 
                                                    & (vlSelfRef.myCPU__DOT__id_ex_ctrl 
                                                       >> 0x00000014U)) 
                                                   & ((0U 
                                                       != 
                                                       (0x0000001fU 
                                                        & vlSelfRef.myCPU__DOT__id_ex_data[5U])) 
                                                      & (((0x0000001fU 
                                                           & vlSelfRef.myCPU__DOT__id_ex_data[5U]) 
                                                          == 
                                                          (0x0000001fU 
                                                           & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                              >> 0x0000000fU))) 
                                                         | ((0x0000001fU 
                                                             & vlSelfRef.myCPU__DOT__id_ex_data[5U]) 
                                                            == 
                                                            (0x0000001fU 
                                                             & (vlSelfRef.myCPU__DOT__if_id_data[1U] 
                                                                >> 0x00000014U)))))));
    vlSelfRef.myCPU__DOT__u_mem__DOT__mem_stall_o = 
        ((vlSelfRef.myCPU__DOT__ex_mem_ctrl >> 0x00000011U) 
         & ((~ (IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__mem_wait_q)) 
            & (IData)(vlSelfRef.myCPU__DOT__ex_mem_valid)));
    vlSelfRef.myCPU__DOT__u_pc_reg__DOT__if_pred_taken_i 
        = (vlSelfRef.myCPU__DOT__u_bp__DOT__btb_valid
           [(0x0000003fU & (vlSelfRef.myCPU__DOT__pc_curr 
                            >> 2U))] & ((vlSelfRef.myCPU__DOT__u_bp__DOT__btb_tag
                                         [(0x0000003fU 
                                           & (vlSelfRef.myCPU__DOT__pc_curr 
                                              >> 2U))] 
                                         == (0x000000ffU 
                                             & (vlSelfRef.myCPU__DOT__pc_curr 
                                                >> 8U))) 
                                        & (vlSelfRef.myCPU__DOT__u_bp__DOT__bht_state
                                           [(0x0000003fU 
                                             & (vlSelfRef.myCPU__DOT__pc_curr 
                                                >> 2U))] 
                                           >> 1U)));
    vlSelfRef.perip_wen = ((vlSelfRef.myCPU__DOT__ex_mem_ctrl 
                            >> 0x00000010U) & ((~ (IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__mem_stall_o)) 
                                               & (IData)(vlSelfRef.myCPU__DOT__ex_mem_valid)));
    vlSelfRef.myCPU__DOT____Vcellinp__u_bp__mem_is_branch_i 
        = ((IData)(vlSelfRef.myCPU__DOT__ex_mem_valid) 
           & ((~ (IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__mem_stall_o)) 
              & (IData)((0U != (0x0000a000U & vlSelfRef.myCPU__DOT__ex_mem_ctrl)))));
    vlSelfRef.myCPU__DOT__if_id_hold = ((IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__mem_stall_o) 
                                        || ((1U & (
                                                   ((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_6)
                                                     ? 0x0cU
                                                     : 0U) 
                                                   >> 3U)) 
                                            && (1U 
                                                & (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_6)
                                                     ? 0x0cU
                                                     : 0U) 
                                                   >> 2U))));
    vlSelfRef.myCPU__DOT__id_ex_hold = ((IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__mem_stall_o) 
                                        || ((1U & (
                                                   ((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_6)
                                                     ? 0x0cU
                                                     : 0U) 
                                                   >> 3U)) 
                                            && (1U 
                                                & (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_6)
                                                     ? 0x0cU
                                                     : 0U) 
                                                   >> 1U))));
    vlSelfRef.myCPU__DOT__u_pc_reg__DOT__if_pred_target_i 
        = ((IData)(vlSelfRef.myCPU__DOT__u_pc_reg__DOT__if_pred_taken_i)
            ? vlSelfRef.myCPU__DOT__u_bp__DOT__btb_target
           [(0x0000003fU & (vlSelfRef.myCPU__DOT__pc_curr 
                            >> 2U))] : 0U);
    vlSelfRef.myCPU__DOT__u_pc_reg__DOT__next_pc_val 
        = ((IData)(vlSelfRef.myCPU__DOT__u_pc_reg__DOT__ex_mispredict_i)
            ? ((IData)(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_actual_taken)
                ? ((IData)(vlSelfRef.myCPU__DOT__u_ex_stage__DOT____VdfgRegularize_h20fff292_0_0)
                    ? vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_actual_target
                    : vlSelfRef.myCPU__DOT__id_ex_data[2U])
                : vlSelfRef.myCPU__DOT__id_ex_data[1U])
            : ((IData)(vlSelfRef.myCPU__DOT__u_pc_reg__DOT__if_pred_taken_i)
                ? vlSelfRef.myCPU__DOT__u_pc_reg__DOT__if_pred_target_i
                : ((IData)(4U) + vlSelfRef.myCPU__DOT__pc_curr)));
}

void VmyCPU___024root___eval_nba(VmyCPU___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___eval_nba\n"); );
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((3ULL & vlSelfRef.__VnbaTriggered[0U])) {
        VmyCPU___024root___nba_sequent__TOP__0(vlSelf);
        vlSelfRef.__Vm_traceActivity[2U] = 1U;
    }
    if ((1ULL & vlSelfRef.__VnbaTriggered[0U])) {
        VmyCPU___024root___nba_sequent__TOP__1(vlSelf);
        vlSelfRef.__Vm_traceActivity[3U] = 1U;
    }
    if ((3ULL & vlSelfRef.__VnbaTriggered[0U])) {
        VmyCPU___024root___nba_sequent__TOP__2(vlSelf);
        vlSelfRef.__Vm_traceActivity[4U] = 1U;
    }
    if ((1ULL & vlSelfRef.__VnbaTriggered[0U])) {
        VmyCPU___024root___nba_sequent__TOP__3(vlSelf);
    }
    if ((3ULL & vlSelfRef.__VnbaTriggered[0U])) {
        VmyCPU___024root___nba_comb__TOP__0(vlSelf);
        vlSelfRef.__Vm_traceActivity[5U] = 1U;
    }
}

void VmyCPU___024root___trigger_orInto__act(VlUnpacked<QData/*63:0*/, 1> &out, const VlUnpacked<QData/*63:0*/, 1> &in) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___trigger_orInto__act\n"); );
    // Locals
    IData/*31:0*/ n;
    // Body
    n = 0U;
    do {
        out[n] = (out[n] | in[n]);
        n = ((IData)(1U) + n);
    } while ((1U > n));
}

bool VmyCPU___024root___eval_phase__act(VmyCPU___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___eval_phase__act\n"); );
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    VmyCPU___024root___eval_triggers__act(vlSelf);
    VmyCPU___024root___trigger_orInto__act(vlSelfRef.__VnbaTriggered, vlSelfRef.__VactTriggered);
    return (0U);
}

void VmyCPU___024root___trigger_clear__act(VlUnpacked<QData/*63:0*/, 1> &out) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___trigger_clear__act\n"); );
    // Locals
    IData/*31:0*/ n;
    // Body
    n = 0U;
    do {
        out[n] = 0ULL;
        n = ((IData)(1U) + n);
    } while ((1U > n));
}

bool VmyCPU___024root___eval_phase__nba(VmyCPU___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___eval_phase__nba\n"); );
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*0:0*/ __VnbaExecute;
    // Body
    __VnbaExecute = VmyCPU___024root___trigger_anySet__act(vlSelfRef.__VnbaTriggered);
    if (__VnbaExecute) {
        VmyCPU___024root___eval_nba(vlSelf);
        VmyCPU___024root___trigger_clear__act(vlSelfRef.__VnbaTriggered);
    }
    return (__VnbaExecute);
}

void VmyCPU___024root___eval(VmyCPU___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___eval\n"); );
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    IData/*31:0*/ __VicoIterCount;
    IData/*31:0*/ __VnbaIterCount;
    // Body
    __VicoIterCount = 0U;
    vlSelfRef.__VicoFirstIteration = 1U;
    do {
        if (VL_UNLIKELY(((0x00000064U < __VicoIterCount)))) {
#ifdef VL_DEBUG
            VmyCPU___024root___dump_triggers__ico(vlSelfRef.__VicoTriggered, "ico"s);
#endif
            VL_FATAL_MT("/home/dream/mycpu/rtl/core_top/myCPU.sv", 6, "", "DIDNOTCONVERGE: Input combinational region did not converge after 100 tries");
        }
        __VicoIterCount = ((IData)(1U) + __VicoIterCount);
        vlSelfRef.__VicoPhaseResult = VmyCPU___024root___eval_phase__ico(vlSelf);
        vlSelfRef.__VicoFirstIteration = 0U;
    } while (vlSelfRef.__VicoPhaseResult);
    __VnbaIterCount = 0U;
    do {
        if (VL_UNLIKELY(((0x00000064U < __VnbaIterCount)))) {
#ifdef VL_DEBUG
            VmyCPU___024root___dump_triggers__act(vlSelfRef.__VnbaTriggered, "nba"s);
#endif
            VL_FATAL_MT("/home/dream/mycpu/rtl/core_top/myCPU.sv", 6, "", "DIDNOTCONVERGE: NBA region did not converge after 100 tries");
        }
        __VnbaIterCount = ((IData)(1U) + __VnbaIterCount);
        vlSelfRef.__VactIterCount = 0U;
        do {
            if (VL_UNLIKELY(((0x00000064U < vlSelfRef.__VactIterCount)))) {
#ifdef VL_DEBUG
                VmyCPU___024root___dump_triggers__act(vlSelfRef.__VactTriggered, "act"s);
#endif
                VL_FATAL_MT("/home/dream/mycpu/rtl/core_top/myCPU.sv", 6, "", "DIDNOTCONVERGE: Active region did not converge after 100 tries");
            }
            vlSelfRef.__VactIterCount = ((IData)(1U) 
                                         + vlSelfRef.__VactIterCount);
            vlSelfRef.__VactPhaseResult = VmyCPU___024root___eval_phase__act(vlSelf);
        } while (vlSelfRef.__VactPhaseResult);
        vlSelfRef.__VnbaPhaseResult = VmyCPU___024root___eval_phase__nba(vlSelf);
    } while (vlSelfRef.__VnbaPhaseResult);
}

#ifdef VL_DEBUG
void VmyCPU___024root___eval_debug_assertions(VmyCPU___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___eval_debug_assertions\n"); );
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if (VL_UNLIKELY(((vlSelfRef.cpu_clk & 0xfeU)))) {
        Verilated::overWidthError("cpu_clk");
    }
    if (VL_UNLIKELY(((vlSelfRef.cpu_rst & 0xfeU)))) {
        Verilated::overWidthError("cpu_rst");
    }
}
#endif  // VL_DEBUG
