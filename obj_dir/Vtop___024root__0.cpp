// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vtop.h for the primary calling header

#include "Vtop__pch.h"

#ifdef VL_DEBUG
VL_ATTR_COLD void Vtop___024root___dump_triggers__act(const VlUnpacked<QData/*63:0*/, 1> &triggers, const std::string &tag);
#endif  // VL_DEBUG

void Vtop___024root___eval_triggers__act(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_triggers__act\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.__VactTriggered[0U] = (QData)((IData)(
                                                    (((((IData)(vlSelfRef.top__DOT____Vcellinp__student_top_inst__w_clk_rst) 
                                                        & (~ (IData)(vlSelfRef.__Vtrigprevexpr___TOP__top__DOT____Vcellinp__student_top_inst__w_clk_rst__0))) 
                                                       << 3U) 
                                                      | (((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__safe_cpu_rst) 
                                                          & (~ (IData)(vlSelfRef.__Vtrigprevexpr___TOP__top__DOT__student_top_inst__DOT__safe_cpu_rst__0))) 
                                                         << 2U)) 
                                                     | ((((~ (IData)(vlSelfRef.top__DOT__w_clk_rst)) 
                                                          & (IData)(vlSelfRef.__Vtrigprevexpr___TOP__top__DOT__w_clk_rst__0)) 
                                                         << 1U) 
                                                        | ((IData)(vlSelfRef.i_sys_clk_p) 
                                                           & (~ (IData)(vlSelfRef.__Vtrigprevexpr___TOP__i_sys_clk_p__0)))))));
    vlSelfRef.__Vtrigprevexpr___TOP__i_sys_clk_p__0 
        = vlSelfRef.i_sys_clk_p;
    vlSelfRef.__Vtrigprevexpr___TOP__top__DOT__w_clk_rst__0 
        = vlSelfRef.top__DOT__w_clk_rst;
    vlSelfRef.__Vtrigprevexpr___TOP__top__DOT__student_top_inst__DOT__safe_cpu_rst__0 
        = vlSelfRef.top__DOT__student_top_inst__DOT__safe_cpu_rst;
    vlSelfRef.__Vtrigprevexpr___TOP__top__DOT____Vcellinp__student_top_inst__w_clk_rst__0 
        = vlSelfRef.top__DOT____Vcellinp__student_top_inst__w_clk_rst;
#ifdef VL_DEBUG
    if (VL_UNLIKELY(vlSymsp->_vm_contextp__->debug())) {
        Vtop___024root___dump_triggers__act(vlSelfRef.__VactTriggered, "act"s);
    }
#endif
}

bool Vtop___024root___trigger_anySet__act(const VlUnpacked<QData/*63:0*/, 1> &in) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___trigger_anySet__act\n"); );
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

void Vtop___024root___nba_sequent__TOP__0(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___nba_sequent__TOP__0\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*0:0*/ __VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v0;
    __VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v0 = 0;
    CData/*5:0*/ __VdlyDim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v64;
    __VdlyDim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v64 = 0;
    CData/*0:0*/ __VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v64;
    __VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v64 = 0;
    CData/*0:0*/ __VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v0;
    __VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v0 = 0;
    CData/*1:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64 = 0;
    CData/*5:0*/ __VdlyDim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64;
    __VdlyDim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64 = 0;
    CData/*0:0*/ __VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64;
    __VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64 = 0;
    // Body
    vlSelfRef.__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cycle_cnt 
        = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__cycle_cnt;
    vlSelfRef.__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_pc_reg__DOT__rst_done 
        = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_pc_reg__DOT__rst_done;
    __VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v0 = 0U;
    __VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v64 = 0U;
    __VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v0 = 0U;
    __VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64 = 0U;
    vlSelfRef.__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_cnt 
        = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_cnt;
    vlSelfRef.__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_miss 
        = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_miss;
    vlSelfRef.__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_cnt 
        = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_cnt;
    if (vlSelfRef.top__DOT__student_top_inst__DOT__safe_cpu_rst) {
        vlSelfRef.__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cycle_cnt = 0U;
        __VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v0 = 1U;
        __VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v0 = 1U;
        vlSelfRef.__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_cnt = 0U;
        vlSelfRef.__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_miss = 0U;
        vlSelfRef.__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_cnt = 0U;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_pred_taken = 0U;
    } else {
        vlSelfRef.__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cycle_cnt 
            = ((IData)(1U) + vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__cycle_cnt);
        if (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT____Vcellinp__u_bp__mem_is_branch_i) {
            __VdlyDim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v64 
                = (0x0000003fU & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                                  >> 8U));
            __VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v64 = 1U;
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64 
                = ((2U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state
                    [(0x0000003fU & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                                     >> 8U))]) ? ((1U 
                                                   & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state
                                                   [
                                                   (0x0000003fU 
                                                    & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                                                       >> 8U))])
                                                   ? 
                                                  ((1U 
                                                    & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[1U])
                                                    ? 3U
                                                    : 2U)
                                                   : 
                                                  ((1U 
                                                    & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[1U])
                                                    ? 3U
                                                    : 1U))
                    : ((1U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state
                        [(0x0000003fU & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                                         >> 8U))]) ? 
                       ((1U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[1U])
                         ? 2U : 0U) : ((1U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[1U])
                                        ? 1U : 0U)));
            __VdlyDim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64 
                = (0x0000003fU & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                                  >> 8U));
            __VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64 = 1U;
        }
        if (((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_valid) 
             & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl 
                >> 0x00000012U))) {
            vlSelfRef.__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_cnt 
                = ((IData)(1U) + vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_cnt);
            if (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__jump_req) {
                vlSelfRef.__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_miss 
                    = ((IData)(1U) + vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_miss);
            }
        }
        if (((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_valid) 
             & (~ (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w)))) {
            vlSelfRef.__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_cnt 
                = ((IData)(1U) + vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_cnt);
        }
        if ((1U & (~ (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_hold)))) {
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_pred_taken 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_pred_taken;
        }
    }
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__mem_wait_q 
        = ((~ (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__safe_cpu_rst)) 
           & (((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                >> 0x00000011U) & (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_valid)) 
              & (~ (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__mem_wait_q))));
    if (__VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v0) {
        IData/*31:0*/ __Vilp1;
        __Vilp1 = 0U;
        while ((__Vilp1 <= 0x0000003fU)) {
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid[__Vilp1] = 0U;
            __Vilp1 = ((IData)(1U) + __Vilp1);
        }
    }
    if (__VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v64) {
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid[__VdlyDim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v64] = 1U;
    }
    if (__VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v0) {
        IData/*31:0*/ __Vilp2;
        __Vilp2 = 0U;
        while ((__Vilp2 <= 0x0000003fU)) {
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state[__Vilp2] = 1U;
            __Vilp2 = ((IData)(1U) + __Vilp2);
        }
    }
    if (__VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64) {
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state[__VdlyDim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64;
    }
}

void Vtop___024root___nba_sequent__TOP__1(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___nba_sequent__TOP__1\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*1:0*/ __Vdly__top__DOT__uart_inst__DOT__rx_state;
    __Vdly__top__DOT__uart_inst__DOT__rx_state = 0;
    SData/*12:0*/ __Vdly__top__DOT__uart_inst__DOT__rx_cnt;
    __Vdly__top__DOT__uart_inst__DOT__rx_cnt = 0;
    CData/*3:0*/ __Vdly__top__DOT__uart_inst__DOT__rx_bit_cnt;
    __Vdly__top__DOT__uart_inst__DOT__rx_bit_cnt = 0;
    CData/*7:0*/ __Vdly__top__DOT__uart_inst__DOT__rx_shift;
    __Vdly__top__DOT__uart_inst__DOT__rx_shift = 0;
    CData/*0:0*/ __Vdly__top__DOT__rx_ready;
    __Vdly__top__DOT__rx_ready = 0;
    SData/*15:0*/ __Vdly__top__DOT__uart_inst__DOT__rx_ready_cnt;
    __Vdly__top__DOT__uart_inst__DOT__rx_ready_cnt = 0;
    SData/*9:0*/ __Vdly__top__DOT__uart_inst__DOT__tx_shift;
    __Vdly__top__DOT__uart_inst__DOT__tx_shift = 0;
    CData/*3:0*/ __Vdly__top__DOT__uart_inst__DOT__tx_state;
    __Vdly__top__DOT__uart_inst__DOT__tx_state = 0;
    SData/*12:0*/ __Vdly__top__DOT__uart_inst__DOT__tx_cnt;
    __Vdly__top__DOT__uart_inst__DOT__tx_cnt = 0;
    CData/*3:0*/ __Vdly__top__DOT__uart_inst__DOT__tx_bit_cnt;
    __Vdly__top__DOT__uart_inst__DOT__tx_bit_cnt = 0;
    CData/*7:0*/ __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v0;
    __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v0 = 0;
    CData/*0:0*/ __VdlySet__top__DOT__twin_controller_inst__DOT__status_buffer__v0;
    __VdlySet__top__DOT__twin_controller_inst__DOT__status_buffer__v0 = 0;
    CData/*7:0*/ __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v1;
    __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v1 = 0;
    CData/*7:0*/ __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v2;
    __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v2 = 0;
    CData/*7:0*/ __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v3;
    __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v3 = 0;
    CData/*7:0*/ __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v4;
    __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v4 = 0;
    CData/*7:0*/ __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v5;
    __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v5 = 0;
    CData/*7:0*/ __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v6;
    __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v6 = 0;
    CData/*7:0*/ __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v7;
    __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v7 = 0;
    CData/*7:0*/ __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v8;
    __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v8 = 0;
    CData/*7:0*/ __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v9;
    __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v9 = 0;
    CData/*7:0*/ __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v10;
    __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v10 = 0;
    CData/*7:0*/ __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v11;
    __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v11 = 0;
    CData/*7:0*/ __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v12;
    __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v12 = 0;
    CData/*7:0*/ __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v13;
    __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v13 = 0;
    CData/*7:0*/ __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v14;
    __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v14 = 0;
    CData/*7:0*/ __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v15;
    __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v15 = 0;
    CData/*7:0*/ __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v16;
    __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v16 = 0;
    CData/*7:0*/ __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v17;
    __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v17 = 0;
    // Body
    __Vdly__top__DOT__uart_inst__DOT__tx_shift = vlSelfRef.top__DOT__uart_inst__DOT__tx_shift;
    __Vdly__top__DOT__uart_inst__DOT__tx_state = vlSelfRef.top__DOT__uart_inst__DOT__tx_state;
    __Vdly__top__DOT__uart_inst__DOT__tx_cnt = vlSelfRef.top__DOT__uart_inst__DOT__tx_cnt;
    __Vdly__top__DOT__uart_inst__DOT__tx_bit_cnt = vlSelfRef.top__DOT__uart_inst__DOT__tx_bit_cnt;
    __Vdly__top__DOT__uart_inst__DOT__rx_state = vlSelfRef.top__DOT__uart_inst__DOT__rx_state;
    __Vdly__top__DOT__uart_inst__DOT__rx_cnt = vlSelfRef.top__DOT__uart_inst__DOT__rx_cnt;
    __Vdly__top__DOT__uart_inst__DOT__rx_bit_cnt = vlSelfRef.top__DOT__uart_inst__DOT__rx_bit_cnt;
    __Vdly__top__DOT__uart_inst__DOT__rx_shift = vlSelfRef.top__DOT__uart_inst__DOT__rx_shift;
    __Vdly__top__DOT__uart_inst__DOT__rx_ready_cnt 
        = vlSelfRef.top__DOT__uart_inst__DOT__rx_ready_cnt;
    __Vdly__top__DOT__rx_ready = vlSelfRef.top__DOT__rx_ready;
    __VdlySet__top__DOT__twin_controller_inst__DOT__status_buffer__v0 = 0U;
    if (vlSelfRef.top__DOT__uart_inst__DOT__rx_ready_pulse) {
        __Vdly__top__DOT__rx_ready = 1U;
        __Vdly__top__DOT__uart_inst__DOT__rx_ready_cnt = 0U;
    } else if (vlSelfRef.top__DOT__rx_ready) {
        if ((0x1457U > (IData)(vlSelfRef.top__DOT__uart_inst__DOT__rx_ready_cnt))) {
            __Vdly__top__DOT__uart_inst__DOT__rx_ready_cnt 
                = (0x0000ffffU & ((IData)(1U) + (IData)(vlSelfRef.top__DOT__uart_inst__DOT__rx_ready_cnt)));
        } else {
            __Vdly__top__DOT__rx_ready = 0U;
        }
    }
    if ((((IData)(vlSelfRef.top__DOT__rx_ready) & (0x80U 
                                                   == (IData)(vlSelfRef.top__DOT__rx_data))) 
         & (~ (IData)(vlSelfRef.top__DOT__twin_controller_inst__DOT__current_state)))) {
        __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v0 
            = (0x000000ffU & (IData)(vlSelfRef.virtual_seg));
        __VdlySet__top__DOT__twin_controller_inst__DOT__status_buffer__v0 = 1U;
        __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v1 
            = (0x000000ffU & (IData)((vlSelfRef.virtual_seg 
                                      >> 8U)));
        __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v2 
            = (0x000000ffU & (IData)((vlSelfRef.virtual_seg 
                                      >> 0x10U)));
        __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v3 
            = (0x000000ffU & (IData)((vlSelfRef.virtual_seg 
                                      >> 0x18U)));
        __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v4 
            = (0x000000ffU & (IData)((vlSelfRef.virtual_seg 
                                      >> 0x20U)));
        __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v5 
            = vlSelfRef.top__DOT__virtual_key;
        __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v6 
            = (0x000000ffU & (IData)(vlSelfRef.top__DOT__virtual_sw));
        __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v7 
            = (0x000000ffU & (IData)((vlSelfRef.top__DOT__virtual_sw 
                                      >> 8U)));
        __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v8 
            = (0x000000ffU & (IData)((vlSelfRef.top__DOT__virtual_sw 
                                      >> 0x10U)));
        __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v9 
            = (0x000000ffU & (IData)((vlSelfRef.top__DOT__virtual_sw 
                                      >> 0x18U)));
        __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v10 
            = (0x000000ffU & (IData)((vlSelfRef.top__DOT__virtual_sw 
                                      >> 0x20U)));
        __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v11 
            = (0x000000ffU & (IData)((vlSelfRef.top__DOT__virtual_sw 
                                      >> 0x28U)));
        __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v12 
            = (0x000000ffU & (IData)((vlSelfRef.top__DOT__virtual_sw 
                                      >> 0x30U)));
        __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v13 
            = (0x000000ffU & (IData)((vlSelfRef.top__DOT__virtual_sw 
                                      >> 0x38U)));
        __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v14 
            = (0x000000ffU & vlSelfRef.virtual_led);
        __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v15 
            = (0x000000ffU & (vlSelfRef.virtual_led 
                              >> 8U));
        __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v16 
            = (0x000000ffU & (vlSelfRef.virtual_led 
                              >> 0x10U));
        __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v17 
            = (vlSelfRef.virtual_led >> 0x18U);
    }
    if ((0U == (IData)(vlSelfRef.top__DOT__uart_inst__DOT__tx_state))) {
        vlSelfRef.top__DOT__tx_busy = 0U;
        if (vlSelfRef.top__DOT__tx_start) {
            __Vdly__top__DOT__uart_inst__DOT__tx_shift 
                = (0x00000200U | ((IData)(vlSelfRef.top__DOT__tx_data) 
                                  << 1U));
            __Vdly__top__DOT__uart_inst__DOT__tx_state = 1U;
            __Vdly__top__DOT__uart_inst__DOT__tx_cnt = 0U;
            __Vdly__top__DOT__uart_inst__DOT__tx_bit_cnt = 0U;
            vlSelfRef.top__DOT__tx_busy = 1U;
        }
    } else if ((1U == (IData)(vlSelfRef.top__DOT__uart_inst__DOT__tx_state))) {
        if ((0x1457U == (IData)(vlSelfRef.top__DOT__uart_inst__DOT__tx_cnt))) {
            __Vdly__top__DOT__uart_inst__DOT__tx_cnt = 0U;
            vlSelfRef.o_uart_tx = (1U & (IData)(vlSelfRef.top__DOT__uart_inst__DOT__tx_shift));
            if ((9U == (IData)(vlSelfRef.top__DOT__uart_inst__DOT__tx_bit_cnt))) {
                __Vdly__top__DOT__uart_inst__DOT__tx_state = 0U;
            } else {
                __Vdly__top__DOT__uart_inst__DOT__tx_bit_cnt 
                    = (0x0000000fU & ((IData)(1U) + (IData)(vlSelfRef.top__DOT__uart_inst__DOT__tx_bit_cnt)));
            }
            __Vdly__top__DOT__uart_inst__DOT__tx_shift 
                = (0x00000200U | (0x000001ffU & ((IData)(vlSelfRef.top__DOT__uart_inst__DOT__tx_shift) 
                                                 >> 1U)));
        } else {
            __Vdly__top__DOT__uart_inst__DOT__tx_cnt 
                = (0x00001fffU & ((IData)(1U) + (IData)(vlSelfRef.top__DOT__uart_inst__DOT__tx_cnt)));
        }
    }
    vlSelfRef.top__DOT__uart_inst__DOT__rx_ready_cnt 
        = __Vdly__top__DOT__uart_inst__DOT__rx_ready_cnt;
    if (__VdlySet__top__DOT__twin_controller_inst__DOT__status_buffer__v0) {
        vlSelfRef.top__DOT__twin_controller_inst__DOT__status_buffer[0U] 
            = __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v0;
        vlSelfRef.top__DOT__twin_controller_inst__DOT__status_buffer[1U] 
            = __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v1;
        vlSelfRef.top__DOT__twin_controller_inst__DOT__status_buffer[2U] 
            = __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v2;
        vlSelfRef.top__DOT__twin_controller_inst__DOT__status_buffer[3U] 
            = __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v3;
        vlSelfRef.top__DOT__twin_controller_inst__DOT__status_buffer[4U] 
            = __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v4;
        vlSelfRef.top__DOT__twin_controller_inst__DOT__status_buffer[5U] 
            = __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v5;
        vlSelfRef.top__DOT__twin_controller_inst__DOT__status_buffer[6U] 
            = __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v6;
        vlSelfRef.top__DOT__twin_controller_inst__DOT__status_buffer[7U] 
            = __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v7;
        vlSelfRef.top__DOT__twin_controller_inst__DOT__status_buffer[8U] 
            = __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v8;
        vlSelfRef.top__DOT__twin_controller_inst__DOT__status_buffer[9U] 
            = __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v9;
        vlSelfRef.top__DOT__twin_controller_inst__DOT__status_buffer[0x0aU] 
            = __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v10;
        vlSelfRef.top__DOT__twin_controller_inst__DOT__status_buffer[0x0bU] 
            = __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v11;
        vlSelfRef.top__DOT__twin_controller_inst__DOT__status_buffer[0x0cU] 
            = __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v12;
        vlSelfRef.top__DOT__twin_controller_inst__DOT__status_buffer[0x0dU] 
            = __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v13;
        vlSelfRef.top__DOT__twin_controller_inst__DOT__status_buffer[0x0eU] 
            = __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v14;
        vlSelfRef.top__DOT__twin_controller_inst__DOT__status_buffer[0x0fU] 
            = __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v15;
        vlSelfRef.top__DOT__twin_controller_inst__DOT__status_buffer[0x10U] 
            = __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v16;
        vlSelfRef.top__DOT__twin_controller_inst__DOT__status_buffer[0x11U] 
            = __VdlyVal__top__DOT__twin_controller_inst__DOT__status_buffer__v17;
    }
    vlSelfRef.top__DOT__uart_inst__DOT__tx_shift = __Vdly__top__DOT__uart_inst__DOT__tx_shift;
    vlSelfRef.top__DOT__uart_inst__DOT__tx_state = __Vdly__top__DOT__uart_inst__DOT__tx_state;
    vlSelfRef.top__DOT__uart_inst__DOT__tx_cnt = __Vdly__top__DOT__uart_inst__DOT__tx_cnt;
    vlSelfRef.top__DOT__uart_inst__DOT__tx_bit_cnt 
        = __Vdly__top__DOT__uart_inst__DOT__tx_bit_cnt;
    if (vlSelfRef.top__DOT__twin_controller_inst__DOT__current_state) {
        if ((((IData)(vlSelfRef.top__DOT__twin_controller_inst__DOT__current_state) 
              & (IData)(vlSelfRef.top__DOT__tx_start)) 
             & (~ (IData)(vlSelfRef.top__DOT__twin_controller_inst__DOT__tx_start_d)))) {
            vlSelfRef.top__DOT__twin_controller_inst__DOT__send_cnt 
                = (0x0000001fU & ((IData)(1U) + (IData)(vlSelfRef.top__DOT__twin_controller_inst__DOT__send_cnt)));
        }
    } else {
        vlSelfRef.top__DOT__twin_controller_inst__DOT__send_cnt = 0U;
    }
    vlSelfRef.top__DOT__twin_controller_inst__DOT__tx_start_d 
        = vlSelfRef.top__DOT__tx_start;
    vlSelfRef.top__DOT__twin_controller_inst__DOT__current_state 
        = vlSelfRef.top__DOT__twin_controller_inst__DOT__next_state;
    if ((((IData)(vlSelfRef.top__DOT__rx_ready) & (0x80U 
                                                   != (IData)(vlSelfRef.top__DOT__rx_data))) 
         & (0U != (IData)(vlSelfRef.top__DOT__rx_data)))) {
        if ((0x40U < (0x0000007fU & (IData)(vlSelfRef.top__DOT__rx_data)))) {
            if ((0x48U >= (0x0000007fU & (IData)(vlSelfRef.top__DOT__rx_data)))) {
                vlSelfRef.top__DOT__virtual_key = (
                                                   ((~ 
                                                     ((IData)(1U) 
                                                      << 
                                                      (7U 
                                                       & ((0x0000007fU 
                                                           & (IData)(vlSelfRef.top__DOT__rx_data)) 
                                                          - (IData)(1U))))) 
                                                    & (IData)(vlSelfRef.top__DOT__virtual_key)) 
                                                   | (0x00ffU 
                                                      & ((1U 
                                                          & ((IData)(vlSelfRef.top__DOT__rx_data) 
                                                             >> 7U)) 
                                                         << 
                                                         (7U 
                                                          & ((0x0000007fU 
                                                              & (IData)(vlSelfRef.top__DOT__rx_data)) 
                                                             - (IData)(1U))))));
            }
        }
        if ((0x40U >= (0x0000007fU & (IData)(vlSelfRef.top__DOT__rx_data)))) {
            vlSelfRef.top__DOT__virtual_sw = (((~ (1ULL 
                                                   << 
                                                   (0x0000003fU 
                                                    & ((0x0000007fU 
                                                        & (IData)(vlSelfRef.top__DOT__rx_data)) 
                                                       - (IData)(1U))))) 
                                               & vlSelfRef.top__DOT__virtual_sw) 
                                              | ((QData)((IData)(
                                                                 (1U 
                                                                  & ((IData)(vlSelfRef.top__DOT__rx_data) 
                                                                     >> 7U)))) 
                                                 << 
                                                 (0x0000003fU 
                                                  & ((0x0000007fU 
                                                      & (IData)(vlSelfRef.top__DOT__rx_data)) 
                                                     - (IData)(1U)))));
        }
    }
    vlSelfRef.top__DOT__tx_data = vlSelfRef.top__DOT__twin_controller_inst__DOT__tx_data_next;
    vlSelfRef.top__DOT__rx_ready = __Vdly__top__DOT__rx_ready;
    vlSelfRef.top__DOT__tx_start = vlSelfRef.top__DOT__twin_controller_inst__DOT__tx_start_next;
    vlSelfRef.top__DOT__uart_inst__DOT__rx_ready_pulse = 0U;
    if ((0U == (IData)(vlSelfRef.top__DOT__uart_inst__DOT__rx_state))) {
        if (((~ (IData)(vlSelfRef.top__DOT__uart_inst__DOT__rx_d1)) 
             & (IData)(vlSelfRef.top__DOT__uart_inst__DOT__rx_d2))) {
            __Vdly__top__DOT__uart_inst__DOT__rx_state = 1U;
            __Vdly__top__DOT__uart_inst__DOT__rx_cnt = 0x0a2cU;
            __Vdly__top__DOT__uart_inst__DOT__rx_bit_cnt = 0U;
        }
    } else if ((1U == (IData)(vlSelfRef.top__DOT__uart_inst__DOT__rx_state))) {
        if ((0x1457U == (IData)(vlSelfRef.top__DOT__uart_inst__DOT__rx_cnt))) {
            __Vdly__top__DOT__uart_inst__DOT__rx_cnt = 0U;
            __Vdly__top__DOT__uart_inst__DOT__rx_state = 2U;
        } else {
            __Vdly__top__DOT__uart_inst__DOT__rx_cnt 
                = (0x00001fffU & ((IData)(1U) + (IData)(vlSelfRef.top__DOT__uart_inst__DOT__rx_cnt)));
        }
    } else if ((2U == (IData)(vlSelfRef.top__DOT__uart_inst__DOT__rx_state))) {
        if ((0x1457U == (IData)(vlSelfRef.top__DOT__uart_inst__DOT__rx_cnt))) {
            __Vdly__top__DOT__uart_inst__DOT__rx_shift 
                = (((IData)(vlSelfRef.top__DOT__uart_inst__DOT__rx_d2) 
                    << 7U) | (0x0000007fU & ((IData)(vlSelfRef.top__DOT__uart_inst__DOT__rx_shift) 
                                             >> 1U)));
            __Vdly__top__DOT__uart_inst__DOT__rx_cnt = 0U;
            if ((7U == (IData)(vlSelfRef.top__DOT__uart_inst__DOT__rx_bit_cnt))) {
                __Vdly__top__DOT__uart_inst__DOT__rx_state = 3U;
            } else {
                __Vdly__top__DOT__uart_inst__DOT__rx_bit_cnt 
                    = (0x0000000fU & ((IData)(1U) + (IData)(vlSelfRef.top__DOT__uart_inst__DOT__rx_bit_cnt)));
            }
        } else {
            __Vdly__top__DOT__uart_inst__DOT__rx_cnt 
                = (0x00001fffU & ((IData)(1U) + (IData)(vlSelfRef.top__DOT__uart_inst__DOT__rx_cnt)));
        }
    } else if ((3U == (IData)(vlSelfRef.top__DOT__uart_inst__DOT__rx_state))) {
        if ((0x1457U == (IData)(vlSelfRef.top__DOT__uart_inst__DOT__rx_cnt))) {
            __Vdly__top__DOT__uart_inst__DOT__rx_cnt = 0U;
            __Vdly__top__DOT__uart_inst__DOT__rx_state = 0U;
            vlSelfRef.top__DOT__rx_data = vlSelfRef.top__DOT__uart_inst__DOT__rx_shift;
            vlSelfRef.top__DOT__uart_inst__DOT__rx_ready_pulse = 1U;
        } else {
            __Vdly__top__DOT__uart_inst__DOT__rx_cnt 
                = (0x00001fffU & ((IData)(1U) + (IData)(vlSelfRef.top__DOT__uart_inst__DOT__rx_cnt)));
        }
    } else {
        __Vdly__top__DOT__uart_inst__DOT__rx_state = 0U;
    }
    vlSelfRef.top__DOT__twin_controller_inst__DOT__tx_data_next 
        = vlSelfRef.top__DOT__tx_data;
    vlSelfRef.top__DOT__uart_inst__DOT__rx_state = __Vdly__top__DOT__uart_inst__DOT__rx_state;
    vlSelfRef.top__DOT__uart_inst__DOT__rx_cnt = __Vdly__top__DOT__uart_inst__DOT__rx_cnt;
    vlSelfRef.top__DOT__uart_inst__DOT__rx_bit_cnt 
        = __Vdly__top__DOT__uart_inst__DOT__rx_bit_cnt;
    vlSelfRef.top__DOT__uart_inst__DOT__rx_shift = __Vdly__top__DOT__uart_inst__DOT__rx_shift;
    vlSelfRef.top__DOT__twin_controller_inst__DOT__tx_start_next = 0U;
    if (vlSelfRef.top__DOT__twin_controller_inst__DOT__current_state) {
        vlSelfRef.top__DOT__twin_controller_inst__DOT__next_state = 1U;
        if ((1U & (~ (IData)(vlSelfRef.top__DOT__tx_busy)))) {
            vlSelfRef.top__DOT__twin_controller_inst__DOT__tx_data_next 
                = ((0x11U >= (IData)(vlSelfRef.top__DOT__twin_controller_inst__DOT__send_cnt))
                    ? vlSelfRef.top__DOT__twin_controller_inst__DOT__status_buffer
                   [vlSelfRef.top__DOT__twin_controller_inst__DOT__send_cnt]
                    : 0U);
            vlSelfRef.top__DOT__twin_controller_inst__DOT__tx_start_next = 1U;
            if ((0x11U == (IData)(vlSelfRef.top__DOT__twin_controller_inst__DOT__send_cnt))) {
                vlSelfRef.top__DOT__twin_controller_inst__DOT__next_state = 0U;
            }
        }
    } else {
        vlSelfRef.top__DOT__twin_controller_inst__DOT__next_state = 0U;
        if (vlSelfRef.top__DOT__rx_ready) {
            if ((0x80U == (IData)(vlSelfRef.top__DOT__rx_data))) {
                vlSelfRef.top__DOT__twin_controller_inst__DOT__tx_start_next = 0U;
                vlSelfRef.top__DOT__twin_controller_inst__DOT__next_state = 1U;
            } else {
                if (((0x48U >= (0x0000007fU & (IData)(vlSelfRef.top__DOT__rx_data))) 
                     & (1U <= (0x0000007fU & (IData)(vlSelfRef.top__DOT__rx_data))))) {
                    vlSelfRef.top__DOT__twin_controller_inst__DOT__tx_start_next = 0U;
                }
                vlSelfRef.top__DOT__twin_controller_inst__DOT__next_state = 0U;
            }
        }
    }
    vlSelfRef.top__DOT__uart_inst__DOT__rx_d2 = vlSelfRef.top__DOT__uart_inst__DOT__rx_d1;
    vlSelfRef.top__DOT__uart_inst__DOT__rx_d1 = vlSelfRef.top__DOT__uart_inst__DOT__rx_d0;
    vlSelfRef.top__DOT__uart_inst__DOT__rx_d0 = vlSelfRef.i_uart_rx;
}

void Vtop___024root___nba_sequent__TOP__2(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___nba_sequent__TOP__2\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__count 
        = (0x0000001fU & ((IData)(1U) + (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__count)));
    vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans 
        = ((0x00000010U & (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__count))
            ? 0x55U : 0xaaU);
}

void Vtop___024root___nba_sequent__TOP__3(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___nba_sequent__TOP__3\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    IData/*31:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a = 0;
    IData/*31:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b = 0;
    IData/*31:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_rs1_val;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_rs1_val = 0;
    IData/*31:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_rs2_val;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_rs2_val = 0;
    CData/*3:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl = 0;
    IData/*31:0*/ __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray;
    __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray = 0;
    IData/*31:0*/ __VdfgRegularize_h6e95ff9d_0_6;
    __VdfgRegularize_h6e95ff9d_0_6 = 0;
    SData/*15:0*/ __Vdly__top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms;
    __Vdly__top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms = 0;
    IData/*31:0*/ __Vdly__top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin;
    __Vdly__top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v0;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v0 = 0;
    CData/*0:0*/ __VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v0;
    __VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v0 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v0;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v0 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v1;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v1 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v1;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v1 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v2;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v2 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v2;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v2 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v3;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v3 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v3;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v3 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v4;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v4 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v4;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v4 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v5;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v5 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v5;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v5 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v6;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v6 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v6;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v6 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v7;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v7 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v7;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v7 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v8;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v8 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v8;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v8 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v9;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v9 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v9;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v9 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v10;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v10 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v10;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v10 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v11;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v11 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v11;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v11 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v12;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v12 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v12;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v12 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v13;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v13 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v13;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v13 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v14;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v14 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v14;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v14 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v15;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v15 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v15;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v15 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0 = 0;
    CData/*4:0*/ __VdlyDim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0;
    __VdlyDim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0 = 0;
    CData/*0:0*/ __VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0;
    __VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0 = 0;
    CData/*7:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0 = 0;
    CData/*5:0*/ __VdlyDim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0;
    __VdlyDim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0 = 0;
    CData/*0:0*/ __VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0;
    __VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0 = 0;
    IData/*31:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0;
    __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0 = 0;
    CData/*5:0*/ __VdlyDim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0;
    __VdlyDim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0 = 0;
    CData/*0:0*/ __VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0;
    __VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0 = 0;
    CData/*7:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0;
    __VdlyVal__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0 = 0;
    SData/*15:0*/ __VdlyDim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0;
    __VdlyDim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0 = 0;
    CData/*0:0*/ __VdlySet__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0;
    __VdlySet__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0 = 0;
    CData/*7:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1;
    __VdlyVal__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1 = 0;
    SData/*15:0*/ __VdlyDim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1;
    __VdlyDim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1 = 0;
    CData/*0:0*/ __VdlySet__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1;
    __VdlySet__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1 = 0;
    CData/*7:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2;
    __VdlyVal__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2 = 0;
    SData/*15:0*/ __VdlyDim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2;
    __VdlyDim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2 = 0;
    CData/*0:0*/ __VdlySet__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2;
    __VdlySet__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2 = 0;
    CData/*7:0*/ __VdlyVal__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3;
    __VdlyVal__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3 = 0;
    SData/*15:0*/ __VdlyDim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3;
    __VdlyDim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3 = 0;
    CData/*0:0*/ __VdlySet__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3;
    __VdlySet__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3 = 0;
    // Body
    __VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0 = 0U;
    __VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0 = 0U;
    __Vdly__top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms 
        = vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms;
    __Vdly__top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin 
        = vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin;
    __VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0 = 0U;
    __VdlySet__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0 = 0U;
    __VdlySet__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1 = 0U;
    __VdlySet__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2 = 0U;
    __VdlySet__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3 = 0U;
    __VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v0 = 0U;
    if (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__we) {
        __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0 
            = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__wb_rd_wdata;
        __VdlyDim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0 
            = (0x0000001fU & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[3U]);
        __VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0 = 1U;
    }
    if (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT____Vcellinp__u_bp__mem_is_branch_i) {
        if ((1U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[1U])) {
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[0U];
            __VdlyDim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0 
                = (0x0000003fU & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                                  >> 8U));
            __VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0 = 1U;
        }
        __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0 
            = (0x000000ffU & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                              >> 0x0000000eU));
        __VdlyDim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0 
            = (0x0000003fU & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                              >> 8U));
        __VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0 = 1U;
    }
    __Vdly__top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms 
        = ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_enable_cnt_d2)
            ? ((0xc34fU == (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms))
                ? 0U : (0x0000ffffU & ((IData)(1U) 
                                       + (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms))))
            : 0U);
    __Vdly__top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin 
        = (((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_enable_cnt_d2) 
            & (0xc34fU == (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms)))
            ? ((IData)(1U) + vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin)
            : vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin);
    if ((1U & (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__actual_wea))) {
        __VdlyVal__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0 
            = (0x000000ffU & vlSelfRef.top__DOT__student_top_inst__DOT__perip_wdata);
        __VdlyDim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0 
            = (0x0000ffffU & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                              >> 3U));
        __VdlySet__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0 = 1U;
    }
    if ((2U & (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__actual_wea))) {
        __VdlyVal__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1 
            = (0x000000ffU & (vlSelfRef.top__DOT__student_top_inst__DOT__perip_wdata 
                              >> 8U));
        __VdlyDim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1 
            = (0x0000ffffU & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                              >> 3U));
        __VdlySet__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1 = 1U;
    }
    if ((4U & (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__actual_wea))) {
        __VdlyVal__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2 
            = (0x000000ffU & (vlSelfRef.top__DOT__student_top_inst__DOT__perip_wdata 
                              >> 0x10U));
        __VdlyDim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2 
            = (0x0000ffffU & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                              >> 3U));
        __VdlySet__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2 = 1U;
    }
    if ((8U & (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__actual_wea))) {
        __VdlyVal__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3 
            = (vlSelfRef.top__DOT__student_top_inst__DOT__perip_wdata 
               >> 0x18U);
        __VdlyDim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3 
            = (0x0000ffffU & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                              >> 3U));
        __VdlySet__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3 = 1U;
    }
    if ((1U & (~ (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__safe_cpu_rst)))) {
        if (((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_valid) 
             & (~ (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w)))) {
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v0 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                [0x0eU];
            __VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v0 = 1U;
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v0 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                [0x0eU];
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v1 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                [0x0dU];
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v1 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                [0x0dU];
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v2 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                [0x0cU];
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v2 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                [0x0cU];
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v3 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                [0x0bU];
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v3 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                [0x0bU];
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v4 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                [0x0aU];
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v4 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                [0x0aU];
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v5 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                [9U];
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v5 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                [9U];
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v6 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                [8U];
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v6 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                [8U];
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v7 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                [7U];
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v7 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                [7U];
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v8 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                [6U];
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v8 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                [6U];
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v9 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                [5U];
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v9 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                [5U];
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v10 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                [4U];
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v10 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                [4U];
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v11 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                [3U];
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v11 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                [3U];
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v12 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                [2U];
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v12 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                [2U];
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v13 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                [1U];
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v13 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                [1U];
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v14 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                [0U];
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v14 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                [0U];
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v15 
                = ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                    << 0x0000001bU) | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[4U] 
                                       >> 5U));
            __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v15 
                = ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[4U] 
                    << 0x0000001bU) | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[3U] 
                                       >> 5U));
        }
        if (VL_UNLIKELY((((0x00010000U <= ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                                            << 0x0000001bU) 
                                           | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[4U] 
                                              >> 5U))) 
                          & (0x80000000U > ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                                             << 0x0000001bU) 
                                            | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[4U] 
                                               >> 5U))))))) {
            VL_WRITEF_NX("\n\360\237\222\245 [FATAL ERROR] \346\212\223\345\210\260\345\205\203\345\207\266\357\274\201PC \350\267\221\351\243\236\345\225\246\357\274\201\n\360\237\222\245 \351\224\231\350\257\257 PC \345\200\274 = 0x%08x (\345\235\240\345\205\245\346\225\260\346\215\256\345\214\272/\345\240\206\346\240\210\345\214\272\357\274\201)\n========================================\n\360\237\223\274 \350\267\221\351\243\236\345\211\215\347\232\204 15 \346\255\245\346\255\273\344\272\241\345\275\225\345\203\217 (CCTV)\357\274\232\n   (\344\273\216\344\270\213\345\276\200\344\270\212\351\230\205\350\257\273\357\274\214\346\234\200\345\220\216\344\270\200\350\241\214\346\230\257\350\267\263\345\264\226\347\236\254\351\227\264)\n   [\345\200\222\346\225\260 15 \346\255\245] PC = 0x%08x | Inst = 0x%08x\n   [\345\200\222\346\225\260 14 \346\255\245] PC = 0x%08x | Inst = 0x%08x\n   [\345\200\222\346\225\260 13 \346\255\245] PC = 0x%08x | Inst = 0x%08x\n   [\345\200\222\346\225\260 12 \346\255\245] PC = 0x%08x | Inst = 0x%08x\n   [\345\200\222\346\225\260 11 \346\255\245] PC = 0x%08x | Inst = 0x%08x\n",0,
                         32,((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                              << 0x0000001bU) | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[4U] 
                                                 >> 5U)),
                         32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                         [0x0fU],32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                         [0x0fU],32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                         [0x0eU],32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                         [0x0eU],32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                         [0x0dU],32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                         [0x0dU],32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                         [0x0cU],32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                         [0x0cU],32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                         [0x0bU],32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                         [0x0bU]);
            VL_WRITEF_NX("   [\345\200\222\346\225\260 10 \346\255\245] PC = 0x%08x | Inst = 0x%08x\n   [\345\200\222\346\225\260  9 \346\255\245] PC = 0x%08x | Inst = 0x%08x\n   [\345\200\222\346\225\260  8 \346\255\245] PC = 0x%08x | Inst = 0x%08x\n   [\345\200\222\346\225\260  7 \346\255\245] PC = 0x%08x | Inst = 0x%08x\n   [\345\200\222\346\225\260  6 \346\255\245] PC = 0x%08x | Inst = 0x%08x\n   [\345\200\222\346\225\260  5 \346\255\245] PC = 0x%08x | Inst = 0x%08x\n   [\345\200\222\346\225\260  4 \346\255\245] PC = 0x%08x | Inst = 0x%08x\n   [\345\200\222\346\225\260  3 \346\255\245] PC = 0x%08x | Inst = 0x%08x\n   [\345\200\222\346\225\260  2 \346\255\245] PC = 0x%08x | Inst = 0x%08x\n   [\345\200\222\346\225\260  1 \346\255\245] PC = 0x%08x | Inst = 0x%08x\n",0,
                         32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                         [0x0aU],32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                         [0x0aU],32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                         [9U],32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                         [9U],32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                         [8U],32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                         [8U],32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                         [7U],32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                         [7U],32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                         [6U],32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                         [6U],32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                         [5U],32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                         [5U],32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                         [4U],32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                         [4U],32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                         [3U],32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                         [3U],32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                         [2U],32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                         [2U],32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                         [1U],32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                         [1U]);
            VL_WRITEF_NX("   [\345\200\222\346\225\260  0 \346\255\245] PC = 0x%08x | Inst = 0x%08x\n========================================\n",0,
                         32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                         [0U],32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                         [0U]);
            VL_FINISH_MT("rtl/core_top/myCPU.sv", 424, "");
        }
        if (vlSelfRef.top__DOT__student_top_inst__DOT__perip_wen) {
            if (VL_UNLIKELY(((0x8020U == (0x0000ffffU 
                                          & ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                              << 0x0000000fU) 
                                             | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                                >> 0x00000011U))))))) {
                VL_WRITEF_NX("\360\237\232\250 [IO WRITE] PC=0x%08x | Addr=0x%08x <- Data=0x%08x\n",0,
                             32,((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[8U] 
                                  << 0x0000001aU) | 
                                 (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                                  >> 6U)),32,(0xfffffffcU 
                                              & ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                                  << 0x0000001fU) 
                                                 | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                                    >> 1U))),
                             32,vlSelfRef.top__DOT__student_top_inst__DOT__perip_wdata);
            }
        }
        if (VL_UNLIKELY((((0U < vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_cnt) 
                          & (0U == VL_MODDIV_III(32, vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_cnt, (IData)(0x00989680U))))))) {
            VL_WRITEF_NX("\360\237\222\223 [Heartbeat] CPU \346\264\273\347\235\200\357\274\201\345\267\262\346\211\247\350\241\214 %0# \345\215\203\344\270\207\346\235\241\346\214\207\344\273\244, \345\275\223\345\211\215 PC=0x%08x\n",0,
                         32,VL_DIV_III(32, vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_cnt, (IData)(0x00989680U)),
                         32,((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                              << 0x0000001bU) | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[4U] 
                                                 >> 5U)));
        }
        if (VL_UNLIKELY(((((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_valid) 
                           & ((0x00100073U == ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[4U] 
                                                << 0x0000001bU) 
                                               | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[3U] 
                                                  >> 5U))) 
                              | (0U == ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[4U] 
                                         << 0x0000001bU) 
                                        | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[3U] 
                                           >> 5U))))) 
                          | ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_valid) 
                             & ((IData)((0U != (0x00050000U 
                                                & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl))) 
                                & ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_actual_taken) 
                                   & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_actual_target 
                                      == ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[8U] 
                                           << 0x00000011U) 
                                          | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[7U] 
                                             >> 0x0000000fU)))))))))) {
            VL_WRITEF_NX("\n========================================\n\360\237\217\201 \344\274\237\345\244\247\350\203\234\345\210\251\357\274\201Simulation Finished Naturally!\nPerformance Counters Summary:\nTotal Cycles     : %0#\nTotal Instructs  : %0#\n",0,
                         32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__cycle_cnt,
                         32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_cnt);
            if (VL_UNLIKELY(((0U < vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__cycle_cnt)))) {
                VL_WRITEF_NX("IPC              : %f\n",0,
                             64,(VL_ITOR_D_I(32, vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_cnt) 
                                 / VL_ITOR_D_I(32, vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__cycle_cnt)));
            }
            VL_WRITEF_NX("----------------------------------------\nB-Type Branches  : %0#\nB-Type Misses    : %0#\n",0,
                         32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_cnt,
                         32,vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_miss);
            if (VL_UNLIKELY(((0U < vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_cnt)))) {
                VL_WRITEF_NX("Prediction Rate  : %f %%\n",0,
                             64,(100.0 * (1.0 - (VL_ITOR_D_I(32, vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_miss) 
                                                 / 
                                                 VL_ITOR_D_I(32, vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_cnt)))));
            }
            VL_WRITEF_NX("========================================\n\n",0);
            VL_FINISH_MT("rtl/core_top/myCPU.sv", 456, "");
        }
    }
    vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_gray_cpu_d2 
        = vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_gray_cpu_d1;
    vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_rdata 
        = vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram
        [(0x0000ffffU & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                         >> 3U))];
    if (__VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0) {
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target[__VdlyDim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0;
    }
    vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms 
        = __Vdly__top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms;
    if (__VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0) {
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag[__VdlyDim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0;
    }
    if (__VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v0) {
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[0x0fU] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v0;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[0x0eU] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v1;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[0x0dU] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v2;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[0x0cU] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v3;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[0x0bU] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v4;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[0x0aU] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v5;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[9U] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v6;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[8U] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v7;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[7U] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v8;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[6U] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v9;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[5U] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v10;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[4U] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v11;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[3U] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v12;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[2U] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v13;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[1U] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v14;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[0U] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v15;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[0x0fU] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v0;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[0x0eU] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v1;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[0x0dU] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v2;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[0x0cU] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v3;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[0x0bU] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v4;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[0x0aU] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v5;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[9U] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v6;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[8U] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v7;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[7U] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v8;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[6U] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v9;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[5U] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v10;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[4U] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v11;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[3U] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v12;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[2U] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v13;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[1U] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v14;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[0U] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v15;
    }
    if (__VdlySet__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0) {
        vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram[__VdlyDim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0] 
            = ((0xffffff00U & vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram
                [__VdlyDim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0]) 
               | (IData)(__VdlyVal__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0));
    }
    if (__VdlySet__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1) {
        vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram[__VdlyDim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1] 
            = ((0xffff00ffU & vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram
                [__VdlyDim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1]) 
               | ((IData)(__VdlyVal__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1) 
                  << 8U));
    }
    if (__VdlySet__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2) {
        vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram[__VdlyDim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2] 
            = ((0xff00ffffU & vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram
                [__VdlyDim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2]) 
               | ((IData)(__VdlyVal__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2) 
                  << 0x00000010U));
    }
    if (__VdlySet__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3) {
        vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram[__VdlyDim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3] 
            = ((0x00ffffffU & vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram
                [__VdlyDim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3]) 
               | ((IData)(__VdlyVal__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3) 
                  << 0x00000018U));
    }
    vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_enable_cnt_d2 
        = vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_enable_cnt_d1;
    if (vlSelfRef.top__DOT__student_top_inst__DOT__safe_cpu_rst) {
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_valid = 0U;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_valid = 0U;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_valid = 0U;
    } else {
        if (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_flush) {
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_valid = 0U;
        } else if ((1U & (~ (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w)))) {
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_valid 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_valid;
        }
        if ((1U & (~ (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w)))) {
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_valid 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_valid;
        }
        if (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_flush) {
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_valid = 0U;
        } else if ((1U & (~ (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_hold)))) {
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_valid 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_valid;
        }
    }
    vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_gray_cpu_d1 
        = (vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin 
           ^ VL_SHIFTR_III(32,32,32, vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin, 1U));
    __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray 
        = vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_gray_cpu_d2;
    vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0x7fffffffU & vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x80000000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray));
    vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xbfffffffU & vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x40000000U & ((0x40000000U & (vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xc0000000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xdfffffffU & vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x20000000U & ((0x60000000U & (vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xe0000000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xefffffffU & vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x10000000U & ((0x70000000U & (vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xf0000000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xf7ffffffU & vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x08000000U & ((0x78000000U & (vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xf8000000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfbffffffU & vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x04000000U & ((0x7c000000U & (vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xfc000000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfdffffffU & vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x02000000U & ((0x7e000000U & (vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xfe000000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfeffffffU & vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x01000000U & ((0x7f000000U & (vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xff000000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xff7fffffU & vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00800000U & ((0x7f800000U & (vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xff800000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffbfffffU & vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00400000U & ((0x7fc00000U & (vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xffc00000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffdfffffU & vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00200000U & ((0x7fe00000U & (vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xffe00000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffefffffU & vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00100000U & ((0x7ff00000U & (vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xfff00000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfff7ffffU & vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00080000U & ((0x7ff80000U & (vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xfff80000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffbffffU & vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00040000U & ((0x7ffc0000U & (vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xfffc0000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffdffffU & vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00020000U & ((0x7ffe0000U & (vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xfffe0000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffeffffU & vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00010000U & ((0x7fff0000U & (vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xffff0000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffff7fffU & vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00008000U & ((0x7fff8000U & (vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xffff8000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffffbfffU & vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00004000U & ((0x7fffc000U & (vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xffffc000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffffdfffU & vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00002000U & ((0x7fffe000U & (vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xffffe000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffffefffU & vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00001000U & ((0x7ffff000U & (vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xfffff000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffff7ffU & vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00000800U & ((0x7ffff800U & (vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xfffff800U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffffbffU & vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00000400U & ((0x7ffffc00U & (vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xfffffc00U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffffdffU & vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00000200U & ((0x7ffffe00U & (vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xfffffe00U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffffeffU & vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00000100U & ((0x7fffff00U & (vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xffffff00U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffffff7fU & vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00000080U & ((0x7fffff80U & (vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xffffff80U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffffffbfU & vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00000040U & ((0x7fffffc0U & (vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xffffffc0U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffffffdfU & vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00000020U & ((0x7fffffe0U & (vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xffffffe0U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffffffefU & vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00000010U & ((0x7ffffff0U & (vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xfffffff0U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffffff7U & vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (8U & ((0x7ffffff8U & (vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                    >> 1U)) ^ (0xfffffff8U 
                                               & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffffffbU & vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (4U & ((0x7ffffffcU & (vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                    >> 1U)) ^ (0xfffffffcU 
                                               & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffffffdU & vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (2U & ((0x7ffffffeU & (vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                    >> 1U)) ^ (0xfffffffeU 
                                               & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffffffeU & vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (1U & ((vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                     >> 1U) ^ __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray)));
    vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__cnt_rdata 
        = vlSelfRef.__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout;
    if (vlSelfRef.top__DOT__student_top_inst__DOT__perip_wen) {
        if ((0x80200040U == (0xfffffffcU & ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                             << 0x0000001fU) 
                                            | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                               >> 1U))))) {
            vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__LED 
                = vlSelfRef.top__DOT__student_top_inst__DOT__perip_wdata;
        }
    }
    vlSelfRef.virtual_led = vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__LED;
    if ((1U & (~ (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__safe_cpu_rst)))) {
        if ((1U & (~ (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w)))) {
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_ctrl 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_ctrl;
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd_valid 
                = (1U & ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_ctrl) 
                         >> 3U));
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd 
                = (0x0000001fU & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data[3U]);
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd 
                = (0x0000001fU & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[6U] 
                                  >> 1U));
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd_valid 
                = (1U & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl 
                         >> 0x00000011U));
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                = (0x0007ffffU & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl 
                                  >> 3U));
        }
    }
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_ctrl 
        = ((8U & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                  >> 0x0000000bU)) | ((6U & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                             << 1U)) 
                                      | (1U & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                               >> 0x00000011U))));
    if ((1U & (~ (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__safe_cpu_rst)))) {
        if ((1U & (~ (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_hold)))) {
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[0U] 
                = (IData)((((QData)((IData)(((IData)(4U) 
                                             + vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[2U]))) 
                            << 0x00000020U) | (QData)((IData)(
                                                              vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[0U]))));
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[1U] 
                = (IData)(((((QData)((IData)(((IData)(4U) 
                                              + vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[2U]))) 
                             << 0x00000020U) | (QData)((IData)(
                                                               vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[0U]))) 
                           >> 0x00000020U));
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[2U] 
                = (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_imm_gen__imm_o 
                   + vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[2U]);
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[3U] 
                = ((0U == (0x0000001fU & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                          >> 0x00000014U)))
                    ? 0U : ((((0x0000001fU & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[3U]) 
                              == (0x0000001fU & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                 >> 0x00000014U))) 
                             & (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__we))
                             ? vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__wb_rd_wdata
                             : vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf
                            [(0x0000001fU & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                             >> 0x00000014U))]));
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[4U] 
                = ((0U == (0x0000001fU & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                          >> 0x0000000fU)))
                    ? 0U : ((((0x0000001fU & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[3U]) 
                              == (0x0000001fU & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                 >> 0x0000000fU))) 
                             & (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__we))
                             ? vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__wb_rd_wdata
                             : vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf
                            [(0x0000001fU & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                             >> 0x0000000fU))]));
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U] 
                = ((0xffff8000U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U]) 
                   | ((0x00007c00U & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                      >> 5U)) | ((0x000003e0U 
                                                  & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                     >> 0x0000000fU)) 
                                                 | (0x0000001fU 
                                                    & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                       >> 7U)))));
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U] 
                = ((0x00007fffU & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U]) 
                   | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_imm_gen__imm_o 
                      << 0x0000000fU));
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[6U] 
                = ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_imm_gen__imm_o 
                    >> 0x00000011U) | ((IData)((((QData)((IData)(
                                                                 vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[2U])) 
                                                 << 0x00000020U) 
                                                | (QData)((IData)(
                                                                  vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])))) 
                                       << 0x0000000fU));
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[7U] 
                = (((IData)((((QData)((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[2U])) 
                              << 0x00000020U) | (QData)((IData)(
                                                                vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])))) 
                    >> 0x00000011U) | ((IData)(((((QData)((IData)(
                                                                  vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[2U])) 
                                                  << 0x00000020U) 
                                                 | (QData)((IData)(
                                                                   vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U]))) 
                                                >> 0x00000020U)) 
                                       << 0x0000000fU));
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[8U] 
                = ((IData)(((((QData)((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[2U])) 
                              << 0x00000020U) | (QData)((IData)(
                                                                vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U]))) 
                            >> 0x00000020U)) >> 0x00000011U);
        }
    }
    if (__VdlySet__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0) {
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[__VdlyDim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0] 
            = __VdlyVal__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0;
    }
    vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin 
        = __Vdly__top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin;
    vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_enable_cnt_d1 
        = vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__cnt_enable_cpu;
    if (vlSelfRef.top__DOT__student_top_inst__DOT__perip_wen) {
        if ((0x80200040U != (0xfffffffcU & ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                             << 0x0000001fU) 
                                            | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                               >> 1U))))) {
            if ((0x80200020U == (0xfffffffcU & ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                                 << 0x0000001fU) 
                                                | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                                   >> 1U))))) {
                vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_wdata 
                    = vlSelfRef.top__DOT__student_top_inst__DOT__perip_wdata;
            }
            if ((0x80200020U != (0xfffffffcU & ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                                 << 0x0000001fU) 
                                                | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                                   >> 1U))))) {
                if ((0x80200050U == (0xfffffffcU & 
                                     ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                       << 0x0000001fU) 
                                      | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                         >> 1U))))) {
                    if ((0x80000000U == vlSelfRef.top__DOT__student_top_inst__DOT__perip_wdata)) {
                        vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__cnt_enable_cpu = 1U;
                    } else if ((0xffffffffU == vlSelfRef.top__DOT__student_top_inst__DOT__perip_wdata)) {
                        vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__cnt_enable_cpu = 0U;
                    }
                }
            }
        }
    }
    if ((1U & (~ (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__safe_cpu_rst)))) {
        if ((1U & (~ (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_hold)))) {
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ctrl;
        }
        if ((1U & (~ (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w)))) {
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[0U] 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data[0U];
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[1U] 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data[1U];
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[2U] 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data[2U];
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[3U] 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data[3U];
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[4U] 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data[4U];
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data[5U];
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[0U] 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[0U];
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[1U] 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[1U];
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[2U] 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[2U];
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[3U] 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[3U];
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[4U];
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[5U];
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[6U];
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[7U];
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[8U] 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[8U];
        }
    }
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT____VdfgRegularize_h20fff292_0_0 
        = (IData)((0x00018000U == (0x00018000U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)));
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__we 
        = (((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_valid) 
            & ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_ctrl) 
               >> 3U)) & (0U != (0x0000001fU & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[3U])));
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__wb_rd_wdata 
        = ((1U == (3U & ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_ctrl) 
                         >> 1U))) ? vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[1U]
            : ((2U == (3U & ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_ctrl) 
                             >> 1U))) ? vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[0U]
                : vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[2U]));
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl = 0U;
    if ((((((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_valid) 
            & (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_valid)) 
           & (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd_valid)) 
          & (0U != (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd))) 
         & ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd) 
            == (0x0000001fU & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U] 
                               >> 0x0000000aU))))) {
        top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl 
            = (8U | (3U & (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl)));
    } else if ((((((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_valid) 
                   & (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_valid)) 
                  & (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd_valid)) 
                 & (0U != (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd))) 
                & ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd) 
                   == (0x0000001fU & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U] 
                                      >> 0x0000000aU))))) {
        top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl 
            = (4U | (3U & (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl)));
    }
    if ((((((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_valid) 
            & (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_valid)) 
           & (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd_valid)) 
          & (0U != (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd))) 
         & ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd) 
            == (0x0000001fU & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U] 
                               >> 5U))))) {
        top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl 
            = (2U | (0x0cU & (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl)));
    } else if ((((((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_valid) 
                   & (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_valid)) 
                  & (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd_valid)) 
                 & (0U != (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd))) 
                & ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd) 
                   == (0x0000001fU & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U] 
                                      >> 5U))))) {
        top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl 
            = (1U | (0x0cU & (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl)));
    }
    vlSelfRef.top__DOT__student_top_inst__DOT__perip_wdata 
        = ((0U == (3U & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                         >> 9U))) ? ((0xff000000U & 
                                      (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[3U] 
                                       << 0x00000017U)) 
                                     | ((0x00ff0000U 
                                         & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[3U] 
                                            << 0x0000000fU)) 
                                        | ((0x0000ff00U 
                                            & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[3U] 
                                               << 7U)) 
                                           | (0x000000ffU 
                                              & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[3U] 
                                                 >> 1U)))))
            : ((1U == (3U & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                             >> 9U))) ? ((0xffff0000U 
                                          & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[3U] 
                                             << 0x0000000fU)) 
                                         | (0x0000ffffU 
                                            & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[3U] 
                                               >> 1U)))
                : ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                    << 0x0000001fU) | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[3U] 
                                       >> 1U))));
    vlSelfRef.__VdfgRegularize_h6e95ff9d_0_7 = ((0x80100000U 
                                                 <= 
                                                 (0xfffffffcU 
                                                  & ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                                      << 0x0000001fU) 
                                                     | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                                        >> 1U)))) 
                                                & (0x8013ffffU 
                                                   > 
                                                   (0xfffffffcU 
                                                    & ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                                        << 0x0000001fU) 
                                                       | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                                          >> 1U)))));
    __VdfgRegularize_h6e95ff9d_0_6 = (((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_valid) 
                                       & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                          >> 0x0000000dU))
                                       ? ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[2U] 
                                           << 0x0000001fU) 
                                          | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[1U] 
                                             >> 1U))
                                       : ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                           << 0x0000001fU) 
                                          | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                             >> 1U)));
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_rs2_val 
        = ((2U == (3U & (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl)))
            ? __VdfgRegularize_h6e95ff9d_0_6 : ((1U 
                                                 == 
                                                 (3U 
                                                  & (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl)))
                                                 ? vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__wb_rd_wdata
                                                 : 
                                                vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[3U]));
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_rs1_val 
        = ((2U == (3U & ((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl) 
                         >> 2U))) ? __VdfgRegularize_h6e95ff9d_0_6
            : ((1U == (3U & ((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl) 
                             >> 2U))) ? vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__wb_rd_wdata
                : vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[4U]));
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b 
        = ((2U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
            ? ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[6U] 
                << 0x00000011U) | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U] 
                                   >> 0x0000000fU))
            : top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_rs2_val);
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a 
        = ((4U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
            ? ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[8U] 
                << 0x00000011U) | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[7U] 
                                   >> 0x0000000fU))
            : top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_rs1_val);
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_actual_target 
        = ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT____VdfgRegularize_h20fff292_0_0)
            ? (0xfffffffeU & (top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_rs1_val 
                              + ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[6U] 
                                  << 0x00000011U) | 
                                 (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U] 
                                  >> 0x0000000fU))))
            : vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[2U]);
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_actual_taken 
        = ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_valid) 
           & (((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl 
                >> 0x00000012U) & ((0x00000800U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                                    ? ((0x00000400U 
                                        & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                                        ? ((0x00000200U 
                                            & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                                            ? (top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_rs1_val 
                                               >= top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_rs2_val)
                                            : (top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_rs1_val 
                                               < top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_rs2_val))
                                        : ((0x00000200U 
                                            & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                                            ? VL_GTES_III(32, top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_rs1_val, top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_rs2_val)
                                            : VL_LTS_III(32, top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_rs1_val, top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_rs2_val)))
                                    : ((~ (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl 
                                           >> 0x0000000aU)) 
                                       & ((0x00000200U 
                                           & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                                           ? (top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_rs1_val 
                                              != top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_rs2_val)
                                           : (top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_rs1_val 
                                              == top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_rs2_val))))) 
              | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl 
                 >> 0x00000010U)));
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[0U] 
        = (IData)((((QData)((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_actual_taken)) 
                    << 0x00000020U) | (QData)((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_actual_target))));
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[1U] 
        = (((IData)((((QData)((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_rs1_val)) 
                      << 0x00000020U) | (QData)((IData)(
                                                        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[1U])))) 
            << 1U) | (IData)(((((QData)((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_actual_taken)) 
                                << 0x00000020U) | (QData)((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_actual_target))) 
                              >> 0x00000020U)));
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[2U] 
        = (((IData)((((QData)((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_rs1_val)) 
                      << 0x00000020U) | (QData)((IData)(
                                                        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[1U])))) 
            >> 0x0000001fU) | ((IData)(((((QData)((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_rs1_val)) 
                                          << 0x00000020U) 
                                         | (QData)((IData)(
                                                           vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[1U]))) 
                                        >> 0x00000020U)) 
                               << 1U));
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[3U] 
        = ((0xfffffffeU & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[3U]) 
           | ((IData)(((((QData)((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_rs1_val)) 
                         << 0x00000020U) | (QData)((IData)(
                                                           vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[1U]))) 
                       >> 0x00000020U)) >> 0x0000001fU));
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[3U] 
        = ((1U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[3U]) 
           | (top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_rs2_val 
              << 1U));
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[4U] 
        = ((0xfffffffeU & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[4U]) 
           | (top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_rs2_val 
              >> 0x0000001fU));
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[4U] 
        = ((1U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[4U]) 
           | (((0x00000100U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                ? ((0x00000080U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                    ? ((0x00000040U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                        ? ((0x00000020U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                            ? 0U : top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b)
                        : ((0x00000020U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                            ? VL_SHIFTRS_III(32,32,5, top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a, 
                                             (0x0000001fU 
                                              & top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b))
                            : 0U)) : ((0x00000040U 
                                       & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                                       ? 0U : ((0x00000020U 
                                                & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                                                ? 0U
                                                : (top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a 
                                                   - top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b))))
                : ((0x00000080U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                    ? ((0x00000040U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                        ? ((0x00000020U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                            ? (top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a 
                               & top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b)
                            : (top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a 
                               | top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b))
                        : ((0x00000020U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                            ? (top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a 
                               >> (0x0000001fU & top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b))
                            : (top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a 
                               ^ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b)))
                    : ((0x00000040U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                        ? ((0x00000020U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                            ? ((top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a 
                                < top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b)
                                ? 1U : 0U) : (VL_LTS_III(32, top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a, top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b)
                                               ? 1U
                                               : 0U))
                        : ((0x00000020U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                            ? (top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a 
                               << (0x0000001fU & top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b))
                            : (top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a 
                               + top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b))))) 
              << 1U));
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[5U] 
        = ((0xfffffffeU & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[5U]) 
           | (((0x00000100U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                ? ((0x00000080U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                    ? ((0x00000040U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                        ? ((0x00000020U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                            ? 0U : top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b)
                        : ((0x00000020U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                            ? VL_SHIFTRS_III(32,32,5, top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a, 
                                             (0x0000001fU 
                                              & top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b))
                            : 0U)) : ((0x00000040U 
                                       & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                                       ? 0U : ((0x00000020U 
                                                & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                                                ? 0U
                                                : (top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a 
                                                   - top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b))))
                : ((0x00000080U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                    ? ((0x00000040U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                        ? ((0x00000020U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                            ? (top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a 
                               & top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b)
                            : (top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a 
                               | top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b))
                        : ((0x00000020U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                            ? (top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a 
                               >> (0x0000001fU & top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b))
                            : (top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a 
                               ^ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b)))
                    : ((0x00000040U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                        ? ((0x00000020U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                            ? ((top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a 
                                < top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b)
                                ? 1U : 0U) : (VL_LTS_III(32, top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a, top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b)
                                               ? 1U
                                               : 0U))
                        : ((0x00000020U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                            ? (top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a 
                               << (0x0000001fU & top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b))
                            : (top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a 
                               + top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b))))) 
              >> 0x0000001fU));
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[5U] 
        = ((1U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[5U]) 
           | ((IData)((((QData)((IData)((0x0000001fU 
                                         & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U]))) 
                        << 0x00000020U) | (QData)((IData)(
                                                          ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[6U] 
                                                            << 0x00000011U) 
                                                           | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U] 
                                                              >> 0x0000000fU)))))) 
              << 1U));
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[6U] 
        = (((IData)((((QData)((IData)((0x0000001fU 
                                       & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U]))) 
                      << 0x00000020U) | (QData)((IData)(
                                                        ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[6U] 
                                                          << 0x00000011U) 
                                                         | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U] 
                                                            >> 0x0000000fU)))))) 
            >> 0x0000001fU) | (((IData)((((QData)((IData)(
                                                          vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[8U])) 
                                          << 0x00000031U) 
                                         | (((QData)((IData)(
                                                             vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[7U])) 
                                             << 0x00000011U) 
                                            | ((QData)((IData)(
                                                               vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[6U])) 
                                               >> 0x0000000fU)))) 
                                << 6U) | ((IData)((
                                                   (((QData)((IData)(
                                                                     (0x0000001fU 
                                                                      & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U]))) 
                                                     << 0x00000020U) 
                                                    | (QData)((IData)(
                                                                      ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[6U] 
                                                                        << 0x00000011U) 
                                                                       | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U] 
                                                                          >> 0x0000000fU))))) 
                                                   >> 0x00000020U)) 
                                          << 1U)));
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[7U] 
        = (((1U & ((IData)((((QData)((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[8U])) 
                             << 0x00000031U) | (((QData)((IData)(
                                                                 vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[7U])) 
                                                 << 0x00000011U) 
                                                | ((QData)((IData)(
                                                                   vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[6U])) 
                                                   >> 0x0000000fU)))) 
                   >> 0x0000001aU)) | ((IData)(((((QData)((IData)(
                                                                  (0x0000001fU 
                                                                   & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U]))) 
                                                  << 0x00000020U) 
                                                 | (QData)((IData)(
                                                                   ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[6U] 
                                                                     << 0x00000011U) 
                                                                    | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U] 
                                                                       >> 0x0000000fU))))) 
                                                >> 0x00000020U)) 
                                       >> 0x0000001fU)) 
           | ((0x0000003eU & ((IData)((((QData)((IData)(
                                                        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[8U])) 
                                        << 0x00000031U) 
                                       | (((QData)((IData)(
                                                           vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[7U])) 
                                           << 0x00000011U) 
                                          | ((QData)((IData)(
                                                             vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[6U])) 
                                             >> 0x0000000fU)))) 
                              >> 0x0000001aU)) | ((IData)(
                                                          ((((QData)((IData)(
                                                                             vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[8U])) 
                                                             << 0x00000031U) 
                                                            | (((QData)((IData)(
                                                                                vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[7U])) 
                                                                << 0x00000011U) 
                                                               | ((QData)((IData)(
                                                                                vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[6U])) 
                                                                  >> 0x0000000fU))) 
                                                           >> 0x00000020U)) 
                                                  << 6U)));
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[8U] 
        = (0x0000003fU & ((1U & ((IData)(((((QData)((IData)(
                                                            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[8U])) 
                                            << 0x00000031U) 
                                           | (((QData)((IData)(
                                                               vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[7U])) 
                                               << 0x00000011U) 
                                              | ((QData)((IData)(
                                                                 vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[6U])) 
                                                 >> 0x0000000fU))) 
                                          >> 0x00000020U)) 
                                 >> 0x0000001aU)) | 
                          (0x0000003eU & ((IData)((
                                                   (((QData)((IData)(
                                                                     vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[8U])) 
                                                     << 0x00000031U) 
                                                    | (((QData)((IData)(
                                                                        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[7U])) 
                                                        << 0x00000011U) 
                                                       | ((QData)((IData)(
                                                                          vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[6U])) 
                                                          >> 0x0000000fU))) 
                                                   >> 0x00000020U)) 
                                          >> 0x0000001aU))));
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__jump_req 
        = ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_valid) 
           & ((IData)((0U != (0x00050000U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl))) 
              & (((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_actual_taken) 
                  != (1U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)) 
                 | ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_actual_target 
                     != vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[0U]) 
                    & (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_actual_taken)))));
}

extern const VlUnpacked<CData/*0:0*/, 128> Vtop__ConstPool__TABLE_hc04ce6df_0;
extern const VlUnpacked<CData/*0:0*/, 128> Vtop__ConstPool__TABLE_h76db6639_0;

void Vtop___024root___nba_sequent__TOP__4(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___nba_sequent__TOP__4\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs2_sel_o;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs2_sel_o = 0;
    CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs1_sel_o;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs1_sel_o = 0;
    CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__jump_o;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__jump_o = 0;
    CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__load_o;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__load_o = 0;
    CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT__u_decoder__DOT__use_alt;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT__u_decoder__DOT__use_alt = 0;
    CData/*6:0*/ __Vtableidx1;
    __Vtableidx1 = 0;
    IData/*31:0*/ __VdfgRegularize_h6e95ff9d_0_1;
    __VdfgRegularize_h6e95ff9d_0_1 = 0;
    IData/*31:0*/ __VdfgRegularize_h6e95ff9d_0_2;
    __VdfgRegularize_h6e95ff9d_0_2 = 0;
    // Body
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_cnt 
        = vlSelfRef.__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_cnt;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__cycle_cnt 
        = vlSelfRef.__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cycle_cnt;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_cnt 
        = vlSelfRef.__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_cnt;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_miss 
        = vlSelfRef.__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_miss;
    if (vlSelfRef.top__DOT__student_top_inst__DOT__safe_cpu_rst) {
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[0U] = 0U;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] = 0x00000013U;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[2U] = 0U;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_valid = 0U;
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_curr = 0x80000000U;
        vlSelfRef.__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_pc_reg__DOT__rst_done = 0U;
    } else {
        if ((1U & (~ (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_hold)))) {
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[0U] 
                = (IData)((((QData)((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__IROM_inst__DOT__rom_array
                                            [(0x00000fffU 
                                              & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_curr 
                                                 >> 2U))])) 
                            << 0x00000020U) | (QData)((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__pred_target_o))));
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                = (IData)(((((QData)((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__IROM_inst__DOT__rom_array
                                             [(0x00000fffU 
                                               & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_curr 
                                                  >> 2U))])) 
                             << 0x00000020U) | (QData)((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__pred_target_o))) 
                           >> 0x00000020U));
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[2U] 
                = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_curr;
        }
        if (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_flush) {
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_valid = 0U;
        } else if ((1U & (~ (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_hold)))) {
            vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_valid = 1U;
        }
        if ((1U & (~ ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w) 
                      || ((1U & (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_8)
                                   ? 0x0cU : 0U) >> 3U)) 
                          && (1U & (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_8)
                                      ? 0x0cU : 0U) 
                                    >> 3U))))))) {
            if (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_pc_reg__DOT__rst_done) {
                vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_curr 
                    = vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_pc_reg__DOT__next_pc_val;
            } else {
                vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_curr = 0x80000000U;
                vlSelfRef.__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_pc_reg__DOT__rst_done = 1U;
            }
        }
    }
    if ((2U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) {
        if ((1U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) {
            __VdfgRegularize_h6e95ff9d_0_1 = (((- (IData)(
                                                          (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                           >> 0x0000001fU))) 
                                               << 0x0000000cU) 
                                              | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                 >> 0x00000014U));
            __VdfgRegularize_h6e95ff9d_0_2 = (0xfffff000U 
                                              & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U]);
        } else {
            __VdfgRegularize_h6e95ff9d_0_1 = 0U;
            __VdfgRegularize_h6e95ff9d_0_2 = 0U;
        }
    } else {
        __VdfgRegularize_h6e95ff9d_0_1 = 0U;
        __VdfgRegularize_h6e95ff9d_0_2 = 0U;
    }
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT__u_decoder__DOT__use_alt = 0U;
    if ((IData)((0x00000033U == (0x0000707fU & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])))) {
        top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT__u_decoder__DOT__use_alt 
            = (1U & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                     >> 0x0000001eU));
    } else if ((IData)(((0x00005000U == (0x00007000U 
                                         & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                        & ((0x13U == (0x0000007fU & 
                                      vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                           | (0x33U == (0x0000007fU 
                                        & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])))))) {
        top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT__u_decoder__DOT__use_alt 
            = (1U & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                     >> 0x0000001eU));
    }
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__load_o 
        = ((3U == (0x0000707fU & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
           | ((0x00001003U == (0x0000707fU & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
              | ((0x00002003U == (0x0000707fU & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                 | ((0x00004003U == (0x0000707fU & 
                                     vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                    | (0x00005003U == (0x0000707fU 
                                       & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U]))))));
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__jump_o 
        = ((0x0000006fU == (0x0000007fU & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
           | (0x00000067U == (0x0000707fU & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])));
    __Vtableidx1 = (0x0000007fU & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U]);
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs1_sel_o 
        = Vtop__ConstPool__TABLE_hc04ce6df_0[__Vtableidx1];
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs2_sel_o 
        = Vtop__ConstPool__TABLE_h76db6639_0[__Vtableidx1];
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_imm_gen__imm_o 
        = ((0x00000040U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
            ? ((0x00000020U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                ? ((0x00000010U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                    ? 0U : ((8U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                             ? ((4U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                 ? ((2U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                     ? ((1U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                         ? (((- (IData)(
                                                        (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                         >> 0x0000001fU))) 
                                             << 0x00000014U) 
                                            | ((((0x000001feU 
                                                  & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                     >> 0x0000000bU)) 
                                                 | (1U 
                                                    & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                       >> 0x00000014U))) 
                                                << 0x0000000bU) 
                                               | (0x000007feU 
                                                  & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                     >> 0x00000014U))))
                                         : 0U) : 0U)
                                 : 0U) : ((4U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                           ? __VdfgRegularize_h6e95ff9d_0_1
                                           : ((2U & 
                                               vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                               ? ((1U 
                                                   & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                                   ? 
                                                  (((- (IData)(
                                                               (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                                >> 0x0000001fU))) 
                                                    << 0x0000000cU) 
                                                   | ((0x00000800U 
                                                       & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                          << 4U)) 
                                                      | ((0x000007e0U 
                                                          & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                             >> 0x00000014U)) 
                                                         | (0x0000001eU 
                                                            & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                               >> 7U)))))
                                                   : 0U)
                                               : 0U))))
                : 0U) : ((0x00000020U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                          ? ((0x00000010U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                              ? ((8U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                  ? 0U : ((4U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                           ? __VdfgRegularize_h6e95ff9d_0_2
                                           : 0U)) : 
                             ((8U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                               ? 0U : ((4U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                        ? 0U : ((2U 
                                                 & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                                 ? 
                                                ((1U 
                                                  & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                                  ? 
                                                 (((- (IData)(
                                                              (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                               >> 0x0000001fU))) 
                                                   << 0x0000000cU) 
                                                  | ((0x00000fe0U 
                                                      & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                         >> 0x00000014U)) 
                                                     | (0x0000001fU 
                                                        & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                           >> 7U))))
                                                  : 0U)
                                                 : 0U))))
                          : ((0x00000010U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                              ? ((8U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                  ? 0U : ((4U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                           ? __VdfgRegularize_h6e95ff9d_0_2
                                           : __VdfgRegularize_h6e95ff9d_0_1))
                              : ((8U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                  ? 0U : ((4U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                           ? 0U : __VdfgRegularize_h6e95ff9d_0_1)))));
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ctrl 
        = ((((((((0x00007013U == (0x0000707fU & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                 | ((0x00000013U == (0x0000707fU & 
                                     vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                    | ((0x00002013U == (0x0000707fU 
                                        & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                       | ((0x00003013U == (0x0000707fU 
                                           & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                          | ((0x00006013U == (0x0000707fU 
                                              & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                             | ((0x00004013U == (0x0000707fU 
                                                 & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                | ((0x00001013U == 
                                    (0xfc00707fU & 
                                     vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                   | ((0x00005013U 
                                       == (0xfc00707fU 
                                           & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                      | ((0x40005013U 
                                          == (0xfc00707fU 
                                              & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                         | ((0x00000037U 
                                             == (0x0000007fU 
                                                 & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                            | ((0x00000017U 
                                                == 
                                                (0x0000007fU 
                                                 & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                               | ((0x00000033U 
                                                   == 
                                                   (0xfe00707fU 
                                                    & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                  | ((0x40000033U 
                                                      == 
                                                      (0xfe00707fU 
                                                       & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                     | ((0x00002033U 
                                                         == 
                                                         (0xfe00707fU 
                                                          & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                        | ((0x00003033U 
                                                            == 
                                                            (0xfe00707fU 
                                                             & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                           | ((0x00004033U 
                                                               == 
                                                               (0xfe00707fU 
                                                                & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                              | ((0x00006033U 
                                                                  == 
                                                                  (0xfe00707fU 
                                                                   & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                 | ((0x00007033U 
                                                                     == 
                                                                     (0xfe00707fU 
                                                                      & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                    | ((0x00001033U 
                                                                        == 
                                                                        (0xfe00707fU 
                                                                         & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                       | ((0x00005033U 
                                                                           == 
                                                                           (0xfe00707fU 
                                                                            & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                          | (0x40005033U 
                                                                             == 
                                                                             (0xfe00707fU 
                                                                              & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])))))))))))))))))))))) 
                << 4U) | (((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__load_o) 
                           << 3U) | (((0x00000023U 
                                       == (0x0000707fU 
                                           & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                      | ((0x00001023U 
                                          == (0x0000707fU 
                                              & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                         | (0x00002023U 
                                            == (0x0000707fU 
                                                & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])))) 
                                     << 2U))) | (((
                                                   (0x00000063U 
                                                    == 
                                                    (0x0000707fU 
                                                     & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                   | ((0x00001063U 
                                                       == 
                                                       (0x0000707fU 
                                                        & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                      | ((0x00004063U 
                                                          == 
                                                          (0x0000707fU 
                                                           & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                         | ((0x00005063U 
                                                             == 
                                                             (0x0000707fU 
                                                              & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                            | ((0x00006063U 
                                                                == 
                                                                (0x0000707fU 
                                                                 & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                               | (0x00007063U 
                                                                  == 
                                                                  (0x0000707fU 
                                                                   & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U]))))))) 
                                                  << 1U) 
                                                 | ((0x00000067U 
                                                     == 
                                                     (0x0000707fU 
                                                      & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                    | ((0x0000006fU 
                                                        == 
                                                        (0x0000007fU 
                                                         & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                       | ((0x00000037U 
                                                           == 
                                                           (0x0000007fU 
                                                            & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                          | ((0x00000017U 
                                                              == 
                                                              (0x0000007fU 
                                                               & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                             | ((0x00000013U 
                                                                 == 
                                                                 (0x0000707fU 
                                                                  & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                | ((0x00001013U 
                                                                    == 
                                                                    (0xfc00707fU 
                                                                     & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                   | ((0x00002013U 
                                                                       == 
                                                                       (0x0000707fU 
                                                                        & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                      | ((0x00003013U 
                                                                          == 
                                                                          (0x0000707fU 
                                                                           & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                         | ((0x00004013U 
                                                                             == 
                                                                             (0x0000707fU 
                                                                              & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                            | ((0x00005013U 
                                                                                == 
                                                                                (0xfc00707fU 
                                                                                & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                               | ((0x40005013U 
                                                                                == 
                                                                                (0xfc00707fU 
                                                                                & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                                | ((0x00006013U 
                                                                                == 
                                                                                (0x0000707fU 
                                                                                & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                                | ((0x00007013U 
                                                                                == 
                                                                                (0x0000707fU 
                                                                                & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                                | ((0x00000033U 
                                                                                == 
                                                                                (0xfe00707fU 
                                                                                & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                                | ((0x40000033U 
                                                                                == 
                                                                                (0xfe00707fU 
                                                                                & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                                | ((0x00001033U 
                                                                                == 
                                                                                (0xfe00707fU 
                                                                                & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                                | ((0x00002033U 
                                                                                == 
                                                                                (0xfe00707fU 
                                                                                & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                                | ((0x00003033U 
                                                                                == 
                                                                                (0xfe00707fU 
                                                                                & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                                | ((0x00004033U 
                                                                                == 
                                                                                (0xfe00707fU 
                                                                                & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                                | ((0x00005033U 
                                                                                == 
                                                                                (0xfe00707fU 
                                                                                & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                                | ((0x40005033U 
                                                                                == 
                                                                                (0xfe00707fU 
                                                                                & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                                | ((0x00006033U 
                                                                                == 
                                                                                (0xfe00707fU 
                                                                                & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                                | ((0x00007033U 
                                                                                == 
                                                                                (0xfe00707fU 
                                                                                & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                                | (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__load_o)))))))))))))))))))))))))) 
             << 0x00000011U) | (((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__jump_o) 
                                 << 0x00000010U) | 
                                (((0x00000067U == (0x0000707fU 
                                                   & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                  << 0x0000000fU) | 
                                 (((IData)((0x00004003U 
                                            == (0x0000407fU 
                                                & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U]))) 
                                   << 0x0000000eU) 
                                  | ((((3U == (0x0000007fU 
                                               & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                       | (0x23U == 
                                          (0x0000007fU 
                                           & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])))
                                       ? (3U & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                >> 0x0000000cU))
                                       : 2U) << 0x0000000cU))))) 
           | ((0x00000e00U & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                              >> 3U)) | ((((0x37U == 
                                            (0x0000007fU 
                                             & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U]))
                                            ? 0x0eU
                                            : (((0x33U 
                                                 == 
                                                 (0x0000007fU 
                                                  & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                | (0x13U 
                                                   == 
                                                   (0x0000007fU 
                                                    & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])))
                                                ? (
                                                   ((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT__u_decoder__DOT__use_alt) 
                                                    << 3U) 
                                                   | (7U 
                                                      & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                         >> 0x0000000cU)))
                                                : (
                                                   (0x63U 
                                                    == 
                                                    (0x0000007fU 
                                                     & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U]))
                                                    ? 8U
                                                    : 0U))) 
                                          << 5U) | 
                                         (((((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__jump_o)
                                              ? 2U : 
                                             ((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__load_o)
                                               ? 1U
                                               : 0U)) 
                                            << 3U) 
                                           | ((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs1_sel_o) 
                                              << 2U)) 
                                          | (((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs2_sel_o) 
                                              << 1U) 
                                             | (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_pred_taken))))));
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_pc_reg__DOT__rst_done 
        = vlSelfRef.__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_pc_reg__DOT__rst_done;
}

extern const VlUnpacked<CData/*6:0*/, 16> Vtop__ConstPool__TABLE_h93123e42_0;

void Vtop___024root___nba_comb__TOP__0(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___nba_comb__TOP__0\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*6:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg4;
    top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg4 = 0;
    CData/*6:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg3;
    top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg3 = 0;
    CData/*6:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg2;
    top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg2 = 0;
    CData/*6:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg1;
    top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg1 = 0;
    CData/*3:0*/ __Vtableidx2;
    __Vtableidx2 = 0;
    CData/*3:0*/ __Vtableidx3;
    __Vtableidx3 = 0;
    CData/*3:0*/ __Vtableidx4;
    __Vtableidx4 = 0;
    CData/*3:0*/ __Vtableidx5;
    __Vtableidx5 = 0;
    // Body
    if ((0x00000010U & (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__count))) {
        vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit1 
            = (0x0000000fU & vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_wdata);
        vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit2 
            = (0x0000000fU & (vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_wdata 
                              >> 8U));
        if (1U) {
            vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit3 
                = (0x0000000fU & (vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_wdata 
                                  >> 0x10U));
        }
        if ((0x00000010U & (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__count))) {
            vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit4 
                = (0x0000000fU & (vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_wdata 
                                  >> 0x18U));
        }
    } else {
        vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit1 
            = (0x0000000fU & (vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_wdata 
                              >> 4U));
        vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit2 
            = (0x0000000fU & (vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_wdata 
                              >> 0x0cU));
        vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit3 
            = (0x0000000fU & (vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_wdata 
                              >> 0x14U));
        vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit4 
            = (vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_wdata 
               >> 0x1cU);
    }
    __Vtableidx2 = vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit1;
    top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg1 
        = Vtop__ConstPool__TABLE_h93123e42_0[__Vtableidx2];
    __Vtableidx3 = vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit2;
    top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg2 
        = Vtop__ConstPool__TABLE_h93123e42_0[__Vtableidx3];
    __Vtableidx4 = vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit3;
    top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg3 
        = Vtop__ConstPool__TABLE_h93123e42_0[__Vtableidx4];
    __Vtableidx5 = vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit4;
    top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg4 
        = Vtop__ConstPool__TABLE_h93123e42_0[__Vtableidx5];
    vlSelfRef.virtual_seg = (((QData)((IData)((3U & 
                                               ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans) 
                                                >> 6U)))) 
                              << 0x00000026U) | (((QData)((IData)(top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg4)) 
                                                  << 0x0000001eU) 
                                                 | (QData)((IData)(
                                                                   ((0x30000000U 
                                                                     & ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans) 
                                                                        << 0x00000018U)) 
                                                                    | (((IData)(top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg3) 
                                                                        << 0x00000014U) 
                                                                       | ((0x000c0000U 
                                                                           & ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans) 
                                                                              << 0x00000010U)) 
                                                                          | (((IData)(top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg2) 
                                                                              << 0x0000000aU) 
                                                                             | ((0x00000300U 
                                                                                & ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans) 
                                                                                << 8U)) 
                                                                                | (IData)(top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg1))))))))));
}

void Vtop___024root___nba_comb__TOP__1(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___nba_comb__TOP__1\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    IData/*31:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__perip_rdata_i;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__perip_rdata_i = 0;
    CData/*7:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte = 0;
    SData/*15:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_half;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_half = 0;
    // Body
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__perip_rdata_i 
        = ((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_7)
            ? vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_rdata
            : ((0x80200050U == (0xfffffffcU & ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                                << 0x0000001fU) 
                                               | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                                  >> 1U))))
                ? vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__cnt_rdata
                : ((0x80200000U == (0xfffffffcU & (
                                                   (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                                    << 0x0000001fU) 
                                                   | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                                      >> 1U))))
                    ? (IData)(vlSelfRef.top__DOT__virtual_sw)
                    : ((0x80200004U == (0xfffffffcU 
                                        & ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                            << 0x0000001fU) 
                                           | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                              >> 1U))))
                        ? (IData)((vlSelfRef.top__DOT__virtual_sw 
                                   >> 0x00000020U))
                        : ((0x80200010U == (0xfffffffcU 
                                            & ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                                << 0x0000001fU) 
                                               | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                                  >> 1U))))
                            ? (IData)(vlSelfRef.top__DOT__virtual_key)
                            : ((0x80200020U == (0xfffffffcU 
                                                & ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                                    << 0x0000001fU) 
                                                   | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                                      >> 1U))))
                                ? vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_wdata
                                : 0U))))));
    if ((4U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U])) {
        top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte 
            = (0x000000ffU & ((2U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U])
                               ? (top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__perip_rdata_i 
                                  >> 0x00000018U) : 
                              (top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__perip_rdata_i 
                               >> 0x00000010U)));
        top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_half 
            = (0x0000ffffU & (top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__perip_rdata_i 
                              >> 0x00000010U));
    } else {
        top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte 
            = (0x000000ffU & ((2U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U])
                               ? (top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__perip_rdata_i 
                                  >> 8U) : top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__perip_rdata_i));
        top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_half 
            = (0x0000ffffU & top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__perip_rdata_i);
    }
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data[0U] 
        = ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[2U] 
            << 0x0000001fU) | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[1U] 
                               >> 1U));
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data[1U] 
        = ((0U == (3U & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                         >> 9U))) ? ((0x00000800U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl)
                                      ? (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte)
                                      : (((- (IData)(
                                                     (1U 
                                                      & ((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte) 
                                                         >> 7U)))) 
                                          << 8U) | (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte)))
            : ((1U == (3U & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                             >> 9U))) ? ((0x00000800U 
                                          & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl)
                                          ? (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_half)
                                          : (((- (IData)(
                                                         (1U 
                                                          & ((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_half) 
                                                             >> 0x0000000fU)))) 
                                              << 0x00000010U) 
                                             | (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_half)))
                : top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__perip_rdata_i));
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data[2U] 
        = ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
            << 0x0000001fU) | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                               >> 1U));
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data[3U] 
        = ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[7U] 
            << 0x0000001fU) | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                               >> 1U));
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data[4U] 
        = ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[8U] 
            << 0x0000001fU) | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                               >> 1U));
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data[5U] 
        = (0x0000001fU & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[8U] 
                          >> 1U));
}

void Vtop___024root___nba_comb__TOP__2(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___nba_comb__TOP__2\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.__VdfgRegularize_h6e95ff9d_0_8 = ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_valid) 
                                                & (((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_valid) 
                                                    & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl 
                                                       >> 0x00000014U)) 
                                                   & ((0U 
                                                       != 
                                                       (0x0000001fU 
                                                        & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U])) 
                                                      & (((0x0000001fU 
                                                           & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U]) 
                                                          == 
                                                          (0x0000001fU 
                                                           & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                              >> 0x0000000fU))) 
                                                         | ((0x0000001fU 
                                                             & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U]) 
                                                            == 
                                                            (0x0000001fU 
                                                             & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                                >> 0x00000014U)))))));
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w 
        = ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
            >> 0x00000011U) & ((~ (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__mem_wait_q)) 
                               & (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_valid)));
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_pred_taken 
        = (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid
           [(0x0000003fU & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_curr 
                            >> 2U))] & ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag
                                         [(0x0000003fU 
                                           & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_curr 
                                              >> 2U))] 
                                         == (0x000000ffU 
                                             & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_curr 
                                                >> 8U))) 
                                        & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state
                                           [(0x0000003fU 
                                             & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_curr 
                                                >> 2U))] 
                                           >> 1U)));
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_flush = 0U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT____Vcellinp__u_bp__mem_is_branch_i 
        = ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_valid) 
           & ((~ (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w)) 
              & (IData)((0U != (0x0000a000U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl)))));
    vlSelfRef.top__DOT__student_top_inst__DOT__perip_wen 
        = ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
            >> 0x00000010U) & ((~ (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w)) 
                               & (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_valid)));
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_hold 
        = ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w) 
           || ((1U & (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_8)
                        ? 0x0cU : 0U) >> 3U)) && (1U 
                                                  & (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_8)
                                                       ? 0x0cU
                                                       : 0U) 
                                                     >> 2U))));
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_hold 
        = ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w) 
           || ((1U & (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_8)
                        ? 0x0cU : 0U) >> 3U)) && (1U 
                                                  & (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_8)
                                                       ? 0x0cU
                                                       : 0U) 
                                                     >> 1U))));
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_flush 
        = ((1U & (~ (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w))) 
           && ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__jump_req)
                ? (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__jump_req)
                : ((1U & (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_8)
                            ? 0x0cU : 0U) >> 3U)) && 
                   (1U & (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_8)
                            ? 2U : 0U) >> 2U)))));
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_flush 
        = ((1U & (~ (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w))) 
           && ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__jump_req)
                ? (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__jump_req)
                : ((1U & (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_8)
                            ? 0x0cU : 0U) >> 3U)) && 
                   (1U & (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_8)
                            ? 2U : 0U) >> 1U)))));
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__pred_target_o 
        = ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_pred_taken)
            ? vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target
           [(0x0000003fU & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_curr 
                            >> 2U))] : 0U);
    vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__actual_wea 
        = (((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__perip_wen) 
            & (IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_7))
            ? (((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                 >> 0x00000010U) & (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_valid))
                ? (0x0000000fU & ((0U == (3U & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                                >> 9U)))
                                   ? ((IData)(1U) << 
                                      (3U & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                             >> 1U)))
                                   : ((1U == (3U & 
                                              (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                               >> 9U)))
                                       ? ((IData)(3U) 
                                          << (2U & 
                                              (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                               >> 1U)))
                                       : ((2U == (3U 
                                                  & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                                     >> 9U)))
                                           ? 0x0fU : 0U))))
                : 0U) : 0U);
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_pc_reg__DOT__next_pc_val 
        = ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__jump_req)
            ? ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_actual_taken)
                ? ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT____VdfgRegularize_h20fff292_0_0)
                    ? vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_actual_target
                    : vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[2U])
                : vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[1U])
            : ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_pred_taken)
                ? vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__pred_target_o
                : ((IData)(4U) + vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_curr)));
}

void Vtop___024root___nba_sequent__TOP__5(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___nba_sequent__TOP__5\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.top__DOT__student_top_inst__DOT__safe_cpu_rst 
        = vlSelfRef.top__DOT__student_top_inst__DOT__rst_sync_d1;
    vlSelfRef.top__DOT__student_top_inst__DOT__rst_sync_d1 = 0U;
}

void Vtop___024root___eval_nba(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_nba\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*6:0*/ __Vinline__nba_comb__TOP__0_top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg4;
    __Vinline__nba_comb__TOP__0_top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg4 = 0;
    CData/*6:0*/ __Vinline__nba_comb__TOP__0_top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg3;
    __Vinline__nba_comb__TOP__0_top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg3 = 0;
    CData/*6:0*/ __Vinline__nba_comb__TOP__0_top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg2;
    __Vinline__nba_comb__TOP__0_top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg2 = 0;
    CData/*6:0*/ __Vinline__nba_comb__TOP__0_top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg1;
    __Vinline__nba_comb__TOP__0_top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg1 = 0;
    CData/*3:0*/ __Vinline__nba_comb__TOP__0___Vtableidx2;
    __Vinline__nba_comb__TOP__0___Vtableidx2 = 0;
    CData/*3:0*/ __Vinline__nba_comb__TOP__0___Vtableidx3;
    __Vinline__nba_comb__TOP__0___Vtableidx3 = 0;
    CData/*3:0*/ __Vinline__nba_comb__TOP__0___Vtableidx4;
    __Vinline__nba_comb__TOP__0___Vtableidx4 = 0;
    CData/*3:0*/ __Vinline__nba_comb__TOP__0___Vtableidx5;
    __Vinline__nba_comb__TOP__0___Vtableidx5 = 0;
    // Body
    if ((5ULL & vlSelfRef.__VnbaTriggered[0U])) {
        Vtop___024root___nba_sequent__TOP__0(vlSelf);
    }
    if ((3ULL & vlSelfRef.__VnbaTriggered[0U])) {
        Vtop___024root___nba_sequent__TOP__1(vlSelf);
    }
    if ((9ULL & vlSelfRef.__VnbaTriggered[0U])) {
        vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__count 
            = (0x0000001fU & ((IData)(1U) + (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__count)));
        vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans 
            = ((0x00000010U & (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__count))
                ? 0x55U : 0xaaU);
    }
    if ((1ULL & vlSelfRef.__VnbaTriggered[0U])) {
        Vtop___024root___nba_sequent__TOP__3(vlSelf);
    }
    if ((5ULL & vlSelfRef.__VnbaTriggered[0U])) {
        Vtop___024root___nba_sequent__TOP__4(vlSelf);
    }
    if ((9ULL & vlSelfRef.__VnbaTriggered[0U])) {
        if ((0x00000010U & (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__count))) {
            vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit1 
                = (0x0000000fU & vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_wdata);
            vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit2 
                = (0x0000000fU & (vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_wdata 
                                  >> 8U));
            if (1U) {
                vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit3 
                    = (0x0000000fU & (vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_wdata 
                                      >> 0x10U));
            }
            if ((0x00000010U & (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__count))) {
                vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit4 
                    = (0x0000000fU & (vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_wdata 
                                      >> 0x18U));
            }
        } else {
            vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit1 
                = (0x0000000fU & (vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_wdata 
                                  >> 4U));
            vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit2 
                = (0x0000000fU & (vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_wdata 
                                  >> 0x0cU));
            vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit3 
                = (0x0000000fU & (vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_wdata 
                                  >> 0x14U));
            vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit4 
                = (vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_wdata 
                   >> 0x1cU);
        }
        __Vinline__nba_comb__TOP__0___Vtableidx2 = vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit1;
        __Vinline__nba_comb__TOP__0_top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg1 
            = Vtop__ConstPool__TABLE_h93123e42_0[__Vinline__nba_comb__TOP__0___Vtableidx2];
        __Vinline__nba_comb__TOP__0___Vtableidx3 = vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit2;
        __Vinline__nba_comb__TOP__0_top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg2 
            = Vtop__ConstPool__TABLE_h93123e42_0[__Vinline__nba_comb__TOP__0___Vtableidx3];
        __Vinline__nba_comb__TOP__0___Vtableidx4 = vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit3;
        __Vinline__nba_comb__TOP__0_top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg3 
            = Vtop__ConstPool__TABLE_h93123e42_0[__Vinline__nba_comb__TOP__0___Vtableidx4];
        __Vinline__nba_comb__TOP__0___Vtableidx5 = vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit4;
        __Vinline__nba_comb__TOP__0_top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg4 
            = Vtop__ConstPool__TABLE_h93123e42_0[__Vinline__nba_comb__TOP__0___Vtableidx5];
        vlSelfRef.virtual_seg = (((QData)((IData)((3U 
                                                   & ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans) 
                                                      >> 6U)))) 
                                  << 0x00000026U) | 
                                 (((QData)((IData)(__Vinline__nba_comb__TOP__0_top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg4)) 
                                   << 0x0000001eU) 
                                  | (QData)((IData)(
                                                    ((0x30000000U 
                                                      & ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans) 
                                                         << 0x00000018U)) 
                                                     | (((IData)(__Vinline__nba_comb__TOP__0_top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg3) 
                                                         << 0x00000014U) 
                                                        | ((0x000c0000U 
                                                            & ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans) 
                                                               << 0x00000010U)) 
                                                           | (((IData)(__Vinline__nba_comb__TOP__0_top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg2) 
                                                               << 0x0000000aU) 
                                                              | ((0x00000300U 
                                                                  & ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans) 
                                                                     << 8U)) 
                                                                 | __Vinline__nba_comb__TOP__0_top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg1)))))))));
    }
    if ((3ULL & vlSelfRef.__VnbaTriggered[0U])) {
        Vtop___024root___nba_comb__TOP__1(vlSelf);
    }
    if ((5ULL & vlSelfRef.__VnbaTriggered[0U])) {
        Vtop___024root___nba_comb__TOP__2(vlSelf);
    }
    if ((1ULL & vlSelfRef.__VnbaTriggered[0U])) {
        vlSelfRef.top__DOT__student_top_inst__DOT__safe_cpu_rst 
            = vlSelfRef.top__DOT__student_top_inst__DOT__rst_sync_d1;
        vlSelfRef.top__DOT__student_top_inst__DOT__rst_sync_d1 = 0U;
    }
}

void Vtop___024root___trigger_orInto__act(VlUnpacked<QData/*63:0*/, 1> &out, const VlUnpacked<QData/*63:0*/, 1> &in) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___trigger_orInto__act\n"); );
    // Locals
    IData/*31:0*/ n;
    // Body
    n = 0U;
    do {
        out[n] = (out[n] | in[n]);
        n = ((IData)(1U) + n);
    } while ((1U > n));
}

bool Vtop___024root___eval_phase__act(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_phase__act\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    Vtop___024root___eval_triggers__act(vlSelf);
    Vtop___024root___trigger_orInto__act(vlSelfRef.__VnbaTriggered, vlSelfRef.__VactTriggered);
    return (0U);
}

void Vtop___024root___trigger_clear__act(VlUnpacked<QData/*63:0*/, 1> &out) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___trigger_clear__act\n"); );
    // Locals
    IData/*31:0*/ n;
    // Body
    n = 0U;
    do {
        out[n] = 0ULL;
        n = ((IData)(1U) + n);
    } while ((1U > n));
}

bool Vtop___024root___eval_phase__nba(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_phase__nba\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*0:0*/ __VnbaExecute;
    // Body
    __VnbaExecute = Vtop___024root___trigger_anySet__act(vlSelfRef.__VnbaTriggered);
    if (__VnbaExecute) {
        Vtop___024root___eval_nba(vlSelf);
        Vtop___024root___trigger_clear__act(vlSelfRef.__VnbaTriggered);
    }
    return (__VnbaExecute);
}

void Vtop___024root___eval(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    IData/*31:0*/ __VnbaIterCount;
    // Body
    __VnbaIterCount = 0U;
    do {
        if (VL_UNLIKELY(((0x00000064U < __VnbaIterCount)))) {
#ifdef VL_DEBUG
            Vtop___024root___dump_triggers__act(vlSelfRef.__VnbaTriggered, "nba"s);
#endif
            VL_FATAL_MT("rtl/soc/top.sv", 23, "", "DIDNOTCONVERGE: NBA region did not converge after 100 tries");
        }
        __VnbaIterCount = ((IData)(1U) + __VnbaIterCount);
        vlSelfRef.__VactIterCount = 0U;
        do {
            if (VL_UNLIKELY(((0x00000064U < vlSelfRef.__VactIterCount)))) {
#ifdef VL_DEBUG
                Vtop___024root___dump_triggers__act(vlSelfRef.__VactTriggered, "act"s);
#endif
                VL_FATAL_MT("rtl/soc/top.sv", 23, "", "DIDNOTCONVERGE: Active region did not converge after 100 tries");
            }
            vlSelfRef.__VactIterCount = ((IData)(1U) 
                                         + vlSelfRef.__VactIterCount);
            vlSelfRef.__VactPhaseResult = Vtop___024root___eval_phase__act(vlSelf);
        } while (vlSelfRef.__VactPhaseResult);
        vlSelfRef.__VnbaPhaseResult = Vtop___024root___eval_phase__nba(vlSelf);
    } while (vlSelfRef.__VnbaPhaseResult);
}

#ifdef VL_DEBUG
void Vtop___024root___eval_debug_assertions(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_debug_assertions\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if (VL_UNLIKELY(((vlSelfRef.i_sys_clk_p & 0xfeU)))) {
        Verilated::overWidthError("i_sys_clk_p");
    }
    if (VL_UNLIKELY(((vlSelfRef.i_sys_clk_n & 0xfeU)))) {
        Verilated::overWidthError("i_sys_clk_n");
    }
    if (VL_UNLIKELY(((vlSelfRef.i_uart_rx & 0xfeU)))) {
        Verilated::overWidthError("i_uart_rx");
    }
}
#endif  // VL_DEBUG
