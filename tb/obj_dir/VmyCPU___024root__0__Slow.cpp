// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See VmyCPU.h for the primary calling header

#include "VmyCPU__pch.h"

VL_ATTR_COLD void VmyCPU___024root___eval_static(VmyCPU___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___eval_static\n"); );
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.__Vtrigprevexpr___TOP__cpu_clk__0 = vlSelfRef.cpu_clk;
    vlSelfRef.__Vtrigprevexpr___TOP__cpu_rst__0 = vlSelfRef.cpu_rst;
}

VL_ATTR_COLD void VmyCPU___024root___eval_initial__TOP(VmyCPU___024root* vlSelf);
VL_ATTR_COLD void VmyCPU___024root____Vm_traceActivitySetAll(VmyCPU___024root* vlSelf);

VL_ATTR_COLD void VmyCPU___024root___eval_initial(VmyCPU___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___eval_initial\n"); );
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    VmyCPU___024root___eval_initial__TOP(vlSelf);
    VmyCPU___024root____Vm_traceActivitySetAll(vlSelf);
}

VL_ATTR_COLD void VmyCPU___024root___eval_initial__TOP(VmyCPU___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___eval_initial__TOP\n"); );
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[0U] = 0U;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[1U] = 0U;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[2U] = 0U;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[3U] = 0U;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[4U] = 0U;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[5U] = 0U;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[6U] = 0U;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[7U] = 0U;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[8U] = 0U;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[9U] = 0U;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x0aU] = 0U;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x0bU] = 0U;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x0cU] = 0U;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x0dU] = 0U;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x0eU] = 0U;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x0fU] = 0U;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x10U] = 0U;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x11U] = 0U;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x12U] = 0U;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x13U] = 0U;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x14U] = 0U;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x15U] = 0U;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x16U] = 0U;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x17U] = 0U;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x18U] = 0U;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x19U] = 0U;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x1aU] = 0U;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x1bU] = 0U;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x1cU] = 0U;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x1dU] = 0U;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x1eU] = 0U;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x1fU] = 0U;
}

VL_ATTR_COLD void VmyCPU___024root___eval_final(VmyCPU___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___eval_final\n"); );
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
}

#ifdef VL_DEBUG
VL_ATTR_COLD void VmyCPU___024root___dump_triggers__stl(const VlUnpacked<QData/*63:0*/, 1> &triggers, const std::string &tag);
#endif  // VL_DEBUG
VL_ATTR_COLD bool VmyCPU___024root___eval_phase__stl(VmyCPU___024root* vlSelf);

VL_ATTR_COLD void VmyCPU___024root___eval_settle(VmyCPU___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___eval_settle\n"); );
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    IData/*31:0*/ __VstlIterCount;
    // Body
    __VstlIterCount = 0U;
    vlSelfRef.__VstlFirstIteration = 1U;
    do {
        if (VL_UNLIKELY(((0x00000064U < __VstlIterCount)))) {
#ifdef VL_DEBUG
            VmyCPU___024root___dump_triggers__stl(vlSelfRef.__VstlTriggered, "stl"s);
#endif
            VL_FATAL_MT("/home/dream/mycpu/rtl/core_top/myCPU.sv", 6, "", "DIDNOTCONVERGE: Settle region did not converge after 100 tries");
        }
        __VstlIterCount = ((IData)(1U) + __VstlIterCount);
        vlSelfRef.__VstlPhaseResult = VmyCPU___024root___eval_phase__stl(vlSelf);
        vlSelfRef.__VstlFirstIteration = 0U;
    } while (vlSelfRef.__VstlPhaseResult);
}

VL_ATTR_COLD void VmyCPU___024root___eval_triggers__stl(VmyCPU___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___eval_triggers__stl\n"); );
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.__VstlTriggered[0U] = ((0xfffffffffffffffeULL 
                                      & vlSelfRef.__VstlTriggered
                                      [0U]) | (IData)((IData)(vlSelfRef.__VstlFirstIteration)));
#ifdef VL_DEBUG
    if (VL_UNLIKELY(vlSymsp->_vm_contextp__->debug())) {
        VmyCPU___024root___dump_triggers__stl(vlSelfRef.__VstlTriggered, "stl"s);
    }
#endif
}

VL_ATTR_COLD bool VmyCPU___024root___trigger_anySet__stl(const VlUnpacked<QData/*63:0*/, 1> &in);

#ifdef VL_DEBUG
VL_ATTR_COLD void VmyCPU___024root___dump_triggers__stl(const VlUnpacked<QData/*63:0*/, 1> &triggers, const std::string &tag) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___dump_triggers__stl\n"); );
    // Body
    if ((1U & (~ (IData)(VmyCPU___024root___trigger_anySet__stl(triggers))))) {
        VL_DBG_MSGS("         No '" + tag + "' region triggers active\n");
    }
    if ((1U & (IData)(triggers[0U]))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 0 is active: Internal 'stl' trigger - first iteration\n");
    }
}
#endif  // VL_DEBUG

VL_ATTR_COLD bool VmyCPU___024root___trigger_anySet__stl(const VlUnpacked<QData/*63:0*/, 1> &in) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___trigger_anySet__stl\n"); );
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

extern const VlUnpacked<CData/*0:0*/, 128> VmyCPU__ConstPool__TABLE_hc04ce6df_0;
extern const VlUnpacked<CData/*0:0*/, 128> VmyCPU__ConstPool__TABLE_h76db6639_0;

VL_ATTR_COLD void VmyCPU___024root___stl_sequent__TOP__0(VmyCPU___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___stl_sequent__TOP__0\n"); );
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*6:0*/ __Vtableidx1;
    __Vtableidx1 = 0;
    IData/*31:0*/ __VdfgRegularize_h6e95ff9d_0_1;
    __VdfgRegularize_h6e95ff9d_0_1 = 0;
    IData/*31:0*/ __VdfgRegularize_h6e95ff9d_0_2;
    __VdfgRegularize_h6e95ff9d_0_2 = 0;
    IData/*31:0*/ __VdfgRegularize_h6e95ff9d_0_5;
    __VdfgRegularize_h6e95ff9d_0_5 = 0;
    // Body
    vlSelfRef.irom_addr = vlSelfRef.myCPU__DOT__pc_curr;
    vlSelfRef.perip_addr = (0xfffffffcU & ((vlSelfRef.myCPU__DOT__ex_mem_data[5U] 
                                            << 0x0000001fU) 
                                           | (vlSelfRef.myCPU__DOT__ex_mem_data[4U] 
                                              >> 1U)));
    vlSelfRef.dbg_pc = vlSelfRef.myCPU__DOT__pc_curr;
    vlSelfRef.dbg_wb_pc = ((vlSelfRef.myCPU__DOT__mem_wb_data[5U] 
                            << 0x0000001bU) | (vlSelfRef.myCPU__DOT__mem_wb_data[4U] 
                                               >> 5U));
    vlSelfRef.dbg_wb_addr = (0x0000001fU & vlSelfRef.myCPU__DOT__mem_wb_data[3U]);
    vlSelfRef.dbg_wb_valid = vlSelfRef.myCPU__DOT__mem_wb_valid;
    vlSelfRef.myCPU__DOT__u_mem__DOT__ctrl_o = ((8U 
                                                 & (vlSelfRef.myCPU__DOT__ex_mem_ctrl 
                                                    >> 0x0000000bU)) 
                                                | ((6U 
                                                    & (vlSelfRef.myCPU__DOT__ex_mem_ctrl 
                                                       << 1U)) 
                                                   | (1U 
                                                      & (vlSelfRef.myCPU__DOT__ex_mem_ctrl 
                                                         >> 0x00000011U))));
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
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__reg_rd_wen_i 
        = ((IData)(vlSelfRef.myCPU__DOT__mem_wb_valid) 
           & ((IData)(vlSelfRef.myCPU__DOT__mem_wb_ctrl) 
              >> 3U));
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
    vlSelfRef.myCPU__DOT__u_ex_stage__DOT____VdfgRegularize_h20fff292_0_0 
        = (IData)((0x00018000U == (0x00018000U & vlSelfRef.myCPU__DOT__id_ex_ctrl)));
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
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__reg_rd_wdata_i 
        = ((1U == (3U & ((IData)(vlSelfRef.myCPU__DOT__mem_wb_ctrl) 
                         >> 1U))) ? vlSelfRef.myCPU__DOT__mem_wb_data[1U]
            : ((2U == (3U & ((IData)(vlSelfRef.myCPU__DOT__mem_wb_ctrl) 
                             >> 1U))) ? vlSelfRef.myCPU__DOT__mem_wb_data[0U]
                : vlSelfRef.myCPU__DOT__mem_wb_data[2U]));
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
    vlSelfRef.dbg_wb_wen = vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__reg_rd_wen_i;
    vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__we 
        = ((IData)(vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__reg_rd_wen_i) 
           & (0U != (0x0000001fU & vlSelfRef.myCPU__DOT__mem_wb_data[3U])));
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
    vlSelfRef.perip_wen = ((vlSelfRef.myCPU__DOT__ex_mem_ctrl 
                            >> 0x00000010U) & ((~ (IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__mem_stall_o)) 
                                               & (IData)(vlSelfRef.myCPU__DOT__ex_mem_valid)));
    vlSelfRef.myCPU__DOT____Vcellinp__u_bp__mem_is_branch_i 
        = ((IData)(vlSelfRef.myCPU__DOT__ex_mem_valid) 
           & ((~ (IData)(vlSelfRef.myCPU__DOT__u_mem__DOT__mem_stall_o)) 
              & (IData)((0U != (0x0000a000U & vlSelfRef.myCPU__DOT__ex_mem_ctrl)))));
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
    vlSelfRef.myCPU__DOT__u_pc_reg__DOT__if_pred_target_i 
        = ((IData)(vlSelfRef.myCPU__DOT__u_pc_reg__DOT__if_pred_taken_i)
            ? vlSelfRef.myCPU__DOT__u_bp__DOT__btb_target
           [(0x0000003fU & (vlSelfRef.myCPU__DOT__pc_curr 
                            >> 2U))] : 0U);
    vlSelfRef.dbg_wb_wdata = vlSelfRef.myCPU__DOT__u_regfile__DOT__u_regfile__DOT__reg_rd_wdata_i;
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
    vlSelfRef.myCPU__DOT__u_pc_reg__DOT__ex_mispredict_i 
        = ((IData)(vlSelfRef.myCPU__DOT__id_ex_valid) 
           & ((IData)((0U != (0x00050000U & vlSelfRef.myCPU__DOT__id_ex_ctrl))) 
              & (((IData)(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_actual_taken) 
                  != (1U & vlSelfRef.myCPU__DOT__id_ex_ctrl)) 
                 | ((vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_actual_target 
                     != vlSelfRef.myCPU__DOT__id_ex_data[0U]) 
                    & (IData)(vlSelfRef.myCPU__DOT__u_ex_stage__DOT__ex_actual_taken)))));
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

VL_ATTR_COLD void VmyCPU___024root___eval_stl(VmyCPU___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___eval_stl\n"); );
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((1ULL & vlSelfRef.__VstlTriggered[0U])) {
        VmyCPU___024root___stl_sequent__TOP__0(vlSelf);
        VmyCPU___024root____Vm_traceActivitySetAll(vlSelf);
    }
}

VL_ATTR_COLD bool VmyCPU___024root___eval_phase__stl(VmyCPU___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___eval_phase__stl\n"); );
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*0:0*/ __VstlExecute;
    // Body
    VmyCPU___024root___eval_triggers__stl(vlSelf);
    __VstlExecute = VmyCPU___024root___trigger_anySet__stl(vlSelfRef.__VstlTriggered);
    if (__VstlExecute) {
        VmyCPU___024root___eval_stl(vlSelf);
    }
    return (__VstlExecute);
}

bool VmyCPU___024root___trigger_anySet__ico(const VlUnpacked<QData/*63:0*/, 1> &in);

#ifdef VL_DEBUG
VL_ATTR_COLD void VmyCPU___024root___dump_triggers__ico(const VlUnpacked<QData/*63:0*/, 1> &triggers, const std::string &tag) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___dump_triggers__ico\n"); );
    // Body
    if ((1U & (~ (IData)(VmyCPU___024root___trigger_anySet__ico(triggers))))) {
        VL_DBG_MSGS("         No '" + tag + "' region triggers active\n");
    }
    if ((1U & (IData)(triggers[0U]))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 0 is active: Internal 'ico' trigger - first iteration\n");
    }
}
#endif  // VL_DEBUG

bool VmyCPU___024root___trigger_anySet__act(const VlUnpacked<QData/*63:0*/, 1> &in);

#ifdef VL_DEBUG
VL_ATTR_COLD void VmyCPU___024root___dump_triggers__act(const VlUnpacked<QData/*63:0*/, 1> &triggers, const std::string &tag) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___dump_triggers__act\n"); );
    // Body
    if ((1U & (~ (IData)(VmyCPU___024root___trigger_anySet__act(triggers))))) {
        VL_DBG_MSGS("         No '" + tag + "' region triggers active\n");
    }
    if ((1U & (IData)(triggers[0U]))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 0 is active: @(posedge cpu_clk)\n");
    }
    if ((1U & (IData)((triggers[0U] >> 1U)))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 1 is active: @(posedge cpu_rst)\n");
    }
}
#endif  // VL_DEBUG

VL_ATTR_COLD void VmyCPU___024root____Vm_traceActivitySetAll(VmyCPU___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root____Vm_traceActivitySetAll\n"); );
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.__Vm_traceActivity[0U] = 1U;
    vlSelfRef.__Vm_traceActivity[1U] = 1U;
    vlSelfRef.__Vm_traceActivity[2U] = 1U;
    vlSelfRef.__Vm_traceActivity[3U] = 1U;
    vlSelfRef.__Vm_traceActivity[4U] = 1U;
    vlSelfRef.__Vm_traceActivity[5U] = 1U;
}

VL_ATTR_COLD void VmyCPU___024root___ctor_var_reset(VmyCPU___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    VmyCPU___024root___ctor_var_reset\n"); );
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    const uint64_t __VscopeHash = VL_MURMUR64_HASH(vlSelf->vlNamep);
    vlSelf->cpu_clk = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 1778734116331908092ull);
    vlSelf->cpu_rst = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 3291203161397430340ull);
    vlSelf->irom_addr = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 7349275729950696893ull);
    vlSelf->irom_data = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 16075597347360609313ull);
    vlSelf->perip_addr = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 1416728468776563980ull);
    vlSelf->perip_wen = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 8673429438361807766ull);
    vlSelf->perip_be = VL_SCOPED_RAND_RESET_I(4, __VscopeHash, 15511282594000979632ull);
    vlSelf->perip_wdata = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 12332798090878616354ull);
    vlSelf->perip_rdata = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 8881359032996310212ull);
    vlSelf->dbg_pc = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 4205037871569850614ull);
    vlSelf->dbg_wb_pc = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 11929510015288531563ull);
    vlSelf->dbg_wb_addr = VL_SCOPED_RAND_RESET_I(5, __VscopeHash, 8648155012965663698ull);
    vlSelf->dbg_wb_wen = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 14878711297295150746ull);
    vlSelf->dbg_wb_wdata = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 17357324579298823287ull);
    vlSelf->dbg_wb_valid = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 10193163535417587523ull);
    VL_SCOPED_RAND_RESET_W(96, vlSelf->myCPU__DOT__if_id_data, __VscopeHash, 11842028973426343319ull);
    vlSelf->myCPU__DOT__pc_curr = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 7893837266096847439ull);
    vlSelf->myCPU__DOT__if_id_valid = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 924237748018377845ull);
    VL_SCOPED_RAND_RESET_W(271, vlSelf->myCPU__DOT__id_ex_data, __VscopeHash, 502394055104096742ull);
    vlSelf->myCPU__DOT__id_ex_ctrl = VL_SCOPED_RAND_RESET_I(22, __VscopeHash, 750267427432204806ull);
    vlSelf->myCPU__DOT__id_ex_valid = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 15434149880431875367ull);
    VL_SCOPED_RAND_RESET_W(262, vlSelf->myCPU__DOT__ex_mem_data, __VscopeHash, 11380210095029564480ull);
    vlSelf->myCPU__DOT__ex_mem_ctrl = VL_SCOPED_RAND_RESET_I(19, __VscopeHash, 12538860156345538166ull);
    vlSelf->myCPU__DOT__ex_mem_valid = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 16754296638716204702ull);
    VL_SCOPED_RAND_RESET_W(165, vlSelf->myCPU__DOT__mem_wb_data, __VscopeHash, 3332468454196381423ull);
    vlSelf->myCPU__DOT__mem_wb_ctrl = VL_SCOPED_RAND_RESET_I(4, __VscopeHash, 1264585532093920075ull);
    vlSelf->myCPU__DOT__mem_wb_valid = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 18204131623696121474ull);
    vlSelf->myCPU__DOT__if_id_hold = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 1136671439772541778ull);
    vlSelf->myCPU__DOT__id_ex_hold = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 17433567792896400076ull);
    vlSelf->myCPU__DOT__if_id_pred_taken = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 68950232869385721ull);
    vlSelf->myCPU__DOT____Vcellinp__u_bp__mem_is_branch_i = 0;
    vlSelf->myCPU__DOT__u_pc_reg__DOT__ex_mispredict_i = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 11182544634739956458ull);
    vlSelf->myCPU__DOT__u_pc_reg__DOT__if_pred_taken_i = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 15679030789627802394ull);
    vlSelf->myCPU__DOT__u_pc_reg__DOT__if_pred_target_i = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 18195620736944605181ull);
    vlSelf->myCPU__DOT__u_pc_reg__DOT__rst_done = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 13167465926889272228ull);
    vlSelf->myCPU__DOT__u_pc_reg__DOT__next_pc_val = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 13445733347434838549ull);
    vlSelf->myCPU__DOT__u_id__DOT__id_ctrl_o = VL_SCOPED_RAND_RESET_I(22, __VscopeHash, 13427140184735819507ull);
    vlSelf->myCPU__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs2_sel_o = 0;
    vlSelf->myCPU__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs1_sel_o = 0;
    vlSelf->myCPU__DOT__u_id__DOT__u_decoder__DOT__exec_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 14230875828788845815ull);
    vlSelf->myCPU__DOT__u_id__DOT__u_decoder__DOT__load_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 12163073533781246974ull);
    vlSelf->myCPU__DOT__u_id__DOT__u_decoder__DOT__rd_valid_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 17099683132143223518ull);
    vlSelf->myCPU__DOT__u_id__DOT__u_decoder__DOT__jump_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 10588137505623363138ull);
    vlSelf->myCPU__DOT__u_id__DOT__u_decoder__DOT__use_alt = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 472862003251867327ull);
    vlSelf->myCPU__DOT__u_id__DOT__u_imm_gen__DOT__imm_o = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 12394255331626720316ull);
    vlSelf->myCPU__DOT__u_ex_stage__DOT__ex_rs1_val_i = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 6273980977615303699ull);
    vlSelf->myCPU__DOT__u_ex_stage__DOT__ex_rs2_val_i = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 8457029396416818059ull);
    VL_SCOPED_RAND_RESET_W(262, vlSelf->myCPU__DOT__u_ex_stage__DOT__data_o, __VscopeHash, 2959952858773337973ull);
    vlSelf->myCPU__DOT__u_ex_stage__DOT__ex_actual_taken = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 15917059177615347616ull);
    vlSelf->myCPU__DOT__u_ex_stage__DOT__ex_actual_target = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 397314503993618500ull);
    vlSelf->myCPU__DOT__u_ex_stage__DOT____VdfgRegularize_h20fff292_0_0 = 0;
    vlSelf->myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 10783354405521822533ull);
    vlSelf->myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 10463514431555079722ull);
    vlSelf->myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_result = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 1394019234374291998ull);
    vlSelf->myCPU__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd = VL_SCOPED_RAND_RESET_I(5, __VscopeHash, 760185129917671934ull);
    vlSelf->myCPU__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd_valid = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 268277232808765660ull);
    VL_SCOPED_RAND_RESET_W(165, vlSelf->myCPU__DOT__u_mem__DOT__data_o, __VscopeHash, 13644542835826626411ull);
    vlSelf->myCPU__DOT__u_mem__DOT__ctrl_o = VL_SCOPED_RAND_RESET_I(4, __VscopeHash, 14773905694522078745ull);
    vlSelf->myCPU__DOT__u_mem__DOT__mem_stall_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 5215812009956870087ull);
    vlSelf->myCPU__DOT__u_mem__DOT__mem_wait_q = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 1552240287369366162ull);
    vlSelf->myCPU__DOT__u_mem__DOT__selected_byte = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 7539738158729700368ull);
    vlSelf->myCPU__DOT__u_mem__DOT__selected_half = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 17397204967583170824ull);
    vlSelf->myCPU__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd = VL_SCOPED_RAND_RESET_I(5, __VscopeHash, 11725813045233716124ull);
    vlSelf->myCPU__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd_valid = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 2833808835031334346ull);
    vlSelf->myCPU__DOT__u_regfile__DOT__u_regfile__DOT__reg_rd_wen_i = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 968324274783048878ull);
    vlSelf->myCPU__DOT__u_regfile__DOT__u_regfile__DOT__reg_rd_wdata_i = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 5869800390761167367ull);
    vlSelf->myCPU__DOT__u_regfile__DOT__u_regfile__DOT__we = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 12276202111315949398ull);
    for (int __Vi0 = 0; __Vi0 < 32; ++__Vi0) {
        vlSelf->myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf[__Vi0] = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 18058170431254530642ull);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->myCPU__DOT__u_bp__DOT__btb_target[__Vi0] = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 12099539169435568714ull);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->myCPU__DOT__u_bp__DOT__btb_tag[__Vi0] = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 8133849868446766053ull);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->myCPU__DOT__u_bp__DOT__btb_valid[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 3414822455221218012ull);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->myCPU__DOT__u_bp__DOT__bht_state[__Vi0] = VL_SCOPED_RAND_RESET_I(2, __VscopeHash, 13129870054897789453ull);
    }
    vlSelf->myCPU__DOT__u_bp__DOT__unnamedblk1__DOT__i = 0;
    vlSelf->myCPU__DOT__u_control__DOT__fwd_ctrl = VL_SCOPED_RAND_RESET_I(4, __VscopeHash, 10390924162818352202ull);
    vlSelf->__VdfgRegularize_h6e95ff9d_0_6 = 0;
    vlSelf->__Vdly__myCPU__DOT__u_pc_reg__DOT__rst_done = 0;
    for (int __Vi0 = 0; __Vi0 < 1; ++__Vi0) {
        vlSelf->__VstlTriggered[__Vi0] = 0;
    }
    for (int __Vi0 = 0; __Vi0 < 1; ++__Vi0) {
        vlSelf->__VicoTriggered[__Vi0] = 0;
    }
    for (int __Vi0 = 0; __Vi0 < 1; ++__Vi0) {
        vlSelf->__VactTriggered[__Vi0] = 0;
    }
    vlSelf->__Vtrigprevexpr___TOP__cpu_clk__0 = 0;
    vlSelf->__Vtrigprevexpr___TOP__cpu_rst__0 = 0;
    for (int __Vi0 = 0; __Vi0 < 1; ++__Vi0) {
        vlSelf->__VnbaTriggered[__Vi0] = 0;
    }
    for (int __Vi0 = 0; __Vi0 < 6; ++__Vi0) {
        vlSelf->__Vm_traceActivity[__Vi0] = 0;
    }
}
