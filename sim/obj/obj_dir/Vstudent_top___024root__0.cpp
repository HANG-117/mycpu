// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vstudent_top.h for the primary calling header

#include "Vstudent_top__pch.h"

void Vstudent_top___024root___eval_triggers_vec__ico(Vstudent_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vstudent_top___024root___eval_triggers_vec__ico\n"); );
    Vstudent_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.__VicoTriggered[0U] = ((0xfffffffffffffffeULL 
                                      & vlSelfRef.__VicoTriggered[0U]) 
                                     | (IData)((IData)(vlSelfRef.__VicoFirstIteration)));
}

bool Vstudent_top___024root___trigger_anySet__ico(const VlUnpacked<QData/*63:0*/, 1> &in) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vstudent_top___024root___trigger_anySet__ico\n"); );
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

void Vstudent_top___024root___ico_sequent__TOP__0(Vstudent_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vstudent_top___024root___ico_sequent__TOP__0\n"); );
    Vstudent_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    IData/*31:0*/ student_top__DOT__perip_rdata;
    student_top__DOT__perip_rdata = 0;
    CData/*7:0*/ student_top__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte;
    student_top__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte = 0;
    SData/*15:0*/ student_top__DOT__Core_cpu__DOT__u_mem__DOT__selected_half;
    student_top__DOT__Core_cpu__DOT__u_mem__DOT__selected_half = 0;
    // Body
    student_top__DOT__perip_rdata = ((IData)(vlSelfRef.__VdfgRegularize_hebeb780c_0_11)
                                      ? vlSelfRef.student_top__DOT__bridge_inst__DOT__dram_rdata
                                      : ((0x80200050U 
                                          == (0xfffffffcU 
                                              & ((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                                                  << 0x0000001dU) 
                                                 | (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                                                    >> 3U))))
                                          ? vlSelfRef.student_top__DOT__bridge_inst__DOT__cnt_rdata
                                          : ((0x80200000U 
                                              == (0xfffffffcU 
                                                  & ((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                                                      << 0x0000001dU) 
                                                     | (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                                                        >> 3U))))
                                              ? (IData)(vlSelfRef.virtual_sw)
                                              : ((0x80200004U 
                                                  == 
                                                  (0xfffffffcU 
                                                   & ((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                                                       << 0x0000001dU) 
                                                      | (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                                                         >> 3U))))
                                                  ? (IData)(
                                                            (vlSelfRef.virtual_sw 
                                                             >> 0x00000020U))
                                                  : 
                                                 ((0x80200010U 
                                                   == 
                                                   (0xfffffffcU 
                                                    & ((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                                                        << 0x0000001dU) 
                                                       | (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                                                          >> 3U))))
                                                   ? (IData)(vlSelfRef.virtual_key)
                                                   : 
                                                  (vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_wdata 
                                                   & (- (IData)(
                                                                (0x80200020U 
                                                                 == 
                                                                 (0xfffffffcU 
                                                                  & ((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                                                                      << 0x0000001dU) 
                                                                     | (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                                                                        >> 3U))))))))))));
    if ((0x00000010U & vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U])) {
        student_top__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte 
            = (0x000000ffU & ((8U & vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U])
                               ? (student_top__DOT__perip_rdata 
                                  >> 0x00000018U) : 
                              (student_top__DOT__perip_rdata 
                               >> 0x00000010U)));
        student_top__DOT__Core_cpu__DOT__u_mem__DOT__selected_half 
            = (0x0000ffffU & (student_top__DOT__perip_rdata 
                              >> 0x00000010U));
    } else {
        student_top__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte 
            = (0x000000ffU & ((8U & vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U])
                               ? (student_top__DOT__perip_rdata 
                                  >> 8U) : student_top__DOT__perip_rdata));
        student_top__DOT__Core_cpu__DOT__u_mem__DOT__selected_half 
            = (0x0000ffffU & student_top__DOT__perip_rdata);
    }
    vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[0U] 
        = (((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[4U] 
             << 0x0000001fU) | (0x7ffffffcU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[3U] 
                                               >> 1U))) 
           | (3U & vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[0U]));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[1U] 
        = ((3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                  >> 1U)) | ((IData)((((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[2U])) 
                                       << 0x0000003eU) 
                                      | (((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[1U])) 
                                          << 0x0000001eU) 
                                         | ((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[0U])) 
                                            >> 2U)))) 
                             << 2U));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[2U] 
        = (((IData)((((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[2U])) 
                      << 0x0000003eU) | (((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[1U])) 
                                          << 0x0000001eU) 
                                         | ((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[0U])) 
                                            >> 2U)))) 
            >> 0x0000001eU) | ((IData)(((((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[2U])) 
                                          << 0x0000003eU) 
                                         | (((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[1U])) 
                                             << 0x0000001eU) 
                                            | ((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[0U])) 
                                               >> 2U))) 
                                        >> 0x00000020U)) 
                               << 2U));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[3U] 
        = ((0xfffffffcU & vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[3U]) 
           | ((IData)(((((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[2U])) 
                         << 0x0000003eU) | (((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[1U])) 
                                             << 0x0000001eU) 
                                            | ((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[0U])) 
                                               >> 2U))) 
                       >> 0x00000020U)) >> 0x0000001eU));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[3U] 
        = ((3U & vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[3U]) 
           | (((0U == (3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
                             >> 0x0000000bU))) ? ((
                                                   ((- (IData)(
                                                               (1U 
                                                                & ((IData)(student_top__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte) 
                                                                   >> 7U)))) 
                                                    & (- (IData)(
                                                                 (1U 
                                                                  & (~ 
                                                                     (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                                                      >> 0x0000000dU)))))) 
                                                   << 8U) 
                                                  | (IData)(student_top__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte))
                : ((1U == (3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                 >> 0x0000000bU))) ? 
                   ((((- (IData)((1U & ((IData)(student_top__DOT__Core_cpu__DOT__u_mem__DOT__selected_half) 
                                        >> 0x0000000fU)))) 
                      & (- (IData)((1U & (~ (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                             >> 0x0000000dU)))))) 
                     << 0x00000010U) | (IData)(student_top__DOT__Core_cpu__DOT__u_mem__DOT__selected_half))
                    : student_top__DOT__perip_rdata)) 
              << 2U));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[4U] 
        = ((0xfffffffcU & vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[4U]) 
           | (((0U == (3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
                             >> 0x0000000bU))) ? ((
                                                   ((- (IData)(
                                                               (1U 
                                                                & ((IData)(student_top__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte) 
                                                                   >> 7U)))) 
                                                    & (- (IData)(
                                                                 (1U 
                                                                  & (~ 
                                                                     (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                                                      >> 0x0000000dU)))))) 
                                                   << 8U) 
                                                  | (IData)(student_top__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte))
                : ((1U == (3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                 >> 0x0000000bU))) ? 
                   ((((- (IData)((1U & ((IData)(student_top__DOT__Core_cpu__DOT__u_mem__DOT__selected_half) 
                                        >> 0x0000000fU)))) 
                      & (- (IData)((1U & (~ (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                             >> 0x0000000dU)))))) 
                     << 0x00000010U) | (IData)(student_top__DOT__Core_cpu__DOT__u_mem__DOT__selected_half))
                    : student_top__DOT__perip_rdata)) 
              >> 0x0000001eU));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[4U] 
        = ((3U & vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[4U]) 
           | ((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[7U] 
               << 0x0000001fU) | (0x7ffffffcU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                                                 >> 1U))));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[5U] 
        = ((3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                  >> 1U)) | ((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[9U] 
                              << 0x0000001fU) | (0x7ffffffcU 
                                                 & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[8U] 
                                                    >> 1U))));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[6U] 
        = ((3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[9U] 
                  >> 1U)) | ((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[10U] 
                              << 0x0000001fU) | (0x7ffffffcU 
                                                 & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[9U] 
                                                    >> 1U))));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[7U] 
        = (0x0000007fU & ((3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[10U] 
                                 >> 1U)) | (0x0000007cU 
                                            & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[10U] 
                                               >> 1U))));
}

void Vstudent_top___024root___eval_ico(Vstudent_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vstudent_top___024root___eval_ico\n"); );
    Vstudent_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((1ULL & vlSelfRef.__VicoTriggered[0U])) {
        Vstudent_top___024root___ico_sequent__TOP__0(vlSelf);
    }
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vstudent_top___024root___dump_triggers__ico(const VlUnpacked<QData/*63:0*/, 1> &triggers, const std::string &tag);
#endif  // VL_DEBUG

bool Vstudent_top___024root___eval_phase__ico(Vstudent_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vstudent_top___024root___eval_phase__ico\n"); );
    Vstudent_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*0:0*/ __VicoExecute;
    // Body
    Vstudent_top___024root___eval_triggers_vec__ico(vlSelf);
#ifdef VL_DEBUG
    if (VL_UNLIKELY(vlSymsp->_vm_contextp__->debug())) {
        Vstudent_top___024root___dump_triggers__ico(vlSelfRef.__VicoTriggered, "ico"s);
    }
#endif
    __VicoExecute = Vstudent_top___024root___trigger_anySet__ico(vlSelfRef.__VicoTriggered);
    if (__VicoExecute) {
        Vstudent_top___024root___eval_ico(vlSelf);
    }
    return (__VicoExecute);
}

void Vstudent_top___024root___eval_triggers_vec__act(Vstudent_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vstudent_top___024root___eval_triggers_vec__act\n"); );
    Vstudent_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.__VactTriggered[0U] = (QData)((IData)(
                                                    (((((IData)(vlSelfRef.w_clk_50Mhz) 
                                                        & (~ (IData)(vlSelfRef.__Vtrigprevexpr___TOP__w_clk_50Mhz__0))) 
                                                       << 3U) 
                                                      | (((IData)(vlSelfRef.w_clk_rst) 
                                                          & (~ (IData)(vlSelfRef.__Vtrigprevexpr___TOP__w_clk_rst__0))) 
                                                         << 2U)) 
                                                     | ((((IData)(vlSelfRef.student_top__DOT__safe_cpu_rst) 
                                                          & (~ (IData)(vlSelfRef.__Vtrigprevexpr___TOP__student_top__DOT__safe_cpu_rst__0))) 
                                                         << 1U) 
                                                        | ((IData)(vlSelfRef.w_cpu_clk) 
                                                           & (~ (IData)(vlSelfRef.__Vtrigprevexpr___TOP__w_cpu_clk__0)))))));
    vlSelfRef.__Vtrigprevexpr___TOP__w_cpu_clk__0 = vlSelfRef.w_cpu_clk;
    vlSelfRef.__Vtrigprevexpr___TOP__student_top__DOT__safe_cpu_rst__0 
        = vlSelfRef.student_top__DOT__safe_cpu_rst;
    vlSelfRef.__Vtrigprevexpr___TOP__w_clk_rst__0 = vlSelfRef.w_clk_rst;
    vlSelfRef.__Vtrigprevexpr___TOP__w_clk_50Mhz__0 
        = vlSelfRef.w_clk_50Mhz;
}

bool Vstudent_top___024root___trigger_anySet__act(const VlUnpacked<QData/*63:0*/, 1> &in) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vstudent_top___024root___trigger_anySet__act\n"); );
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

void Vstudent_top___024root___nba_sequent__TOP__0(Vstudent_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vstudent_top___024root___nba_sequent__TOP__0\n"); );
    Vstudent_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__count 
        = ((IData)(vlSelfRef.w_clk_rst) ? 0U : (0x0000001fU 
                                                & ((IData)(1U) 
                                                   + (IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__count))));
    vlSelfRef.student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans 
        = ((0x00000010U & (IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__count))
            ? 0x55U : 0xaaU);
    vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output 
        = ((0x0000003fffffffffULL & vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output) 
           | ((QData)((IData)((3U & ((IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans) 
                                     >> 6U)))) << 0x00000026U));
    vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output 
        = ((0x000000ffcfffffffULL & vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output) 
           | ((QData)((IData)((3U & ((IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans) 
                                     >> 4U)))) << 0x0000001cU));
    vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output 
        = ((0x000000fffff3ffffULL & vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output) 
           | ((QData)((IData)((3U & ((IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans) 
                                     >> 2U)))) << 0x00000012U));
    vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output 
        = ((0x000000fffffffcffULL & vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output) 
           | ((QData)((IData)((3U & (IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans)))) 
              << 8U));
}

void Vstudent_top___024root___nba_sequent__TOP__1(Vstudent_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vstudent_top___024root___nba_sequent__TOP__1\n"); );
    Vstudent_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    IData/*31:0*/ __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout;
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout = 0;
    IData/*31:0*/ __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray;
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray = 0;
    CData/*5:0*/ __Vdly__student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__iter_cnt;
    __Vdly__student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__iter_cnt = 0;
    QData/*63:0*/ __Vdly__student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__acc;
    __Vdly__student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__acc = 0;
    IData/*31:0*/ __Vdly__student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__divisor_r;
    __Vdly__student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__divisor_r = 0;
    CData/*7:0*/ __VdlyVal__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0;
    __VdlyVal__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0 = 0;
    CData/*5:0*/ __VdlyDim0__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0;
    __VdlyDim0__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0 = 0;
    CData/*0:0*/ __VdlySet__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0;
    __VdlySet__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0 = 0;
    IData/*31:0*/ __VdlyVal__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0;
    __VdlyVal__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0 = 0;
    CData/*5:0*/ __VdlyDim0__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0;
    __VdlyDim0__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0 = 0;
    CData/*0:0*/ __VdlySet__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0;
    __VdlySet__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0 = 0;
    CData/*7:0*/ __VdlyVal__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v0;
    __VdlyVal__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v0 = 0;
    SData/*15:0*/ __VdlyDim0__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v0;
    __VdlyDim0__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v0 = 0;
    CData/*0:0*/ __VdlySet__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v0;
    __VdlySet__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v0 = 0;
    CData/*7:0*/ __VdlyVal__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v1;
    __VdlyVal__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v1 = 0;
    SData/*15:0*/ __VdlyDim0__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v1;
    __VdlyDim0__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v1 = 0;
    CData/*0:0*/ __VdlySet__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v1;
    __VdlySet__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v1 = 0;
    CData/*7:0*/ __VdlyVal__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v2;
    __VdlyVal__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v2 = 0;
    SData/*15:0*/ __VdlyDim0__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v2;
    __VdlyDim0__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v2 = 0;
    CData/*0:0*/ __VdlySet__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v2;
    __VdlySet__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v2 = 0;
    CData/*7:0*/ __VdlyVal__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v3;
    __VdlyVal__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v3 = 0;
    SData/*15:0*/ __VdlyDim0__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v3;
    __VdlyDim0__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v3 = 0;
    CData/*0:0*/ __VdlySet__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v3;
    __VdlySet__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v3 = 0;
    VlWide<3>/*95:0*/ __Vtemp_33;
    VlWide<3>/*95:0*/ __Vtemp_34;
    VlWide<3>/*95:0*/ __Vtemp_35;
    // Body
    vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__0__KET____DOT__u_ram32m__DOT__mem__v0 = 0U;
    vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__1__KET____DOT__u_ram32m__DOT__mem__v0 = 0U;
    vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__2__KET____DOT__u_ram32m__DOT__mem__v0 = 0U;
    vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__3__KET____DOT__u_ram32m__DOT__mem__v0 = 0U;
    vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__4__KET____DOT__u_ram32m__DOT__mem__v0 = 0U;
    vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__5__KET____DOT__u_ram32m__DOT__mem__v0 = 0U;
    vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__6__KET____DOT__u_ram32m__DOT__mem__v0 = 0U;
    vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__7__KET____DOT__u_ram32m__DOT__mem__v0 = 0U;
    vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__8__KET____DOT__u_ram32m__DOT__mem__v0 = 0U;
    vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__9__KET____DOT__u_ram32m__DOT__mem__v0 = 0U;
    vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__10__KET____DOT__u_ram32m__DOT__mem__v0 = 0U;
    vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__11__KET____DOT__u_ram32m__DOT__mem__v0 = 0U;
    vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__12__KET____DOT__u_ram32m__DOT__mem__v0 = 0U;
    vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__13__KET____DOT__u_ram32m__DOT__mem__v0 = 0U;
    vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__14__KET____DOT__u_ram32m__DOT__mem__v0 = 0U;
    vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__15__KET____DOT__u_ram32m__DOT__mem__v0 = 0U;
    __VdlySet__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0 = 0U;
    __VdlySet__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0 = 0U;
    __VdlySet__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v0 = 0U;
    __VdlySet__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v1 = 0U;
    __VdlySet__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v2 = 0U;
    __VdlySet__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v3 = 0U;
    __Vdly__student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__divisor_r 
        = vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__divisor_r;
    __Vdly__student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__iter_cnt 
        = vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__iter_cnt;
    __Vdly__student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__acc 
        = vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__acc;
    if (vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__we) {
        vlSelfRef.__VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__0__KET____DOT__u_ram32m__DOT__mem__v0 
            = (3U & vlSelfRef.student_top__DOT__Core_cpu__DOT__u_wbu__DOT__wb_data);
        vlSelfRef.__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__0__KET____DOT__u_ram32m__DOT__mem__v0 
            = (0x0000001fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                              >> 2U));
        vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__0__KET____DOT__u_ram32m__DOT__mem__v0 = 1U;
        vlSelfRef.__VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__1__KET____DOT__u_ram32m__DOT__mem__v0 
            = (3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__u_wbu__DOT__wb_data 
                     >> 2U));
        vlSelfRef.__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__1__KET____DOT__u_ram32m__DOT__mem__v0 
            = (0x0000001fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                              >> 2U));
        vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__1__KET____DOT__u_ram32m__DOT__mem__v0 = 1U;
        vlSelfRef.__VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__2__KET____DOT__u_ram32m__DOT__mem__v0 
            = (3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__u_wbu__DOT__wb_data 
                     >> 4U));
        vlSelfRef.__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__2__KET____DOT__u_ram32m__DOT__mem__v0 
            = (0x0000001fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                              >> 2U));
        vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__2__KET____DOT__u_ram32m__DOT__mem__v0 = 1U;
        vlSelfRef.__VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__3__KET____DOT__u_ram32m__DOT__mem__v0 
            = (3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__u_wbu__DOT__wb_data 
                     >> 6U));
        vlSelfRef.__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__3__KET____DOT__u_ram32m__DOT__mem__v0 
            = (0x0000001fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                              >> 2U));
        vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__3__KET____DOT__u_ram32m__DOT__mem__v0 = 1U;
        vlSelfRef.__VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__4__KET____DOT__u_ram32m__DOT__mem__v0 
            = (3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__u_wbu__DOT__wb_data 
                     >> 8U));
        vlSelfRef.__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__4__KET____DOT__u_ram32m__DOT__mem__v0 
            = (0x0000001fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                              >> 2U));
        vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__4__KET____DOT__u_ram32m__DOT__mem__v0 = 1U;
        vlSelfRef.__VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__5__KET____DOT__u_ram32m__DOT__mem__v0 
            = (3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__u_wbu__DOT__wb_data 
                     >> 0x0000000aU));
        vlSelfRef.__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__5__KET____DOT__u_ram32m__DOT__mem__v0 
            = (0x0000001fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                              >> 2U));
        vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__5__KET____DOT__u_ram32m__DOT__mem__v0 = 1U;
        vlSelfRef.__VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__6__KET____DOT__u_ram32m__DOT__mem__v0 
            = (3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__u_wbu__DOT__wb_data 
                     >> 0x0000000cU));
        vlSelfRef.__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__6__KET____DOT__u_ram32m__DOT__mem__v0 
            = (0x0000001fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                              >> 2U));
        vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__6__KET____DOT__u_ram32m__DOT__mem__v0 = 1U;
        vlSelfRef.__VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__7__KET____DOT__u_ram32m__DOT__mem__v0 
            = (3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__u_wbu__DOT__wb_data 
                     >> 0x0000000eU));
        vlSelfRef.__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__7__KET____DOT__u_ram32m__DOT__mem__v0 
            = (0x0000001fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                              >> 2U));
        vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__7__KET____DOT__u_ram32m__DOT__mem__v0 = 1U;
        vlSelfRef.__VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__8__KET____DOT__u_ram32m__DOT__mem__v0 
            = (3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__u_wbu__DOT__wb_data 
                     >> 0x00000010U));
        vlSelfRef.__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__8__KET____DOT__u_ram32m__DOT__mem__v0 
            = (0x0000001fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                              >> 2U));
        vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__8__KET____DOT__u_ram32m__DOT__mem__v0 = 1U;
        vlSelfRef.__VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__9__KET____DOT__u_ram32m__DOT__mem__v0 
            = (3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__u_wbu__DOT__wb_data 
                     >> 0x00000012U));
        vlSelfRef.__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__9__KET____DOT__u_ram32m__DOT__mem__v0 
            = (0x0000001fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                              >> 2U));
        vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__9__KET____DOT__u_ram32m__DOT__mem__v0 = 1U;
        vlSelfRef.__VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__10__KET____DOT__u_ram32m__DOT__mem__v0 
            = (3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__u_wbu__DOT__wb_data 
                     >> 0x00000014U));
        vlSelfRef.__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__10__KET____DOT__u_ram32m__DOT__mem__v0 
            = (0x0000001fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                              >> 2U));
        vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__10__KET____DOT__u_ram32m__DOT__mem__v0 = 1U;
        vlSelfRef.__VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__11__KET____DOT__u_ram32m__DOT__mem__v0 
            = (3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__u_wbu__DOT__wb_data 
                     >> 0x00000016U));
        vlSelfRef.__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__11__KET____DOT__u_ram32m__DOT__mem__v0 
            = (0x0000001fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                              >> 2U));
        vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__11__KET____DOT__u_ram32m__DOT__mem__v0 = 1U;
        vlSelfRef.__VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__12__KET____DOT__u_ram32m__DOT__mem__v0 
            = (3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__u_wbu__DOT__wb_data 
                     >> 0x00000018U));
        vlSelfRef.__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__12__KET____DOT__u_ram32m__DOT__mem__v0 
            = (0x0000001fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                              >> 2U));
        vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__12__KET____DOT__u_ram32m__DOT__mem__v0 = 1U;
        vlSelfRef.__VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__13__KET____DOT__u_ram32m__DOT__mem__v0 
            = (3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__u_wbu__DOT__wb_data 
                     >> 0x0000001aU));
        vlSelfRef.__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__13__KET____DOT__u_ram32m__DOT__mem__v0 
            = (0x0000001fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                              >> 2U));
        vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__13__KET____DOT__u_ram32m__DOT__mem__v0 = 1U;
        vlSelfRef.__VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__14__KET____DOT__u_ram32m__DOT__mem__v0 
            = (3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__u_wbu__DOT__wb_data 
                     >> 0x0000001cU));
        vlSelfRef.__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__14__KET____DOT__u_ram32m__DOT__mem__v0 
            = (0x0000001fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                              >> 2U));
        vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__14__KET____DOT__u_ram32m__DOT__mem__v0 = 1U;
        vlSelfRef.__VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__15__KET____DOT__u_ram32m__DOT__mem__v0 
            = (vlSelfRef.student_top__DOT__Core_cpu__DOT__u_wbu__DOT__wb_data 
               >> 0x0000001eU);
        vlSelfRef.__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__15__KET____DOT__u_ram32m__DOT__mem__v0 
            = (0x0000001fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                              >> 2U));
        vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__15__KET____DOT__u_ram32m__DOT__mem__v0 = 1U;
    }
    if (vlSelfRef.student_top__DOT__Core_cpu__DOT____Vcellinp__u_bp__mem_is_branch_i) {
        if ((4U & vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[3U])) {
            __VdlyVal__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0 
                = ((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[3U] 
                    << 0x0000001eU) | (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[2U] 
                                       >> 2U));
            __VdlyDim0__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0 
                = (0x0000003fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[9U] 
                                  >> 0x0000000aU));
            __VdlySet__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0 = 1U;
        }
        __VdlyVal__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0 
            = (0x000000ffU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[9U] 
                              >> 0x00000010U));
        __VdlyDim0__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0 
            = (0x0000003fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[9U] 
                              >> 0x0000000aU));
        __VdlySet__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0 = 1U;
    }
    if ((1U & (IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__actual_wea))) {
        __VdlyVal__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v0 
            = (0x000000ffU & vlSelfRef.student_top__DOT__perip_wdata);
        __VdlyDim0__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v0 
            = (0x0000ffffU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                              >> 5U));
        __VdlySet__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v0 = 1U;
    }
    if ((2U & (IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__actual_wea))) {
        __VdlyVal__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v1 
            = (0x000000ffU & (vlSelfRef.student_top__DOT__perip_wdata 
                              >> 8U));
        __VdlyDim0__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v1 
            = (0x0000ffffU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                              >> 5U));
        __VdlySet__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v1 = 1U;
    }
    if ((4U & (IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__actual_wea))) {
        __VdlyVal__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v2 
            = (0x000000ffU & (vlSelfRef.student_top__DOT__perip_wdata 
                              >> 0x10U));
        __VdlyDim0__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v2 
            = (0x0000ffffU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                              >> 5U));
        __VdlySet__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v2 = 1U;
    }
    if ((8U & (IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__actual_wea))) {
        __VdlyVal__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v3 
            = (vlSelfRef.student_top__DOT__perip_wdata 
               >> 0x18U);
        __VdlyDim0__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v3 
            = (0x0000ffffU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                              >> 5U));
        __VdlySet__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v3 = 1U;
    }
    if (vlSelfRef.w_clk_rst) {
        vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_gray_cpu_d2 = 0U;
        vlSelfRef.student_top__DOT__bridge_inst__DOT__LED = 0U;
        vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_wdata = 0U;
        vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_gray_cpu_d1 = 0U;
    } else {
        vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_gray_cpu_d2 
            = vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_gray_cpu_d1;
        if (vlSelfRef.student_top__DOT__perip_wen) {
            if ((0x80200040U == (0xfffffffcU & ((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                                                 << 0x0000001dU) 
                                                | (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                                                   >> 3U))))) {
                vlSelfRef.student_top__DOT__bridge_inst__DOT__LED 
                    = vlSelfRef.student_top__DOT__perip_wdata;
            }
            if ((0x80200040U != (0xfffffffcU & ((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                                                 << 0x0000001dU) 
                                                | (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                                                   >> 3U))))) {
                if ((0x80200020U == (0xfffffffcU & 
                                     ((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                                       << 0x0000001dU) 
                                      | (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                                         >> 3U))))) {
                    vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_wdata 
                        = vlSelfRef.student_top__DOT__perip_wdata;
                }
            }
        }
        vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_gray_cpu_d1 
            = (vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin 
               ^ VL_SHIFTR_III(32,32,32, vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin, 1U));
    }
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__valid_r 
        = ((1U & (~ (IData)(vlSelfRef.student_top__DOT__safe_cpu_rst))) 
           && (4U == (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__state)));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__valid_e3 
        = ((1U & (~ (IData)(vlSelfRef.student_top__DOT__safe_cpu_rst))) 
           && (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__valid_e2));
    vlSelfRef.student_top__DOT__bridge_inst__DOT__dram_rdata 
        = vlSelfRef.student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem
        [(0x0000ffffU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                         >> 5U))];
    if (vlSelfRef.student_top__DOT__safe_cpu_rst) {
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__rs2_reg_e1 = 0ULL;
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__rs1_reg_e1 = 0ULL;
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__stage3_res = 0U;
        __Vdly__student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__iter_cnt = 0U;
        __Vdly__student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__acc = 0ULL;
        __Vdly__student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__divisor_r = 0U;
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__is_rem_r = 0U;
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__result_neg_r = 0U;
        vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_valid = 0U;
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__stage2_res = 0U;
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__state = 0U;
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__sel_high_e1 = 0U;
    } else {
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__stage3_res 
            = vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__stage2_res;
        if (((0U == (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__state)) 
             & (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__div_valid_in))) {
            __Vdly__student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__iter_cnt = 0U;
            __Vdly__student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__acc 
                = (QData)((IData)(((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__dividend_neg)
                                    ? (- vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__dividend_signed)
                                    : vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__dividend_signed)));
            __Vdly__student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__divisor_r 
                = ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__divisor_neg)
                    ? (- vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__divisor_signed)
                    : vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__divisor_signed);
            if ((1U & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl)) {
                vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__is_rem_r = 1U;
                vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__result_neg_r 
                    = vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__dividend_neg;
            } else {
                vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__is_rem_r = 0U;
                vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__result_neg_r 
                    = ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__dividend_neg) 
                       ^ (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__divisor_neg));
            }
        } else if ((2U == (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__state))) {
            __Vdly__student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__iter_cnt 
                = (0x0000003fU & ((IData)(1U) + (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__iter_cnt)));
            __Vdly__student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__acc 
                = (vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__acc 
                   << 1U);
            if (((IData)((vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__acc 
                          >> 0x20U)) >= vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__divisor_r)) {
                __Vdly__student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__acc 
                    = ((0x00000000ffffffffULL & __Vdly__student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__acc) 
                       | ((QData)((IData)(((IData)(
                                                   (vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__acc 
                                                    >> 0x20U)) 
                                           - vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__divisor_r))) 
                          << 0x00000020U));
                __Vdly__student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__acc 
                    = (1ULL | __Vdly__student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__acc);
            }
        }
        if ((1U & (~ (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_stall_w)))) {
            vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_valid 
                = vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_valid;
        }
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__stage2_res 
            = ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__sel_high_e1)
                ? vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__mul_result[1U]
                : vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__mul_result[0U]);
        if (vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__mul_valid_in) {
            vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__rs2_reg_e1 
                = (((QData)((IData)(((vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl 
                                      >> 4U) & (vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__divisor_signed 
                                                >> 0x0000001fU)))) 
                    << 0x00000020U) | (QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__divisor_signed)));
            vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__rs1_reg_e1 
                = (((QData)((IData)(((vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl 
                                      >> 5U) & (vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__dividend_signed 
                                                >> 0x0000001fU)))) 
                    << 0x00000020U) | (QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__dividend_signed)));
            vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__sel_high_e1 
                = (1U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl 
                         >> 3U));
        }
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__state 
            = vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__next_state;
    }
    if ((1U & (~ (IData)(vlSelfRef.student_top__DOT__safe_cpu_rst)))) {
        if ((1U & (~ (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_hold)))) {
            vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd_valid 
                = (1U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_ctrl 
                         >> 0x00000010U));
            vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd 
                = (0x0000001fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[8U] 
                                  >> 3U));
            vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl 
                = ((((((((((0x00007013U == (0x0000707fU 
                                            & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                           | ((0x00000013U == (0x0000707fU 
                                               & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                              | ((0x00002013U == (0x0000707fU 
                                                  & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                 | ((0x00003013U == 
                                     (0x0000707fU & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                    | ((0x00006013U 
                                        == (0x0000707fU 
                                            & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                       | ((0x00004013U 
                                           == (0x0000707fU 
                                               & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                          | ((0x00001013U 
                                              == (0xfc00707fU 
                                                  & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                             | ((0x00005013U 
                                                 == 
                                                 (0xfc00707fU 
                                                  & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                | ((0x40005013U 
                                                    == 
                                                    (0xfc00707fU 
                                                     & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                   | ((0x00000037U 
                                                       == 
                                                       (0x0000007fU 
                                                        & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                      | ((0x00000017U 
                                                          == 
                                                          (0x0000007fU 
                                                           & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                         | ((0x00000033U 
                                                             == 
                                                             (0xfe00707fU 
                                                              & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                            | ((0x40000033U 
                                                                == 
                                                                (0xfe00707fU 
                                                                 & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                               | ((0x00002033U 
                                                                   == 
                                                                   (0xfe00707fU 
                                                                    & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                  | ((0x00003033U 
                                                                      == 
                                                                      (0xfe00707fU 
                                                                       & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                     | ((0x00004033U 
                                                                         == 
                                                                         (0xfe00707fU 
                                                                          & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                        | ((0x00006033U 
                                                                            == 
                                                                            (0xfe00707fU 
                                                                             & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                           | ((0x00007033U 
                                                                               == 
                                                                               (0xfe00707fU 
                                                                                & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                              | ((0x00001033U 
                                                                                == 
                                                                                (0xfe00707fU 
                                                                                & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                                | (IData)(vlSelfRef.__VdfgRegularize_hebeb780c_0_19)))))))))))))))))))) 
                          << 3U) | ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__load_o) 
                                    << 2U)) | ((((0x00000023U 
                                                  == 
                                                  (0x0000707fU 
                                                   & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                 | ((0x00001023U 
                                                     == 
                                                     (0x0000707fU 
                                                      & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                    | (0x00002023U 
                                                       == 
                                                       (0x0000707fU 
                                                        & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])))) 
                                                << 1U) 
                                               | ((0x00000063U 
                                                   == 
                                                   (0x0000707fU 
                                                    & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                  | ((0x00001063U 
                                                      == 
                                                      (0x0000707fU 
                                                       & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                     | ((0x00004063U 
                                                         == 
                                                         (0x0000707fU 
                                                          & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                        | ((0x00005063U 
                                                            == 
                                                            (0x0000707fU 
                                                             & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                           | ((0x00006063U 
                                                               == 
                                                               (0x0000707fU 
                                                                & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                              | (0x00007063U 
                                                                 == 
                                                                 (0x0000707fU 
                                                                  & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U]))))))))) 
                       << 9U) | ((((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT__u_decoder__DOT__is_jump) 
                                   | ((0x00000037U 
                                       == (0x0000007fU 
                                           & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                      | ((0x00000017U 
                                          == (0x0000007fU 
                                              & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                         | ((0x00000013U 
                                             == (0x0000707fU 
                                                 & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                            | ((0x00001013U 
                                                == 
                                                (0xfc00707fU 
                                                 & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                               | ((0x00002013U 
                                                   == 
                                                   (0x0000707fU 
                                                    & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                  | ((0x00003013U 
                                                      == 
                                                      (0x0000707fU 
                                                       & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                     | ((0x00004013U 
                                                         == 
                                                         (0x0000707fU 
                                                          & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                        | ((0x00005013U 
                                                            == 
                                                            (0xfc00707fU 
                                                             & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                           | ((0x40005013U 
                                                               == 
                                                               (0xfc00707fU 
                                                                & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                              | ((0x00006013U 
                                                                  == 
                                                                  (0x0000707fU 
                                                                   & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                 | ((0x00007013U 
                                                                     == 
                                                                     (0x0000707fU 
                                                                      & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                    | ((0x00000033U 
                                                                        == 
                                                                        (0xfe00707fU 
                                                                         & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                       | ((0x40000033U 
                                                                           == 
                                                                           (0xfe00707fU 
                                                                            & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                          | ((0x00001033U 
                                                                              == 
                                                                              (0xfe00707fU 
                                                                               & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                             | ((0x00002033U 
                                                                                == 
                                                                                (0xfe00707fU 
                                                                                & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                                | ((0x00003033U 
                                                                                == 
                                                                                (0xfe00707fU 
                                                                                & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                                | ((0x00004033U 
                                                                                == 
                                                                                (0xfe00707fU 
                                                                                & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                                | ((IData)(vlSelfRef.__VdfgRegularize_hebeb780c_0_19) 
                                                                                | ((0x00006033U 
                                                                                == 
                                                                                (0xfe00707fU 
                                                                                & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                                | ((0x00007033U 
                                                                                == 
                                                                                (0xfe00707fU 
                                                                                & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                                | ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__load_o) 
                                                                                | ((0x02000033U 
                                                                                == 
                                                                                (0xfe00707fU 
                                                                                & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                                | ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__mul_rs1_sign_o) 
                                                                                | ((0x02003033U 
                                                                                == 
                                                                                (0xfe00707fU 
                                                                                & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                                                | (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__div_o)))))))))))))))))))))))))) 
                                  << 8U) | (((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT__u_decoder__DOT__is_jump) 
                                             << 7U) 
                                            | ((0x00000067U 
                                                == 
                                                (0x0000707fU 
                                                 & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                               << 6U)))) 
                     | (((IData)((0x00004003U == (0x0000407fU 
                                                  & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U]))) 
                         << 5U) | (((((3U == (0x0000007fU 
                                              & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                      | (0x23U == (0x0000007fU 
                                                   & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])))
                                      ? (3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                               >> 0x0000000cU))
                                      : 2U) << 3U) 
                                   | (7U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                            >> 0x0000000cU))))) 
                    << 0x00000010U) | (((((0x37U == 
                                           (0x0000007fU 
                                            & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U]))
                                           ? 0x0eU : 
                                          (((0x33U 
                                             == (0x0000007fU 
                                                 & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                            | (0x13U 
                                               == (0x0000007fU 
                                                   & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])))
                                            ? (((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT__u_decoder__DOT__use_alt) 
                                                << 3U) 
                                               | (7U 
                                                  & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                     >> 0x0000000cU)))
                                            : (8U & 
                                               (- (IData)(
                                                          (0x63U 
                                                           == 
                                                           (0x0000007fU 
                                                            & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U]))))))) 
                                         << 0x0000000cU) 
                                        | ((((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT__u_decoder__DOT__is_jump)
                                              ? 2U : 
                                             ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__load_o)
                                               ? 1U
                                               : (3U 
                                                  & (- (IData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__mul_o)))))) 
                                            << 0x0000000aU) 
                                           | (((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs1_sel_o) 
                                               << 9U) 
                                              | ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs2_sel_o) 
                                                 << 8U)))) 
                                       | ((((((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_pred_taken) 
                                              << 3U) 
                                             | ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__mul_o) 
                                                << 2U)) 
                                            | (((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__mul_rs1_sign_o) 
                                                << 1U) 
                                               | (0x02001033U 
                                                  == 
                                                  (0xfe00707fU 
                                                   & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])))) 
                                           << 4U) | 
                                          ((((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__mul_sel_hign_o) 
                                             << 3U) 
                                            | ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__div_o) 
                                               << 2U)) 
                                           | ((((0x02004033U 
                                                 == 
                                                 (0xfe00707fU 
                                                  & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                | (0x02006033U 
                                                   == 
                                                   (0xfe00707fU 
                                                    & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U]))) 
                                               << 1U) 
                                              | (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__div_rem_o))))));
        }
        if ((1U & (~ (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_stall_w)))) {
            vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_ctrl 
                = vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_ctrl;
            vlSelfRef.student_top__DOT__Core_cpu__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd_valid 
                = (1U & ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_ctrl) 
                         >> 5U));
            vlSelfRef.student_top__DOT__Core_cpu__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd 
                = (0x0000001fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[5U] 
                                  >> 2U));
        }
    }
    if (__VdlySet__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0) {
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_target[__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0] 
            = __VdlyVal__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_target__v0;
    }
    if (__VdlySet__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0) {
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag[__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0] 
            = __VdlyVal__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag__v0;
    }
    if (__VdlySet__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v0) {
        vlSelfRef.student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem[__VdlyDim0__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v0] 
            = ((0xffffff00U & vlSelfRef.student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem
                [__VdlyDim0__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v0]) 
               | (IData)(__VdlyVal__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v0));
    }
    if (__VdlySet__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v1) {
        vlSelfRef.student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem[__VdlyDim0__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v1] 
            = ((0xffff00ffU & vlSelfRef.student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem
                [__VdlyDim0__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v1]) 
               | ((IData)(__VdlyVal__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v1) 
                  << 8U));
    }
    if (__VdlySet__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v2) {
        vlSelfRef.student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem[__VdlyDim0__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v2] 
            = ((0xff00ffffU & vlSelfRef.student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem
                [__VdlyDim0__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v2]) 
               | ((IData)(__VdlyVal__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v2) 
                  << 0x00000010U));
    }
    if (__VdlySet__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v3) {
        vlSelfRef.student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem[__VdlyDim0__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v3] 
            = ((0x00ffffffU & vlSelfRef.student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem
                [__VdlyDim0__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v3]) 
               | ((IData)(__VdlyVal__student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem__v3) 
                  << 0x00000018U));
    }
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__divisor_r 
        = __Vdly__student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__divisor_r;
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__iter_cnt 
        = __Vdly__student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__iter_cnt;
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__acc 
        = __Vdly__student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__acc;
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray 
        = vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_gray_cpu_d2;
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout = 0;
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0x7fffffffU & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x80000000U & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray));
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xbfffffffU & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x40000000U & ((0x40000000U & (__Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xc0000000U & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xdfffffffU & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x20000000U & ((0x60000000U & (__Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xe0000000U & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xefffffffU & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x10000000U & ((0x70000000U & (__Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xf0000000U & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xf7ffffffU & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x08000000U & ((0x78000000U & (__Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xf8000000U & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfbffffffU & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x04000000U & ((0x7c000000U & (__Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xfc000000U & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfdffffffU & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x02000000U & ((0x7e000000U & (__Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xfe000000U & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfeffffffU & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x01000000U & ((0x7f000000U & (__Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xff000000U & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xff7fffffU & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00800000U & ((0x7f800000U & (__Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xff800000U & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffbfffffU & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00400000U & ((0x7fc00000U & (__Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xffc00000U & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffdfffffU & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00200000U & ((0x7fe00000U & (__Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xffe00000U & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffefffffU & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00100000U & ((0x7ff00000U & (__Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xfff00000U & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfff7ffffU & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00080000U & ((0x7ff80000U & (__Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xfff80000U & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffbffffU & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00040000U & ((0x7ffc0000U & (__Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xfffc0000U & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffdffffU & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00020000U & ((0x7ffe0000U & (__Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xfffe0000U & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffeffffU & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00010000U & ((0x7fff0000U & (__Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xffff0000U & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffff7fffU & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00008000U & ((0x7fff8000U & (__Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xffff8000U & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffffbfffU & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00004000U & ((0x7fffc000U & (__Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xffffc000U & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffffdfffU & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00002000U & ((0x7fffe000U & (__Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xffffe000U & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffffefffU & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00001000U & ((0x7ffff000U & (__Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xfffff000U & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffff7ffU & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00000800U & ((0x7ffff800U & (__Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xfffff800U & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffffbffU & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00000400U & ((0x7ffffc00U & (__Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xfffffc00U & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffffdffU & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00000200U & ((0x7ffffe00U & (__Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xfffffe00U & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffffeffU & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00000100U & ((0x7fffff00U & (__Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xffffff00U & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffffff7fU & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00000080U & ((0x7fffff80U & (__Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xffffff80U & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffffffbfU & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00000040U & ((0x7fffffc0U & (__Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xffffffc0U & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffffffdfU & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00000020U & ((0x7fffffe0U & (__Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xffffffe0U & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xffffffefU & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (0x00000010U & ((0x7ffffff0U & (__Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                             >> 1U)) 
                             ^ (0xfffffff0U & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffffff7U & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (8U & ((0x7ffffff8U & (__Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                    >> 1U)) ^ (0xfffffff8U 
                                               & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffffffbU & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (4U & ((0x7ffffffcU & (__Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                    >> 1U)) ^ (0xfffffffcU 
                                               & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffffffdU & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (2U & ((0x7ffffffeU & (__Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                                    >> 1U)) ^ (0xfffffffeU 
                                               & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray))));
    __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
        = ((0xfffffffeU & __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout) 
           | (1U & ((__Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout 
                     >> 1U) ^ __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray)));
    vlSelfRef.student_top__DOT__bridge_inst__DOT__cnt_rdata 
        = __Vfunc_student_top__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout;
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__valid_e2 
        = ((1U & (~ (IData)(vlSelfRef.student_top__DOT__safe_cpu_rst))) 
           && (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__valid_e1));
    vlSelfRef.virtual_led = vlSelfRef.student_top__DOT__bridge_inst__DOT__LED;
    vlSelfRef.virtual_wb_valid = vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_valid;
    __Vtemp_33[0U] = (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__rs2_reg_e1);
    __Vtemp_33[1U] = (IData)((vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__rs2_reg_e1 
                              >> 0x00000020U));
    __Vtemp_33[2U] = 0U;
    __Vtemp_34[0U] = (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__rs1_reg_e1);
    __Vtemp_34[1U] = (IData)((vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__rs1_reg_e1 
                              >> 0x00000020U));
    __Vtemp_34[2U] = 0U;
    VL_MUL_W(3, __Vtemp_35, __Vtemp_33, __Vtemp_34);
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__mul_result[0U] 
        = __Vtemp_35[0U];
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__mul_result[1U] 
        = __Vtemp_35[1U];
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__mul_result[2U] 
        = (3U & __Vtemp_35[2U]);
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__valid_e1 
        = ((1U & (~ (IData)(vlSelfRef.student_top__DOT__safe_cpu_rst))) 
           && (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__mul_valid_in));
}

void Vstudent_top___024root___nba_sequent__TOP__2(Vstudent_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vstudent_top___024root___nba_sequent__TOP__2\n"); );
    Vstudent_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    SData/*15:0*/ __Vdly__student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms;
    __Vdly__student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms = 0;
    // Body
    __Vdly__student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms 
        = vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms;
    if (vlSelfRef.w_clk_rst) {
        __Vdly__student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms = 0U;
        vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin = 0U;
    } else {
        __Vdly__student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms 
            = ((IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_enable_cnt_d2)
                ? ((0xc34fU == (IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms))
                    ? 0U : (0x0000ffffU & ((IData)(1U) 
                                           + (IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms))))
                : 0U);
        vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin 
            = (((IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_enable_cnt_d2) 
                & (0xc34fU == (IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms)))
                ? ((IData)(1U) + vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin)
                : vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin);
    }
    vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms 
        = __Vdly__student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms;
    vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_enable_cnt_d2 
        = ((1U & (~ (IData)(vlSelfRef.w_clk_rst))) 
           && (IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_enable_cnt_d1));
    vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_enable_cnt_d1 
        = ((1U & (~ (IData)(vlSelfRef.w_clk_rst))) 
           && (IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT__cnt_enable_cpu));
}

void Vstudent_top___024root___nba_sequent__TOP__3(Vstudent_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vstudent_top___024root___nba_sequent__TOP__3\n"); );
    Vstudent_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*0:0*/ __Vdly__student_top__DOT__Core_cpu__DOT__u_pc_reg__DOT__rst_done;
    __Vdly__student_top__DOT__Core_cpu__DOT__u_pc_reg__DOT__rst_done = 0;
    CData/*0:0*/ __VdlySet__student_top__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v0;
    __VdlySet__student_top__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v0 = 0;
    CData/*1:0*/ __VdlyVal__student_top__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64;
    __VdlyVal__student_top__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64 = 0;
    CData/*5:0*/ __VdlyDim0__student_top__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64;
    __VdlyDim0__student_top__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64 = 0;
    CData/*0:0*/ __VdlySet__student_top__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64;
    __VdlySet__student_top__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64 = 0;
    CData/*0:0*/ __VdlySet__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v0;
    __VdlySet__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v0 = 0;
    CData/*5:0*/ __VdlyDim0__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v64;
    __VdlyDim0__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v64 = 0;
    CData/*0:0*/ __VdlySet__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v64;
    __VdlySet__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v64 = 0;
    IData/*31:0*/ __Vilp1;
    IData/*31:0*/ __Vilp2;
    // Body
    __VdlySet__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v0 = 0U;
    __VdlySet__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v64 = 0U;
    __VdlySet__student_top__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v0 = 0U;
    __VdlySet__student_top__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64 = 0U;
    __Vdly__student_top__DOT__Core_cpu__DOT__u_pc_reg__DOT__rst_done 
        = vlSelfRef.student_top__DOT__Core_cpu__DOT__u_pc_reg__DOT__rst_done;
    vlSelfRef.__Vdly__student_top__DOT__Core_cpu__DOT__pc_curr 
        = vlSelfRef.student_top__DOT__Core_cpu__DOT__pc_curr;
    if (vlSelfRef.student_top__DOT__safe_cpu_rst) {
        __VdlySet__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v0 = 1U;
        __VdlySet__student_top__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v0 = 1U;
        vlSelfRef.__Vdly__student_top__DOT__Core_cpu__DOT__pc_curr = 0x80000000U;
        __Vdly__student_top__DOT__Core_cpu__DOT__u_pc_reg__DOT__rst_done = 0U;
        vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_pred_taken = 0U;
    } else {
        if (vlSelfRef.student_top__DOT__Core_cpu__DOT____Vcellinp__u_bp__mem_is_branch_i) {
            __VdlyDim0__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v64 
                = (0x0000003fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[9U] 
                                  >> 0x0000000aU));
            __VdlySet__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v64 = 1U;
            __VdlyVal__student_top__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64 
                = ((2U & vlSelfRef.student_top__DOT__Core_cpu__DOT__u_bp__DOT__bht_state
                    [(0x0000003fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[9U] 
                                     >> 0x0000000aU))])
                    ? ((1U & vlSelfRef.student_top__DOT__Core_cpu__DOT__u_bp__DOT__bht_state
                        [(0x0000003fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[9U] 
                                         >> 0x0000000aU))])
                        ? ((4U & vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[3U])
                            ? 3U : 2U) : ((4U & vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[3U])
                                           ? 3U : 1U))
                    : ((1U & vlSelfRef.student_top__DOT__Core_cpu__DOT__u_bp__DOT__bht_state
                        [(0x0000003fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[9U] 
                                         >> 0x0000000aU))])
                        ? ((4U & vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[3U])
                            ? 2U : 0U) : ((4U & vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[3U])
                                           ? 1U : 0U)));
            __VdlyDim0__student_top__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64 
                = (0x0000003fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[9U] 
                                  >> 0x0000000aU));
            __VdlySet__student_top__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64 = 1U;
        }
        if ((1U & (~ (((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_stall_w) 
                       | (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__div_stall)) 
                      || (IData)(vlSelfRef.__VdfgRegularize_hebeb780c_0_12))))) {
            if (vlSelfRef.student_top__DOT__Core_cpu__DOT__u_pc_reg__DOT__rst_done) {
                vlSelfRef.__Vdly__student_top__DOT__Core_cpu__DOT__pc_curr 
                    = ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_control__DOT__jump_req)
                        ? ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT____Vcellout__u_jump_check__actual_taken)
                            ? vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_jump_check__DOT__real_target_pc
                            : vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[1U])
                        : ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__if_pred_taken)
                            ? vlSelfRef.student_top__DOT__Core_cpu__DOT__if_pred_target
                            : ((IData)(4U) + vlSelfRef.student_top__DOT__Core_cpu__DOT__pc_curr)));
            } else {
                vlSelfRef.__Vdly__student_top__DOT__Core_cpu__DOT__pc_curr = 0x80000000U;
                __Vdly__student_top__DOT__Core_cpu__DOT__u_pc_reg__DOT__rst_done = 1U;
            }
        }
        if ((1U & (~ (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_hold)))) {
            vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_pred_taken 
                = vlSelfRef.student_top__DOT__Core_cpu__DOT__if_pred_taken;
        }
    }
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_mem__DOT__mem_wait_q 
        = ((~ (IData)(vlSelfRef.student_top__DOT__safe_cpu_rst)) 
           & (((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
                >> 0x00000013U) & (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_valid)) 
              & (~ (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_mem__DOT__mem_wait_q))));
    if (__VdlySet__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v0) {
        __Vilp1 = 0U;
        while ((__Vilp1 <= 0x0000003fU)) {
            vlSelfRef.student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid[__Vilp1] = 0U;
            __Vilp1 = ((IData)(1U) + __Vilp1);
        }
    }
    if (__VdlySet__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v64) {
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid[__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid__v64] = 1U;
    }
    if (__VdlySet__student_top__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v0) {
        __Vilp2 = 0U;
        while ((__Vilp2 <= 0x0000003fU)) {
            vlSelfRef.student_top__DOT__Core_cpu__DOT__u_bp__DOT__bht_state[__Vilp2] = 1U;
            __Vilp2 = ((IData)(1U) + __Vilp2);
        }
    }
    if (__VdlySet__student_top__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64) {
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_bp__DOT__bht_state[__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64] 
            = __VdlyVal__student_top__DOT__Core_cpu__DOT__u_bp__DOT__bht_state__v64;
    }
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_pc_reg__DOT__rst_done 
        = __Vdly__student_top__DOT__Core_cpu__DOT__u_pc_reg__DOT__rst_done;
}

extern const VlUnpacked<CData/*6:0*/, 16> Vstudent_top__ConstPool__TABLE_h150c8023_0;

void Vstudent_top___024root___nba_comb__TOP__0(Vstudent_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vstudent_top___024root___nba_comb__TOP__0\n"); );
    Vstudent_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*6:0*/ student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg4;
    student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg4 = 0;
    CData/*6:0*/ student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg3;
    student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg3 = 0;
    CData/*6:0*/ student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg2;
    student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg2 = 0;
    CData/*6:0*/ student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg1;
    student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg1 = 0;
    CData/*3:0*/ __Vtableidx2;
    __Vtableidx2 = 0;
    CData/*3:0*/ __Vtableidx3;
    __Vtableidx3 = 0;
    CData/*3:0*/ __Vtableidx4;
    __Vtableidx4 = 0;
    CData/*3:0*/ __Vtableidx5;
    __Vtableidx5 = 0;
    // Body
    if ((0x00000010U & (IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__count))) {
        vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__digit1 
            = (0x0000000fU & vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_wdata);
        vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__digit2 
            = (0x0000000fU & (vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_wdata 
                              >> 8U));
        if (1U) {
            vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__digit3 
                = (0x0000000fU & (vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_wdata 
                                  >> 0x10U));
        }
        if ((0x00000010U & (IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__count))) {
            vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__digit4 
                = (0x0000000fU & (vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_wdata 
                                  >> 0x18U));
        }
    } else {
        vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__digit1 
            = (0x0000000fU & (vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_wdata 
                              >> 4U));
        vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__digit2 
            = (0x0000000fU & (vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_wdata 
                              >> 0x0cU));
        vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__digit3 
            = (0x0000000fU & (vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_wdata 
                              >> 0x14U));
        vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__digit4 
            = (vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_wdata 
               >> 0x1cU);
    }
    __Vtableidx2 = vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__digit1;
    student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg1 
        = Vstudent_top__ConstPool__TABLE_h150c8023_0
        [__Vtableidx2];
    __Vtableidx3 = vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__digit2;
    student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg2 
        = Vstudent_top__ConstPool__TABLE_h150c8023_0
        [__Vtableidx3];
    __Vtableidx4 = vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__digit3;
    student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg3 
        = Vstudent_top__ConstPool__TABLE_h150c8023_0
        [__Vtableidx4];
    __Vtableidx5 = vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__digit4;
    student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg4 
        = Vstudent_top__ConstPool__TABLE_h150c8023_0
        [__Vtableidx5];
    vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output 
        = ((0x000000ffffffff00ULL & vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output) 
           | (IData)((IData)(student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg1)));
    vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output 
        = ((0x000000fffffc03ffULL & vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output) 
           | ((QData)((IData)(student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg2)) 
              << 0x0000000aU));
    vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output 
        = ((0x000000fff00fffffULL & vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output) 
           | ((QData)((IData)(student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg3)) 
              << 0x00000014U));
    vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output 
        = ((0x000000c03fffffffULL & vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output) 
           | ((QData)((IData)(student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg4)) 
              << 0x0000001eU));
    vlSelfRef.virtual_seg = vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output;
}

void Vstudent_top___024root___nba_sequent__TOP__4(Vstudent_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vstudent_top___024root___nba_sequent__TOP__4\n"); );
    Vstudent_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    IData/*31:0*/ student_top__DOT__perip_rdata;
    student_top__DOT__perip_rdata = 0;
    IData/*31:0*/ student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o;
    student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o = 0;
    IData/*31:0*/ student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o;
    student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o = 0;
    CData/*7:0*/ student_top__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte;
    student_top__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte = 0;
    SData/*15:0*/ student_top__DOT__Core_cpu__DOT__u_mem__DOT__selected_half;
    student_top__DOT__Core_cpu__DOT__u_mem__DOT__selected_half = 0;
    CData/*3:0*/ student_top__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl;
    student_top__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl = 0;
    IData/*31:0*/ __VdfgRegularize_hebeb780c_0_10;
    __VdfgRegularize_hebeb780c_0_10 = 0;
    // Body
    if (vlSelfRef.w_clk_rst) {
        vlSelfRef.student_top__DOT__bridge_inst__DOT__cnt_enable_cpu = 0U;
    } else if (vlSelfRef.student_top__DOT__perip_wen) {
        if ((0x80200040U != (0xfffffffcU & ((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                                             << 0x0000001dU) 
                                            | (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                                               >> 3U))))) {
            if ((0x80200020U != (0xfffffffcU & ((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                                                 << 0x0000001dU) 
                                                | (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                                                   >> 3U))))) {
                if ((0x80200050U == (0xfffffffcU & 
                                     ((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                                       << 0x0000001dU) 
                                      | (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                                         >> 3U))))) {
                    if ((0x80000000U == vlSelfRef.student_top__DOT__perip_wdata)) {
                        vlSelfRef.student_top__DOT__bridge_inst__DOT__cnt_enable_cpu = 1U;
                    } else if ((0xffffffffU == vlSelfRef.student_top__DOT__perip_wdata)) {
                        vlSelfRef.student_top__DOT__bridge_inst__DOT__cnt_enable_cpu = 0U;
                    }
                }
            }
        }
    }
    if ((1U & (~ (IData)(vlSelfRef.student_top__DOT__safe_cpu_rst)))) {
        if ((1U & (~ (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_hold)))) {
            vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[0U] 
                = (IData)((((QData)((IData)(((IData)(4U) 
                                             + vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[2U]))) 
                            << 0x00000020U) | (QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[0U]))));
            vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[1U] 
                = (IData)(((((QData)((IData)(((IData)(4U) 
                                              + vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[2U]))) 
                             << 0x00000020U) | (QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[0U]))) 
                           >> 0x00000020U));
            vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[2U] 
                = (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[2U] 
                   + vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_imm_gen__imm_o);
            vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[3U] 
                = (((((0x0000001fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                                      >> 2U)) == (0x0000001fU 
                                                  & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                     >> 0x00000014U))) 
                     & (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__we))
                     ? vlSelfRef.student_top__DOT__Core_cpu__DOT__u_wbu__DOT__wb_data
                     : ((((((((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__15__KET____DOT__u_ram32m__DOT__mem
                                      [(0x0000001fU 
                                        & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                           >> 0x00000014U))]) 
                              << 2U) | vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__14__KET____DOT__u_ram32m__DOT__mem
                             [(0x0000001fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                              >> 0x00000014U))]) 
                            << 0x0000000cU) | ((((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__13__KET____DOT__u_ram32m__DOT__mem
                                                         [
                                                         (0x0000001fU 
                                                          & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                             >> 0x00000014U))]) 
                                                 << 2U) 
                                                | vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__12__KET____DOT__u_ram32m__DOT__mem
                                                [(0x0000001fU 
                                                  & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                     >> 0x00000014U))]) 
                                               << 8U)) 
                          | (((((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__11__KET____DOT__u_ram32m__DOT__mem
                                        [(0x0000001fU 
                                          & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                             >> 0x00000014U))]) 
                                << 2U) | vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__10__KET____DOT__u_ram32m__DOT__mem
                               [(0x0000001fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                >> 0x00000014U))]) 
                              << 4U) | (((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__9__KET____DOT__u_ram32m__DOT__mem
                                                 [(0x0000001fU 
                                                   & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                      >> 0x00000014U))]) 
                                         << 2U) | vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__8__KET____DOT__u_ram32m__DOT__mem
                                        [(0x0000001fU 
                                          & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                             >> 0x00000014U))]))) 
                         << 0x00000010U) | ((((((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__7__KET____DOT__u_ram32m__DOT__mem
                                                        [
                                                        (0x0000001fU 
                                                         & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                            >> 0x00000014U))]) 
                                                << 2U) 
                                               | vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__6__KET____DOT__u_ram32m__DOT__mem
                                               [(0x0000001fU 
                                                 & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                    >> 0x00000014U))]) 
                                              << 0x0000000cU) 
                                             | ((((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__5__KET____DOT__u_ram32m__DOT__mem
                                                          [
                                                          (0x0000001fU 
                                                           & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                              >> 0x00000014U))]) 
                                                  << 2U) 
                                                 | vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__4__KET____DOT__u_ram32m__DOT__mem
                                                 [(0x0000001fU 
                                                   & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                      >> 0x00000014U))]) 
                                                << 8U)) 
                                            | (((((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__3__KET____DOT__u_ram32m__DOT__mem
                                                          [
                                                          (0x0000001fU 
                                                           & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                              >> 0x00000014U))]) 
                                                  << 2U) 
                                                 | vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__2__KET____DOT__u_ram32m__DOT__mem
                                                 [(0x0000001fU 
                                                   & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                      >> 0x00000014U))]) 
                                                << 4U) 
                                               | (((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__1__KET____DOT__u_ram32m__DOT__mem
                                                           [
                                                           (0x0000001fU 
                                                            & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                               >> 0x00000014U))]) 
                                                   << 2U) 
                                                  | vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__0__KET____DOT__u_ram32m__DOT__mem
                                                  [
                                                  (0x0000001fU 
                                                   & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                      >> 0x00000014U))]))))) 
                   & (- (IData)((0U != (0x0000001fU 
                                        & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                           >> 0x00000014U))))));
            vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[4U] 
                = (((((0x0000001fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                                      >> 2U)) == (0x0000001fU 
                                                  & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                     >> 0x0000000fU))) 
                     & (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__we))
                     ? vlSelfRef.student_top__DOT__Core_cpu__DOT__u_wbu__DOT__wb_data
                     : ((((((((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__15__KET____DOT__u_ram32m__DOT__mem
                                      [(0x0000001fU 
                                        & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                           >> 0x0000000fU))]) 
                              << 2U) | vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__14__KET____DOT__u_ram32m__DOT__mem
                             [(0x0000001fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                              >> 0x0000000fU))]) 
                            << 0x0000000cU) | ((((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__13__KET____DOT__u_ram32m__DOT__mem
                                                         [
                                                         (0x0000001fU 
                                                          & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                             >> 0x0000000fU))]) 
                                                 << 2U) 
                                                | vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__12__KET____DOT__u_ram32m__DOT__mem
                                                [(0x0000001fU 
                                                  & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                     >> 0x0000000fU))]) 
                                               << 8U)) 
                          | (((((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__11__KET____DOT__u_ram32m__DOT__mem
                                        [(0x0000001fU 
                                          & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                             >> 0x0000000fU))]) 
                                << 2U) | vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__10__KET____DOT__u_ram32m__DOT__mem
                               [(0x0000001fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                >> 0x0000000fU))]) 
                              << 4U) | (((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__9__KET____DOT__u_ram32m__DOT__mem
                                                 [(0x0000001fU 
                                                   & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                      >> 0x0000000fU))]) 
                                         << 2U) | vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__8__KET____DOT__u_ram32m__DOT__mem
                                        [(0x0000001fU 
                                          & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                             >> 0x0000000fU))]))) 
                         << 0x00000010U) | ((((((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__7__KET____DOT__u_ram32m__DOT__mem
                                                        [
                                                        (0x0000001fU 
                                                         & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                            >> 0x0000000fU))]) 
                                                << 2U) 
                                               | vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__6__KET____DOT__u_ram32m__DOT__mem
                                               [(0x0000001fU 
                                                 & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                    >> 0x0000000fU))]) 
                                              << 0x0000000cU) 
                                             | ((((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__5__KET____DOT__u_ram32m__DOT__mem
                                                          [
                                                          (0x0000001fU 
                                                           & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                              >> 0x0000000fU))]) 
                                                  << 2U) 
                                                 | vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__4__KET____DOT__u_ram32m__DOT__mem
                                                 [(0x0000001fU 
                                                   & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                      >> 0x0000000fU))]) 
                                                << 8U)) 
                                            | (((((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__3__KET____DOT__u_ram32m__DOT__mem
                                                          [
                                                          (0x0000001fU 
                                                           & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                              >> 0x0000000fU))]) 
                                                  << 2U) 
                                                 | vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__2__KET____DOT__u_ram32m__DOT__mem
                                                 [(0x0000001fU 
                                                   & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                      >> 0x0000000fU))]) 
                                                << 4U) 
                                               | (((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__1__KET____DOT__u_ram32m__DOT__mem
                                                           [
                                                           (0x0000001fU 
                                                            & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                               >> 0x0000000fU))]) 
                                                   << 2U) 
                                                  | vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__0__KET____DOT__u_ram32m__DOT__mem
                                                  [
                                                  (0x0000001fU 
                                                   & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                      >> 0x0000000fU))]))))) 
                   & (- (IData)((0U != (0x0000001fU 
                                        & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                           >> 0x0000000fU))))));
            vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[5U] 
                = ((0xffff8000U & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[5U]) 
                   | ((0x00007c00U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                      >> 5U)) | ((0x000003e0U 
                                                  & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                     >> 0x0000000fU)) 
                                                 | (0x0000001fU 
                                                    & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                       >> 7U)))));
            vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[5U] 
                = ((0x00007fffU & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[5U]) 
                   | (vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_imm_gen__imm_o 
                      << 0x0000000fU));
            vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[6U] 
                = ((vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_imm_gen__imm_o 
                    >> 0x00000011U) | ((IData)((((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[2U])) 
                                                 << 0x00000020U) 
                                                | (QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])))) 
                                       << 0x0000000fU));
            vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[7U] 
                = (((IData)((((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[2U])) 
                              << 0x00000020U) | (QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])))) 
                    >> 0x00000011U) | ((IData)(((((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[2U])) 
                                                  << 0x00000020U) 
                                                 | (QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U]))) 
                                                >> 0x00000020U)) 
                                       << 0x0000000fU));
            vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[8U] 
                = ((IData)(((((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[2U])) 
                              << 0x00000020U) | (QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U]))) 
                            >> 0x00000020U)) >> 0x00000011U);
            vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
                = vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_ctrl;
            vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[0U] 
                = vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[0U];
            vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[1U] 
                = vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[1U];
            vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[2U] 
                = vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[2U];
            vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[3U] 
                = vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[3U];
            vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                = vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[4U];
            vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                = vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[5U];
            vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                = vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[6U];
            vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                = vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[7U];
            vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[8U] 
                = vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[8U];
            vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[9U] 
                = vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[9U];
            vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[10U] 
                = vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[10U];
        }
        if ((1U & (~ (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_stall_w)))) {
            vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[0U] 
                = vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[0U];
            vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[1U] 
                = vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[1U];
            vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[2U] 
                = vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[2U];
            vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[3U] 
                = vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[3U];
            vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[4U] 
                = vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[4U];
            vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                = vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[5U];
            vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[6U] 
                = vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[6U];
            vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[7U] 
                = vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[7U];
        }
    }
    if (vlSelfRef.student_top__DOT__safe_cpu_rst) {
        vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_valid = 0U;
        vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_valid = 0U;
    } else {
        if ((1U & (~ (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_hold)))) {
            vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_valid 
                = vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_valid;
        }
        if (((1U & (~ (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_stall_w))) 
             && ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_control__DOT__jump_req)
                  ? (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_control__DOT__jump_req)
                  : (IData)(vlSelfRef.__VdfgRegularize_hebeb780c_0_12)))) {
            vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_valid = 0U;
        } else if ((1U & (~ (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_hold)))) {
            vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_valid 
                = vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_valid;
        }
    }
    if (vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__15__KET____DOT__u_ram32m__DOT__mem__v0) {
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__15__KET____DOT__u_ram32m__DOT__mem[vlSelfRef.__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__15__KET____DOT__u_ram32m__DOT__mem__v0] 
            = vlSelfRef.__VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__15__KET____DOT__u_ram32m__DOT__mem__v0;
    }
    if (vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__14__KET____DOT__u_ram32m__DOT__mem__v0) {
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__14__KET____DOT__u_ram32m__DOT__mem[vlSelfRef.__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__14__KET____DOT__u_ram32m__DOT__mem__v0] 
            = vlSelfRef.__VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__14__KET____DOT__u_ram32m__DOT__mem__v0;
    }
    if (vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__13__KET____DOT__u_ram32m__DOT__mem__v0) {
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__13__KET____DOT__u_ram32m__DOT__mem[vlSelfRef.__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__13__KET____DOT__u_ram32m__DOT__mem__v0] 
            = vlSelfRef.__VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__13__KET____DOT__u_ram32m__DOT__mem__v0;
    }
    if (vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__12__KET____DOT__u_ram32m__DOT__mem__v0) {
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__12__KET____DOT__u_ram32m__DOT__mem[vlSelfRef.__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__12__KET____DOT__u_ram32m__DOT__mem__v0] 
            = vlSelfRef.__VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__12__KET____DOT__u_ram32m__DOT__mem__v0;
    }
    if (vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__11__KET____DOT__u_ram32m__DOT__mem__v0) {
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__11__KET____DOT__u_ram32m__DOT__mem[vlSelfRef.__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__11__KET____DOT__u_ram32m__DOT__mem__v0] 
            = vlSelfRef.__VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__11__KET____DOT__u_ram32m__DOT__mem__v0;
    }
    if (vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__10__KET____DOT__u_ram32m__DOT__mem__v0) {
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__10__KET____DOT__u_ram32m__DOT__mem[vlSelfRef.__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__10__KET____DOT__u_ram32m__DOT__mem__v0] 
            = vlSelfRef.__VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__10__KET____DOT__u_ram32m__DOT__mem__v0;
    }
    if (vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__9__KET____DOT__u_ram32m__DOT__mem__v0) {
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__9__KET____DOT__u_ram32m__DOT__mem[vlSelfRef.__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__9__KET____DOT__u_ram32m__DOT__mem__v0] 
            = vlSelfRef.__VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__9__KET____DOT__u_ram32m__DOT__mem__v0;
    }
    if (vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__8__KET____DOT__u_ram32m__DOT__mem__v0) {
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__8__KET____DOT__u_ram32m__DOT__mem[vlSelfRef.__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__8__KET____DOT__u_ram32m__DOT__mem__v0] 
            = vlSelfRef.__VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__8__KET____DOT__u_ram32m__DOT__mem__v0;
    }
    if (vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__7__KET____DOT__u_ram32m__DOT__mem__v0) {
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__7__KET____DOT__u_ram32m__DOT__mem[vlSelfRef.__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__7__KET____DOT__u_ram32m__DOT__mem__v0] 
            = vlSelfRef.__VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__7__KET____DOT__u_ram32m__DOT__mem__v0;
    }
    if (vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__6__KET____DOT__u_ram32m__DOT__mem__v0) {
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__6__KET____DOT__u_ram32m__DOT__mem[vlSelfRef.__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__6__KET____DOT__u_ram32m__DOT__mem__v0] 
            = vlSelfRef.__VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__6__KET____DOT__u_ram32m__DOT__mem__v0;
    }
    if (vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__5__KET____DOT__u_ram32m__DOT__mem__v0) {
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__5__KET____DOT__u_ram32m__DOT__mem[vlSelfRef.__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__5__KET____DOT__u_ram32m__DOT__mem__v0] 
            = vlSelfRef.__VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__5__KET____DOT__u_ram32m__DOT__mem__v0;
    }
    if (vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__4__KET____DOT__u_ram32m__DOT__mem__v0) {
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__4__KET____DOT__u_ram32m__DOT__mem[vlSelfRef.__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__4__KET____DOT__u_ram32m__DOT__mem__v0] 
            = vlSelfRef.__VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__4__KET____DOT__u_ram32m__DOT__mem__v0;
    }
    if (vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__3__KET____DOT__u_ram32m__DOT__mem__v0) {
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__3__KET____DOT__u_ram32m__DOT__mem[vlSelfRef.__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__3__KET____DOT__u_ram32m__DOT__mem__v0] 
            = vlSelfRef.__VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__3__KET____DOT__u_ram32m__DOT__mem__v0;
    }
    if (vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__2__KET____DOT__u_ram32m__DOT__mem__v0) {
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__2__KET____DOT__u_ram32m__DOT__mem[vlSelfRef.__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__2__KET____DOT__u_ram32m__DOT__mem__v0] 
            = vlSelfRef.__VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__2__KET____DOT__u_ram32m__DOT__mem__v0;
    }
    if (vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__1__KET____DOT__u_ram32m__DOT__mem__v0) {
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__1__KET____DOT__u_ram32m__DOT__mem[vlSelfRef.__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__1__KET____DOT__u_ram32m__DOT__mem__v0] 
            = vlSelfRef.__VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__1__KET____DOT__u_ram32m__DOT__mem__v0;
    }
    if (vlSelfRef.__VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__0__KET____DOT__u_ram32m__DOT__mem__v0) {
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__0__KET____DOT__u_ram32m__DOT__mem[vlSelfRef.__VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__0__KET____DOT__u_ram32m__DOT__mem__v0] 
            = vlSelfRef.__VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__0__KET____DOT__u_ram32m__DOT__mem__v0;
    }
    vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_ctrl 
        = ((0x001ffffcU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl 
                           >> 8U)) | ((2U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl 
                                             >> 5U)) 
                                      | (1U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl 
                                               >> 2U))));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_ctrl 
        = ((((4U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
                    >> 0x0000000eU)) | (3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                              >> 2U))) 
            << 3U) | ((4U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
                             >> 0x00000011U)) | (3U 
                                                 & vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl)));
    vlSelfRef.__VdfgRegularize_hebeb780c_0_14 = ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_valid) 
                                                 & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                                    >> 0x00000012U));
    vlSelfRef.student_top__DOT__perip_wdata = ((0U 
                                                == 
                                                (3U 
                                                 & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                                    >> 0x0000000bU)))
                                                ? (
                                                   (0xff000000U 
                                                    & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                                       << 0x00000015U)) 
                                                   | ((0x00ff0000U 
                                                       & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                                          << 0x0000000dU)) 
                                                      | ((0x0000ff00U 
                                                          & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                                             << 5U)) 
                                                         | (0x000000ffU 
                                                            & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                                               >> 3U)))))
                                                : (
                                                   (1U 
                                                    == 
                                                    (3U 
                                                     & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                                        >> 0x0000000bU)))
                                                    ? 
                                                   ((0xffff0000U 
                                                     & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                                        << 0x0000000dU)) 
                                                    | (0x0000ffffU 
                                                       & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                                          >> 3U)))
                                                    : 
                                                   ((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                                                     << 0x0000001dU) 
                                                    | (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[5U] 
                                                       >> 3U))));
    vlSelfRef.__VdfgRegularize_hebeb780c_0_11 = ((0x80100000U 
                                                  <= 
                                                  (0xfffffffcU 
                                                   & ((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                                                       << 0x0000001dU) 
                                                      | (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                                                         >> 3U)))) 
                                                 & (0x8013ffffU 
                                                    > 
                                                    (0xfffffffcU 
                                                     & ((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                                                         << 0x0000001dU) 
                                                        | (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                                                           >> 3U)))));
    __VdfgRegularize_hebeb780c_0_10 = (((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_valid) 
                                        & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                           >> 0x0000000fU))
                                        ? ((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                                            << 0x0000001dU) 
                                           | (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[3U] 
                                              >> 3U))
                                        : ((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                                            << 0x0000001dU) 
                                           | (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                                              >> 3U)));
    vlSelfRef.virtual_wb_pc = ((vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[7U] 
                                << 0x00000019U) | (vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[6U] 
                                                   >> 7U));
    vlSelfRef.virtual_wb_instr = ((vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[6U] 
                                   << 0x00000019U) 
                                  | (vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                                     >> 7U));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__we 
        = ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_valid) 
           & (((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_ctrl) 
               >> 5U) & (0U != (0x0000001fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                                               >> 2U)))));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_wbu__DOT__wb_data 
        = ((0x00000010U & (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_ctrl))
            ? ((8U & (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_ctrl))
                ? ((vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[3U] 
                    << 0x0000001eU) | (vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[2U] 
                                       >> 2U)) : ((vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[1U] 
                                                   << 0x0000001eU) 
                                                  | (vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[0U] 
                                                     >> 2U)))
            : ((8U & (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_ctrl))
                ? ((vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[4U] 
                    << 0x0000001eU) | (vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[3U] 
                                       >> 2U)) : ((vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[5U] 
                                                   << 0x0000001eU) 
                                                  | (vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_data[4U] 
                                                     >> 2U))));
    student_top__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl = 0U;
    if ((((((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_valid) 
            & (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_valid)) 
           & (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd_valid)) 
          & (0U != (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd))) 
         & ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd) 
            == (0x0000001fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[5U] 
                               >> 0x0000000aU))))) {
        student_top__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl 
            = (8U | (3U & (IData)(student_top__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl)));
    } else if ((((((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_valid) 
                   & (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_valid)) 
                  & (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd_valid)) 
                 & (0U != (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd))) 
                & ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd) 
                   == (0x0000001fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[5U] 
                                      >> 0x0000000aU))))) {
        student_top__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl 
            = (4U | (3U & (IData)(student_top__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl)));
    }
    if ((((((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_valid) 
            & (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_valid)) 
           & (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd_valid)) 
          & (0U != (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd))) 
         & ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd) 
            == (0x0000001fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[5U] 
                               >> 5U))))) {
        student_top__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl 
            = (2U | (0x0cU & (IData)(student_top__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl)));
    } else if ((((((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_wb_valid) 
                   & (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_valid)) 
                  & (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd_valid)) 
                 & (0U != (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd))) 
                & ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd) 
                   == (0x0000001fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[5U] 
                                      >> 5U))))) {
        student_top__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl 
            = (1U | (0x0cU & (IData)(student_top__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl)));
    }
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__mul_valid_in 
        = ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_valid) 
           & (vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl 
              >> 6U));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__div_valid_in 
        = ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_valid) 
           & (vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl 
              >> 2U));
    student_top__DOT__perip_rdata = ((IData)(vlSelfRef.__VdfgRegularize_hebeb780c_0_11)
                                      ? vlSelfRef.student_top__DOT__bridge_inst__DOT__dram_rdata
                                      : ((0x80200050U 
                                          == (0xfffffffcU 
                                              & ((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                                                  << 0x0000001dU) 
                                                 | (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                                                    >> 3U))))
                                          ? vlSelfRef.student_top__DOT__bridge_inst__DOT__cnt_rdata
                                          : ((0x80200000U 
                                              == (0xfffffffcU 
                                                  & ((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                                                      << 0x0000001dU) 
                                                     | (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                                                        >> 3U))))
                                              ? (IData)(vlSelfRef.virtual_sw)
                                              : ((0x80200004U 
                                                  == 
                                                  (0xfffffffcU 
                                                   & ((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                                                       << 0x0000001dU) 
                                                      | (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                                                         >> 3U))))
                                                  ? (IData)(
                                                            (vlSelfRef.virtual_sw 
                                                             >> 0x00000020U))
                                                  : 
                                                 ((0x80200010U 
                                                   == 
                                                   (0xfffffffcU 
                                                    & ((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                                                        << 0x0000001dU) 
                                                       | (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                                                          >> 3U))))
                                                   ? (IData)(vlSelfRef.virtual_key)
                                                   : 
                                                  (vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_wdata 
                                                   & (- (IData)(
                                                                (0x80200020U 
                                                                 == 
                                                                 (0xfffffffcU 
                                                                  & ((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                                                                      << 0x0000001dU) 
                                                                     | (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                                                                        >> 3U))))))))))));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__divisor_signed 
        = ((2U == (3U & (IData)(student_top__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl)))
            ? __VdfgRegularize_hebeb780c_0_10 : ((1U 
                                                  == 
                                                  (3U 
                                                   & (IData)(student_top__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl)))
                                                  ? vlSelfRef.student_top__DOT__Core_cpu__DOT__u_wbu__DOT__wb_data
                                                  : vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[3U]));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__dividend_signed 
        = ((2U == (3U & ((IData)(student_top__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl) 
                         >> 2U))) ? __VdfgRegularize_hebeb780c_0_10
            : ((1U == (3U & ((IData)(student_top__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl) 
                             >> 2U))) ? vlSelfRef.student_top__DOT__Core_cpu__DOT__u_wbu__DOT__wb_data
                : vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[4U]));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__next_state 
        = vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__state;
    if ((0U == (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__state))) {
        if (vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__div_valid_in) {
            vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__next_state = 1U;
        }
    } else if ((1U == (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__state))) {
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__next_state = 2U;
    } else if ((2U == (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__state))) {
        if ((0x1fU == (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__iter_cnt))) {
            vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__next_state = 3U;
        }
    } else if ((3U == (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__state))) {
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__next_state = 4U;
    } else if ((4U == (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__state))) {
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__next_state = 0U;
    }
    vlSelfRef.student_top__DOT__Core_cpu__DOT__div_stall 
        = ((0U != (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__state)) 
           & (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__div_valid_in));
    if ((0x00000010U & vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U])) {
        student_top__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte 
            = (0x000000ffU & ((8U & vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U])
                               ? (student_top__DOT__perip_rdata 
                                  >> 0x00000018U) : 
                              (student_top__DOT__perip_rdata 
                               >> 0x00000010U)));
        student_top__DOT__Core_cpu__DOT__u_mem__DOT__selected_half 
            = (0x0000ffffU & (student_top__DOT__perip_rdata 
                              >> 0x00000010U));
    } else {
        student_top__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte 
            = (0x000000ffU & ((8U & vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U])
                               ? (student_top__DOT__perip_rdata 
                                  >> 8U) : student_top__DOT__perip_rdata));
        student_top__DOT__Core_cpu__DOT__u_mem__DOT__selected_half 
            = (0x0000ffffU & student_top__DOT__perip_rdata);
    }
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__divisor_neg 
        = (IData)(((vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl 
                    >> 1U) & (vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__divisor_signed 
                              >> 0x0000001fU)));
    student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o 
        = ((0x00000100U & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl)
            ? ((vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[6U] 
                << 0x00000011U) | (vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[5U] 
                                   >> 0x0000000fU))
            : vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__divisor_signed);
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__dividend_neg 
        = (IData)(((vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl 
                    >> 1U) & (vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__dividend_signed 
                              >> 0x0000001fU)));
    student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o 
        = ((0x00000200U & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl)
            ? ((vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[8U] 
                << 0x00000011U) | (vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[7U] 
                                   >> 0x0000000fU))
            : vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__dividend_signed);
    vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[0U] 
        = (((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[4U] 
             << 0x0000001fU) | (0x7ffffffcU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[3U] 
                                               >> 1U))) 
           | (3U & vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[0U]));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[1U] 
        = ((3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                  >> 1U)) | ((IData)((((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[2U])) 
                                       << 0x0000003eU) 
                                      | (((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[1U])) 
                                          << 0x0000001eU) 
                                         | ((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[0U])) 
                                            >> 2U)))) 
                             << 2U));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[2U] 
        = (((IData)((((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[2U])) 
                      << 0x0000003eU) | (((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[1U])) 
                                          << 0x0000001eU) 
                                         | ((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[0U])) 
                                            >> 2U)))) 
            >> 0x0000001eU) | ((IData)(((((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[2U])) 
                                          << 0x0000003eU) 
                                         | (((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[1U])) 
                                             << 0x0000001eU) 
                                            | ((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[0U])) 
                                               >> 2U))) 
                                        >> 0x00000020U)) 
                               << 2U));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[3U] 
        = ((0xfffffffcU & vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[3U]) 
           | ((IData)(((((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[2U])) 
                         << 0x0000003eU) | (((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[1U])) 
                                             << 0x0000001eU) 
                                            | ((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[0U])) 
                                               >> 2U))) 
                       >> 0x00000020U)) >> 0x0000001eU));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[3U] 
        = ((3U & vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[3U]) 
           | (((0U == (3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
                             >> 0x0000000bU))) ? ((
                                                   ((- (IData)(
                                                               (1U 
                                                                & ((IData)(student_top__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte) 
                                                                   >> 7U)))) 
                                                    & (- (IData)(
                                                                 (1U 
                                                                  & (~ 
                                                                     (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                                                      >> 0x0000000dU)))))) 
                                                   << 8U) 
                                                  | (IData)(student_top__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte))
                : ((1U == (3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                 >> 0x0000000bU))) ? 
                   ((((- (IData)((1U & ((IData)(student_top__DOT__Core_cpu__DOT__u_mem__DOT__selected_half) 
                                        >> 0x0000000fU)))) 
                      & (- (IData)((1U & (~ (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                             >> 0x0000000dU)))))) 
                     << 0x00000010U) | (IData)(student_top__DOT__Core_cpu__DOT__u_mem__DOT__selected_half))
                    : student_top__DOT__perip_rdata)) 
              << 2U));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[4U] 
        = ((0xfffffffcU & vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[4U]) 
           | (((0U == (3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
                             >> 0x0000000bU))) ? ((
                                                   ((- (IData)(
                                                               (1U 
                                                                & ((IData)(student_top__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte) 
                                                                   >> 7U)))) 
                                                    & (- (IData)(
                                                                 (1U 
                                                                  & (~ 
                                                                     (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                                                      >> 0x0000000dU)))))) 
                                                   << 8U) 
                                                  | (IData)(student_top__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte))
                : ((1U == (3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                 >> 0x0000000bU))) ? 
                   ((((- (IData)((1U & ((IData)(student_top__DOT__Core_cpu__DOT__u_mem__DOT__selected_half) 
                                        >> 0x0000000fU)))) 
                      & (- (IData)((1U & (~ (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                             >> 0x0000000dU)))))) 
                     << 0x00000010U) | (IData)(student_top__DOT__Core_cpu__DOT__u_mem__DOT__selected_half))
                    : student_top__DOT__perip_rdata)) 
              >> 0x0000001eU));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[4U] 
        = ((3U & vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[4U]) 
           | ((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[7U] 
               << 0x0000001fU) | (0x7ffffffcU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                                                 >> 1U))));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[5U] 
        = ((3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[7U] 
                  >> 1U)) | ((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[9U] 
                              << 0x0000001fU) | (0x7ffffffcU 
                                                 & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[8U] 
                                                    >> 1U))));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[6U] 
        = ((3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[9U] 
                  >> 1U)) | ((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[10U] 
                              << 0x0000001fU) | (0x7ffffffcU 
                                                 & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[9U] 
                                                    >> 1U))));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_data[7U] 
        = (0x0000007fU & ((3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[10U] 
                                 >> 1U)) | (0x0000007cU 
                                            & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[10U] 
                                               >> 1U))));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_jump_check__DOT__real_target_pc 
        = ((3U == (3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl 
                         >> 0x00000016U))) ? (0xfffffffeU 
                                              & (((vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[6U] 
                                                   << 0x00000011U) 
                                                  | (vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[5U] 
                                                     >> 0x0000000fU)) 
                                                 + 
                                                 (1U 
                                                  & student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o)))
            : vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[2U]);
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT____Vcellout__u_jump_check__actual_taken 
        = ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_valid) 
           & ((vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl 
               >> 0x00000017U) | ((vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl 
                                   >> 0x00000019U) 
                                  & ((0x00040000U & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl)
                                      ? ((0x00020000U 
                                          & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl)
                                          ? ((0x00010000U 
                                              & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl)
                                              ? ((1U 
                                                  & student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o) 
                                                 >= 
                                                 (1U 
                                                  & student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o))
                                              : ((1U 
                                                  & student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o) 
                                                 < 
                                                 (1U 
                                                  & student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o)))
                                          : ((0x00010000U 
                                              & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl)
                                              ? VL_GTES_III(1, 
                                                            (1U 
                                                             & student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o), 
                                                            (1U 
                                                             & student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o))
                                              : VL_LTS_III(1, 
                                                           (1U 
                                                            & student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o), 
                                                           (1U 
                                                            & student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o))))
                                      : ((~ (vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl 
                                             >> 0x00000011U)) 
                                         & ((0x00010000U 
                                             & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl)
                                             ? ((1U 
                                                 & student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o) 
                                                != 
                                                (1U 
                                                 & student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o))
                                             : ((1U 
                                                 & student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o) 
                                                == 
                                                (1U 
                                                 & student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o))))))));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[0U] 
        = ((0xfffffffcU & vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[0U]) 
           | (((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__valid_e3) 
               << 1U) | (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__valid_r)));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[0U] 
        = ((3U & vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[0U]) 
           | (((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__is_rem_r)
                ? ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__result_neg_r)
                    ? (- (IData)((vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__acc 
                                  >> 0x00000020U)))
                    : (IData)((vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__acc 
                               >> 0x00000020U))) : 
               ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__result_neg_r)
                 ? (- (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__acc))
                 : (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__acc))) 
              << 2U));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[1U] 
        = ((0xfffffffcU & vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[1U]) 
           | (((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__is_rem_r)
                ? ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__result_neg_r)
                    ? (- (IData)((vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__acc 
                                  >> 0x00000020U)))
                    : (IData)((vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__acc 
                               >> 0x00000020U))) : 
               ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__result_neg_r)
                 ? (- (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__acc))
                 : (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__acc))) 
              >> 0x0000001eU));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[1U] 
        = ((3U & vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[1U]) 
           | ((IData)((((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_jump_check__DOT__real_target_pc)) 
                        << 0x00000020U) | (QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__stage3_res)))) 
              << 2U));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[2U] 
        = (((IData)((((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_jump_check__DOT__real_target_pc)) 
                      << 0x00000020U) | (QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__stage3_res)))) 
            >> 0x0000001eU) | ((IData)(((((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_jump_check__DOT__real_target_pc)) 
                                          << 0x00000020U) 
                                         | (QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__stage3_res))) 
                                        >> 0x00000020U)) 
                               << 2U));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[3U] 
        = (((IData)(((((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_jump_check__DOT__real_target_pc)) 
                       << 0x00000020U) | (QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__stage3_res))) 
                     >> 0x00000020U)) >> 0x0000001eU) 
           | ((vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[1U] 
               << 3U) | ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT____Vcellout__u_jump_check__actual_taken) 
                         << 2U)));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[4U] 
        = ((0xfffffff8U & vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[4U]) 
           | (((3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[1U] 
                      >> 0x0000001dU)) | ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT____Vcellout__u_jump_check__actual_taken) 
                                          >> 0x0000001eU)) 
              | (4U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[1U] 
                       >> 0x0000001dU))));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[4U] 
        = ((7U & vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[4U]) 
           | ((IData)((((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__divisor_signed)) 
                        << 0x00000020U) | (QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__dividend_signed)))) 
              << 3U));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[5U] 
        = (((IData)((((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__divisor_signed)) 
                      << 0x00000020U) | (QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__dividend_signed)))) 
            >> 0x0000001dU) | ((IData)(((((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__divisor_signed)) 
                                          << 0x00000020U) 
                                         | (QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__dividend_signed))) 
                                        >> 0x00000020U)) 
                               << 3U));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[6U] 
        = ((0xfffffff8U & vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[6U]) 
           | ((IData)(((((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__divisor_signed)) 
                         << 0x00000020U) | (QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__dividend_signed))) 
                       >> 0x00000020U)) >> 0x0000001dU));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[6U] 
        = ((7U & vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[6U]) 
           | (((0x00008000U & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl)
                ? ((0x00004000U & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl)
                    ? ((0x00002000U & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl)
                        ? ((- (IData)((1U & (~ (vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl 
                                                >> 0x0000000cU))))) 
                           & student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o)
                        : (VL_SHIFTRS_III(32,32,5, student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o, 
                                          (0x0000001fU 
                                           & student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o)) 
                           & (- (IData)((1U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl 
                                               >> 0x0000000cU))))))
                    : ((- (IData)((1U & (~ (vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl 
                                            >> 0x0000000cU))))) 
                       & ((student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o 
                           - student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o) 
                          & (- (IData)((1U & (~ (vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl 
                                                 >> 0x0000000dU))))))))
                : ((0x00004000U & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl)
                    ? ((0x00002000U & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl)
                        ? ((0x00001000U & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl)
                            ? (student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o 
                               & student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o)
                            : (student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o 
                               | student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o))
                        : ((0x00001000U & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl)
                            ? (student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o 
                               >> (0x0000001fU & student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o))
                            : (student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o 
                               ^ student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o)))
                    : ((0x00002000U & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl)
                        ? ((0x00001000U & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl)
                            ? (1U & (- (IData)((student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o 
                                                < student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o))))
                            : (1U & (- (IData)(VL_LTS_III(32, student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o, student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o)))))
                        : ((0x00001000U & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl)
                            ? (student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o 
                               << (0x0000001fU & student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o))
                            : (student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o 
                               + student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o))))) 
              << 3U));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[7U] 
        = ((0xfffffff8U & vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[7U]) 
           | (((0x00008000U & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl)
                ? ((0x00004000U & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl)
                    ? ((0x00002000U & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl)
                        ? ((- (IData)((1U & (~ (vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl 
                                                >> 0x0000000cU))))) 
                           & student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o)
                        : (VL_SHIFTRS_III(32,32,5, student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o, 
                                          (0x0000001fU 
                                           & student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o)) 
                           & (- (IData)((1U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl 
                                               >> 0x0000000cU))))))
                    : ((- (IData)((1U & (~ (vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl 
                                            >> 0x0000000cU))))) 
                       & ((student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o 
                           - student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o) 
                          & (- (IData)((1U & (~ (vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl 
                                                 >> 0x0000000dU))))))))
                : ((0x00004000U & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl)
                    ? ((0x00002000U & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl)
                        ? ((0x00001000U & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl)
                            ? (student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o 
                               & student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o)
                            : (student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o 
                               | student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o))
                        : ((0x00001000U & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl)
                            ? (student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o 
                               >> (0x0000001fU & student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o))
                            : (student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o 
                               ^ student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o)))
                    : ((0x00002000U & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl)
                        ? ((0x00001000U & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl)
                            ? (1U & (- (IData)((student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o 
                                                < student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o))))
                            : (1U & (- (IData)(VL_LTS_III(32, student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o, student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o)))))
                        : ((0x00001000U & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl)
                            ? (student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o 
                               << (0x0000001fU & student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o))
                            : (student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs2_o 
                               + student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_alu_rs1_o))))) 
              >> 0x0000001dU));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[7U] 
        = ((7U & vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[7U]) 
           | ((IData)((((QData)((IData)((0x0000001fU 
                                         & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[5U]))) 
                        << 0x00000020U) | (QData)((IData)(
                                                          ((vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[6U] 
                                                            << 0x00000011U) 
                                                           | (vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[5U] 
                                                              >> 0x0000000fU)))))) 
              << 3U));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[8U] 
        = (((IData)((((QData)((IData)((0x0000001fU 
                                       & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[5U]))) 
                      << 0x00000020U) | (QData)((IData)(
                                                        ((vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[6U] 
                                                          << 0x00000011U) 
                                                         | (vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[5U] 
                                                            >> 0x0000000fU)))))) 
            >> 0x0000001dU) | (((IData)((((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[8U])) 
                                          << 0x00000031U) 
                                         | (((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[7U])) 
                                             << 0x00000011U) 
                                            | ((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[6U])) 
                                               >> 0x0000000fU)))) 
                                << 8U) | ((IData)((
                                                   (((QData)((IData)(
                                                                     (0x0000001fU 
                                                                      & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[5U]))) 
                                                     << 0x00000020U) 
                                                    | (QData)((IData)(
                                                                      ((vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[6U] 
                                                                        << 0x00000011U) 
                                                                       | (vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[5U] 
                                                                          >> 0x0000000fU))))) 
                                                   >> 0x00000020U)) 
                                          << 3U)));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[9U] 
        = (((7U & ((IData)((((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[8U])) 
                             << 0x00000031U) | (((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[7U])) 
                                                 << 0x00000011U) 
                                                | ((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[6U])) 
                                                   >> 0x0000000fU)))) 
                   >> 0x00000018U)) | ((IData)(((((QData)((IData)(
                                                                  (0x0000001fU 
                                                                   & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[5U]))) 
                                                  << 0x00000020U) 
                                                 | (QData)((IData)(
                                                                   ((vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[6U] 
                                                                     << 0x00000011U) 
                                                                    | (vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[5U] 
                                                                       >> 0x0000000fU))))) 
                                                >> 0x00000020U)) 
                                       >> 0x0000001dU)) 
           | ((0x000000f8U & ((IData)((((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[8U])) 
                                        << 0x00000031U) 
                                       | (((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[7U])) 
                                           << 0x00000011U) 
                                          | ((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[6U])) 
                                             >> 0x0000000fU)))) 
                              >> 0x00000018U)) | ((IData)(
                                                          ((((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[8U])) 
                                                             << 0x00000031U) 
                                                            | (((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[7U])) 
                                                                << 0x00000011U) 
                                                               | ((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[6U])) 
                                                                  >> 0x0000000fU))) 
                                                           >> 0x00000020U)) 
                                                  << 8U)));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_data[10U] 
        = (0x000000ffU & ((7U & ((IData)(((((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[8U])) 
                                            << 0x00000031U) 
                                           | (((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[7U])) 
                                               << 0x00000011U) 
                                              | ((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[6U])) 
                                                 >> 0x0000000fU))) 
                                          >> 0x00000020U)) 
                                 >> 0x00000018U)) | 
                          (0x000000f8U & ((IData)((
                                                   (((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[8U])) 
                                                     << 0x00000031U) 
                                                    | (((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[7U])) 
                                                        << 0x00000011U) 
                                                       | ((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[6U])) 
                                                          >> 0x0000000fU))) 
                                                   >> 0x00000020U)) 
                                          >> 0x00000018U))));
}

extern const VlUnpacked<CData/*0:0*/, 128> Vstudent_top__ConstPool__TABLE_h1b218d4a_0;
extern const VlUnpacked<CData/*0:0*/, 128> Vstudent_top__ConstPool__TABLE_h1de7120f_0;

void Vstudent_top___024root___nba_sequent__TOP__5(Vstudent_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vstudent_top___024root___nba_sequent__TOP__5\n"); );
    Vstudent_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*6:0*/ __Vtableidx1;
    __Vtableidx1 = 0;
    IData/*31:0*/ __VdfgRegularize_hebeb780c_0_8;
    __VdfgRegularize_hebeb780c_0_8 = 0;
    IData/*31:0*/ __VdfgRegularize_hebeb780c_0_18;
    __VdfgRegularize_hebeb780c_0_18 = 0;
    // Body
    if (vlSelfRef.student_top__DOT__safe_cpu_rst) {
        vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[0U] = 0U;
        vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] = 0x00000013U;
        vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[2U] = 0U;
        vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_valid = 0U;
    } else {
        if ((1U & (~ (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_hold)))) {
            vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[0U] 
                = vlSelfRef.student_top__DOT__Core_cpu__DOT__if_pred_target;
            vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                = (IData)((((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__pc_curr)) 
                            << 0x00000020U) | (QData)((IData)(vlSelfRef.virtual_instr))));
            vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[2U] 
                = (IData)(((((QData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__pc_curr)) 
                             << 0x00000020U) | (QData)((IData)(vlSelfRef.virtual_instr))) 
                           >> 0x00000020U));
        }
        if (((1U & (~ (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_stall_w))) 
             && (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_control__DOT__jump_req))) {
            vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_valid = 0U;
        } else if ((1U & (~ (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_hold)))) {
            vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_valid = 1U;
        }
    }
    vlSelfRef.student_top__DOT__Core_cpu__DOT__pc_curr 
        = vlSelfRef.__Vdly__student_top__DOT__Core_cpu__DOT__pc_curr;
    vlSelfRef.virtual_pc = vlSelfRef.student_top__DOT__Core_cpu__DOT__pc_curr;
    vlSelfRef.virtual_instr = vlSelfRef.student_top__DOT__IROM_inst__DOT__mem
        [(0x00000fffU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__pc_curr 
                         >> 2U))];
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT__u_decoder__DOT__use_alt = 0U;
    if ((IData)((0x00000033U == (0x0000707fU & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])))) {
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT__u_decoder__DOT__use_alt 
            = (1U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                     >> 0x0000001eU));
    } else if ((IData)(((0x00005000U == (0x00007000U 
                                         & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                        & ((0x13U == (0x0000007fU & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                           | (0x33U == (0x0000007fU 
                                        & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])))))) {
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT__u_decoder__DOT__use_alt 
            = (1U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                     >> 0x0000001eU));
    }
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__load_o 
        = ((3U == (0x0000707fU & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
           | ((0x00001003U == (0x0000707fU & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
              | ((0x00002003U == (0x0000707fU & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                 | ((0x00004003U == (0x0000707fU & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                    | (0x00005003U == (0x0000707fU 
                                       & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U]))))));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT__u_decoder__DOT__is_jump 
        = ((0x00000067U == (0x0000707fU & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
           | (0x0000006fU == (0x0000007fU & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])));
    vlSelfRef.__VdfgRegularize_hebeb780c_0_19 = ((0x00005033U 
                                                  == 
                                                  (0xfe00707fU 
                                                   & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
                                                 | (0x40005033U 
                                                    == 
                                                    (0xfe00707fU 
                                                     & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__div_rem_o 
        = ((0x02006033U == (0xfe00707fU & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
           | (0x02007033U == (0xfe00707fU & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])));
    __VdfgRegularize_hebeb780c_0_8 = ((((- (IData)(
                                                   (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                    >> 0x0000001fU))) 
                                        << 0x0000000cU) 
                                       | (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                          >> 0x00000014U)) 
                                      & (- (IData)(
                                                   (3U 
                                                    == 
                                                    (3U 
                                                     & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])))));
    __VdfgRegularize_hebeb780c_0_18 = (0xfffff000U 
                                       & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                          & (- (IData)(
                                                       (3U 
                                                        == 
                                                        (3U 
                                                         & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U]))))));
    __Vtableidx1 = (0x0000007fU & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U]);
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs1_sel_o 
        = Vstudent_top__ConstPool__TABLE_h1b218d4a_0
        [__Vtableidx1];
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs2_sel_o 
        = Vstudent_top__ConstPool__TABLE_h1de7120f_0
        [__Vtableidx1];
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__mul_rs1_sign_o 
        = ((0x02001033U == (0xfe00707fU & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
           | (0x02002033U == (0xfe00707fU & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__div_o 
        = ((0x02004033U == (0xfe00707fU & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
           | ((0x02005033U == (0xfe00707fU & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
              | (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__div_rem_o)));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_imm_gen__imm_o 
        = ((0x00000040U & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])
            ? ((- (IData)((1U & (~ (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                    >> 4U))))) & ((
                                                   (8U 
                                                    & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])
                                                    ? 
                                                   ((((- (IData)(
                                                                 (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                                  >> 0x0000001fU))) 
                                                      << 0x00000014U) 
                                                     | ((((0x000001feU 
                                                           & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                              >> 0x0000000bU)) 
                                                          | (1U 
                                                             & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                                >> 0x00000014U))) 
                                                         << 0x0000000bU) 
                                                        | (0x000007feU 
                                                           & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                              >> 0x00000014U)))) 
                                                    & (- (IData)(
                                                                 (7U 
                                                                  == 
                                                                  (7U 
                                                                   & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])))))
                                                    : 
                                                   ((4U 
                                                     & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])
                                                     ? __VdfgRegularize_hebeb780c_0_8
                                                     : 
                                                    ((((- (IData)(
                                                                  (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                                   >> 0x0000001fU))) 
                                                       << 0x0000000cU) 
                                                      | ((0x00000800U 
                                                          & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                             << 4U)) 
                                                         | ((0x000007e0U 
                                                             & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                                >> 0x00000014U)) 
                                                            | (0x0000001eU 
                                                               & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                                  >> 7U))))) 
                                                     & (- (IData)(
                                                                  (3U 
                                                                   == 
                                                                   (3U 
                                                                    & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U]))))))) 
                                                  & (- (IData)(
                                                               (1U 
                                                                & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                                   >> 5U))))))
            : ((0x00000020U & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])
                ? ((0x00000010U & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])
                    ? ((- (IData)((IData)((4U == (0x0000000cU 
                                                  & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U]))))) 
                       & __VdfgRegularize_hebeb780c_0_18)
                    : ((((- (IData)((vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                     >> 0x0000001fU))) 
                         << 0x0000000cU) | ((0x00000fe0U 
                                             & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                >> 0x00000014U)) 
                                            | (0x0000001fU 
                                               & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                  >> 7U)))) 
                       & (- (IData)((IData)((3U == 
                                             (0x0000000fU 
                                              & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])))))))
                : ((0x00000010U & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])
                    ? (((4U & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])
                         ? __VdfgRegularize_hebeb780c_0_18
                         : __VdfgRegularize_hebeb780c_0_8) 
                       & (- (IData)((1U & (~ (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                              >> 3U))))))
                    : (__VdfgRegularize_hebeb780c_0_8 
                       & ((- (IData)((1U & (~ (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                               >> 3U))))) 
                          & (- (IData)((1U & (~ (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                 >> 2U))))))))));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__mul_sel_hign_o 
        = ((0x02003033U == (0xfe00707fU & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
           | (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__mul_rs1_sign_o));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__mul_o 
        = ((0x02000033U == (0xfe00707fU & vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U])) 
           | (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__mul_sel_hign_o));
}

void Vstudent_top___024root___nba_sequent__TOP__6(Vstudent_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vstudent_top___024root___nba_sequent__TOP__6\n"); );
    Vstudent_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.student_top__DOT__Core_cpu__DOT__u_control__DOT__jump_req 
        = ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_valid) 
           & ((IData)((0U != (0x02800000U & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl))) 
              & (((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT____Vcellout__u_jump_check__actual_taken) 
                  != (1U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl 
                            >> 7U))) | ((vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_jump_check__DOT__real_target_pc 
                                         != vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[0U]) 
                                        & (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT____Vcellout__u_jump_check__actual_taken)))));
    vlSelfRef.student_top__DOT__safe_cpu_rst = vlSelfRef.student_top__DOT__rst_sync_d1;
    vlSelfRef.student_top__DOT__rst_sync_d1 = vlSelfRef.w_clk_rst;
}

void Vstudent_top___024root___nba_comb__TOP__1(Vstudent_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vstudent_top___024root___nba_comb__TOP__1\n"); );
    Vstudent_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_stall_w 
        = ((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
            >> 0x00000013U) & ((~ (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_mem__DOT__mem_wait_q)) 
                               & (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_valid)));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__if_pred_taken 
        = (vlSelfRef.student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid
           [(0x0000003fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__pc_curr 
                            >> 2U))] & ((vlSelfRef.student_top__DOT__Core_cpu__DOT__u_bp__DOT__bht_state
                                         [(0x0000003fU 
                                           & (vlSelfRef.student_top__DOT__Core_cpu__DOT__pc_curr 
                                              >> 2U))] 
                                         >> 1U) & (
                                                   (0x000000ffU 
                                                    & (vlSelfRef.student_top__DOT__Core_cpu__DOT__pc_curr 
                                                       >> 8U)) 
                                                   == vlSelfRef.student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag
                                                   [
                                                   (0x0000003fU 
                                                    & (vlSelfRef.student_top__DOT__Core_cpu__DOT__pc_curr 
                                                       >> 2U))])));
    vlSelfRef.__VdfgRegularize_hebeb780c_0_12 = ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_valid) 
                                                 & ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_valid) 
                                                    & ((vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl 
                                                        >> 0x0000001bU) 
                                                       & ((0U 
                                                           != 
                                                           (0x0000001fU 
                                                            & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[5U])) 
                                                          & (((0x0000001fU 
                                                               & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[5U]) 
                                                              == 
                                                              (0x0000001fU 
                                                               & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                                  >> 0x0000000fU))) 
                                                             | ((0x0000001fU 
                                                                 & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[5U]) 
                                                                == 
                                                                (0x0000001fU 
                                                                 & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                                    >> 0x00000014U))))))));
    vlSelfRef.student_top__DOT__Core_cpu__DOT____Vcellinp__u_bp__mem_is_branch_i 
        = ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_valid) 
           & ((~ (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_stall_w)) 
              & (IData)((0U != (0x00028000U & vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl)))));
    vlSelfRef.student_top__DOT__perip_wen = ((~ (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_stall_w)) 
                                             & (IData)(vlSelfRef.__VdfgRegularize_hebeb780c_0_14));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_hold 
        = ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_stall_w) 
           | (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__div_stall));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__if_pred_target 
        = (vlSelfRef.student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_target
           [(0x0000003fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__pc_curr 
                            >> 2U))] & (- (IData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__if_pred_taken))));
    vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_hold 
        = (((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_stall_w) 
            | (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__div_stall)) 
           || (IData)(vlSelfRef.__VdfgRegularize_hebeb780c_0_12));
    vlSelfRef.student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__actual_wea 
        = (0x0000000fU & ((- (IData)(((IData)(vlSelfRef.student_top__DOT__perip_wen) 
                                      & (IData)(vlSelfRef.__VdfgRegularize_hebeb780c_0_11)))) 
                          & (((0U == (3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                            >> 0x0000000bU)))
                               ? ((IData)(1U) << (3U 
                                                  & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                                                     >> 3U)))
                               : ((1U == (3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                                >> 0x0000000bU)))
                                   ? ((IData)(3U) << 
                                      (2U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                                             >> 3U)))
                                   : (- (IData)((2U 
                                                 == 
                                                 (3U 
                                                  & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                                     >> 0x0000000bU))))))) 
                             & (- (IData)((IData)(vlSelfRef.__VdfgRegularize_hebeb780c_0_14))))));
}

void Vstudent_top___024root___eval_nba(Vstudent_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vstudent_top___024root___eval_nba\n"); );
    Vstudent_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    SData/*15:0*/ __Vinline__nba_sequent__TOP__2___Vdly__student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms;
    __Vinline__nba_sequent__TOP__2___Vdly__student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms = 0;
    CData/*6:0*/ __Vinline__nba_comb__TOP__0_student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg4;
    __Vinline__nba_comb__TOP__0_student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg4 = 0;
    CData/*6:0*/ __Vinline__nba_comb__TOP__0_student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg3;
    __Vinline__nba_comb__TOP__0_student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg3 = 0;
    CData/*6:0*/ __Vinline__nba_comb__TOP__0_student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg2;
    __Vinline__nba_comb__TOP__0_student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg2 = 0;
    CData/*6:0*/ __Vinline__nba_comb__TOP__0_student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg1;
    __Vinline__nba_comb__TOP__0_student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg1 = 0;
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
        vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__count 
            = ((IData)(vlSelfRef.w_clk_rst) ? 0U : 
               (0x0000001fU & ((IData)(1U) + (IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__count))));
        vlSelfRef.student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans 
            = ((0x00000010U & (IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__count))
                ? 0x55U : 0xaaU);
        vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output 
            = ((0x0000003fffffffffULL & vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output) 
               | ((QData)((IData)((3U & ((IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans) 
                                         >> 6U)))) 
                  << 0x00000026U));
        vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output 
            = ((0x000000ffcfffffffULL & vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output) 
               | ((QData)((IData)((3U & ((IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans) 
                                         >> 4U)))) 
                  << 0x0000001cU));
        vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output 
            = ((0x000000fffff3ffffULL & vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output) 
               | ((QData)((IData)((3U & ((IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans) 
                                         >> 2U)))) 
                  << 0x00000012U));
        vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output 
            = ((0x000000fffffffcffULL & vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output) 
               | ((QData)((IData)((3U & (IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans)))) 
                  << 8U));
    }
    if ((1ULL & vlSelfRef.__VnbaTriggered[0U])) {
        Vstudent_top___024root___nba_sequent__TOP__1(vlSelf);
    }
    if ((8ULL & vlSelfRef.__VnbaTriggered[0U])) {
        __Vinline__nba_sequent__TOP__2___Vdly__student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms 
            = vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms;
        if (vlSelfRef.w_clk_rst) {
            __Vinline__nba_sequent__TOP__2___Vdly__student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms = 0U;
            vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin = 0U;
        } else {
            __Vinline__nba_sequent__TOP__2___Vdly__student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms 
                = ((IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_enable_cnt_d2)
                    ? ((0xc34fU == (IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms))
                        ? 0U : (0x0000ffffU & ((IData)(1U) 
                                               + (IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms))))
                    : 0U);
            vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin 
                = (((IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_enable_cnt_d2) 
                    & (0xc34fU == (IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms)))
                    ? ((IData)(1U) + vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin)
                    : vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin);
        }
        vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms 
            = __Vinline__nba_sequent__TOP__2___Vdly__student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms;
        vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_enable_cnt_d2 
            = ((1U & (~ (IData)(vlSelfRef.w_clk_rst))) 
               && (IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_enable_cnt_d1));
        vlSelfRef.student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_enable_cnt_d1 
            = ((1U & (~ (IData)(vlSelfRef.w_clk_rst))) 
               && (IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT__cnt_enable_cpu));
    }
    if ((3ULL & vlSelfRef.__VnbaTriggered[0U])) {
        Vstudent_top___024root___nba_sequent__TOP__3(vlSelf);
    }
    if ((5ULL & vlSelfRef.__VnbaTriggered[0U])) {
        if ((0x00000010U & (IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__count))) {
            vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__digit1 
                = (0x0000000fU & vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_wdata);
            vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__digit2 
                = (0x0000000fU & (vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_wdata 
                                  >> 8U));
            if (1U) {
                vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__digit3 
                    = (0x0000000fU & (vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_wdata 
                                      >> 0x10U));
            }
            if ((0x00000010U & (IData)(vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__count))) {
                vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__digit4 
                    = (0x0000000fU & (vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_wdata 
                                      >> 0x18U));
            }
        } else {
            vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__digit1 
                = (0x0000000fU & (vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_wdata 
                                  >> 4U));
            vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__digit2 
                = (0x0000000fU & (vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_wdata 
                                  >> 0x0cU));
            vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__digit3 
                = (0x0000000fU & (vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_wdata 
                                  >> 0x14U));
            vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__digit4 
                = (vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_wdata 
                   >> 0x1cU);
        }
        __Vinline__nba_comb__TOP__0___Vtableidx2 = vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__digit1;
        __Vinline__nba_comb__TOP__0_student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg1 
            = Vstudent_top__ConstPool__TABLE_h150c8023_0
            [__Vinline__nba_comb__TOP__0___Vtableidx2];
        __Vinline__nba_comb__TOP__0___Vtableidx3 = vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__digit2;
        __Vinline__nba_comb__TOP__0_student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg2 
            = Vstudent_top__ConstPool__TABLE_h150c8023_0
            [__Vinline__nba_comb__TOP__0___Vtableidx3];
        __Vinline__nba_comb__TOP__0___Vtableidx4 = vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__digit3;
        __Vinline__nba_comb__TOP__0_student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg3 
            = Vstudent_top__ConstPool__TABLE_h150c8023_0
            [__Vinline__nba_comb__TOP__0___Vtableidx4];
        __Vinline__nba_comb__TOP__0___Vtableidx5 = vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_driver__DOT__digit4;
        __Vinline__nba_comb__TOP__0_student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg4 
            = Vstudent_top__ConstPool__TABLE_h150c8023_0
            [__Vinline__nba_comb__TOP__0___Vtableidx5];
        vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output 
            = ((0x000000ffffffff00ULL & vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output) 
               | (IData)((IData)(__Vinline__nba_comb__TOP__0_student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg1)));
        vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output 
            = ((0x000000fffffc03ffULL & vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output) 
               | ((QData)((IData)(__Vinline__nba_comb__TOP__0_student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg2)) 
                  << 0x0000000aU));
        vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output 
            = ((0x000000fff00fffffULL & vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output) 
               | ((QData)((IData)(__Vinline__nba_comb__TOP__0_student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg3)) 
                  << 0x00000014U));
        vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output 
            = ((0x000000c03fffffffULL & vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output) 
               | ((QData)((IData)(__Vinline__nba_comb__TOP__0_student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg4)) 
                  << 0x0000001eU));
        vlSelfRef.virtual_seg = vlSelfRef.student_top__DOT__bridge_inst__DOT__seg_output;
    }
    if ((1ULL & vlSelfRef.__VnbaTriggered[0U])) {
        Vstudent_top___024root___nba_sequent__TOP__4(vlSelf);
    }
    if ((3ULL & vlSelfRef.__VnbaTriggered[0U])) {
        Vstudent_top___024root___nba_sequent__TOP__5(vlSelf);
    }
    if ((1ULL & vlSelfRef.__VnbaTriggered[0U])) {
        vlSelfRef.student_top__DOT__Core_cpu__DOT__u_control__DOT__jump_req 
            = ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_valid) 
               & ((IData)((0U != (0x02800000U & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl))) 
                  & (((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT____Vcellout__u_jump_check__actual_taken) 
                      != (1U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl 
                                >> 7U))) | ((vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_jump_check__DOT__real_target_pc 
                                             != vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[0U]) 
                                            & (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT____Vcellout__u_jump_check__actual_taken)))));
        vlSelfRef.student_top__DOT__safe_cpu_rst = vlSelfRef.student_top__DOT__rst_sync_d1;
        vlSelfRef.student_top__DOT__rst_sync_d1 = vlSelfRef.w_clk_rst;
    }
    if ((3ULL & vlSelfRef.__VnbaTriggered[0U])) {
        vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_stall_w 
            = ((vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
                >> 0x00000013U) & ((~ (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__u_mem__DOT__mem_wait_q)) 
                                   & (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_valid)));
        vlSelfRef.student_top__DOT__Core_cpu__DOT__if_pred_taken 
            = (vlSelfRef.student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid
               [(0x0000003fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__pc_curr 
                                >> 2U))] & ((vlSelfRef.student_top__DOT__Core_cpu__DOT__u_bp__DOT__bht_state
                                             [(0x0000003fU 
                                               & (vlSelfRef.student_top__DOT__Core_cpu__DOT__pc_curr 
                                                  >> 2U))] 
                                             >> 1U) 
                                            & ((0x000000ffU 
                                                & (vlSelfRef.student_top__DOT__Core_cpu__DOT__pc_curr 
                                                   >> 8U)) 
                                               == vlSelfRef.student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag
                                               [(0x0000003fU 
                                                 & (vlSelfRef.student_top__DOT__Core_cpu__DOT__pc_curr 
                                                    >> 2U))])));
        vlSelfRef.__VdfgRegularize_hebeb780c_0_12 = 
            ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_valid) 
             & ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_valid) 
                & ((vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_ctrl 
                    >> 0x0000001bU) & ((0U != (0x0000001fU 
                                               & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[5U])) 
                                       & (((0x0000001fU 
                                            & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[5U]) 
                                           == (0x0000001fU 
                                               & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                  >> 0x0000000fU))) 
                                          | ((0x0000001fU 
                                              & vlSelfRef.student_top__DOT__Core_cpu__DOT__id_ex_data[5U]) 
                                             == (0x0000001fU 
                                                 & (vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_data[1U] 
                                                    >> 0x00000014U))))))));
        vlSelfRef.student_top__DOT__Core_cpu__DOT____Vcellinp__u_bp__mem_is_branch_i 
            = ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_valid) 
               & ((~ (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_stall_w)) 
                  & (IData)((0U != (0x00028000U & vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl)))));
        vlSelfRef.student_top__DOT__perip_wen = ((~ (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_stall_w)) 
                                                 & (IData)(vlSelfRef.__VdfgRegularize_hebeb780c_0_14));
        vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_hold 
            = ((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_stall_w) 
               | (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__div_stall));
        vlSelfRef.student_top__DOT__Core_cpu__DOT__if_pred_target 
            = (vlSelfRef.student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_target
               [(0x0000003fU & (vlSelfRef.student_top__DOT__Core_cpu__DOT__pc_curr 
                                >> 2U))] & (- (IData)((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__if_pred_taken))));
        vlSelfRef.student_top__DOT__Core_cpu__DOT__if_id_hold 
            = (((IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__mem_stall_w) 
                | (IData)(vlSelfRef.student_top__DOT__Core_cpu__DOT__div_stall)) 
               || (IData)(vlSelfRef.__VdfgRegularize_hebeb780c_0_12));
        vlSelfRef.student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__actual_wea 
            = (0x0000000fU & ((- (IData)(((IData)(vlSelfRef.student_top__DOT__perip_wen) 
                                          & (IData)(vlSelfRef.__VdfgRegularize_hebeb780c_0_11)))) 
                              & (((0U == (3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                                >> 0x0000000bU)))
                                   ? ((IData)(1U) << 
                                      (3U & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                                             >> 3U)))
                                   : ((1U == (3U & 
                                              (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                               >> 0x0000000bU)))
                                       ? ((IData)(3U) 
                                          << (2U & 
                                              (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_data[6U] 
                                               >> 3U)))
                                       : (- (IData)(
                                                    (2U 
                                                     == 
                                                     (3U 
                                                      & (vlSelfRef.student_top__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                                         >> 0x0000000bU))))))) 
                                 & (- (IData)((IData)(vlSelfRef.__VdfgRegularize_hebeb780c_0_14))))));
    }
}

void Vstudent_top___024root___trigger_orInto__act_vec_vec(VlUnpacked<QData/*63:0*/, 1> &out, const VlUnpacked<QData/*63:0*/, 1> &in) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vstudent_top___024root___trigger_orInto__act_vec_vec\n"); );
    // Locals
    IData/*31:0*/ n;
    // Body
    n = 0U;
    do {
        out[n] = (out[n] | in[n]);
        n = ((IData)(1U) + n);
    } while ((0U >= n));
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vstudent_top___024root___dump_triggers__act(const VlUnpacked<QData/*63:0*/, 1> &triggers, const std::string &tag);
#endif  // VL_DEBUG

bool Vstudent_top___024root___eval_phase__act(Vstudent_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vstudent_top___024root___eval_phase__act\n"); );
    Vstudent_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    Vstudent_top___024root___eval_triggers_vec__act(vlSelf);
#ifdef VL_DEBUG
    if (VL_UNLIKELY(vlSymsp->_vm_contextp__->debug())) {
        Vstudent_top___024root___dump_triggers__act(vlSelfRef.__VactTriggered, "act"s);
    }
#endif
    Vstudent_top___024root___trigger_orInto__act_vec_vec(vlSelfRef.__VnbaTriggered, vlSelfRef.__VactTriggered);
    return (0U);
}

void Vstudent_top___024root___trigger_clear__act(VlUnpacked<QData/*63:0*/, 1> &out) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vstudent_top___024root___trigger_clear__act\n"); );
    // Locals
    IData/*31:0*/ n;
    // Body
    n = 0U;
    do {
        out[n] = 0ULL;
        n = ((IData)(1U) + n);
    } while ((1U > n));
}

bool Vstudent_top___024root___eval_phase__nba(Vstudent_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vstudent_top___024root___eval_phase__nba\n"); );
    Vstudent_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*0:0*/ __VnbaExecute;
    // Body
    __VnbaExecute = Vstudent_top___024root___trigger_anySet__act(vlSelfRef.__VnbaTriggered);
    if (__VnbaExecute) {
        Vstudent_top___024root___eval_nba(vlSelf);
        Vstudent_top___024root___trigger_clear__act(vlSelfRef.__VnbaTriggered);
    }
    return (__VnbaExecute);
}

void Vstudent_top___024root___eval(Vstudent_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vstudent_top___024root___eval\n"); );
    Vstudent_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    IData/*31:0*/ __VicoIterCount;
    IData/*31:0*/ __VnbaIterCount;
    // Body
    __VicoIterCount = 0U;
    vlSelfRef.__VicoFirstIteration = 1U;
    do {
        if (VL_UNLIKELY(((0x00002710U < __VicoIterCount)))) {
#ifdef VL_DEBUG
            Vstudent_top___024root___dump_triggers__ico(vlSelfRef.__VicoTriggered, "ico"s);
#endif
            VL_FATAL_MT("/Users/gaohang/Desktop/mycpu/rtl/soc/student_top.sv", 10, "", "DIDNOTCONVERGE: Input combinational region did not converge after '--converge-limit' of 10000 tries");
        }
        __VicoIterCount = ((IData)(1U) + __VicoIterCount);
        vlSelfRef.__VicoPhaseResult = Vstudent_top___024root___eval_phase__ico(vlSelf);
        vlSelfRef.__VicoFirstIteration = 0U;
    } while (vlSelfRef.__VicoPhaseResult);
    __VnbaIterCount = 0U;
    do {
        if (VL_UNLIKELY(((0x00002710U < __VnbaIterCount)))) {
#ifdef VL_DEBUG
            Vstudent_top___024root___dump_triggers__act(vlSelfRef.__VnbaTriggered, "nba"s);
#endif
            VL_FATAL_MT("/Users/gaohang/Desktop/mycpu/rtl/soc/student_top.sv", 10, "", "DIDNOTCONVERGE: NBA region did not converge after '--converge-limit' of 10000 tries");
        }
        __VnbaIterCount = ((IData)(1U) + __VnbaIterCount);
        vlSelfRef.__VactIterCount = 0U;
        do {
            if (VL_UNLIKELY(((0x00002710U < vlSelfRef.__VactIterCount)))) {
#ifdef VL_DEBUG
                Vstudent_top___024root___dump_triggers__act(vlSelfRef.__VactTriggered, "act"s);
#endif
                VL_FATAL_MT("/Users/gaohang/Desktop/mycpu/rtl/soc/student_top.sv", 10, "", "DIDNOTCONVERGE: Active region did not converge after '--converge-limit' of 10000 tries");
            }
            vlSelfRef.__VactIterCount = ((IData)(1U) 
                                         + vlSelfRef.__VactIterCount);
            vlSelfRef.__VactPhaseResult = Vstudent_top___024root___eval_phase__act(vlSelf);
        } while (vlSelfRef.__VactPhaseResult);
        vlSelfRef.__VnbaPhaseResult = Vstudent_top___024root___eval_phase__nba(vlSelf);
    } while (vlSelfRef.__VnbaPhaseResult);
}

#ifdef VL_DEBUG
void Vstudent_top___024root___eval_debug_assertions(Vstudent_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vstudent_top___024root___eval_debug_assertions\n"); );
    Vstudent_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if (VL_UNLIKELY(((vlSelfRef.w_cpu_clk & 0xfeU)))) {
        Verilated::overWidthError("w_cpu_clk");
    }
    if (VL_UNLIKELY(((vlSelfRef.w_clk_50Mhz & 0xfeU)))) {
        Verilated::overWidthError("w_clk_50Mhz");
    }
    if (VL_UNLIKELY(((vlSelfRef.w_clk_rst & 0xfeU)))) {
        Verilated::overWidthError("w_clk_rst");
    }
}
#endif  // VL_DEBUG
