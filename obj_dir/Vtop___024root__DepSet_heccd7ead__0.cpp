// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vtop.h for the primary calling header

#include "verilated.h"

#include "Vtop___024root.h"

VL_INLINE_OPT void Vtop___024root___act_sequent__TOP__0(Vtop___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___act_sequent__TOP__0\n"); );
    // Init
    CData/*3:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__stall_ctrl;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__stall_ctrl = 0;
    CData/*2:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__base_flush;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__base_flush = 0;
    VlWide<9>/*287:0*/ __Vtemp_h0d33078b__0;
    // Body
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__reg_rdata1 
        = ((0U == (0x1fU & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[5U] 
                            >> 0xaU))) ? 0U : ((((0x1fU 
                                                  & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[3U]) 
                                                 == 
                                                 (0x1fU 
                                                  & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[5U] 
                                                     >> 0xaU))) 
                                                & (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__we))
                                                ? vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__wb_rd_wdata
                                                : vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf
                                               [(0x1fU 
                                                 & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[5U] 
                                                    >> 0xaU))]));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__reg_rdata2 
        = ((0U == (0x1fU & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[5U] 
                            >> 5U))) ? 0U : ((((0x1fU 
                                                & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[3U]) 
                                               == (0x1fU 
                                                   & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[5U] 
                                                      >> 5U))) 
                                              & (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__we))
                                              ? vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__wb_rd_wdata
                                              : vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf
                                             [(0x1fU 
                                               & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[5U] 
                                                  >> 5U))]));
    __Vtemp_h0d33078b__0[2U] = (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[2U] 
                                + ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[6U] 
                                    << 0x11U) | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[5U] 
                                                 >> 0xfU)));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[0U] 
        = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[0U];
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[1U] 
        = ((IData)(4U) + vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[2U]);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[2U] 
        = __Vtemp_h0d33078b__0[2U];
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[3U] 
        = (IData)((((QData)((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__reg_rdata1)) 
                    << 0x20U) | (QData)((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__reg_rdata2))));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[4U] 
        = (IData)(((((QData)((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__reg_rdata1)) 
                     << 0x20U) | (QData)((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__reg_rdata2))) 
                   >> 0x20U));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[5U] 
        = ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_imm_gen__imm_o 
            << 0xfU) | ((0x7c00U & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                    >> 5U)) | ((0x3e0U 
                                                & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                   >> 0xfU)) 
                                               | (0x1fU 
                                                  & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                     >> 7U)))));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[6U] 
        = ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_imm_gen__imm_o 
            >> 0x11U) | ((IData)((((QData)((IData)(
                                                   vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[2U])) 
                                   << 0x20U) | (QData)((IData)(
                                                               vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])))) 
                         << 0xfU));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[7U] 
        = (((IData)((((QData)((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[2U])) 
                      << 0x20U) | (QData)((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])))) 
            >> 0x11U) | ((IData)(((((QData)((IData)(
                                                    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[2U])) 
                                    << 0x20U) | (QData)((IData)(
                                                                vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U]))) 
                                  >> 0x20U)) << 0xfU));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[8U] 
        = ((IData)(((((QData)((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[2U])) 
                      << 0x20U) | (QData)((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U]))) 
                    >> 0x20U)) >> 0x11U);
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__base_flush = 0U;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__stall_ctrl = 0U;
    if ((((((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_valid) 
            & (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_valid)) 
           & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl 
              >> 0x14U)) & (0U != (0x1fU & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U]))) 
         & (((0x1fU & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U]) 
             == (0x1fU & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[5U] 
                          >> 0xaU))) | ((0x1fU & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U]) 
                                        == (0x1fU & 
                                            (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[5U] 
                                             >> 5U)))))) {
        top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__base_flush 
            = (2U | (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__base_flush));
        top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__stall_ctrl 
            = (0xcU | (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__stall_ctrl));
    }
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_hold 
        = ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w) 
           | ((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__stall_ctrl) 
              >> 3U));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_hold 
        = ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w) 
           | (0xcU == (0xcU & (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__stall_ctrl))));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_hold 
        = ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w) 
           | (0xaU == (0xaU & (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__stall_ctrl))));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_flush 
        = (1U & ((~ (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w)) 
                 & ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mispredict)
                     ? ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__jump_flush) 
                        >> 2U) : (((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__stall_ctrl) 
                                   >> 3U) & ((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__base_flush) 
                                             >> 2U)))));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_flush 
        = (1U & ((~ (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w)) 
                 & ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mispredict)
                     ? ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__jump_flush) 
                        >> 1U) : (((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__stall_ctrl) 
                                   >> 3U) & ((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__base_flush) 
                                             >> 1U)))));
}

void Vtop___024root___eval_act(Vtop___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_act\n"); );
    // Body
    if (vlSelf->__VactTriggered.at(0U)) {
        Vtop___024root___act_sequent__TOP__0(vlSelf);
    }
}

VL_INLINE_OPT void Vtop___024root___nba_sequent__TOP__0(Vtop___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___nba_sequent__TOP__0\n"); );
    // Init
    CData/*0:0*/ __Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v0;
    __Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v0 = 0;
    CData/*5:0*/ __Vdlyvdim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v64;
    __Vdlyvdim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v64 = 0;
    CData/*0:0*/ __Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v64;
    __Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v64 = 0;
    CData/*0:0*/ __Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v0;
    __Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v0 = 0;
    CData/*5:0*/ __Vdlyvdim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64;
    __Vdlyvdim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64 = 0;
    CData/*1:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64 = 0;
    CData/*0:0*/ __Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64;
    __Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64 = 0;
    IData/*31:0*/ __Vilp;
    // Body
    vlSelf->__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cycle_cnt 
        = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__cycle_cnt;
    vlSelf->__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_pc_reg__DOT__rst_done 
        = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_pc_reg__DOT__rst_done;
    __Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v0 = 0U;
    __Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v64 = 0U;
    __Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v0 = 0U;
    __Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64 = 0U;
    vlSelf->__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_cnt 
        = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_cnt;
    vlSelf->__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_miss 
        = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_miss;
    vlSelf->__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_cnt 
        = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_cnt;
    if (vlSelf->top__DOT__student_top_inst__DOT__safe_cpu_rst) {
        vlSelf->__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cycle_cnt = 0U;
        __Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v0 = 1U;
        __Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v0 = 1U;
        vlSelf->__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_cnt = 0U;
        vlSelf->__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_miss = 0U;
        vlSelf->__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_cnt = 0U;
    } else {
        vlSelf->__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cycle_cnt 
            = ((IData)(1U) + vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__cycle_cnt);
        if (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT____Vcellinp__u_bp__mem_is_branch_i) {
            __Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v64 = 1U;
            __Vdlyvdim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v64 
                = (0x3fU & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                            >> 8U));
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64 
                = ((2U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state
                    [(0x3fU & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                               >> 8U))]) ? ((1U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state
                                             [(0x3fU 
                                               & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                                                  >> 8U))])
                                             ? ((1U 
                                                 & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[1U])
                                                 ? 3U
                                                 : 2U)
                                             : ((1U 
                                                 & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[1U])
                                                 ? 3U
                                                 : 1U))
                    : ((1U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state
                        [(0x3fU & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                                   >> 8U))]) ? ((1U 
                                                 & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[1U])
                                                 ? 2U
                                                 : 0U)
                        : ((1U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[1U])
                            ? 1U : 0U)));
            __Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64 = 1U;
            __Vdlyvdim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64 
                = (0x3fU & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                            >> 8U));
        }
        if (((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_valid) 
             & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl 
                >> 0x12U))) {
            vlSelf->__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_cnt 
                = ((IData)(1U) + vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_cnt);
            if (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mispredict) {
                vlSelf->__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_miss 
                    = ((IData)(1U) + vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_miss);
            }
        }
        if (((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_valid) 
             & (~ (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w)))) {
            vlSelf->__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_cnt 
                = ((IData)(1U) + vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_cnt);
        }
    }
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__mem_wait_q 
        = ((~ (IData)(vlSelf->top__DOT__student_top_inst__DOT__safe_cpu_rst)) 
           & (((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                >> 0x11U) & (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_valid)) 
              & (~ (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__mem_wait_q))));
    if (__Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v0) {
        __Vilp = 0U;
        while ((__Vilp <= 0x3fU)) {
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid[__Vilp] = 0U;
            __Vilp = ((IData)(1U) + __Vilp);
        }
    }
    if (__Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v64) {
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid[__Vdlyvdim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v64] = 1U;
    }
    if (__Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v0) {
        __Vilp = 0U;
        while ((__Vilp <= 0x3fU)) {
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state[__Vilp] = 1U;
            __Vilp = ((IData)(1U) + __Vilp);
        }
    }
    if (__Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64) {
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state[__Vdlyvdim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64;
    }
}

VL_INLINE_OPT void Vtop___024root___nba_sequent__TOP__1(Vtop___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___nba_sequent__TOP__1\n"); );
    // Init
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
    CData/*7:0*/ __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v0;
    __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v0 = 0;
    CData/*0:0*/ __Vdlyvset__top__DOT__twin_controller_inst__DOT__status_buffer__v0;
    __Vdlyvset__top__DOT__twin_controller_inst__DOT__status_buffer__v0 = 0;
    CData/*7:0*/ __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v1;
    __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v1 = 0;
    CData/*7:0*/ __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v2;
    __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v2 = 0;
    CData/*7:0*/ __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v3;
    __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v3 = 0;
    CData/*7:0*/ __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v4;
    __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v4 = 0;
    CData/*7:0*/ __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v5;
    __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v5 = 0;
    CData/*7:0*/ __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v6;
    __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v6 = 0;
    CData/*7:0*/ __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v7;
    __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v7 = 0;
    CData/*7:0*/ __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v8;
    __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v8 = 0;
    CData/*7:0*/ __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v9;
    __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v9 = 0;
    CData/*7:0*/ __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v10;
    __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v10 = 0;
    CData/*7:0*/ __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v11;
    __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v11 = 0;
    CData/*7:0*/ __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v12;
    __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v12 = 0;
    CData/*7:0*/ __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v13;
    __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v13 = 0;
    CData/*7:0*/ __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v14;
    __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v14 = 0;
    CData/*7:0*/ __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v15;
    __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v15 = 0;
    CData/*7:0*/ __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v16;
    __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v16 = 0;
    CData/*7:0*/ __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v17;
    __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v17 = 0;
    CData/*0:0*/ __Vdlyvset__top__DOT__twin_controller_inst__DOT__status_buffer__v18;
    __Vdlyvset__top__DOT__twin_controller_inst__DOT__status_buffer__v18 = 0;
    // Body
    __Vdly__top__DOT__uart_inst__DOT__tx_bit_cnt = vlSelf->top__DOT__uart_inst__DOT__tx_bit_cnt;
    __Vdly__top__DOT__uart_inst__DOT__tx_cnt = vlSelf->top__DOT__uart_inst__DOT__tx_cnt;
    __Vdly__top__DOT__uart_inst__DOT__tx_state = vlSelf->top__DOT__uart_inst__DOT__tx_state;
    __Vdly__top__DOT__uart_inst__DOT__tx_shift = vlSelf->top__DOT__uart_inst__DOT__tx_shift;
    __Vdly__top__DOT__uart_inst__DOT__rx_shift = vlSelf->top__DOT__uart_inst__DOT__rx_shift;
    __Vdly__top__DOT__uart_inst__DOT__rx_bit_cnt = vlSelf->top__DOT__uart_inst__DOT__rx_bit_cnt;
    __Vdly__top__DOT__uart_inst__DOT__rx_cnt = vlSelf->top__DOT__uart_inst__DOT__rx_cnt;
    __Vdly__top__DOT__uart_inst__DOT__rx_state = vlSelf->top__DOT__uart_inst__DOT__rx_state;
    __Vdly__top__DOT__uart_inst__DOT__rx_ready_cnt 
        = vlSelf->top__DOT__uart_inst__DOT__rx_ready_cnt;
    __Vdly__top__DOT__rx_ready = vlSelf->top__DOT__rx_ready;
    __Vdlyvset__top__DOT__twin_controller_inst__DOT__status_buffer__v0 = 0U;
    __Vdlyvset__top__DOT__twin_controller_inst__DOT__status_buffer__v18 = 0U;
    if (vlSelf->top__DOT__w_clk_rst) {
        vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__count 
            = (0x1fU & ((IData)(1U) + (IData)(vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__count)));
        if (vlSelf->top__DOT__twin_controller_inst__DOT__current_state) {
            if ((((IData)(vlSelf->top__DOT__twin_controller_inst__DOT__current_state) 
                  & (IData)(vlSelf->top__DOT__tx_start)) 
                 & (~ (IData)(vlSelf->top__DOT__twin_controller_inst__DOT__tx_start_d)))) {
                vlSelf->top__DOT__twin_controller_inst__DOT__send_cnt 
                    = (0x1fU & ((IData)(1U) + (IData)(vlSelf->top__DOT__twin_controller_inst__DOT__send_cnt)));
            }
        } else {
            vlSelf->top__DOT__twin_controller_inst__DOT__send_cnt = 0U;
        }
        if (vlSelf->top__DOT__uart_inst__DOT__rx_ready_pulse) {
            __Vdly__top__DOT__rx_ready = 1U;
            __Vdly__top__DOT__uart_inst__DOT__rx_ready_cnt = 0U;
        } else if (vlSelf->top__DOT__rx_ready) {
            if ((0x1457U > (IData)(vlSelf->top__DOT__uart_inst__DOT__rx_ready_cnt))) {
                __Vdly__top__DOT__uart_inst__DOT__rx_ready_cnt 
                    = (0xffffU & ((IData)(1U) + (IData)(vlSelf->top__DOT__uart_inst__DOT__rx_ready_cnt)));
            } else {
                __Vdly__top__DOT__rx_ready = 0U;
            }
        }
        if ((((IData)(vlSelf->top__DOT__rx_ready) & 
              (0x80U == (IData)(vlSelf->top__DOT__rx_data))) 
             & (~ (IData)(vlSelf->top__DOT__twin_controller_inst__DOT__current_state)))) {
            __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v0 
                = (0xffU & (IData)(vlSelf->virtual_seg));
            __Vdlyvset__top__DOT__twin_controller_inst__DOT__status_buffer__v0 = 1U;
            __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v1 
                = (0xffU & (IData)((vlSelf->virtual_seg 
                                    >> 8U)));
            __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v2 
                = (0xffU & (IData)((vlSelf->virtual_seg 
                                    >> 0x10U)));
            __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v3 
                = (0xffU & (IData)((vlSelf->virtual_seg 
                                    >> 0x18U)));
            __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v4 
                = (0xffU & (IData)((vlSelf->virtual_seg 
                                    >> 0x20U)));
            __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v5 
                = vlSelf->top__DOT__virtual_key;
            __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v6 
                = (0xffU & (IData)(vlSelf->top__DOT__virtual_sw));
            __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v7 
                = (0xffU & (IData)((vlSelf->top__DOT__virtual_sw 
                                    >> 8U)));
            __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v8 
                = (0xffU & (IData)((vlSelf->top__DOT__virtual_sw 
                                    >> 0x10U)));
            __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v9 
                = (0xffU & (IData)((vlSelf->top__DOT__virtual_sw 
                                    >> 0x18U)));
            __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v10 
                = (0xffU & (IData)((vlSelf->top__DOT__virtual_sw 
                                    >> 0x20U)));
            __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v11 
                = (0xffU & (IData)((vlSelf->top__DOT__virtual_sw 
                                    >> 0x28U)));
            __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v12 
                = (0xffU & (IData)((vlSelf->top__DOT__virtual_sw 
                                    >> 0x30U)));
            __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v13 
                = (0xffU & (IData)((vlSelf->top__DOT__virtual_sw 
                                    >> 0x38U)));
            __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v14 
                = (0xffU & vlSelf->virtual_led);
            __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v15 
                = (0xffU & (vlSelf->virtual_led >> 8U));
            __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v16 
                = (0xffU & (vlSelf->virtual_led >> 0x10U));
            __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v17 
                = (vlSelf->virtual_led >> 0x18U);
        }
        if ((0U == (IData)(vlSelf->top__DOT__uart_inst__DOT__tx_state))) {
            vlSelf->top__DOT__tx_busy = 0U;
            if (vlSelf->top__DOT__tx_start) {
                __Vdly__top__DOT__uart_inst__DOT__tx_shift 
                    = (0x200U | ((IData)(vlSelf->top__DOT__tx_data) 
                                 << 1U));
                __Vdly__top__DOT__uart_inst__DOT__tx_state = 1U;
                __Vdly__top__DOT__uart_inst__DOT__tx_cnt = 0U;
                __Vdly__top__DOT__uart_inst__DOT__tx_bit_cnt = 0U;
                vlSelf->top__DOT__tx_busy = 1U;
            }
        } else if ((1U == (IData)(vlSelf->top__DOT__uart_inst__DOT__tx_state))) {
            if ((0x1457U == (IData)(vlSelf->top__DOT__uart_inst__DOT__tx_cnt))) {
                __Vdly__top__DOT__uart_inst__DOT__tx_cnt = 0U;
                vlSelf->o_uart_tx = (1U & (IData)(vlSelf->top__DOT__uart_inst__DOT__tx_shift));
                if ((9U == (IData)(vlSelf->top__DOT__uart_inst__DOT__tx_bit_cnt))) {
                    __Vdly__top__DOT__uart_inst__DOT__tx_state = 0U;
                } else {
                    __Vdly__top__DOT__uart_inst__DOT__tx_bit_cnt 
                        = (0xfU & ((IData)(1U) + (IData)(vlSelf->top__DOT__uart_inst__DOT__tx_bit_cnt)));
                }
                __Vdly__top__DOT__uart_inst__DOT__tx_shift 
                    = (0x200U | (0x1ffU & ((IData)(vlSelf->top__DOT__uart_inst__DOT__tx_shift) 
                                           >> 1U)));
            } else {
                __Vdly__top__DOT__uart_inst__DOT__tx_cnt 
                    = (0x1fffU & ((IData)(1U) + (IData)(vlSelf->top__DOT__uart_inst__DOT__tx_cnt)));
            }
        }
        if ((((IData)(vlSelf->top__DOT__rx_ready) & 
              (0x80U != (IData)(vlSelf->top__DOT__rx_data))) 
             & (0U != (IData)(vlSelf->top__DOT__rx_data)))) {
            if ((0x40U < (0x7fU & (IData)(vlSelf->top__DOT__rx_data)))) {
                if ((0x48U >= (0x7fU & (IData)(vlSelf->top__DOT__rx_data)))) {
                    vlSelf->top__DOT__virtual_key = 
                        (((~ ((IData)(1U) << (7U & 
                                              ((0x7fU 
                                                & (IData)(vlSelf->top__DOT__rx_data)) 
                                               - (IData)(1U))))) 
                          & (IData)(vlSelf->top__DOT__virtual_key)) 
                         | (0xffU & ((1U & ((IData)(vlSelf->top__DOT__rx_data) 
                                            >> 7U)) 
                                     << (7U & ((0x7fU 
                                                & (IData)(vlSelf->top__DOT__rx_data)) 
                                               - (IData)(1U))))));
                }
            }
            if ((0x40U >= (0x7fU & (IData)(vlSelf->top__DOT__rx_data)))) {
                vlSelf->top__DOT__virtual_sw = (((~ 
                                                  (1ULL 
                                                   << 
                                                   (0x3fU 
                                                    & ((0x7fU 
                                                        & (IData)(vlSelf->top__DOT__rx_data)) 
                                                       - (IData)(1U))))) 
                                                 & vlSelf->top__DOT__virtual_sw) 
                                                | ((QData)((IData)(
                                                                   (1U 
                                                                    & ((IData)(vlSelf->top__DOT__rx_data) 
                                                                       >> 7U)))) 
                                                   << 
                                                   (0x3fU 
                                                    & ((0x7fU 
                                                        & (IData)(vlSelf->top__DOT__rx_data)) 
                                                       - (IData)(1U)))));
            }
        }
        vlSelf->top__DOT__tx_data = vlSelf->top__DOT__twin_controller_inst__DOT__tx_data_next;
        vlSelf->top__DOT__uart_inst__DOT__rx_ready_pulse = 0U;
        if ((0U == (IData)(vlSelf->top__DOT__uart_inst__DOT__rx_state))) {
            if (((~ (IData)(vlSelf->top__DOT__uart_inst__DOT__rx_d1)) 
                 & (IData)(vlSelf->top__DOT__uart_inst__DOT__rx_d2))) {
                __Vdly__top__DOT__uart_inst__DOT__rx_state = 1U;
                __Vdly__top__DOT__uart_inst__DOT__rx_cnt = 0xa2cU;
                __Vdly__top__DOT__uart_inst__DOT__rx_bit_cnt = 0U;
            }
        } else if ((1U == (IData)(vlSelf->top__DOT__uart_inst__DOT__rx_state))) {
            if ((0x1457U == (IData)(vlSelf->top__DOT__uart_inst__DOT__rx_cnt))) {
                __Vdly__top__DOT__uart_inst__DOT__rx_cnt = 0U;
                __Vdly__top__DOT__uart_inst__DOT__rx_state = 2U;
            } else {
                __Vdly__top__DOT__uart_inst__DOT__rx_cnt 
                    = (0x1fffU & ((IData)(1U) + (IData)(vlSelf->top__DOT__uart_inst__DOT__rx_cnt)));
            }
        } else if ((2U == (IData)(vlSelf->top__DOT__uart_inst__DOT__rx_state))) {
            if ((0x1457U == (IData)(vlSelf->top__DOT__uart_inst__DOT__rx_cnt))) {
                __Vdly__top__DOT__uart_inst__DOT__rx_shift 
                    = (((IData)(vlSelf->top__DOT__uart_inst__DOT__rx_d2) 
                        << 7U) | (0x7fU & ((IData)(vlSelf->top__DOT__uart_inst__DOT__rx_shift) 
                                           >> 1U)));
                __Vdly__top__DOT__uart_inst__DOT__rx_cnt = 0U;
                if ((7U == (IData)(vlSelf->top__DOT__uart_inst__DOT__rx_bit_cnt))) {
                    __Vdly__top__DOT__uart_inst__DOT__rx_state = 3U;
                } else {
                    __Vdly__top__DOT__uart_inst__DOT__rx_bit_cnt 
                        = (0xfU & ((IData)(1U) + (IData)(vlSelf->top__DOT__uart_inst__DOT__rx_bit_cnt)));
                }
            } else {
                __Vdly__top__DOT__uart_inst__DOT__rx_cnt 
                    = (0x1fffU & ((IData)(1U) + (IData)(vlSelf->top__DOT__uart_inst__DOT__rx_cnt)));
            }
        } else if ((3U == (IData)(vlSelf->top__DOT__uart_inst__DOT__rx_state))) {
            if ((0x1457U == (IData)(vlSelf->top__DOT__uart_inst__DOT__rx_cnt))) {
                __Vdly__top__DOT__uart_inst__DOT__rx_cnt = 0U;
                __Vdly__top__DOT__uart_inst__DOT__rx_state = 0U;
                vlSelf->top__DOT__rx_data = vlSelf->top__DOT__uart_inst__DOT__rx_shift;
                vlSelf->top__DOT__uart_inst__DOT__rx_ready_pulse = 1U;
            } else {
                __Vdly__top__DOT__uart_inst__DOT__rx_cnt 
                    = (0x1fffU & ((IData)(1U) + (IData)(vlSelf->top__DOT__uart_inst__DOT__rx_cnt)));
            }
        } else {
            __Vdly__top__DOT__uart_inst__DOT__rx_state = 0U;
        }
    } else {
        vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__count = 0U;
        vlSelf->top__DOT__twin_controller_inst__DOT__send_cnt = 0U;
        __Vdly__top__DOT__rx_ready = 0U;
        __Vdly__top__DOT__uart_inst__DOT__rx_ready_cnt = 0U;
        __Vdlyvset__top__DOT__twin_controller_inst__DOT__status_buffer__v18 = 1U;
        __Vdly__top__DOT__uart_inst__DOT__tx_state = 0U;
        vlSelf->top__DOT__tx_busy = 0U;
        __Vdly__top__DOT__uart_inst__DOT__tx_cnt = 0U;
        __Vdly__top__DOT__uart_inst__DOT__tx_bit_cnt = 0U;
        __Vdly__top__DOT__uart_inst__DOT__tx_shift = 0x3ffU;
        vlSelf->o_uart_tx = 1U;
        vlSelf->top__DOT__virtual_key = 0U;
        vlSelf->top__DOT__virtual_sw = 0ULL;
        vlSelf->top__DOT__tx_data = 0U;
        __Vdly__top__DOT__uart_inst__DOT__rx_shift = 0U;
        __Vdly__top__DOT__uart_inst__DOT__rx_state = 0U;
        __Vdly__top__DOT__uart_inst__DOT__rx_cnt = 0U;
        __Vdly__top__DOT__uart_inst__DOT__rx_bit_cnt = 0U;
        vlSelf->top__DOT__rx_data = 0U;
        vlSelf->top__DOT__uart_inst__DOT__rx_ready_pulse = 0U;
    }
    vlSelf->top__DOT__uart_inst__DOT__rx_ready_cnt 
        = __Vdly__top__DOT__uart_inst__DOT__rx_ready_cnt;
    if (__Vdlyvset__top__DOT__twin_controller_inst__DOT__status_buffer__v0) {
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[0U] 
            = __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v0;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[1U] 
            = __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v1;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[2U] 
            = __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v2;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[3U] 
            = __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v3;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[4U] 
            = __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v4;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[5U] 
            = __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v5;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[6U] 
            = __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v6;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[7U] 
            = __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v7;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[8U] 
            = __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v8;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[9U] 
            = __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v9;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[0xaU] 
            = __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v10;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[0xbU] 
            = __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v11;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[0xcU] 
            = __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v12;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[0xdU] 
            = __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v13;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[0xeU] 
            = __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v14;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[0xfU] 
            = __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v15;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[0x10U] 
            = __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v16;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[0x11U] 
            = __Vdlyvval__top__DOT__twin_controller_inst__DOT__status_buffer__v17;
    }
    if (__Vdlyvset__top__DOT__twin_controller_inst__DOT__status_buffer__v18) {
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[0U] = 0U;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[1U] = 0U;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[2U] = 0U;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[3U] = 0U;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[4U] = 0U;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[5U] = 0U;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[6U] = 0U;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[7U] = 0U;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[8U] = 0U;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[9U] = 0U;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[0xaU] = 0U;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[0xbU] = 0U;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[0xcU] = 0U;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[0xdU] = 0U;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[0xeU] = 0U;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[0xfU] = 0U;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[0x10U] = 0U;
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[0x11U] = 0U;
    }
    vlSelf->top__DOT__uart_inst__DOT__tx_shift = __Vdly__top__DOT__uart_inst__DOT__tx_shift;
    vlSelf->top__DOT__uart_inst__DOT__tx_state = __Vdly__top__DOT__uart_inst__DOT__tx_state;
    vlSelf->top__DOT__uart_inst__DOT__tx_cnt = __Vdly__top__DOT__uart_inst__DOT__tx_cnt;
    vlSelf->top__DOT__uart_inst__DOT__tx_bit_cnt = __Vdly__top__DOT__uart_inst__DOT__tx_bit_cnt;
    if ((0x10U & (IData)(vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__count))) {
        if ((0x10U & (IData)(vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__count))) {
            vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans = 0x55U;
        }
    } else {
        vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans = 0xaaU;
    }
    vlSelf->top__DOT__twin_controller_inst__DOT__tx_start_d 
        = ((IData)(vlSelf->top__DOT__w_clk_rst) & (IData)(vlSelf->top__DOT__tx_start));
    vlSelf->top__DOT__twin_controller_inst__DOT__current_state 
        = ((IData)(vlSelf->top__DOT__w_clk_rst) & (IData)(vlSelf->top__DOT__twin_controller_inst__DOT__next_state));
    vlSelf->top__DOT__rx_ready = __Vdly__top__DOT__rx_ready;
    vlSelf->top__DOT__tx_start = ((IData)(vlSelf->top__DOT__w_clk_rst) 
                                  & (IData)(vlSelf->top__DOT__twin_controller_inst__DOT__tx_start_next));
    vlSelf->top__DOT__twin_controller_inst__DOT__tx_data_next 
        = vlSelf->top__DOT__tx_data;
    vlSelf->top__DOT__uart_inst__DOT__rx_state = __Vdly__top__DOT__uart_inst__DOT__rx_state;
    vlSelf->top__DOT__uart_inst__DOT__rx_cnt = __Vdly__top__DOT__uart_inst__DOT__rx_cnt;
    vlSelf->top__DOT__uart_inst__DOT__rx_bit_cnt = __Vdly__top__DOT__uart_inst__DOT__rx_bit_cnt;
    vlSelf->top__DOT__uart_inst__DOT__rx_shift = __Vdly__top__DOT__uart_inst__DOT__rx_shift;
    vlSelf->top__DOT__twin_controller_inst__DOT__tx_start_next = 0U;
    if (vlSelf->top__DOT__twin_controller_inst__DOT__current_state) {
        vlSelf->top__DOT__twin_controller_inst__DOT__next_state = 1U;
        if (vlSelf->top__DOT__twin_controller_inst__DOT__current_state) {
            if ((1U & (~ (IData)(vlSelf->top__DOT__tx_busy)))) {
                vlSelf->top__DOT__twin_controller_inst__DOT__tx_data_next 
                    = ((0x11U >= (IData)(vlSelf->top__DOT__twin_controller_inst__DOT__send_cnt))
                        ? vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer
                       [vlSelf->top__DOT__twin_controller_inst__DOT__send_cnt]
                        : 0U);
                vlSelf->top__DOT__twin_controller_inst__DOT__tx_start_next = 1U;
                if ((0x11U == (IData)(vlSelf->top__DOT__twin_controller_inst__DOT__send_cnt))) {
                    vlSelf->top__DOT__twin_controller_inst__DOT__next_state = 0U;
                }
            }
        } else {
            vlSelf->top__DOT__twin_controller_inst__DOT__next_state = 0U;
        }
    } else {
        vlSelf->top__DOT__twin_controller_inst__DOT__next_state = 0U;
        if (vlSelf->top__DOT__rx_ready) {
            if ((0x80U == (IData)(vlSelf->top__DOT__rx_data))) {
                vlSelf->top__DOT__twin_controller_inst__DOT__tx_start_next = 0U;
                vlSelf->top__DOT__twin_controller_inst__DOT__next_state = 1U;
            } else {
                if (((0x48U >= (0x7fU & (IData)(vlSelf->top__DOT__rx_data))) 
                     & (1U <= (0x7fU & (IData)(vlSelf->top__DOT__rx_data))))) {
                    vlSelf->top__DOT__twin_controller_inst__DOT__tx_start_next = 0U;
                }
                vlSelf->top__DOT__twin_controller_inst__DOT__next_state = 0U;
            }
        }
    }
    vlSelf->top__DOT__uart_inst__DOT__rx_d2 = (1U & 
                                               ((~ (IData)(vlSelf->top__DOT__w_clk_rst)) 
                                                | (IData)(vlSelf->top__DOT__uart_inst__DOT__rx_d1)));
    vlSelf->top__DOT__uart_inst__DOT__rx_d1 = (1U & 
                                               ((~ (IData)(vlSelf->top__DOT__w_clk_rst)) 
                                                | (IData)(vlSelf->top__DOT__uart_inst__DOT__rx_d0)));
    vlSelf->top__DOT__uart_inst__DOT__rx_d0 = (1U & 
                                               ((~ (IData)(vlSelf->top__DOT__w_clk_rst)) 
                                                | (IData)(vlSelf->i_uart_rx)));
}

VL_INLINE_OPT void Vtop___024root___nba_sequent__TOP__2(Vtop___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___nba_sequent__TOP__2\n"); );
    // Init
    IData/*31:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__fwd_rs1_val;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__fwd_rs1_val = 0;
    IData/*31:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__fwd_rs2_val;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__fwd_rs2_val = 0;
    IData/*31:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o = 0;
    IData/*31:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o = 0;
    IData/*31:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT____Vcellout__u_alu__alu_result;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT____Vcellout__u_alu__alu_result = 0;
    CData/*3:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl = 0;
    CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__ex_mem_jal_forward;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__ex_mem_jal_forward = 0;
    IData/*31:0*/ __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray;
    __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v0;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v0 = 0;
    CData/*0:0*/ __Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v0;
    __Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v0 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v0;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v0 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v1;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v1 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v1;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v1 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v2;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v2 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v2;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v2 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v3;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v3 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v3;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v3 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v4;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v4 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v4;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v4 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v5;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v5 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v5;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v5 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v6;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v6 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v6;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v6 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v7;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v7 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v7;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v7 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v8;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v8 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v8;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v8 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v9;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v9 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v9;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v9 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v10;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v10 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v10;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v10 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v11;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v11 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v11;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v11 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v12;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v12 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v12;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v12 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v13;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v13 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v13;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v13 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v14;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v14 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v14;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v14 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v15;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v15 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v15;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v15 = 0;
    CData/*4:0*/ __Vdlyvdim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0;
    __Vdlyvdim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0 = 0;
    CData/*0:0*/ __Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0;
    __Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0 = 0;
    CData/*5:0*/ __Vdlyvdim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0;
    __Vdlyvdim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0 = 0;
    CData/*7:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0 = 0;
    CData/*0:0*/ __Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0;
    __Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0 = 0;
    CData/*5:0*/ __Vdlyvdim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0;
    __Vdlyvdim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0 = 0;
    IData/*31:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0;
    __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0 = 0;
    CData/*0:0*/ __Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0;
    __Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0 = 0;
    SData/*15:0*/ __Vdlyvdim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0;
    __Vdlyvdim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0 = 0;
    CData/*4:0*/ __Vdlyvlsb__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0;
    __Vdlyvlsb__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0 = 0;
    CData/*7:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0;
    __Vdlyvval__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0 = 0;
    CData/*0:0*/ __Vdlyvset__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0;
    __Vdlyvset__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0 = 0;
    SData/*15:0*/ __Vdlyvdim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1;
    __Vdlyvdim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1 = 0;
    CData/*4:0*/ __Vdlyvlsb__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1;
    __Vdlyvlsb__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1 = 0;
    CData/*7:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1;
    __Vdlyvval__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1 = 0;
    CData/*0:0*/ __Vdlyvset__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1;
    __Vdlyvset__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1 = 0;
    SData/*15:0*/ __Vdlyvdim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2;
    __Vdlyvdim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2 = 0;
    CData/*4:0*/ __Vdlyvlsb__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2;
    __Vdlyvlsb__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2 = 0;
    CData/*7:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2;
    __Vdlyvval__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2 = 0;
    CData/*0:0*/ __Vdlyvset__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2;
    __Vdlyvset__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2 = 0;
    SData/*15:0*/ __Vdlyvdim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3;
    __Vdlyvdim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3 = 0;
    CData/*4:0*/ __Vdlyvlsb__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3;
    __Vdlyvlsb__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3 = 0;
    CData/*7:0*/ __Vdlyvval__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3;
    __Vdlyvval__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3 = 0;
    CData/*0:0*/ __Vdlyvset__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3;
    __Vdlyvset__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3 = 0;
    SData/*15:0*/ __Vdly__top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms;
    __Vdly__top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms = 0;
    IData/*31:0*/ __Vdly__top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin;
    __Vdly__top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin = 0;
    // Body
    __Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0 = 0U;
    __Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0 = 0U;
    __Vdly__top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms 
        = vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms;
    __Vdly__top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin 
        = vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin;
    __Vdlyvset__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0 = 0U;
    __Vdlyvset__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1 = 0U;
    __Vdlyvset__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2 = 0U;
    __Vdlyvset__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3 = 0U;
    __Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0 = 0U;
    __Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v0 = 0U;
    if (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT____Vcellinp__u_bp__mem_is_branch_i) {
        if ((1U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[1U])) {
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[0U];
            __Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0 = 1U;
            __Vdlyvdim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0 
                = (0x3fU & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                            >> 8U));
        }
        __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0 
            = (0xffU & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                        >> 0xeU));
        __Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0 = 1U;
        __Vdlyvdim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0 
            = (0x3fU & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                        >> 8U));
    }
    if ((1U & (IData)(vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__actual_wea))) {
        __Vdlyvval__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0 
            = (0xffU & vlSelf->top__DOT__student_top_inst__DOT__perip_wdata);
        __Vdlyvset__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0 = 1U;
        __Vdlyvlsb__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0 = 0U;
        __Vdlyvdim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0 
            = (0xffffU & ((0x20000000U & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                          << 0x1dU)) 
                          | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                             >> 3U)));
    }
    if ((2U & (IData)(vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__actual_wea))) {
        __Vdlyvval__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1 
            = (0xffU & (vlSelf->top__DOT__student_top_inst__DOT__perip_wdata 
                        >> 8U));
        __Vdlyvset__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1 = 1U;
        __Vdlyvlsb__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1 = 8U;
        __Vdlyvdim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1 
            = (0xffffU & ((0x20000000U & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                          << 0x1dU)) 
                          | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                             >> 3U)));
    }
    if ((4U & (IData)(vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__actual_wea))) {
        __Vdlyvval__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2 
            = (0xffU & (vlSelf->top__DOT__student_top_inst__DOT__perip_wdata 
                        >> 0x10U));
        __Vdlyvset__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2 = 1U;
        __Vdlyvlsb__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2 = 0x10U;
        __Vdlyvdim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2 
            = (0xffffU & ((0x20000000U & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                          << 0x1dU)) 
                          | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                             >> 3U)));
    }
    if ((8U & (IData)(vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__actual_wea))) {
        __Vdlyvval__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3 
            = (vlSelf->top__DOT__student_top_inst__DOT__perip_wdata 
               >> 0x18U);
        __Vdlyvset__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3 = 1U;
        __Vdlyvlsb__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3 = 0x18U;
        __Vdlyvdim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3 
            = (0xffffU & ((0x20000000U & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                          << 0x1dU)) 
                          | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                             >> 3U)));
    }
    if (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__we) {
        __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0 
            = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__wb_rd_wdata;
        __Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0 = 1U;
        __Vdlyvdim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0 
            = (0x1fU & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[3U]);
    }
    if (vlSelf->top__DOT__w_clk_rst) {
        __Vdly__top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms 
            = ((IData)(vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_enable_cnt_d2)
                ? ((0xc34fU == (IData)(vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms))
                    ? 0U : (0xffffU & ((IData)(1U) 
                                       + (IData)(vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms))))
                : 0U);
        __Vdly__top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin 
            = (((IData)(vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_enable_cnt_d2) 
                & (0xc34fU == (IData)(vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms)))
                ? ((IData)(1U) + vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin)
                : vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin);
    } else {
        __Vdly__top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms = 0U;
        __Vdly__top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin = 0U;
    }
    if ((1U & (~ (IData)(vlSelf->top__DOT__student_top_inst__DOT__safe_cpu_rst)))) {
        if (((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_valid) 
             & (~ (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w)))) {
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v0 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                [0xeU];
            __Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v0 = 1U;
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v0 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                [0xeU];
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v1 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                [0xdU];
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v1 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                [0xdU];
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v2 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                [0xcU];
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v2 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                [0xcU];
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v3 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                [0xbU];
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v3 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                [0xbU];
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v4 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                [0xaU];
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v4 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                [0xaU];
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v5 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                [9U];
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v5 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                [9U];
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v6 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                [8U];
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v6 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                [8U];
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v7 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                [7U];
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v7 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                [7U];
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v8 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                [6U];
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v8 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                [6U];
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v9 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                [5U];
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v9 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                [5U];
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v10 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                [4U];
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v10 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                [4U];
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v11 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                [3U];
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v11 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                [3U];
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v12 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                [2U];
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v12 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                [2U];
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v13 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                [1U];
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v13 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                [1U];
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v14 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                [0U];
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v14 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                [0U];
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v15 
                = ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                    << 0x1bU) | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[4U] 
                                 >> 5U));
            __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v15 
                = ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[4U] 
                    << 0x1bU) | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[3U] 
                                 >> 5U));
        }
        if (VL_UNLIKELY(((0x10000U <= ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                                        << 0x1bU) | 
                                       (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[4U] 
                                        >> 5U))) & 
                         (0x80000000U > ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                                          << 0x1bU) 
                                         | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[4U] 
                                            >> 5U)))))) {
            VL_WRITEF("\n\360\237\222\245 [FATAL ERROR] \346\212\223\345\210\260\345\205\203\345\207\266\357\274\201PC \350\267\221\351\243\236\345\225\246\357\274\201\n\360\237\222\245 \351\224\231\350\257\257 PC \345\200\274 = 0x%08x (\345\235\240\345\205\245\346\225\260\346\215\256\345\214\272/\345\240\206\346\240\210\345\214\272\357\274\201)\n========================================\n\360\237\223\274 \350\267\221\351\243\236\345\211\215\347\232\204 15 \346\255\245\346\255\273\344\272\241\345\275\225\345\203\217 (CCTV)\357\274\232\n   (\344\273\216\344\270\213\345\276\200\344\270\212\351\230\205\350\257\273\357\274\214\346\234\200\345\220\216\344\270\200\350\241\214\346\230\257\350\267\263\345\264\226\347\236\254\351\227\264)\n   [\345\200\222\346\225\260 15 \346\255\245] PC = 0x%08x | Inst = 0x%08x\n   [\345\200\222\346\225\260 14 \346\255\245] PC = 0x%08x | Inst = 0x%08x\n   [\345\200\222\346\225\260 13 \346\255\245] PC = 0x%08x | Inst = 0x%08x\n   [\345\200\222\346\225\260 12 \346\255\245] PC = 0x%08x | Inst = 0x%08x\n   [\345\200\222\346\225\260 11 \346\255\245] PC = 0x%08x | Inst = 0x%08x\n",
                      32,((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                           << 0x1bU) | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[4U] 
                                        >> 5U)),32,
                      vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                      [0xfU],32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                      [0xfU],32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                      [0xeU],32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                      [0xeU],32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                      [0xdU],32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                      [0xdU],32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                      [0xcU],32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                      [0xcU],32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                      [0xbU],32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                      [0xbU]);
            VL_WRITEF("   [\345\200\222\346\225\260 10 \346\255\245] PC = 0x%08x | Inst = 0x%08x\n   [\345\200\222\346\225\260  9 \346\255\245] PC = 0x%08x | Inst = 0x%08x\n   [\345\200\222\346\225\260  8 \346\255\245] PC = 0x%08x | Inst = 0x%08x\n   [\345\200\222\346\225\260  7 \346\255\245] PC = 0x%08x | Inst = 0x%08x\n   [\345\200\222\346\225\260  6 \346\255\245] PC = 0x%08x | Inst = 0x%08x\n   [\345\200\222\346\225\260  5 \346\255\245] PC = 0x%08x | Inst = 0x%08x\n   [\345\200\222\346\225\260  4 \346\255\245] PC = 0x%08x | Inst = 0x%08x\n   [\345\200\222\346\225\260  3 \346\255\245] PC = 0x%08x | Inst = 0x%08x\n   [\345\200\222\346\225\260  2 \346\255\245] PC = 0x%08x | Inst = 0x%08x\n   [\345\200\222\346\225\260  1 \346\255\245] PC = 0x%08x | Inst = 0x%08x\n",
                      32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                      [0xaU],32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                      [0xaU],32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                      [9U],32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                      [9U],32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                      [8U],32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                      [8U],32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                      [7U],32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                      [7U],32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                      [6U],32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                      [6U],32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                      [5U],32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                      [5U],32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                      [4U],32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                      [4U],32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                      [3U],32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                      [3U],32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                      [2U],32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                      [2U],32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                      [1U],32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                      [1U]);
            VL_WRITEF("   [\345\200\222\346\225\260  0 \346\255\245] PC = 0x%08x | Inst = 0x%08x\n========================================\n",
                      32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace
                      [0U],32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace
                      [0U]);
            VL_FINISH_MT("rtl/core_top/myCPU.sv", 424, "");
        }
        if (vlSelf->top__DOT__student_top_inst__DOT__perip_wen) {
            if (VL_UNLIKELY((0x8020U == (0xffffU & 
                                         ((0x8000U 
                                           & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                              << 0xfU)) 
                                          | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                             >> 0x11U)))))) {
                VL_WRITEF("\360\237\232\250 [IO WRITE] PC=0x%08x | Addr=0x%08x <- Data=0x%08x\n",
                          32,((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[8U] 
                               << 0x1aU) | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                                            >> 6U)),
                          32,(0xfffffffcU & ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                              << 0x1fU) 
                                             | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                                >> 1U))),
                          32,vlSelf->top__DOT__student_top_inst__DOT__perip_wdata);
            }
        }
        if (VL_UNLIKELY(((0U < vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_cnt) 
                         & (0U == VL_MODDIV_III(32, vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_cnt, (IData)(0x989680U)))))) {
            VL_WRITEF("\360\237\222\223 [Heartbeat] CPU \346\264\273\347\235\200\357\274\201\345\267\262\346\211\247\350\241\214 %0# \345\215\203\344\270\207\346\235\241\346\214\207\344\273\244, \345\275\223\345\211\215 PC=0x%08x\n",
                      32,VL_DIV_III(32, vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_cnt, (IData)(0x989680U)),
                      32,((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                           << 0x1bU) | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[4U] 
                                        >> 5U)));
        }
        if (VL_UNLIKELY((((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_valid) 
                          & ((0x100073U == ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[4U] 
                                             << 0x1bU) 
                                            | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[3U] 
                                               >> 5U))) 
                             | (0U == ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[4U] 
                                        << 0x1bU) | 
                                       (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[3U] 
                                        >> 5U))))) 
                         | ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_valid) 
                            & ((IData)((0U != (0x50000U 
                                               & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl))) 
                               & ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_actual_taken) 
                                  & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_actual_target 
                                     == ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[8U] 
                                          << 0x11U) 
                                         | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[7U] 
                                            >> 0xfU))))))))) {
            VL_WRITEF("\n========================================\n\360\237\217\201 \344\274\237\345\244\247\350\203\234\345\210\251\357\274\201Simulation Finished Naturally!\nPerformance Counters Summary:\nTotal Cycles     : %0#\nTotal Instructs  : %0#\n",
                      32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__cycle_cnt,
                      32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_cnt);
            if (VL_UNLIKELY((0U < vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__cycle_cnt))) {
                VL_WRITEF("IPC              : %f\n",
                          64,(VL_ITOR_D_I(32, vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_cnt) 
                              / VL_ITOR_D_I(32, vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__cycle_cnt)));
            }
            VL_WRITEF("----------------------------------------\nB-Type Branches  : %0#\nB-Type Misses    : %0#\n",
                      32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_cnt,
                      32,vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_miss);
            if (VL_UNLIKELY((0U < vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_cnt))) {
                VL_WRITEF("Prediction Rate  : %f %%\n",
                          64,(100.0 * (1.0 - (VL_ITOR_D_I(32, vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_miss) 
                                              / VL_ITOR_D_I(32, vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_cnt)))));
            }
            VL_WRITEF("========================================\n\n");
            VL_FINISH_MT("rtl/core_top/myCPU.sv", 456, "");
        }
    }
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_rdata 
        = vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram
        [(0xffffU & ((0x20000000U & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                     << 0x1dU)) | (
                                                   vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                                   >> 3U)))];
    if (__Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0) {
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target[__Vdlyvdim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0;
    }
    if (__Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0) {
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag[__Vdlyvdim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0;
    }
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms 
        = __Vdly__top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms;
    if (__Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0) {
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[__Vdlyvdim0__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf__v0;
    }
    if (__Vdlyvset__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v0) {
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[0xfU] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v0;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[0xeU] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v1;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[0xdU] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v2;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[0xcU] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v3;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[0xbU] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v4;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[0xaU] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v5;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[9U] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v6;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[8U] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v7;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[7U] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v8;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[6U] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v9;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[5U] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v10;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[4U] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v11;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[3U] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v12;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[2U] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v13;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[1U] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v14;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[0U] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace__v15;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[0xfU] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v0;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[0xeU] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v1;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[0xdU] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v2;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[0xcU] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v3;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[0xbU] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v4;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[0xaU] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v5;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[9U] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v6;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[8U] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v7;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[7U] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v8;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[6U] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v9;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[5U] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v10;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[4U] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v11;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[3U] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v12;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[2U] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v13;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[1U] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v14;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[0U] 
            = __Vdlyvval__top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace__v15;
    }
    if (__Vdlyvset__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0) {
        vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram[__Vdlyvdim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0] 
            = (((~ ((IData)(0xffU) << (IData)(__Vdlyvlsb__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0))) 
                & vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram
                [__Vdlyvdim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0]) 
               | (0xffffffffULL & ((IData)(__Vdlyvval__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0) 
                                   << (IData)(__Vdlyvlsb__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v0))));
    }
    if (__Vdlyvset__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1) {
        vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram[__Vdlyvdim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1] 
            = (((~ ((IData)(0xffU) << (IData)(__Vdlyvlsb__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1))) 
                & vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram
                [__Vdlyvdim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1]) 
               | (0xffffffffULL & ((IData)(__Vdlyvval__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1) 
                                   << (IData)(__Vdlyvlsb__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v1))));
    }
    if (__Vdlyvset__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2) {
        vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram[__Vdlyvdim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2] 
            = (((~ ((IData)(0xffU) << (IData)(__Vdlyvlsb__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2))) 
                & vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram
                [__Vdlyvdim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2]) 
               | (0xffffffffULL & ((IData)(__Vdlyvval__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2) 
                                   << (IData)(__Vdlyvlsb__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v2))));
    }
    if (__Vdlyvset__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3) {
        vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram[__Vdlyvdim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3] 
            = (((~ ((IData)(0xffU) << (IData)(__Vdlyvlsb__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3))) 
                & vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram
                [__Vdlyvdim0__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3]) 
               | (0xffffffffULL & ((IData)(__Vdlyvval__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3) 
                                   << (IData)(__Vdlyvlsb__top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram__v3))));
    }
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_enable_cnt_d2 
        = ((IData)(vlSelf->top__DOT__w_clk_rst) & (IData)(vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_enable_cnt_d1));
    if (vlSelf->top__DOT__student_top_inst__DOT__safe_cpu_rst) {
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_valid = 0U;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_valid = 0U;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_valid = 0U;
    } else {
        if (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_flush) {
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_valid = 0U;
        } else if ((1U & (~ (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w)))) {
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_valid 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_valid;
        }
        if ((1U & (~ (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_hold)))) {
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_valid 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_valid;
        }
        if (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_flush) {
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_valid = 0U;
        } else if ((1U & (~ (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_hold)))) {
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_valid 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_valid;
        }
    }
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_gray_cpu_d2 
        = ((IData)(vlSelf->top__DOT__w_clk_rst) ? vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_gray_cpu_d1
            : 0U);
    __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray 
        = vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_gray_cpu_d2;
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0x7fffffffU & vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x80000000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray));
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xbfffffffU & vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x40000000U & ((0x40000000U & (vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xc0000000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xdfffffffU & vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x20000000U & ((0x60000000U & (vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xe0000000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xefffffffU & vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x10000000U & ((0x70000000U & (vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xf0000000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xf7ffffffU & vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x8000000U & ((0x78000000U & (vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                            >> 1U)) 
                            ^ (0xf8000000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfbffffffU & vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x4000000U & ((0x7c000000U & (vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                            >> 1U)) 
                            ^ (0xfc000000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfdffffffU & vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x2000000U & ((0x7e000000U & (vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                            >> 1U)) 
                            ^ (0xfe000000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfeffffffU & vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x1000000U & ((0x7f000000U & (vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                            >> 1U)) 
                            ^ (0xff000000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xff7fffffU & vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x800000U & ((0x7f800000U & (vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                           >> 1U)) 
                           ^ (0xff800000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffbfffffU & vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x400000U & ((0x7fc00000U & (vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                           >> 1U)) 
                           ^ (0xffc00000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffdfffffU & vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x200000U & ((0x7fe00000U & (vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                           >> 1U)) 
                           ^ (0xffe00000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffefffffU & vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x100000U & ((0x7ff00000U & (vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                           >> 1U)) 
                           ^ (0xfff00000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfff7ffffU & vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x80000U & ((0x7ff80000U & (vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                          >> 1U)) ^ 
                          (0xfff80000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffbffffU & vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x40000U & ((0x7ffc0000U & (vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                          >> 1U)) ^ 
                          (0xfffc0000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffdffffU & vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x20000U & ((0x7ffe0000U & (vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                          >> 1U)) ^ 
                          (0xfffe0000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffeffffU & vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x10000U & ((0x7fff0000U & (vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                          >> 1U)) ^ 
                          (0xffff0000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffff7fffU & vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x8000U & ((0x7fff8000U & (vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                         >> 1U)) ^ 
                         (0xffff8000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffffbfffU & vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x4000U & ((0x7fffc000U & (vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                         >> 1U)) ^ 
                         (0xffffc000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffffdfffU & vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x2000U & ((0x7fffe000U & (vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                         >> 1U)) ^ 
                         (0xffffe000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffffefffU & vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x1000U & ((0x7ffff000U & (vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                         >> 1U)) ^ 
                         (0xfffff000U & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffff7ffU & vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x800U & ((0x7ffff800U & (vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                        >> 1U)) ^ (0xfffff800U 
                                                   & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffffbffU & vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x400U & ((0x7ffffc00U & (vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                        >> 1U)) ^ (0xfffffc00U 
                                                   & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffffdffU & vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x200U & ((0x7ffffe00U & (vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                        >> 1U)) ^ (0xfffffe00U 
                                                   & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffffeffU & vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x100U & ((0x7fffff00U & (vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                        >> 1U)) ^ (0xffffff00U 
                                                   & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffffff7fU & vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x80U & ((0x7fffff80U & (vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                       >> 1U)) ^ (0xffffff80U 
                                                  & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffffffbfU & vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x40U & ((0x7fffffc0U & (vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                       >> 1U)) ^ (0xffffffc0U 
                                                  & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffffffdfU & vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x20U & ((0x7fffffe0U & (vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                       >> 1U)) ^ (0xffffffe0U 
                                                  & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffffffefU & vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x10U & ((0x7ffffff0U & (vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                       >> 1U)) ^ (0xfffffff0U 
                                                  & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffffff7U & vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (8U & ((0x7ffffff8U & (vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                    >> 1U)) ^ (0xfffffff8U 
                                               & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffffffbU & vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (4U & ((0x7ffffffcU & (vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                    >> 1U)) ^ (0xfffffffcU 
                                               & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffffffdU & vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (2U & ((0x7ffffffeU & (vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                    >> 1U)) ^ (0xfffffffeU 
                                               & __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffffffeU & vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (1U & ((vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                     >> 1U) ^ __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray)));
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__cnt_rdata 
        = vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout;
    if (vlSelf->top__DOT__w_clk_rst) {
        if (vlSelf->top__DOT__student_top_inst__DOT__perip_wen) {
            if ((0x80200040U == (0xfffffffcU & ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                                 << 0x1fU) 
                                                | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                                   >> 1U))))) {
                vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__LED 
                    = vlSelf->top__DOT__student_top_inst__DOT__perip_wdata;
            } else if ((0x80200020U != (0xfffffffcU 
                                        & ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                            << 0x1fU) 
                                           | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                              >> 1U))))) {
                if ((0x80200050U != (0xfffffffcU & 
                                     ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                       << 0x1fU) | 
                                      (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                       >> 1U))))) {
                    if ((0x80107fecU == (0xfffffffcU 
                                         & ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                             << 0x1fU) 
                                            | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                               >> 1U))))) {
                        vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__LED 
                            = vlSelf->top__DOT__student_top_inst__DOT__perip_wdata;
                    }
                }
            }
        }
    } else {
        vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__LED = 0U;
    }
    vlSelf->virtual_led = vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__LED;
    if ((1U & (~ (IData)(vlSelf->top__DOT__student_top_inst__DOT__safe_cpu_rst)))) {
        if ((1U & (~ (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_hold)))) {
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd 
                = (0x1fU & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[6U] 
                            >> 1U));
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd_valid 
                = (1U & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl 
                         >> 0x11U));
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                = (0x7ffffU & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl 
                               >> 3U));
        }
        if ((1U & (~ (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w)))) {
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd_valid 
                = (1U & ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_ctrl) 
                         >> 3U));
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd 
                = (0x1fU & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data[3U]);
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_ctrl 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_ctrl;
        }
    }
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_ctrl 
        = ((8U & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                  >> 0xbU)) | ((6U & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                      << 1U)) | (1U 
                                                 & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                                    >> 0x11U))));
    if (vlSelf->top__DOT__w_clk_rst) {
        vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_gray_cpu_d1 
            = (vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin 
               ^ (vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin 
                  >> 1U));
        vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin 
            = __Vdly__top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin;
        vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_enable_cnt_d1 
            = vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__cnt_enable_cpu;
        if (vlSelf->top__DOT__student_top_inst__DOT__perip_wen) {
            if ((0x80200040U != (0xfffffffcU & ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                                 << 0x1fU) 
                                                | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                                   >> 1U))))) {
                if ((0x80200020U == (0xfffffffcU & 
                                     ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                       << 0x1fU) | 
                                      (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                       >> 1U))))) {
                    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_wdata 
                        = vlSelf->top__DOT__student_top_inst__DOT__perip_wdata;
                }
                if ((0x80200020U != (0xfffffffcU & 
                                     ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                       << 0x1fU) | 
                                      (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                       >> 1U))))) {
                    if ((0x80200050U == (0xfffffffcU 
                                         & ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                             << 0x1fU) 
                                            | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                               >> 1U))))) {
                        if ((0x80000000U == vlSelf->top__DOT__student_top_inst__DOT__perip_wdata)) {
                            vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__cnt_enable_cpu = 1U;
                        } else if ((0xffffffffU == vlSelf->top__DOT__student_top_inst__DOT__perip_wdata)) {
                            vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__cnt_enable_cpu = 0U;
                        }
                    }
                }
            }
        }
    } else {
        vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_wdata = 0U;
        vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_gray_cpu_d1 = 0U;
        vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin 
            = __Vdly__top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin;
        vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_enable_cnt_d1 = 0U;
        vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__cnt_enable_cpu = 0U;
    }
    if ((1U & (~ (IData)(vlSelf->top__DOT__student_top_inst__DOT__safe_cpu_rst)))) {
        if ((1U & (~ (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w)))) {
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[0U] 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data[0U];
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[1U] 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data[1U];
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[2U] 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data[2U];
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[3U] 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data[3U];
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[4U] 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data[4U];
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data[5U];
        }
        if ((1U & (~ (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_hold)))) {
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[0U] 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[0U];
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[1U] 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[1U];
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[2U] 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[2U];
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[3U] 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[3U];
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[4U] 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[4U];
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U] 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[5U];
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[6U] 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[6U];
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[7U] 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[7U];
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[8U] 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[8U];
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl 
                = (((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__exec_o) 
                    << 0x15U) | (((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__load_o) 
                                  << 0x14U) | ((((0x23U 
                                                  == 
                                                  (0x707fU 
                                                   & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                 | ((0x1023U 
                                                     == 
                                                     (0x707fU 
                                                      & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                    | (0x2023U 
                                                       == 
                                                       (0x707fU 
                                                        & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])))) 
                                                << 0x13U) 
                                               | ((((0x63U 
                                                     == 
                                                     (0x707fU 
                                                      & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                    | ((0x1063U 
                                                        == 
                                                        (0x707fU 
                                                         & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                       | ((0x4063U 
                                                           == 
                                                           (0x707fU 
                                                            & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                          | ((0x5063U 
                                                              == 
                                                              (0x707fU 
                                                               & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                             | ((0x6063U 
                                                                 == 
                                                                 (0x707fU 
                                                                  & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                | (0x7063U 
                                                                   == 
                                                                   (0x707fU 
                                                                    & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U]))))))) 
                                                   << 0x12U) 
                                                  | (((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__rd_valid_o) 
                                                      << 0x11U) 
                                                     | (((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__jump_o) 
                                                         << 0x10U) 
                                                        | (((0x67U 
                                                             == 
                                                             (0x707fU 
                                                              & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                            << 0xfU) 
                                                           | (((IData)(
                                                                       (0x4003U 
                                                                        == 
                                                                        (0x407fU 
                                                                         & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U]))) 
                                                               << 0xeU) 
                                                              | (((((3U 
                                                                     == 
                                                                     (0x7fU 
                                                                      & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                    | (0x23U 
                                                                       == 
                                                                       (0x7fU 
                                                                        & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])))
                                                                    ? 
                                                                   (3U 
                                                                    & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                                       >> 0xcU))
                                                                    : 2U) 
                                                                  << 0xcU) 
                                                                 | ((0xe00U 
                                                                     & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                                        >> 3U)) 
                                                                    | ((((0x37U 
                                                                          == 
                                                                          (0x7fU 
                                                                           & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U]))
                                                                          ? 0xeU
                                                                          : 
                                                                         (((0x33U 
                                                                            == 
                                                                            (0x7fU 
                                                                             & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                           | (0x13U 
                                                                              == 
                                                                              (0x7fU 
                                                                               & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])))
                                                                           ? 
                                                                          (((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT__u_decoder__DOT__use_alt) 
                                                                            << 3U) 
                                                                           | (7U 
                                                                              & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                                                >> 0xcU)))
                                                                           : 
                                                                          ((0x63U 
                                                                            == 
                                                                            (0x7fU 
                                                                             & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U]))
                                                                            ? 8U
                                                                            : 0U))) 
                                                                        << 5U) 
                                                                       | ((((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__jump_o)
                                                                             ? 2U
                                                                             : 
                                                                            ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__load_o)
                                                                              ? 1U
                                                                              : 0U)) 
                                                                           << 3U) 
                                                                          | (((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs1_sel_o) 
                                                                              << 2U) 
                                                                             | (((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs2_sel_o) 
                                                                                << 1U) 
                                                                                | (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_pred_taken)))))))))))))));
        }
        if ((1U & (~ (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_hold)))) {
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[0U] 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[0U];
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[1U] 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[1U];
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[2U] 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[2U];
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[3U] 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[3U];
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[4U];
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[5U];
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[6U];
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[7U];
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[8U] 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[8U];
        }
    }
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__wb_rd_wdata 
        = ((1U == (3U & ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_ctrl) 
                         >> 1U))) ? vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[1U]
            : ((2U == (3U & ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_ctrl) 
                             >> 1U))) ? vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[0U]
                : vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[2U]));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__we 
        = (((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_valid) 
            & ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_ctrl) 
               >> 3U)) & (0U != (0x1fU & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[3U])));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT____VdfgTmp_h3c815916__0 
        = (IData)((0x18000U == (0x18000U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)));
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__ex_mem_jal_forward 
        = ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_valid) 
           & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
              >> 0xdU));
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl = 0U;
    if ((((((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_valid) 
            & (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_valid)) 
           & (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd_valid)) 
          & (0U != (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd))) 
         & ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd) 
            == (0x1fU & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U] 
                         >> 0xaU))))) {
        top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl 
            = (8U | (3U & (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl)));
    } else if ((((((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_valid) 
                   & (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_valid)) 
                  & (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd_valid)) 
                 & (0U != (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd))) 
                & ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd) 
                   == (0x1fU & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U] 
                                >> 0xaU))))) {
        top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl 
            = (4U | (3U & (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl)));
    }
    if ((((((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_valid) 
            & (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_valid)) 
           & (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd_valid)) 
          & (0U != (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd))) 
         & ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd) 
            == (0x1fU & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U] 
                         >> 5U))))) {
        top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl 
            = (2U | (0xcU & (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl)));
    } else if ((((((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_valid) 
                   & (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_valid)) 
                  & (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd_valid)) 
                 & (0U != (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd))) 
                & ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd) 
                   == (0x1fU & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U] 
                                >> 5U))))) {
        top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl 
            = (1U | (0xcU & (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl)));
    }
    vlSelf->top__DOT__student_top_inst__DOT__perip_wdata 
        = ((0U == (3U & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                         >> 9U))) ? ((0xff000000U & 
                                      (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[3U] 
                                       << 0x17U)) | 
                                     ((0xff0000U & 
                                       (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[3U] 
                                        << 0xfU)) | 
                                      ((0xff00U & (
                                                   vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[3U] 
                                                   << 7U)) 
                                       | (0xffU & (
                                                   vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[3U] 
                                                   >> 1U)))))
            : ((1U == (3U & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                             >> 9U))) ? ((0xffff0000U 
                                          & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[3U] 
                                             << 0xfU)) 
                                         | (0xffffU 
                                            & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[3U] 
                                               >> 1U)))
                : ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                    << 0x1fU) | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[3U] 
                                 >> 1U))));
    vlSelf->top__DOT__student_top_inst__DOT__perip_be = 0U;
    if (((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
          >> 0x10U) & (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_valid))) {
        vlSelf->top__DOT__student_top_inst__DOT__perip_be 
            = (0xfU & ((0U == (3U & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                     >> 9U))) ? ((IData)(1U) 
                                                 << 
                                                 (3U 
                                                  & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                                     >> 1U)))
                        : ((1U == (3U & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                         >> 9U))) ? 
                           ((IData)(3U) << (2U & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                                  >> 1U)))
                            : ((2U == (3U & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                             >> 9U)))
                                ? 0xfU : 0U))));
    }
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__fwd_rs2_val 
        = ((2U == (3U & (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl)))
            ? ((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__ex_mem_jal_forward)
                ? ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[2U] 
                    << 0x1fU) | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[1U] 
                                 >> 1U)) : ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                             << 0x1fU) 
                                            | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                               >> 1U)))
            : ((1U == (3U & (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl)))
                ? vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__wb_rd_wdata
                : vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[3U]));
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__fwd_rs1_val 
        = ((2U == (3U & ((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl) 
                         >> 2U))) ? ((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__ex_mem_jal_forward)
                                      ? ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[2U] 
                                          << 0x1fU) 
                                         | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[1U] 
                                            >> 1U))
                                      : ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                          << 0x1fU) 
                                         | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                            >> 1U)))
            : ((1U == (3U & ((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl) 
                             >> 2U))) ? vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__wb_rd_wdata
                : vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[4U]));
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o 
        = ((2U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
            ? ((2U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                ? ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[6U] 
                    << 0x11U) | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U] 
                                 >> 0xfU)) : 0U) : top__DOT__student_top_inst__DOT__Core_cpu__DOT__fwd_rs2_val);
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o 
        = ((4U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
            ? ((4U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                ? ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[8U] 
                    << 0x11U) | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[7U] 
                                 >> 0xfU)) : 0U) : top__DOT__student_top_inst__DOT__Core_cpu__DOT__fwd_rs1_val);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_actual_target 
        = ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT____VdfgTmp_h3c815916__0)
            ? (0xfffffffeU & (top__DOT__student_top_inst__DOT__Core_cpu__DOT__fwd_rs1_val 
                              + ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[6U] 
                                  << 0x11U) | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U] 
                                               >> 0xfU))))
            : vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[2U]);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_actual_taken 
        = ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_valid) 
           & (((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl 
                >> 0x12U) & ((0x800U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                              ? ((0x400U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                                  ? ((0x200U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                                      ? (top__DOT__student_top_inst__DOT__Core_cpu__DOT__fwd_rs1_val 
                                         >= top__DOT__student_top_inst__DOT__Core_cpu__DOT__fwd_rs2_val)
                                      : (top__DOT__student_top_inst__DOT__Core_cpu__DOT__fwd_rs1_val 
                                         < top__DOT__student_top_inst__DOT__Core_cpu__DOT__fwd_rs2_val))
                                  : ((0x200U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                                      ? VL_GTES_III(32, top__DOT__student_top_inst__DOT__Core_cpu__DOT__fwd_rs1_val, top__DOT__student_top_inst__DOT__Core_cpu__DOT__fwd_rs2_val)
                                      : VL_LTS_III(32, top__DOT__student_top_inst__DOT__Core_cpu__DOT__fwd_rs1_val, top__DOT__student_top_inst__DOT__Core_cpu__DOT__fwd_rs2_val)))
                              : ((~ (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl 
                                     >> 0xaU)) & ((0x200U 
                                                   & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                                                   ? 
                                                  (top__DOT__student_top_inst__DOT__Core_cpu__DOT__fwd_rs1_val 
                                                   != top__DOT__student_top_inst__DOT__Core_cpu__DOT__fwd_rs2_val)
                                                   : 
                                                  (top__DOT__student_top_inst__DOT__Core_cpu__DOT__fwd_rs1_val 
                                                   == top__DOT__student_top_inst__DOT__Core_cpu__DOT__fwd_rs2_val))))) 
              | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl 
                 >> 0x10U)));
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT____Vcellout__u_alu__alu_result 
        = ((0x100U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
            ? ((0x80U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                ? ((0x40U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                    ? ((0x20U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                        ? 0U : top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o)
                    : ((0x20U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                        ? VL_SHIFTRS_III(32,32,5, top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o, 
                                         (0x1fU & top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o))
                        : 0U)) : ((0x40U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                                   ? 0U : ((0x20U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                                            ? 0U : 
                                           (top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o 
                                            - top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o))))
            : ((0x80U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                ? ((0x40U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                    ? ((0x20U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                        ? (top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o 
                           & top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o)
                        : (top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o 
                           | top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o))
                    : ((0x20U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                        ? (top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o 
                           >> (0x1fU & top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o))
                        : (top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o 
                           ^ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o)))
                : ((0x40U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                    ? ((0x20U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                        ? ((top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o 
                            < top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o)
                            ? 1U : 0U) : (VL_LTS_III(32, top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o, top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o)
                                           ? 1U : 0U))
                    : ((0x20U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)
                        ? (top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o 
                           << (0x1fU & top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o))
                        : (top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o 
                           + top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o)))));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mispredict 
        = ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_valid) 
           & ((IData)((0U != (0x50000U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl))) 
              & (((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_actual_taken) 
                  != (1U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)) 
                 | ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_actual_target 
                     != vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[0U]) 
                    & (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_actual_taken)))));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[0U] 
        = (IData)((((QData)((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_actual_taken)) 
                    << 0x20U) | (QData)((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_actual_target))));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[1U] 
        = ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[1U] 
            << 1U) | (IData)(((((QData)((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_actual_taken)) 
                                << 0x20U) | (QData)((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_actual_target))) 
                              >> 0x20U)));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[2U] 
        = ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[1U] 
            >> 0x1fU) | (top__DOT__student_top_inst__DOT__Core_cpu__DOT__fwd_rs1_val 
                         << 1U));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[3U] 
        = ((top__DOT__student_top_inst__DOT__Core_cpu__DOT__fwd_rs1_val 
            >> 0x1fU) | (top__DOT__student_top_inst__DOT__Core_cpu__DOT__fwd_rs2_val 
                         << 1U));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[4U] 
        = ((top__DOT__student_top_inst__DOT__Core_cpu__DOT__fwd_rs2_val 
            >> 0x1fU) | ((IData)((((QData)((IData)(
                                                   ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[6U] 
                                                     << 0x11U) 
                                                    | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U] 
                                                       >> 0xfU)))) 
                                   << 0x20U) | (QData)((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT____Vcellout__u_alu__alu_result)))) 
                         << 1U));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[5U] 
        = (((IData)((((QData)((IData)(((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[6U] 
                                        << 0x11U) | 
                                       (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U] 
                                        >> 0xfU)))) 
                      << 0x20U) | (QData)((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT____Vcellout__u_alu__alu_result)))) 
            >> 0x1fU) | ((IData)(((((QData)((IData)(
                                                    ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[6U] 
                                                      << 0x11U) 
                                                     | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U] 
                                                        >> 0xfU)))) 
                                    << 0x20U) | (QData)((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT____Vcellout__u_alu__alu_result))) 
                                  >> 0x20U)) << 1U));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[6U] 
        = (((IData)((((QData)((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[8U])) 
                      << 0x31U) | (((QData)((IData)(
                                                    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[7U])) 
                                    << 0x11U) | ((QData)((IData)(
                                                                 vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[6U])) 
                                                 >> 0xfU)))) 
            << 6U) | ((0x3eU & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U] 
                                << 1U)) | ((IData)(
                                                   ((((QData)((IData)(
                                                                      ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[6U] 
                                                                        << 0x11U) 
                                                                       | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U] 
                                                                          >> 0xfU)))) 
                                                      << 0x20U) 
                                                     | (QData)((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT____Vcellout__u_alu__alu_result))) 
                                                    >> 0x20U)) 
                                           >> 0x1fU)));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[7U] 
        = (((IData)((((QData)((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[8U])) 
                      << 0x31U) | (((QData)((IData)(
                                                    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[7U])) 
                                    << 0x11U) | ((QData)((IData)(
                                                                 vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[6U])) 
                                                 >> 0xfU)))) 
            >> 0x1aU) | ((IData)(((((QData)((IData)(
                                                    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[8U])) 
                                    << 0x31U) | (((QData)((IData)(
                                                                  vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[7U])) 
                                                  << 0x11U) 
                                                 | ((QData)((IData)(
                                                                    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[6U])) 
                                                    >> 0xfU))) 
                                  >> 0x20U)) << 6U));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data[8U] 
        = ((IData)(((((QData)((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[8U])) 
                      << 0x31U) | (((QData)((IData)(
                                                    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[7U])) 
                                    << 0x11U) | ((QData)((IData)(
                                                                 vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[6U])) 
                                                 >> 0xfU))) 
                    >> 0x20U)) >> 0x1aU);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__jump_flush = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__jump_flush 
        = ((1U & (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__jump_flush)) 
           | (6U & ((- (IData)((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mispredict))) 
                    << 1U)));
}

extern const VlUnpacked<CData/*0:0*/, 128> Vtop__ConstPool__TABLE_hc392c3e9_0;
extern const VlUnpacked<CData/*0:0*/, 128> Vtop__ConstPool__TABLE_he26e5453_0;

VL_INLINE_OPT void Vtop___024root___nba_sequent__TOP__3(Vtop___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___nba_sequent__TOP__3\n"); );
    // Init
    CData/*6:0*/ __Vtableidx1;
    __Vtableidx1 = 0;
    // Body
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_cnt 
        = vlSelf->__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_cnt;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__cycle_cnt 
        = vlSelf->__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cycle_cnt;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_cnt 
        = vlSelf->__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_cnt;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_miss 
        = vlSelf->__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_miss;
    if (vlSelf->top__DOT__student_top_inst__DOT__safe_cpu_rst) {
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_pred_taken = 0U;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[0U] = 0U;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] = 0x13U;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[2U] = 0U;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_valid = 0U;
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_curr = 0x80000000U;
        vlSelf->__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_pc_reg__DOT__rst_done = 0U;
    } else {
        if ((1U & (~ (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_hold)))) {
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_pred_taken 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_pred_taken;
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[0U] 
                = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_pred_target;
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                = (IData)((((QData)((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_curr)) 
                            << 0x20U) | (QData)((IData)(
                                                        vlSelf->top__DOT__student_top_inst__DOT__IROM_inst__DOT__rom_array
                                                        [
                                                        (0xfffU 
                                                         & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_curr 
                                                            >> 2U))]))));
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[2U] 
                = (IData)(((((QData)((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_curr)) 
                             << 0x20U) | (QData)((IData)(
                                                         vlSelf->top__DOT__student_top_inst__DOT__IROM_inst__DOT__rom_array
                                                         [
                                                         (0xfffU 
                                                          & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_curr 
                                                             >> 2U))]))) 
                           >> 0x20U));
        }
        if (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_flush) {
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_valid = 0U;
        } else if ((1U & (~ (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_hold)))) {
            vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_valid = 1U;
        }
        if ((1U & (~ (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_hold)))) {
            if (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_pc_reg__DOT__rst_done) {
                vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_curr 
                    = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_pc_reg__DOT__next_pc_val;
            } else {
                vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_curr = 0x80000000U;
                vlSelf->__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_pc_reg__DOT__rst_done = 1U;
            }
        }
    }
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT__u_decoder__DOT__use_alt = 0U;
    if ((IData)((0x33U == (0x707fU & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])))) {
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT__u_decoder__DOT__use_alt 
            = (1U & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                     >> 0x1eU));
    } else if ((IData)(((0x5000U == (0x7000U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                        & ((0x13U == (0x7fU & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                           | (0x33U == (0x7fU & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])))))) {
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT__u_decoder__DOT__use_alt 
            = (1U & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                     >> 0x1eU));
    }
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__exec_o 
        = ((0x7013U == (0x707fU & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
           | ((0x13U == (0x707fU & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
              | ((0x2013U == (0x707fU & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                 | ((0x3013U == (0x707fU & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                    | ((0x6013U == (0x707fU & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                       | ((0x4013U == (0x707fU & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                          | ((0x1013U == (0xfc00707fU 
                                          & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                             | ((0x5013U == (0xfc00707fU 
                                             & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                | ((0x40005013U == 
                                    (0xfc00707fU & 
                                     vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                   | ((0x37U == (0x7fU 
                                                 & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                      | ((0x17U == 
                                          (0x7fU & 
                                           vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                         | ((0x33U 
                                             == (0xfe00707fU 
                                                 & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                            | ((0x40000033U 
                                                == 
                                                (0xfe00707fU 
                                                 & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                               | ((0x2033U 
                                                   == 
                                                   (0xfe00707fU 
                                                    & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                  | ((0x3033U 
                                                      == 
                                                      (0xfe00707fU 
                                                       & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                     | ((0x4033U 
                                                         == 
                                                         (0xfe00707fU 
                                                          & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                        | ((0x6033U 
                                                            == 
                                                            (0xfe00707fU 
                                                             & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                           | ((0x7033U 
                                                               == 
                                                               (0xfe00707fU 
                                                                & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                              | ((0x1033U 
                                                                  == 
                                                                  (0xfe00707fU 
                                                                   & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                 | ((0x5033U 
                                                                     == 
                                                                     (0xfe00707fU 
                                                                      & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                    | (0x40005033U 
                                                                       == 
                                                                       (0xfe00707fU 
                                                                        & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U]))))))))))))))))))))));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__jump_o 
        = ((0x6fU == (0x7fU & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
           | (0x67U == (0x707fU & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__load_o 
        = ((3U == (0x707fU & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
           | ((0x1003U == (0x707fU & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
              | ((0x2003U == (0x707fU & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                 | ((0x4003U == (0x707fU & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                    | (0x5003U == (0x707fU & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U]))))));
    __Vtableidx1 = (0x7fU & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U]);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs1_sel_o 
        = Vtop__ConstPool__TABLE_hc392c3e9_0[__Vtableidx1];
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs2_sel_o 
        = Vtop__ConstPool__TABLE_he26e5453_0[__Vtableidx1];
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_imm_gen__imm_o 
        = ((0x40U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
            ? ((0x20U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                ? ((0x10U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                    ? 0U : ((8U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                             ? ((4U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                 ? ((2U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                     ? ((1U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                         ? (((- (IData)(
                                                        (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                         >> 0x1fU))) 
                                             << 0x14U) 
                                            | ((0xff000U 
                                                & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U]) 
                                               | ((0x800U 
                                                   & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                      >> 9U)) 
                                                  | (0x7feU 
                                                     & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                        >> 0x14U)))))
                                         : 0U) : 0U)
                                 : 0U) : ((4U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                           ? ((2U & 
                                               vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                               ? ((1U 
                                                   & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                                   ? 
                                                  (((- (IData)(
                                                               (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                                >> 0x1fU))) 
                                                    << 0xcU) 
                                                   | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                      >> 0x14U))
                                                   : 0U)
                                               : 0U)
                                           : ((2U & 
                                               vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                               ? ((1U 
                                                   & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                                   ? 
                                                  (((- (IData)(
                                                               (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                                >> 0x1fU))) 
                                                    << 0xcU) 
                                                   | ((0x800U 
                                                       & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                          << 4U)) 
                                                      | ((0x7e0U 
                                                          & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                             >> 0x14U)) 
                                                         | (0x1eU 
                                                            & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                               >> 7U)))))
                                                   : 0U)
                                               : 0U))))
                : 0U) : ((0x20U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                          ? ((0x10U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                              ? ((8U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                  ? 0U : ((4U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                           ? ((2U & 
                                               vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                               ? ((1U 
                                                   & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                                   ? 
                                                  (0xfffff000U 
                                                   & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                                   : 0U)
                                               : 0U)
                                           : 0U)) : 
                             ((8U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                               ? 0U : ((4U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                        ? 0U : ((2U 
                                                 & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                                 ? 
                                                ((1U 
                                                  & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                                  ? 
                                                 (((- (IData)(
                                                              (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                               >> 0x1fU))) 
                                                   << 0xcU) 
                                                  | ((0xfe0U 
                                                      & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                         >> 0x14U)) 
                                                     | (0x1fU 
                                                        & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                           >> 7U))))
                                                  : 0U)
                                                 : 0U))))
                          : ((0x10U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                              ? ((8U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                  ? 0U : ((4U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                           ? ((2U & 
                                               vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                               ? ((1U 
                                                   & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                                   ? 
                                                  (0xfffff000U 
                                                   & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                                   : 0U)
                                               : 0U)
                                           : ((2U & 
                                               vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                               ? ((1U 
                                                   & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                                   ? 
                                                  (((- (IData)(
                                                               (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                                >> 0x1fU))) 
                                                    << 0xcU) 
                                                   | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                      >> 0x14U))
                                                   : 0U)
                                               : 0U)))
                              : ((8U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                  ? 0U : ((4U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                           ? 0U : (
                                                   (2U 
                                                    & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                                    ? 
                                                   ((1U 
                                                     & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])
                                                     ? 
                                                    (((- (IData)(
                                                                 (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                                  >> 0x1fU))) 
                                                      << 0xcU) 
                                                     | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                        >> 0x14U))
                                                     : 0U)
                                                    : 0U))))));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__rd_valid_o 
        = ((0x67U == (0x707fU & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
           | ((0x6fU == (0x7fU & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
              | ((0x37U == (0x7fU & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                 | ((0x17U == (0x7fU & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                    | ((0x13U == (0x707fU & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                       | ((0x1013U == (0xfc00707fU 
                                       & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                          | ((0x2013U == (0x707fU & 
                                          vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                             | ((0x3013U == (0x707fU 
                                             & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                | ((0x4013U == (0x707fU 
                                                & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                   | ((0x5013U == (0xfc00707fU 
                                                   & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                      | ((0x40005013U 
                                          == (0xfc00707fU 
                                              & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                         | ((0x6013U 
                                             == (0x707fU 
                                                 & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                            | ((0x7013U 
                                                == 
                                                (0x707fU 
                                                 & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                               | ((0x33U 
                                                   == 
                                                   (0xfe00707fU 
                                                    & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                  | ((0x40000033U 
                                                      == 
                                                      (0xfe00707fU 
                                                       & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                     | ((0x1033U 
                                                         == 
                                                         (0xfe00707fU 
                                                          & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                        | ((0x2033U 
                                                            == 
                                                            (0xfe00707fU 
                                                             & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                           | ((0x3033U 
                                                               == 
                                                               (0xfe00707fU 
                                                                & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                              | ((0x4033U 
                                                                  == 
                                                                  (0xfe00707fU 
                                                                   & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                 | ((0x5033U 
                                                                     == 
                                                                     (0xfe00707fU 
                                                                      & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                    | ((0x40005033U 
                                                                        == 
                                                                        (0xfe00707fU 
                                                                         & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                       | ((0x6033U 
                                                                           == 
                                                                           (0xfe00707fU 
                                                                            & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                          | ((0x7033U 
                                                                              == 
                                                                              (0xfe00707fU 
                                                                               & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                             | (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__load_o))))))))))))))))))))))));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_pc_reg__DOT__rst_done 
        = vlSelf->__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_pc_reg__DOT__rst_done;
}

extern const VlUnpacked<CData/*6:0*/, 16> Vtop__ConstPool__TABLE_h6a560e40_0;

VL_INLINE_OPT void Vtop___024root___nba_comb__TOP__0(Vtop___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___nba_comb__TOP__0\n"); );
    // Init
    IData/*31:0*/ top__DOT__student_top_inst__DOT__perip_rdata;
    top__DOT__student_top_inst__DOT__perip_rdata = 0;
    CData/*7:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte = 0;
    SData/*15:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_half;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_half = 0;
    CData/*6:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg4;
    top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg4 = 0;
    CData/*6:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg3;
    top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg3 = 0;
    CData/*6:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg2;
    top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg2 = 0;
    CData/*6:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg1;
    top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg1 = 0;
    IData/*31:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellinp__seg_driver__s;
    top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellinp__seg_driver__s = 0;
    CData/*3:0*/ __Vtableidx2;
    __Vtableidx2 = 0;
    CData/*3:0*/ __Vtableidx3;
    __Vtableidx3 = 0;
    CData/*3:0*/ __Vtableidx4;
    __Vtableidx4 = 0;
    CData/*3:0*/ __Vtableidx5;
    __Vtableidx5 = 0;
    VlWide<3>/*95:0*/ __Vtemp_h906f3f0b__0;
    // Body
    top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellinp__seg_driver__s 
        = ((1U & (IData)(vlSelf->top__DOT__virtual_sw))
            ? vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__cnt_rdata
            : vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_wdata);
    top__DOT__student_top_inst__DOT__perip_rdata = 
        (((0x80100000U <= (0xfffffffcU & ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                           << 0x1fU) 
                                          | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                             >> 1U)))) 
          & (0x8013ffffU > (0xfffffffcU & ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                            << 0x1fU) 
                                           | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                              >> 1U)))))
          ? vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_rdata
          : ((0x80200050U == (0xfffffffcU & ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                              << 0x1fU) 
                                             | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                                >> 1U))))
              ? vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__cnt_rdata
              : ((0x80200000U == (0xfffffffcU & ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                                  << 0x1fU) 
                                                 | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                                    >> 1U))))
                  ? (IData)(vlSelf->top__DOT__virtual_sw)
                  : ((0x80200004U == (0xfffffffcU & 
                                      ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                        << 0x1fU) | 
                                       (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                        >> 1U)))) ? (IData)(
                                                            (vlSelf->top__DOT__virtual_sw 
                                                             >> 0x20U))
                      : ((0x80200010U == (0xfffffffcU 
                                          & ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                              << 0x1fU) 
                                             | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                                >> 1U))))
                          ? (IData)(vlSelf->top__DOT__virtual_key)
                          : ((0x80200020U == (0xfffffffcU 
                                              & ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                                  << 0x1fU) 
                                                 | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                                    >> 1U))))
                              ? vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_wdata
                              : 0U))))));
    if ((0x10U & (IData)(vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__count))) {
        if ((0x10U & (IData)(vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__count))) {
            vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit1 
                = (0xfU & top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellinp__seg_driver__s);
            vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit2 
                = (0xfU & (top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellinp__seg_driver__s 
                           >> 8U));
            vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit3 
                = (0xfU & (top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellinp__seg_driver__s 
                           >> 0x10U));
            vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit4 
                = (0xfU & (top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellinp__seg_driver__s 
                           >> 0x18U));
        }
    } else {
        vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit1 
            = (0xfU & (top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellinp__seg_driver__s 
                       >> 4U));
        vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit2 
            = (0xfU & (top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellinp__seg_driver__s 
                       >> 0xcU));
        vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit3 
            = (0xfU & (top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellinp__seg_driver__s 
                       >> 0x14U));
        vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit4 
            = (top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellinp__seg_driver__s 
               >> 0x1cU);
    }
    if ((4U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U])) {
        top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte 
            = (0xffU & ((2U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U])
                         ? (top__DOT__student_top_inst__DOT__perip_rdata 
                            >> 0x18U) : (top__DOT__student_top_inst__DOT__perip_rdata 
                                         >> 0x10U)));
        top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_half 
            = (0xffffU & (top__DOT__student_top_inst__DOT__perip_rdata 
                          >> 0x10U));
    } else {
        top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte 
            = (0xffU & ((2U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U])
                         ? (top__DOT__student_top_inst__DOT__perip_rdata 
                            >> 8U) : top__DOT__student_top_inst__DOT__perip_rdata));
        top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_half 
            = (0xffffU & top__DOT__student_top_inst__DOT__perip_rdata);
    }
    __Vtableidx2 = vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit1;
    top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg1 
        = Vtop__ConstPool__TABLE_h6a560e40_0[__Vtableidx2];
    __Vtableidx3 = vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit2;
    top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg2 
        = Vtop__ConstPool__TABLE_h6a560e40_0[__Vtableidx3];
    __Vtableidx4 = vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit3;
    top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg3 
        = Vtop__ConstPool__TABLE_h6a560e40_0[__Vtableidx4];
    __Vtableidx5 = vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit4;
    top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg4 
        = Vtop__ConstPool__TABLE_h6a560e40_0[__Vtableidx5];
    __Vtemp_h906f3f0b__0[2U] = (IData)(((((QData)((IData)(
                                                          ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                                            << 0x1fU) 
                                                           | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                                              >> 1U)))) 
                                          << 0x20U) 
                                         | (QData)((IData)(
                                                           ((0U 
                                                             == 
                                                             (3U 
                                                              & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                                                 >> 9U)))
                                                             ? 
                                                            ((0x800U 
                                                              & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl)
                                                              ? (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte)
                                                              : 
                                                             (((- (IData)(
                                                                          (1U 
                                                                           & ((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte) 
                                                                              >> 7U)))) 
                                                               << 8U) 
                                                              | (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte)))
                                                             : 
                                                            ((1U 
                                                              == 
                                                              (3U 
                                                               & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                                                  >> 9U)))
                                                              ? 
                                                             ((0x800U 
                                                               & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl)
                                                               ? (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_half)
                                                               : 
                                                              (((- (IData)(
                                                                           (1U 
                                                                            & ((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_half) 
                                                                               >> 0xfU)))) 
                                                                << 0x10U) 
                                                               | (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_half)))
                                                              : top__DOT__student_top_inst__DOT__perip_rdata))))) 
                                        >> 0x20U));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data[0U] 
        = ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[2U] 
            << 0x1fU) | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[1U] 
                         >> 1U));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data[1U] 
        = (IData)((((QData)((IData)(((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                      << 0x1fU) | (
                                                   vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                                   >> 1U)))) 
                    << 0x20U) | (QData)((IData)(((0U 
                                                  == 
                                                  (3U 
                                                   & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                                      >> 9U)))
                                                  ? 
                                                 ((0x800U 
                                                   & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl)
                                                   ? (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte)
                                                   : 
                                                  (((- (IData)(
                                                               (1U 
                                                                & ((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte) 
                                                                   >> 7U)))) 
                                                    << 8U) 
                                                   | (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte)))
                                                  : 
                                                 ((1U 
                                                   == 
                                                   (3U 
                                                    & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                                       >> 9U)))
                                                   ? 
                                                  ((0x800U 
                                                    & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl)
                                                    ? (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_half)
                                                    : 
                                                   (((- (IData)(
                                                                (1U 
                                                                 & ((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_half) 
                                                                    >> 0xfU)))) 
                                                     << 0x10U) 
                                                    | (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_half)))
                                                   : top__DOT__student_top_inst__DOT__perip_rdata))))));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data[2U] 
        = __Vtemp_h906f3f0b__0[2U];
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data[3U] 
        = ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[7U] 
            << 0x1fU) | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                         >> 1U));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data[4U] 
        = ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[8U] 
            << 0x1fU) | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                         >> 1U));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data[5U] 
        = (0x1fU & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[8U] 
                    >> 1U));
    vlSelf->virtual_seg = (((QData)((IData)((3U & ((IData)(vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans) 
                                                   >> 6U)))) 
                            << 0x26U) | (((QData)((IData)(top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg4)) 
                                          << 0x1eU) 
                                         | (QData)((IData)(
                                                           ((0x30000000U 
                                                             & ((IData)(vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans) 
                                                                << 0x18U)) 
                                                            | (((IData)(top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg3) 
                                                                << 0x14U) 
                                                               | ((0xc0000U 
                                                                   & ((IData)(vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans) 
                                                                      << 0x10U)) 
                                                                  | (((IData)(top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg2) 
                                                                      << 0xaU) 
                                                                     | ((0x300U 
                                                                         & ((IData)(vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans) 
                                                                            << 8U)) 
                                                                        | (IData)(top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg1))))))))));
}

VL_INLINE_OPT void Vtop___024root___nba_comb__TOP__1(Vtop___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___nba_comb__TOP__1\n"); );
    // Body
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__reg_rdata1 
        = ((0U == (0x1fU & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[5U] 
                            >> 0xaU))) ? 0U : ((((0x1fU 
                                                  & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[3U]) 
                                                 == 
                                                 (0x1fU 
                                                  & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[5U] 
                                                     >> 0xaU))) 
                                                & (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__we))
                                                ? vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__wb_rd_wdata
                                                : vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf
                                               [(0x1fU 
                                                 & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[5U] 
                                                    >> 0xaU))]));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__reg_rdata2 
        = ((0U == (0x1fU & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[5U] 
                            >> 5U))) ? 0U : ((((0x1fU 
                                                & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[3U]) 
                                               == (0x1fU 
                                                   & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[5U] 
                                                      >> 5U))) 
                                              & (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__we))
                                              ? vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__wb_rd_wdata
                                              : vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf
                                             [(0x1fU 
                                               & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[5U] 
                                                  >> 5U))]));
}

VL_INLINE_OPT void Vtop___024root___nba_comb__TOP__2(Vtop___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___nba_comb__TOP__2\n"); );
    // Body
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w 
        = ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
            >> 0x11U) & ((~ (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__mem_wait_q)) 
                         & (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_valid)));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_pred_taken 
        = (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid
           [(0x3fU & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_curr 
                      >> 2U))] & ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag
                                   [(0x3fU & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_curr 
                                              >> 2U))] 
                                   == (0xffU & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_curr 
                                                >> 8U))) 
                                  & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state
                                     [(0x3fU & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_curr 
                                                >> 2U))] 
                                     >> 1U)));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_flush = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT____Vcellinp__u_bp__mem_is_branch_i 
        = ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_valid) 
           & ((~ (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w)) 
              & (IData)((0U != (0xa000U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl)))));
    vlSelf->top__DOT__student_top_inst__DOT__perip_wen 
        = ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
            >> 0x10U) & ((~ (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w)) 
                         & (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_valid)));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_hold 
        = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_pred_target 
        = ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_pred_taken)
            ? vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target
           [(0x3fU & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_curr 
                      >> 2U))] : 0U);
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__actual_wea 
        = (((IData)(vlSelf->top__DOT__student_top_inst__DOT__perip_wen) 
            & ((0x80100000U <= (0xfffffffcU & ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                                << 0x1fU) 
                                               | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                                  >> 1U)))) 
               & (0x8013ffffU > (0xfffffffcU & ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                                 << 0x1fU) 
                                                | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                                   >> 1U))))))
            ? (IData)(vlSelf->top__DOT__student_top_inst__DOT__perip_be)
            : 0U);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_pc_reg__DOT__next_pc_val 
        = ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mispredict)
            ? ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_actual_taken)
                ? ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT____VdfgTmp_h3c815916__0)
                    ? vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_actual_target
                    : vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[2U])
                : vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[1U])
            : ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_pred_taken)
                ? vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_pred_target
                : ((IData)(4U) + vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_curr)));
}

VL_INLINE_OPT void Vtop___024root___nba_sequent__TOP__4(Vtop___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___nba_sequent__TOP__4\n"); );
    // Body
    vlSelf->top__DOT__student_top_inst__DOT__safe_cpu_rst 
        = vlSelf->top__DOT__student_top_inst__DOT__rst_sync_d1;
    vlSelf->top__DOT__student_top_inst__DOT__rst_sync_d1 
        = (1U & (~ (IData)(vlSelf->top__DOT__w_clk_rst)));
}

VL_INLINE_OPT void Vtop___024root___nba_comb__TOP__3(Vtop___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___nba_comb__TOP__3\n"); );
    // Init
    CData/*3:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__stall_ctrl;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__stall_ctrl = 0;
    CData/*2:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__base_flush;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__base_flush = 0;
    VlWide<9>/*287:0*/ __Vtemp_h0d33078b__0;
    // Body
    __Vtemp_h0d33078b__0[2U] = (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[2U] 
                                + ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[6U] 
                                    << 0x11U) | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[5U] 
                                                 >> 0xfU)));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[0U] 
        = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[0U];
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[1U] 
        = ((IData)(4U) + vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[2U]);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[2U] 
        = __Vtemp_h0d33078b__0[2U];
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[3U] 
        = (IData)((((QData)((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__reg_rdata1)) 
                    << 0x20U) | (QData)((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__reg_rdata2))));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[4U] 
        = (IData)(((((QData)((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__reg_rdata1)) 
                     << 0x20U) | (QData)((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__reg_rdata2))) 
                   >> 0x20U));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[5U] 
        = ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_imm_gen__imm_o 
            << 0xfU) | ((0x7c00U & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                    >> 5U)) | ((0x3e0U 
                                                & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                   >> 0xfU)) 
                                               | (0x1fU 
                                                  & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                     >> 7U)))));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[6U] 
        = ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_imm_gen__imm_o 
            >> 0x11U) | ((IData)((((QData)((IData)(
                                                   vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[2U])) 
                                   << 0x20U) | (QData)((IData)(
                                                               vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])))) 
                         << 0xfU));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[7U] 
        = (((IData)((((QData)((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[2U])) 
                      << 0x20U) | (QData)((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U])))) 
            >> 0x11U) | ((IData)(((((QData)((IData)(
                                                    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[2U])) 
                                    << 0x20U) | (QData)((IData)(
                                                                vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U]))) 
                                  >> 0x20U)) << 0xfU));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[8U] 
        = ((IData)(((((QData)((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[2U])) 
                      << 0x20U) | (QData)((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U]))) 
                    >> 0x20U)) >> 0x11U);
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__base_flush = 0U;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__stall_ctrl = 0U;
    if ((((((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_valid) 
            & (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_valid)) 
           & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl 
              >> 0x14U)) & (0U != (0x1fU & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U]))) 
         & (((0x1fU & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U]) 
             == (0x1fU & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[5U] 
                          >> 0xaU))) | ((0x1fU & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data[5U]) 
                                        == (0x1fU & 
                                            (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[5U] 
                                             >> 5U)))))) {
        top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__base_flush 
            = (2U | (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__base_flush));
        top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__stall_ctrl 
            = (0xcU | (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__stall_ctrl));
    }
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_hold 
        = ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w) 
           | ((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__stall_ctrl) 
              >> 3U));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_hold 
        = ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w) 
           | (0xcU == (0xcU & (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__stall_ctrl))));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_hold 
        = ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w) 
           | (0xaU == (0xaU & (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__stall_ctrl))));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_flush 
        = (1U & ((~ (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w)) 
                 & ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mispredict)
                     ? ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__jump_flush) 
                        >> 2U) : (((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__stall_ctrl) 
                                   >> 3U) & ((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__base_flush) 
                                             >> 2U)))));
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_flush 
        = (1U & ((~ (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w)) 
                 & ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mispredict)
                     ? ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__jump_flush) 
                        >> 1U) : (((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__stall_ctrl) 
                                   >> 3U) & ((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__base_flush) 
                                             >> 1U)))));
}

void Vtop___024root___eval_nba(Vtop___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_nba\n"); );
    // Body
    if (vlSelf->__VnbaTriggered.at(3U)) {
        Vtop___024root___nba_sequent__TOP__0(vlSelf);
    }
    if (vlSelf->__VnbaTriggered.at(1U)) {
        Vtop___024root___nba_sequent__TOP__1(vlSelf);
    }
    if (vlSelf->__VnbaTriggered.at(2U)) {
        Vtop___024root___nba_sequent__TOP__2(vlSelf);
    }
    if (vlSelf->__VnbaTriggered.at(3U)) {
        Vtop___024root___nba_sequent__TOP__3(vlSelf);
    }
    if ((vlSelf->__VnbaTriggered.at(1U) | vlSelf->__VnbaTriggered.at(2U))) {
        Vtop___024root___nba_comb__TOP__0(vlSelf);
    }
    if ((vlSelf->__VnbaTriggered.at(0U) | vlSelf->__VnbaTriggered.at(2U))) {
        Vtop___024root___nba_comb__TOP__1(vlSelf);
    }
    if ((vlSelf->__VnbaTriggered.at(2U) | vlSelf->__VnbaTriggered.at(3U))) {
        Vtop___024root___nba_comb__TOP__2(vlSelf);
    }
    if (vlSelf->__VnbaTriggered.at(2U)) {
        Vtop___024root___nba_sequent__TOP__4(vlSelf);
    }
    if (((vlSelf->__VnbaTriggered.at(0U) | vlSelf->__VnbaTriggered.at(2U)) 
         | vlSelf->__VnbaTriggered.at(3U))) {
        Vtop___024root___nba_comb__TOP__3(vlSelf);
    }
}

void Vtop___024root___eval_triggers__act(Vtop___024root* vlSelf);
#ifdef VL_DEBUG
VL_ATTR_COLD void Vtop___024root___dump_triggers__act(Vtop___024root* vlSelf);
#endif  // VL_DEBUG
#ifdef VL_DEBUG
VL_ATTR_COLD void Vtop___024root___dump_triggers__nba(Vtop___024root* vlSelf);
#endif  // VL_DEBUG

void Vtop___024root___eval(Vtop___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval\n"); );
    // Init
    VlTriggerVec<4> __VpreTriggered;
    IData/*31:0*/ __VnbaIterCount;
    CData/*0:0*/ __VnbaContinue;
    // Body
    __VnbaIterCount = 0U;
    __VnbaContinue = 1U;
    while (__VnbaContinue) {
        __VnbaContinue = 0U;
        vlSelf->__VnbaTriggered.clear();
        vlSelf->__VactIterCount = 0U;
        vlSelf->__VactContinue = 1U;
        while (vlSelf->__VactContinue) {
            vlSelf->__VactContinue = 0U;
            Vtop___024root___eval_triggers__act(vlSelf);
            if (vlSelf->__VactTriggered.any()) {
                vlSelf->__VactContinue = 1U;
                if (VL_UNLIKELY((0x64U < vlSelf->__VactIterCount))) {
#ifdef VL_DEBUG
                    Vtop___024root___dump_triggers__act(vlSelf);
#endif
                    VL_FATAL_MT("rtl/soc/top.sv", 23, "", "Active region did not converge.");
                }
                vlSelf->__VactIterCount = ((IData)(1U) 
                                           + vlSelf->__VactIterCount);
                __VpreTriggered.andNot(vlSelf->__VactTriggered, vlSelf->__VnbaTriggered);
                vlSelf->__VnbaTriggered.set(vlSelf->__VactTriggered);
                Vtop___024root___eval_act(vlSelf);
            }
        }
        if (vlSelf->__VnbaTriggered.any()) {
            __VnbaContinue = 1U;
            if (VL_UNLIKELY((0x64U < __VnbaIterCount))) {
#ifdef VL_DEBUG
                Vtop___024root___dump_triggers__nba(vlSelf);
#endif
                VL_FATAL_MT("rtl/soc/top.sv", 23, "", "NBA region did not converge.");
            }
            __VnbaIterCount = ((IData)(1U) + __VnbaIterCount);
            Vtop___024root___eval_nba(vlSelf);
        }
    }
}

#ifdef VL_DEBUG
void Vtop___024root___eval_debug_assertions(Vtop___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_debug_assertions\n"); );
    // Body
    if (VL_UNLIKELY((vlSelf->i_sys_clk_p & 0xfeU))) {
        Verilated::overWidthError("i_sys_clk_p");}
    if (VL_UNLIKELY((vlSelf->i_sys_clk_n & 0xfeU))) {
        Verilated::overWidthError("i_sys_clk_n");}
    if (VL_UNLIKELY((vlSelf->i_uart_rx & 0xfeU))) {
        Verilated::overWidthError("i_uart_rx");}
}
#endif  // VL_DEBUG
