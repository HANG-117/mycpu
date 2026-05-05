// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vtop.h for the primary calling header

#include "verilated.h"

#include "Vtop__Syms.h"
#include "Vtop___024root.h"

#ifdef VL_DEBUG
VL_ATTR_COLD void Vtop___024root___dump_triggers__act(Vtop___024root* vlSelf);
#endif  // VL_DEBUG

void Vtop___024root___eval_triggers__act(Vtop___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_triggers__act\n"); );
    // Body
    vlSelf->__VactTriggered.at(0U) = (0U != (((((((
                                                   ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[0U] 
                                                     ^ 
                                                     vlSelf->__Vtrigrprev__TOP__top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[0U]) 
                                                    | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[1U] 
                                                       ^ 
                                                       vlSelf->__Vtrigrprev__TOP__top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[1U])) 
                                                   | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[2U] 
                                                      ^ 
                                                      vlSelf->__Vtrigrprev__TOP__top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[2U])) 
                                                  | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[3U] 
                                                     ^ 
                                                     vlSelf->__Vtrigrprev__TOP__top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[3U])) 
                                                 | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[4U] 
                                                    ^ 
                                                    vlSelf->__Vtrigrprev__TOP__top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[4U])) 
                                                | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[5U] 
                                                   ^ 
                                                   vlSelf->__Vtrigrprev__TOP__top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[5U])) 
                                               | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[6U] 
                                                  ^ 
                                                  vlSelf->__Vtrigrprev__TOP__top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[6U])) 
                                              | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[7U] 
                                                 ^ 
                                                 vlSelf->__Vtrigrprev__TOP__top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[7U])) 
                                             | (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[8U] 
                                                ^ vlSelf->__Vtrigrprev__TOP__top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[8U])));
    vlSelf->__VactTriggered.at(1U) = (((IData)(vlSelf->i_sys_clk_p) 
                                       & (~ (IData)(vlSelf->__Vtrigrprev__TOP__i_sys_clk_p))) 
                                      | ((~ (IData)(vlSelf->top__DOT__w_clk_rst)) 
                                         & (IData)(vlSelf->__Vtrigrprev__TOP__top__DOT__w_clk_rst)));
    vlSelf->__VactTriggered.at(2U) = ((IData)(vlSelf->i_sys_clk_p) 
                                      & (~ (IData)(vlSelf->__Vtrigrprev__TOP__i_sys_clk_p)));
    vlSelf->__VactTriggered.at(3U) = (((IData)(vlSelf->i_sys_clk_p) 
                                       & (~ (IData)(vlSelf->__Vtrigrprev__TOP__i_sys_clk_p))) 
                                      | ((IData)(vlSelf->top__DOT__student_top_inst__DOT__safe_cpu_rst) 
                                         & (~ (IData)(vlSelf->__Vtrigrprev__TOP__top__DOT__student_top_inst__DOT__safe_cpu_rst))));
    vlSelf->__Vtrigrprev__TOP__top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[0U] 
        = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[0U];
    vlSelf->__Vtrigrprev__TOP__top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[1U] 
        = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[1U];
    vlSelf->__Vtrigrprev__TOP__top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[2U] 
        = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[2U];
    vlSelf->__Vtrigrprev__TOP__top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[3U] 
        = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[3U];
    vlSelf->__Vtrigrprev__TOP__top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[4U] 
        = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[4U];
    vlSelf->__Vtrigrprev__TOP__top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[5U] 
        = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[5U];
    vlSelf->__Vtrigrprev__TOP__top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[6U] 
        = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[6U];
    vlSelf->__Vtrigrprev__TOP__top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[7U] 
        = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[7U];
    vlSelf->__Vtrigrprev__TOP__top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[8U] 
        = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data[8U];
    vlSelf->__Vtrigrprev__TOP__i_sys_clk_p = vlSelf->i_sys_clk_p;
    vlSelf->__Vtrigrprev__TOP__top__DOT__w_clk_rst 
        = vlSelf->top__DOT__w_clk_rst;
    vlSelf->__Vtrigrprev__TOP__top__DOT__student_top_inst__DOT__safe_cpu_rst 
        = vlSelf->top__DOT__student_top_inst__DOT__safe_cpu_rst;
    if (VL_UNLIKELY((1U & (~ (IData)(vlSelf->__VactDidInit))))) {
        vlSelf->__VactDidInit = 1U;
        vlSelf->__VactTriggered.at(0U) = 1U;
    }
#ifdef VL_DEBUG
    if (VL_UNLIKELY(vlSymsp->_vm_contextp__->debug())) {
        Vtop___024root___dump_triggers__act(vlSelf);
    }
#endif
}
