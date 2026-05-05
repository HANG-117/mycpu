// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vtop.h for the primary calling header

#include "verilated.h"

#include "Vtop__Syms.h"
#include "Vtop___024root.h"

#ifdef VL_DEBUG
VL_ATTR_COLD void Vtop___024root___dump_triggers__stl(Vtop___024root* vlSelf);
#endif  // VL_DEBUG

VL_ATTR_COLD void Vtop___024root___eval_triggers__stl(Vtop___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_triggers__stl\n"); );
    // Body
    vlSelf->__VstlTriggered.at(0U) = (0U == vlSelf->__VstlIterCount);
    vlSelf->__VstlTriggered.at(1U) = (0U != (((((((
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
    if (VL_UNLIKELY((1U & (~ (IData)(vlSelf->__VstlDidInit))))) {
        vlSelf->__VstlDidInit = 1U;
        vlSelf->__VstlTriggered.at(1U) = 1U;
    }
#ifdef VL_DEBUG
    if (VL_UNLIKELY(vlSymsp->_vm_contextp__->debug())) {
        Vtop___024root___dump_triggers__stl(vlSelf);
    }
#endif
}
