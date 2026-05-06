// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vtop.h for the primary calling header

#include "Vtop__pch.h"

VL_ATTR_COLD void Vtop___024root___eval_static(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_static\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.__Vtrigprevexpr___TOP__i_sys_clk_p__0 
        = vlSelfRef.i_sys_clk_p;
    vlSelfRef.__Vtrigprevexpr___TOP__top__DOT__w_clk_rst__0 
        = vlSelfRef.top__DOT__w_clk_rst;
    vlSelfRef.__Vtrigprevexpr___TOP__top__DOT__student_top_inst__DOT__safe_cpu_rst__0 
        = vlSelfRef.top__DOT__student_top_inst__DOT__safe_cpu_rst;
    vlSelfRef.__Vtrigprevexpr___TOP__top__DOT____Vcellinp__student_top_inst__w_clk_rst__0 
        = vlSelfRef.top__DOT____Vcellinp__student_top_inst__w_clk_rst;
}

VL_ATTR_COLD void Vtop___024root___eval_initial__TOP(Vtop___024root* vlSelf);

VL_ATTR_COLD void Vtop___024root___eval_initial(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_initial\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    Vtop___024root___eval_initial__TOP(vlSelf);
}

VL_ATTR_COLD void Vtop___024root___eval_initial__TOP(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_initial__TOP\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    IData/*31:0*/ top__DOT__student_top_inst__DOT__IROM_inst__DOT__unnamedblk1__DOT__i;
    top__DOT__student_top_inst__DOT__IROM_inst__DOT__unnamedblk1__DOT__i = 0;
    IData/*31:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__unnamedblk1__DOT__i;
    top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__unnamedblk1__DOT__i = 0;
    // Body
    vlSelfRef.top__DOT____Vcellinp__student_top_inst__w_clk_rst = 0U;
    vlSelfRef.top__DOT__w_clk_rst = 1U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0U] = 0U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[1U] = 0U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[2U] = 0U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[3U] = 0U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[4U] = 0U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[5U] = 0U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[6U] = 0U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[7U] = 0U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[8U] = 0U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[9U] = 0U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x0aU] = 0U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x0bU] = 0U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x0cU] = 0U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x0dU] = 0U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x0eU] = 0U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x0fU] = 0U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x10U] = 0U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x11U] = 0U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x12U] = 0U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x13U] = 0U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x14U] = 0U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x15U] = 0U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x16U] = 0U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x17U] = 0U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x18U] = 0U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x19U] = 0U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x1aU] = 0U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x1bU] = 0U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x1cU] = 0U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x1dU] = 0U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x1eU] = 0U;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x1fU] = 0U;
    top__DOT__student_top_inst__DOT__IROM_inst__DOT__unnamedblk1__DOT__i = 0U;
    while (VL_GTS_III(32, 0x00001000U, top__DOT__student_top_inst__DOT__IROM_inst__DOT__unnamedblk1__DOT__i)) {
        vlSelfRef.top__DOT__student_top_inst__DOT__IROM_inst__DOT__rom_array[(0x00000fffU 
                                                                              & top__DOT__student_top_inst__DOT__IROM_inst__DOT__unnamedblk1__DOT__i)] = 0U;
        top__DOT__student_top_inst__DOT__IROM_inst__DOT__unnamedblk1__DOT__i 
            = ((IData)(1U) + top__DOT__student_top_inst__DOT__IROM_inst__DOT__unnamedblk1__DOT__i);
    }
    VL_READMEM_N(true, 32, 4096, 0, "inst.hex"s,  &(vlSelfRef.top__DOT__student_top_inst__DOT__IROM_inst__DOT__rom_array)
                 , 0, ~0ULL);
    top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__unnamedblk1__DOT__i = 0U;
    while (VL_GTS_III(32, 0x00010000U, top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__unnamedblk1__DOT__i)) {
        vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram[(0x0000ffffU 
                                                                                & top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__unnamedblk1__DOT__i)] = 0U;
        top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__unnamedblk1__DOT__i 
            = ((IData)(1U) + top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__unnamedblk1__DOT__i);
    }
    VL_READMEM_N(true, 32, 65536, 0, "data.hex"s,  &(vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram)
                 , 0, ~0ULL);
}

VL_ATTR_COLD void Vtop___024root___eval_final(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_final\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vtop___024root___dump_triggers__stl(const VlUnpacked<QData/*63:0*/, 1> &triggers, const std::string &tag);
#endif  // VL_DEBUG
VL_ATTR_COLD bool Vtop___024root___eval_phase__stl(Vtop___024root* vlSelf);

VL_ATTR_COLD void Vtop___024root___eval_settle(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_settle\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    IData/*31:0*/ __VstlIterCount;
    // Body
    __VstlIterCount = 0U;
    vlSelfRef.__VstlFirstIteration = 1U;
    do {
        if (VL_UNLIKELY(((0x00000064U < __VstlIterCount)))) {
#ifdef VL_DEBUG
            Vtop___024root___dump_triggers__stl(vlSelfRef.__VstlTriggered, "stl"s);
#endif
            VL_FATAL_MT("rtl/soc/top.sv", 23, "", "DIDNOTCONVERGE: Settle region did not converge after 100 tries");
        }
        __VstlIterCount = ((IData)(1U) + __VstlIterCount);
        vlSelfRef.__VstlPhaseResult = Vtop___024root___eval_phase__stl(vlSelf);
        vlSelfRef.__VstlFirstIteration = 0U;
    } while (vlSelfRef.__VstlPhaseResult);
}

VL_ATTR_COLD void Vtop___024root___eval_triggers__stl(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_triggers__stl\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.__VstlTriggered[0U] = ((0xfffffffffffffffeULL 
                                      & vlSelfRef.__VstlTriggered
                                      [0U]) | (IData)((IData)(vlSelfRef.__VstlFirstIteration)));
#ifdef VL_DEBUG
    if (VL_UNLIKELY(vlSymsp->_vm_contextp__->debug())) {
        Vtop___024root___dump_triggers__stl(vlSelfRef.__VstlTriggered, "stl"s);
    }
#endif
}

VL_ATTR_COLD bool Vtop___024root___trigger_anySet__stl(const VlUnpacked<QData/*63:0*/, 1> &in);

#ifdef VL_DEBUG
VL_ATTR_COLD void Vtop___024root___dump_triggers__stl(const VlUnpacked<QData/*63:0*/, 1> &triggers, const std::string &tag) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___dump_triggers__stl\n"); );
    // Body
    if ((1U & (~ (IData)(Vtop___024root___trigger_anySet__stl(triggers))))) {
        VL_DBG_MSGS("         No '" + tag + "' region triggers active\n");
    }
    if ((1U & (IData)(triggers[0U]))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 0 is active: Internal 'stl' trigger - first iteration\n");
    }
}
#endif  // VL_DEBUG

VL_ATTR_COLD bool Vtop___024root___trigger_anySet__stl(const VlUnpacked<QData/*63:0*/, 1> &in) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___trigger_anySet__stl\n"); );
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

extern const VlUnpacked<CData/*0:0*/, 128> Vtop__ConstPool__TABLE_hc04ce6df_0;
extern const VlUnpacked<CData/*0:0*/, 128> Vtop__ConstPool__TABLE_h76db6639_0;
extern const VlUnpacked<CData/*6:0*/, 16> Vtop__ConstPool__TABLE_h93123e42_0;

VL_ATTR_COLD void Vtop___024root___stl_sequent__TOP__0(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___stl_sequent__TOP__0\n"); );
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
    IData/*31:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a = 0;
    IData/*31:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b = 0;
    IData/*31:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__perip_rdata_i;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__perip_rdata_i = 0;
    CData/*7:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte = 0;
    SData/*15:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_half;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_half = 0;
    IData/*31:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_rs1_val;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_rs1_val = 0;
    IData/*31:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_rs2_val;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_rs2_val = 0;
    CData/*3:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl = 0;
    CData/*6:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg4;
    top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg4 = 0;
    CData/*6:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg3;
    top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg3 = 0;
    CData/*6:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg2;
    top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg2 = 0;
    CData/*6:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg1;
    top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__seg1 = 0;
    IData/*31:0*/ __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray;
    __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__gray = 0;
    CData/*6:0*/ __Vtableidx1;
    __Vtableidx1 = 0;
    CData/*3:0*/ __Vtableidx2;
    __Vtableidx2 = 0;
    CData/*3:0*/ __Vtableidx3;
    __Vtableidx3 = 0;
    CData/*3:0*/ __Vtableidx4;
    __Vtableidx4 = 0;
    CData/*3:0*/ __Vtableidx5;
    __Vtableidx5 = 0;
    IData/*31:0*/ __VdfgRegularize_h6e95ff9d_0_1;
    __VdfgRegularize_h6e95ff9d_0_1 = 0;
    IData/*31:0*/ __VdfgRegularize_h6e95ff9d_0_2;
    __VdfgRegularize_h6e95ff9d_0_2 = 0;
    IData/*31:0*/ __VdfgRegularize_h6e95ff9d_0_6;
    __VdfgRegularize_h6e95ff9d_0_6 = 0;
    // Body
    vlSelfRef.virtual_led = vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__LED;
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_ctrl 
        = ((8U & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                  >> 0x0000000bU)) | ((6U & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                             << 1U)) 
                                      | (1U & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                               >> 0x00000011U))));
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__we 
        = (((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_valid) 
            & ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_ctrl) 
               >> 3U)) & (0U != (0x0000001fU & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[3U])));
    vlSelfRef.top__DOT__twin_controller_inst__DOT__tx_start_next = 0U;
    if (vlSelfRef.top__DOT__twin_controller_inst__DOT__current_state) {
        vlSelfRef.top__DOT__twin_controller_inst__DOT__next_state = 1U;
        vlSelfRef.top__DOT__twin_controller_inst__DOT__tx_data_next 
            = vlSelfRef.top__DOT__tx_data;
        if ((1U & (~ (IData)(vlSelfRef.top__DOT__tx_busy)))) {
            vlSelfRef.top__DOT__twin_controller_inst__DOT__tx_start_next = 1U;
            if ((0x11U == (IData)(vlSelfRef.top__DOT__twin_controller_inst__DOT__send_cnt))) {
                vlSelfRef.top__DOT__twin_controller_inst__DOT__next_state = 0U;
            }
            vlSelfRef.top__DOT__twin_controller_inst__DOT__tx_data_next 
                = ((0x11U >= (IData)(vlSelfRef.top__DOT__twin_controller_inst__DOT__send_cnt))
                    ? vlSelfRef.top__DOT__twin_controller_inst__DOT__status_buffer
                   [vlSelfRef.top__DOT__twin_controller_inst__DOT__send_cnt]
                    : 0U);
        }
    } else {
        vlSelfRef.top__DOT__twin_controller_inst__DOT__next_state = 0U;
        vlSelfRef.top__DOT__twin_controller_inst__DOT__tx_data_next 
            = vlSelfRef.top__DOT__tx_data;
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
    if ((0x00000010U & (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__count))) {
        vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans = 0x55U;
        vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit1 
            = (0x0000000fU & vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_wdata);
        vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit2 
            = (0x0000000fU & (vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_wdata 
                              >> 8U));
        vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit3 
            = (0x0000000fU & (vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_wdata 
                              >> 0x10U));
        if (1U) {
            vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit4 
                = (0x0000000fU & (vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_wdata 
                                  >> 0x18U));
        }
    } else {
        vlSelfRef.top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans = 0xaaU;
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
    __Vtableidx1 = (0x0000007fU & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data[1U]);
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs1_sel_o 
        = Vtop__ConstPool__TABLE_hc04ce6df_0[__Vtableidx1];
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs2_sel_o 
        = Vtop__ConstPool__TABLE_h76db6639_0[__Vtableidx1];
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
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w 
        = ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
            >> 0x00000011U) & ((~ (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__mem_wait_q)) 
                               & (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_valid)));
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
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT____VdfgRegularize_h20fff292_0_0 
        = (IData)((0x00018000U == (0x00018000U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)));
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__wb_rd_wdata 
        = ((1U == (3U & ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_ctrl) 
                         >> 1U))) ? vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[1U]
            : ((2U == (3U & ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_ctrl) 
                             >> 1U))) ? vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[0U]
                : vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[2U]));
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
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__pred_target_o 
        = ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_pred_taken)
            ? vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target
           [(0x0000003fU & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_curr 
                            >> 2U))] : 0U);
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_flush = 0U;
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
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT____Vcellinp__u_bp__mem_is_branch_i 
        = ((IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_valid) 
           & ((~ (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w)) 
              & (IData)((0U != (0x0000a000U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl)))));
    vlSelfRef.top__DOT__student_top_inst__DOT__perip_wen 
        = ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
            >> 0x00000010U) & ((~ (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w)) 
                               & (IData)(vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_valid)));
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
    vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data[0U] 
        = ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[2U] 
            << 0x0000001fU) | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[1U] 
                               >> 1U));
    if ((0U == (3U & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                      >> 9U)))) {
        vlSelfRef.top__DOT__student_top_inst__DOT__perip_wdata 
            = ((0xff000000U & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[3U] 
                               << 0x00000017U)) | (
                                                   (0x00ff0000U 
                                                    & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[3U] 
                                                       << 0x0000000fU)) 
                                                   | ((0x0000ff00U 
                                                       & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[3U] 
                                                          << 7U)) 
                                                      | (0x000000ffU 
                                                         & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[3U] 
                                                            >> 1U)))));
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data[1U] 
            = ((0x00000800U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl)
                ? (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte)
                : (((- (IData)((1U & ((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte) 
                                      >> 7U)))) << 8U) 
                   | (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte)));
    } else if ((1U == (3U & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                             >> 9U)))) {
        vlSelfRef.top__DOT__student_top_inst__DOT__perip_wdata 
            = ((0xffff0000U & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[3U] 
                               << 0x0000000fU)) | (0x0000ffffU 
                                                   & (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[3U] 
                                                      >> 1U)));
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data[1U] 
            = ((0x00000800U & vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl)
                ? (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_half)
                : (((- (IData)((1U & ((IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_half) 
                                      >> 0x0000000fU)))) 
                    << 0x00000010U) | (IData)(top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_half)));
    } else {
        vlSelfRef.top__DOT__student_top_inst__DOT__perip_wdata 
            = ((vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[4U] 
                << 0x0000001fU) | (vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data[3U] 
                                   >> 1U));
        vlSelfRef.top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data[1U] 
            = top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__perip_rdata_i;
    }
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

VL_ATTR_COLD void Vtop___024root___eval_stl(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_stl\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((1ULL & vlSelfRef.__VstlTriggered[0U])) {
        Vtop___024root___stl_sequent__TOP__0(vlSelf);
    }
}

VL_ATTR_COLD bool Vtop___024root___eval_phase__stl(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_phase__stl\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*0:0*/ __VstlExecute;
    // Body
    Vtop___024root___eval_triggers__stl(vlSelf);
    __VstlExecute = Vtop___024root___trigger_anySet__stl(vlSelfRef.__VstlTriggered);
    if (__VstlExecute) {
        Vtop___024root___eval_stl(vlSelf);
    }
    return (__VstlExecute);
}

bool Vtop___024root___trigger_anySet__act(const VlUnpacked<QData/*63:0*/, 1> &in);

#ifdef VL_DEBUG
VL_ATTR_COLD void Vtop___024root___dump_triggers__act(const VlUnpacked<QData/*63:0*/, 1> &triggers, const std::string &tag) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___dump_triggers__act\n"); );
    // Body
    if ((1U & (~ (IData)(Vtop___024root___trigger_anySet__act(triggers))))) {
        VL_DBG_MSGS("         No '" + tag + "' region triggers active\n");
    }
    if ((1U & (IData)(triggers[0U]))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 0 is active: @(posedge i_sys_clk_p)\n");
    }
    if ((1U & (IData)((triggers[0U] >> 1U)))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 1 is active: @(negedge top.w_clk_rst)\n");
    }
    if ((1U & (IData)((triggers[0U] >> 2U)))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 2 is active: @(posedge top.student_top_inst.safe_cpu_rst)\n");
    }
    if ((1U & (IData)((triggers[0U] >> 3U)))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 3 is active: @(posedge top.__Vcellinp__student_top_inst__w_clk_rst)\n");
    }
}
#endif  // VL_DEBUG

VL_ATTR_COLD void Vtop___024root___ctor_var_reset(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___ctor_var_reset\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    const uint64_t __VscopeHash = VL_MURMUR64_HASH(vlSelf->vlNamep);
    vlSelf->i_sys_clk_p = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 6739758611968166996ull);
    vlSelf->i_sys_clk_n = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 10005146732982704539ull);
    vlSelf->i_uart_rx = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 9411014026501502818ull);
    vlSelf->o_uart_tx = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7822871877728210579ull);
    vlSelf->virtual_led = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 2507327525225957876ull);
    vlSelf->virtual_seg = VL_SCOPED_RAND_RESET_Q(40, __VscopeHash, 5621641838766598154ull);
    vlSelf->top__DOT__w_clk_rst = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 6488153389424630068ull);
    vlSelf->top__DOT__virtual_key = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 4900931338394437346ull);
    vlSelf->top__DOT__virtual_sw = VL_SCOPED_RAND_RESET_Q(64, __VscopeHash, 14414634142239009264ull);
    vlSelf->top__DOT__rx_data = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 476709824311888456ull);
    vlSelf->top__DOT__rx_ready = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 9011629616623358723ull);
    vlSelf->top__DOT__tx_start = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 13118346234163859542ull);
    vlSelf->top__DOT__tx_data = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 11323067948367761523ull);
    vlSelf->top__DOT__tx_busy = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 15219358439695185403ull);
    vlSelf->top__DOT____Vcellinp__student_top_inst__w_clk_rst = 0;
    vlSelf->top__DOT__uart_inst__DOT__rx_state = VL_SCOPED_RAND_RESET_I(2, __VscopeHash, 17457288878463655255ull);
    vlSelf->top__DOT__uart_inst__DOT__rx_cnt = VL_SCOPED_RAND_RESET_I(13, __VscopeHash, 1747341178612994409ull);
    vlSelf->top__DOT__uart_inst__DOT__rx_shift = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 2447310644899973819ull);
    vlSelf->top__DOT__uart_inst__DOT__rx_d0 = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 9316750553819621707ull);
    vlSelf->top__DOT__uart_inst__DOT__rx_d1 = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 16505813781426763059ull);
    vlSelf->top__DOT__uart_inst__DOT__rx_d2 = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 258437565249531233ull);
    vlSelf->top__DOT__uart_inst__DOT__rx_bit_cnt = VL_SCOPED_RAND_RESET_I(4, __VscopeHash, 12796815510302725756ull);
    vlSelf->top__DOT__uart_inst__DOT__rx_ready_pulse = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 10296651271859032003ull);
    vlSelf->top__DOT__uart_inst__DOT__rx_ready_cnt = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 6921835110708512689ull);
    vlSelf->top__DOT__uart_inst__DOT__tx_state = VL_SCOPED_RAND_RESET_I(4, __VscopeHash, 12844404334321466565ull);
    vlSelf->top__DOT__uart_inst__DOT__tx_cnt = VL_SCOPED_RAND_RESET_I(13, __VscopeHash, 11507325916162713480ull);
    vlSelf->top__DOT__uart_inst__DOT__tx_bit_cnt = VL_SCOPED_RAND_RESET_I(4, __VscopeHash, 17987479552859106571ull);
    vlSelf->top__DOT__uart_inst__DOT__tx_shift = VL_SCOPED_RAND_RESET_I(10, __VscopeHash, 7753550495706681909ull);
    vlSelf->top__DOT__twin_controller_inst__DOT__send_cnt = VL_SCOPED_RAND_RESET_I(5, __VscopeHash, 106883643166703662ull);
    for (int __Vi0 = 0; __Vi0 < 18; ++__Vi0) {
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[__Vi0] = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 347946148315702269ull);
    }
    vlSelf->top__DOT__twin_controller_inst__DOT__tx_data_next = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 6482265298656781777ull);
    vlSelf->top__DOT__twin_controller_inst__DOT__tx_start_next = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 12402930101192638433ull);
    vlSelf->top__DOT__twin_controller_inst__DOT__current_state = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 17039874599434695486ull);
    vlSelf->top__DOT__twin_controller_inst__DOT__next_state = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 14771736833370030158ull);
    vlSelf->top__DOT__twin_controller_inst__DOT__tx_start_d = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 14059030407750420242ull);
    vlSelf->top__DOT__student_top_inst__DOT__perip_wdata = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 11919488778655752853ull);
    vlSelf->top__DOT__student_top_inst__DOT__perip_wen = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 3250838906202083718ull);
    vlSelf->top__DOT__student_top_inst__DOT__safe_cpu_rst = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 8141864747035902288ull);
    vlSelf->top__DOT__student_top_inst__DOT__rst_sync_d1 = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 9781066831453221478ull);
    VL_SCOPED_RAND_RESET_W(96, vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data, __VscopeHash, 13231546225417199770ull);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_curr = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 14398569779762797373ull);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_valid = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 11283944332917859690ull);
    VL_SCOPED_RAND_RESET_W(271, vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data, __VscopeHash, 4871330870655098319ull);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl = VL_SCOPED_RAND_RESET_I(22, __VscopeHash, 9618306743048070546ull);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ctrl = VL_SCOPED_RAND_RESET_I(22, __VscopeHash, 3567619517902496206ull);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_valid = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 1133620893009955234ull);
    VL_SCOPED_RAND_RESET_W(262, vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data, __VscopeHash, 2381322473742049084ull);
    VL_SCOPED_RAND_RESET_W(262, vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data, __VscopeHash, 15804529026660412218ull);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl = VL_SCOPED_RAND_RESET_I(19, __VscopeHash, 8869283234070937066ull);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_valid = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 9659507769524505531ull);
    VL_SCOPED_RAND_RESET_W(165, vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data, __VscopeHash, 10767825599733652872ull);
    VL_SCOPED_RAND_RESET_W(165, vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data, __VscopeHash, 1572750827289909269ull);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_ctrl = VL_SCOPED_RAND_RESET_I(4, __VscopeHash, 9649192513865125968ull);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_ctrl = VL_SCOPED_RAND_RESET_I(4, __VscopeHash, 15910876815361171260ull);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_valid = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7496644569838487058ull);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_hold = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7098320097408364406ull);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_hold = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 6234779333646441979ull);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_flush = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 8990640473214475085ull);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_flush = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 4861371599565182117ull);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_flush = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 8424367609352761066ull);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_pred_taken = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 4530160143837366375ull);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_pred_taken = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 12817479887374932693ull);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 9076735401805308315ull);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__wb_rd_wdata = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 11383311965648832754ull);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT____Vcellinp__u_bp__mem_is_branch_i = 0;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__cycle_cnt = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 9633032732442184119ull);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_cnt = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 402220502396388659ull);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_cnt = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 6683244244160619667ull);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_miss = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 9856417402226119808ull);
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[__Vi0] = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 14062704237043997627ull);
    }
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[__Vi0] = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 11531633996365033864ull);
    }
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_pc_reg__DOT__rst_done = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 420931036449719981ull);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_pc_reg__DOT__next_pc_val = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 374210283575885479ull);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_imm_gen__imm_o = 0;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_actual_taken = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 15056453425236553037ull);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_actual_target = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 3919499814430468943ull);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT____VdfgRegularize_h20fff292_0_0 = 0;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd = VL_SCOPED_RAND_RESET_I(5, __VscopeHash, 4593877019767752141ull);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd_valid = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 8871327824281418560ull);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__mem_wait_q = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 2723374856567403939ull);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd = VL_SCOPED_RAND_RESET_I(5, __VscopeHash, 9208430261016112610ull);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd_valid = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 6822149960283255988ull);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__we = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7266865442577145971ull);
    for (int __Vi0 = 0; __Vi0 < 32; ++__Vi0) {
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[__Vi0] = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 1762303388696563911ull);
    }
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__pred_target_o = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 10598695620036109080ull);
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target[__Vi0] = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 17126232898643529134ull);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag[__Vi0] = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 4557022814628877979ull);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid[__Vi0] = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 3968937521899631762ull);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state[__Vi0] = VL_SCOPED_RAND_RESET_I(2, __VscopeHash, 14069763651810620563ull);
    }
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__jump_req = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 1328829309736536914ull);
    for (int __Vi0 = 0; __Vi0 < 4096; ++__Vi0) {
        vlSelf->top__DOT__student_top_inst__DOT__IROM_inst__DOT__rom_array[__Vi0] = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 14048316935297830963ull);
    }
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__LED = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 7438792516181666409ull);
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_wdata = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 11168830795588686069ull);
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__cnt_rdata = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 9185694925843717988ull);
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_rdata = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 15451329197188224636ull);
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__cnt_enable_cpu = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 874389471771493950ull);
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans = 0;
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__count = VL_SCOPED_RAND_RESET_I(5, __VscopeHash, 7288435650532583689ull);
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit1 = VL_SCOPED_RAND_RESET_I(4, __VscopeHash, 3040328865409928159ull);
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit2 = VL_SCOPED_RAND_RESET_I(4, __VscopeHash, 10918830130450696556ull);
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit3 = VL_SCOPED_RAND_RESET_I(4, __VscopeHash, 1911110736025254604ull);
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit4 = VL_SCOPED_RAND_RESET_I(4, __VscopeHash, 4158539239659818920ull);
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__actual_wea = VL_SCOPED_RAND_RESET_I(4, __VscopeHash, 2494189794233213186ull);
    for (int __Vi0 = 0; __Vi0 < 65536; ++__Vi0) {
        vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram[__Vi0] = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 10739607333769124039ull);
    }
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 6058048549244490693ull);
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 5542366475911680677ull);
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_enable_cnt_d1 = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 15607695869751133228ull);
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_enable_cnt_d2 = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 244534327895747840ull);
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_gray_cpu_d1 = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 6686070335898535027ull);
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_gray_cpu_d2 = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 3733901623844233286ull);
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout = 0;
    vlSelf->__VdfgRegularize_h6e95ff9d_0_7 = 0;
    vlSelf->__VdfgRegularize_h6e95ff9d_0_8 = 0;
    vlSelf->__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cycle_cnt = 0;
    vlSelf->__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_cnt = 0;
    vlSelf->__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_cnt = 0;
    vlSelf->__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_miss = 0;
    vlSelf->__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_pc_reg__DOT__rst_done = 0;
    for (int __Vi0 = 0; __Vi0 < 1; ++__Vi0) {
        vlSelf->__VstlTriggered[__Vi0] = 0;
    }
    for (int __Vi0 = 0; __Vi0 < 1; ++__Vi0) {
        vlSelf->__VactTriggered[__Vi0] = 0;
    }
    vlSelf->__Vtrigprevexpr___TOP__i_sys_clk_p__0 = 0;
    vlSelf->__Vtrigprevexpr___TOP__top__DOT__w_clk_rst__0 = 0;
    vlSelf->__Vtrigprevexpr___TOP__top__DOT__student_top_inst__DOT__safe_cpu_rst__0 = 0;
    vlSelf->__Vtrigprevexpr___TOP__top__DOT____Vcellinp__student_top_inst__w_clk_rst__0 = 0;
    for (int __Vi0 = 0; __Vi0 < 1; ++__Vi0) {
        vlSelf->__VnbaTriggered[__Vi0] = 0;
    }
}
