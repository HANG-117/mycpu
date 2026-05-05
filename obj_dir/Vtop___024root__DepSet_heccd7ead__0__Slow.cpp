// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vtop.h for the primary calling header

#include "verilated.h"

#include "Vtop___024root.h"

VL_ATTR_COLD void Vtop___024root___eval_static(Vtop___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_static\n"); );
}

VL_ATTR_COLD void Vtop___024root___eval_initial__TOP(Vtop___024root* vlSelf);

VL_ATTR_COLD void Vtop___024root___eval_initial(Vtop___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_initial\n"); );
    // Body
    Vtop___024root___eval_initial__TOP(vlSelf);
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
    vlSelf->__Vtrigrprev__TOP__top__DOT__w_clk_rst = 1U;
    vlSelf->__Vtrigrprev__TOP__top__DOT__student_top_inst__DOT__safe_cpu_rst 
        = vlSelf->top__DOT__student_top_inst__DOT__safe_cpu_rst;
}

VL_ATTR_COLD void Vtop___024root___eval_initial__TOP(Vtop___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_initial__TOP\n"); );
    // Init
    IData/*31:0*/ top__DOT__student_top_inst__DOT__IROM_inst__DOT__unnamedblk1__DOT__i;
    top__DOT__student_top_inst__DOT__IROM_inst__DOT__unnamedblk1__DOT__i = 0;
    IData/*31:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__unnamedblk1__DOT__i;
    top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__unnamedblk1__DOT__i = 0;
    // Body
    vlSelf->top__DOT__w_clk_rst = 1U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0U] = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[1U] = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[2U] = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[3U] = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[4U] = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[5U] = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[6U] = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[7U] = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[8U] = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[9U] = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0xaU] = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0xbU] = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0xcU] = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0xdU] = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0xeU] = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0xfU] = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x10U] = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x11U] = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x12U] = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x13U] = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x14U] = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x15U] = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x16U] = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x17U] = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x18U] = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x19U] = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x1aU] = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x1bU] = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x1cU] = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x1dU] = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x1eU] = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[0x1fU] = 0U;
    top__DOT__student_top_inst__DOT__IROM_inst__DOT__unnamedblk1__DOT__i = 0U;
    while (VL_GTS_III(32, 0x1000U, top__DOT__student_top_inst__DOT__IROM_inst__DOT__unnamedblk1__DOT__i)) {
        vlSelf->top__DOT__student_top_inst__DOT__IROM_inst__DOT__rom_array[(0xfffU 
                                                                            & top__DOT__student_top_inst__DOT__IROM_inst__DOT__unnamedblk1__DOT__i)] = 0U;
        top__DOT__student_top_inst__DOT__IROM_inst__DOT__unnamedblk1__DOT__i 
            = ((IData)(1U) + top__DOT__student_top_inst__DOT__IROM_inst__DOT__unnamedblk1__DOT__i);
    }
    VL_READMEM_N(true, 32, 4096, 0, std::string{"inst.hex"}
                 ,  &(vlSelf->top__DOT__student_top_inst__DOT__IROM_inst__DOT__rom_array)
                 , 0, ~0ULL);
    top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__unnamedblk1__DOT__i = 0U;
    while (VL_GTS_III(32, 0x10000U, top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__unnamedblk1__DOT__i)) {
        vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram[(0xffffU 
                                                                                & top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__unnamedblk1__DOT__i)] = 0U;
        top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__unnamedblk1__DOT__i 
            = ((IData)(1U) + top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__unnamedblk1__DOT__i);
    }
    VL_READMEM_N(true, 32, 65536, 0, std::string{"data.hex"}
                 ,  &(vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram)
                 , 0, ~0ULL);
}

VL_ATTR_COLD void Vtop___024root___eval_final(Vtop___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_final\n"); );
}

VL_ATTR_COLD void Vtop___024root___eval_triggers__stl(Vtop___024root* vlSelf);
#ifdef VL_DEBUG
VL_ATTR_COLD void Vtop___024root___dump_triggers__stl(Vtop___024root* vlSelf);
#endif  // VL_DEBUG
VL_ATTR_COLD void Vtop___024root___eval_stl(Vtop___024root* vlSelf);

VL_ATTR_COLD void Vtop___024root___eval_settle(Vtop___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_settle\n"); );
    // Init
    CData/*0:0*/ __VstlContinue;
    // Body
    vlSelf->__VstlIterCount = 0U;
    __VstlContinue = 1U;
    while (__VstlContinue) {
        __VstlContinue = 0U;
        Vtop___024root___eval_triggers__stl(vlSelf);
        if (vlSelf->__VstlTriggered.any()) {
            __VstlContinue = 1U;
            if (VL_UNLIKELY((0x64U < vlSelf->__VstlIterCount))) {
#ifdef VL_DEBUG
                Vtop___024root___dump_triggers__stl(vlSelf);
#endif
                VL_FATAL_MT("rtl/soc/top.sv", 23, "", "Settle region did not converge.");
            }
            vlSelf->__VstlIterCount = ((IData)(1U) 
                                       + vlSelf->__VstlIterCount);
            Vtop___024root___eval_stl(vlSelf);
        }
    }
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vtop___024root___dump_triggers__stl(Vtop___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___dump_triggers__stl\n"); );
    // Body
    if ((1U & (~ (IData)(vlSelf->__VstlTriggered.any())))) {
        VL_DBG_MSGF("         No triggers active\n");
    }
    if (vlSelf->__VstlTriggered.at(0U)) {
        VL_DBG_MSGF("         'stl' region trigger index 0 is active: Internal 'stl' trigger - first iteration\n");
    }
    if (vlSelf->__VstlTriggered.at(1U)) {
        VL_DBG_MSGF("         'stl' region trigger index 1 is active: @([hybrid] top.student_top_inst.Core_cpu.id_data)\n");
    }
}
#endif  // VL_DEBUG

extern const VlUnpacked<CData/*0:0*/, 128> Vtop__ConstPool__TABLE_hc392c3e9_0;
extern const VlUnpacked<CData/*0:0*/, 128> Vtop__ConstPool__TABLE_he26e5453_0;
extern const VlUnpacked<CData/*6:0*/, 16> Vtop__ConstPool__TABLE_h6a560e40_0;

VL_ATTR_COLD void Vtop___024root___stl_sequent__TOP__0(Vtop___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___stl_sequent__TOP__0\n"); );
    // Init
    IData/*31:0*/ top__DOT__student_top_inst__DOT__perip_rdata;
    top__DOT__student_top_inst__DOT__perip_rdata = 0;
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
    CData/*7:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_byte = 0;
    SData/*15:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_half;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__selected_half = 0;
    CData/*3:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__fwd_ctrl = 0;
    CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__ex_mem_jal_forward;
    top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__ex_mem_jal_forward = 0;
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
    VlWide<3>/*95:0*/ __Vtemp_h906f3f0b__0;
    // Body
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
    vlSelf->virtual_led = vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__LED;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_ctrl 
        = ((8U & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                  >> 0xbU)) | ((6U & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                      << 1U)) | (1U 
                                                 & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
                                                    >> 0x11U))));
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
    vlSelf->top__DOT__twin_controller_inst__DOT__tx_start_next = 0U;
    if (vlSelf->top__DOT__twin_controller_inst__DOT__current_state) {
        vlSelf->top__DOT__twin_controller_inst__DOT__next_state = 1U;
        vlSelf->top__DOT__twin_controller_inst__DOT__tx_data_next 
            = vlSelf->top__DOT__tx_data;
        if (vlSelf->top__DOT__twin_controller_inst__DOT__current_state) {
            if ((1U & (~ (IData)(vlSelf->top__DOT__tx_busy)))) {
                vlSelf->top__DOT__twin_controller_inst__DOT__tx_start_next = 1U;
                if ((0x11U == (IData)(vlSelf->top__DOT__twin_controller_inst__DOT__send_cnt))) {
                    vlSelf->top__DOT__twin_controller_inst__DOT__next_state = 0U;
                }
                vlSelf->top__DOT__twin_controller_inst__DOT__tx_data_next 
                    = ((0x11U >= (IData)(vlSelf->top__DOT__twin_controller_inst__DOT__send_cnt))
                        ? vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer
                       [vlSelf->top__DOT__twin_controller_inst__DOT__send_cnt]
                        : 0U);
            }
        } else {
            vlSelf->top__DOT__twin_controller_inst__DOT__next_state = 0U;
        }
    } else {
        vlSelf->top__DOT__twin_controller_inst__DOT__next_state = 0U;
        vlSelf->top__DOT__twin_controller_inst__DOT__tx_data_next 
            = vlSelf->top__DOT__tx_data;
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
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w 
        = ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
            >> 0x11U) & ((~ (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__mem_wait_q)) 
                         & (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_valid)));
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
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT____VdfgTmp_h3c815916__0 
        = (IData)((0x18000U == (0x18000U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl)));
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
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__we 
        = (((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_valid) 
            & ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_ctrl) 
               >> 3U)) & (0U != (0x1fU & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[3U])));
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
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__wb_rd_wdata 
        = ((1U == (3U & ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_ctrl) 
                         >> 1U))) ? vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[1U]
            : ((2U == (3U & ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_ctrl) 
                             >> 1U))) ? vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[0U]
                : vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data[2U]));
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
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_pred_target 
        = ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_pred_taken)
            ? vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target
           [(0x3fU & (vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_curr 
                      >> 2U))] : 0U);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_hold 
        = vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_flush = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT____Vcellinp__u_bp__mem_is_branch_i 
        = ((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_valid) 
           & ((~ (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w)) 
              & (IData)((0U != (0xa000U & vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl)))));
    vlSelf->top__DOT__student_top_inst__DOT__perip_wen 
        = ((vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl 
            >> 0x10U) & ((~ (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w)) 
                         & (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_valid)));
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
    top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellinp__seg_driver__s 
        = ((1U & (IData)(vlSelf->top__DOT__virtual_sw))
            ? vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__cnt_rdata
            : vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_wdata);
    if ((0x10U & (IData)(vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__count))) {
        if ((0x10U & (IData)(vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__count))) {
            vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans = 0x55U;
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
        vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans = 0xaaU;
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
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__jump_flush = 0U;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__jump_flush 
        = ((1U & (IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__jump_flush)) 
           | (6U & ((- (IData)((IData)(vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mispredict))) 
                    << 1U)));
}

void Vtop___024root___act_sequent__TOP__0(Vtop___024root* vlSelf);

VL_ATTR_COLD void Vtop___024root___eval_stl(Vtop___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_stl\n"); );
    // Body
    if (vlSelf->__VstlTriggered.at(0U)) {
        Vtop___024root___stl_sequent__TOP__0(vlSelf);
    }
    if ((vlSelf->__VstlTriggered.at(0U) | vlSelf->__VstlTriggered.at(1U))) {
        Vtop___024root___act_sequent__TOP__0(vlSelf);
    }
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vtop___024root___dump_triggers__act(Vtop___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___dump_triggers__act\n"); );
    // Body
    if ((1U & (~ (IData)(vlSelf->__VactTriggered.any())))) {
        VL_DBG_MSGF("         No triggers active\n");
    }
    if (vlSelf->__VactTriggered.at(0U)) {
        VL_DBG_MSGF("         'act' region trigger index 0 is active: @([hybrid] top.student_top_inst.Core_cpu.id_data)\n");
    }
    if (vlSelf->__VactTriggered.at(1U)) {
        VL_DBG_MSGF("         'act' region trigger index 1 is active: @(posedge i_sys_clk_p or negedge top.w_clk_rst)\n");
    }
    if (vlSelf->__VactTriggered.at(2U)) {
        VL_DBG_MSGF("         'act' region trigger index 2 is active: @(posedge i_sys_clk_p)\n");
    }
    if (vlSelf->__VactTriggered.at(3U)) {
        VL_DBG_MSGF("         'act' region trigger index 3 is active: @(posedge i_sys_clk_p or posedge top.student_top_inst.safe_cpu_rst)\n");
    }
}
#endif  // VL_DEBUG

#ifdef VL_DEBUG
VL_ATTR_COLD void Vtop___024root___dump_triggers__nba(Vtop___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___dump_triggers__nba\n"); );
    // Body
    if ((1U & (~ (IData)(vlSelf->__VnbaTriggered.any())))) {
        VL_DBG_MSGF("         No triggers active\n");
    }
    if (vlSelf->__VnbaTriggered.at(0U)) {
        VL_DBG_MSGF("         'nba' region trigger index 0 is active: @([hybrid] top.student_top_inst.Core_cpu.id_data)\n");
    }
    if (vlSelf->__VnbaTriggered.at(1U)) {
        VL_DBG_MSGF("         'nba' region trigger index 1 is active: @(posedge i_sys_clk_p or negedge top.w_clk_rst)\n");
    }
    if (vlSelf->__VnbaTriggered.at(2U)) {
        VL_DBG_MSGF("         'nba' region trigger index 2 is active: @(posedge i_sys_clk_p)\n");
    }
    if (vlSelf->__VnbaTriggered.at(3U)) {
        VL_DBG_MSGF("         'nba' region trigger index 3 is active: @(posedge i_sys_clk_p or posedge top.student_top_inst.safe_cpu_rst)\n");
    }
}
#endif  // VL_DEBUG

VL_ATTR_COLD void Vtop___024root___ctor_var_reset(Vtop___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___ctor_var_reset\n"); );
    // Body
    vlSelf->i_sys_clk_p = VL_RAND_RESET_I(1);
    vlSelf->i_sys_clk_n = VL_RAND_RESET_I(1);
    vlSelf->i_uart_rx = VL_RAND_RESET_I(1);
    vlSelf->o_uart_tx = VL_RAND_RESET_I(1);
    vlSelf->virtual_led = VL_RAND_RESET_I(32);
    vlSelf->virtual_seg = VL_RAND_RESET_Q(40);
    vlSelf->top__DOT__w_clk_rst = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__virtual_key = VL_RAND_RESET_I(8);
    vlSelf->top__DOT__virtual_sw = VL_RAND_RESET_Q(64);
    vlSelf->top__DOT__rx_data = VL_RAND_RESET_I(8);
    vlSelf->top__DOT__rx_ready = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__tx_start = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__tx_data = VL_RAND_RESET_I(8);
    vlSelf->top__DOT__tx_busy = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__uart_inst__DOT__rx_state = VL_RAND_RESET_I(2);
    vlSelf->top__DOT__uart_inst__DOT__rx_cnt = VL_RAND_RESET_I(13);
    vlSelf->top__DOT__uart_inst__DOT__rx_shift = VL_RAND_RESET_I(8);
    vlSelf->top__DOT__uart_inst__DOT__rx_d0 = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__uart_inst__DOT__rx_d1 = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__uart_inst__DOT__rx_d2 = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__uart_inst__DOT__rx_bit_cnt = VL_RAND_RESET_I(4);
    vlSelf->top__DOT__uart_inst__DOT__rx_ready_pulse = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__uart_inst__DOT__rx_ready_cnt = VL_RAND_RESET_I(16);
    vlSelf->top__DOT__uart_inst__DOT__tx_state = VL_RAND_RESET_I(4);
    vlSelf->top__DOT__uart_inst__DOT__tx_cnt = VL_RAND_RESET_I(13);
    vlSelf->top__DOT__uart_inst__DOT__tx_bit_cnt = VL_RAND_RESET_I(4);
    vlSelf->top__DOT__uart_inst__DOT__tx_shift = VL_RAND_RESET_I(10);
    vlSelf->top__DOT__twin_controller_inst__DOT__send_cnt = VL_RAND_RESET_I(5);
    for (int __Vi0 = 0; __Vi0 < 18; ++__Vi0) {
        vlSelf->top__DOT__twin_controller_inst__DOT__status_buffer[__Vi0] = VL_RAND_RESET_I(8);
    }
    vlSelf->top__DOT__twin_controller_inst__DOT__tx_data_next = VL_RAND_RESET_I(8);
    vlSelf->top__DOT__twin_controller_inst__DOT__tx_start_next = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__twin_controller_inst__DOT__current_state = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__twin_controller_inst__DOT__next_state = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__twin_controller_inst__DOT__tx_start_d = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__student_top_inst__DOT__perip_wdata = VL_RAND_RESET_I(32);
    vlSelf->top__DOT__student_top_inst__DOT__perip_wen = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__student_top_inst__DOT__perip_be = VL_RAND_RESET_I(4);
    vlSelf->top__DOT__student_top_inst__DOT__safe_cpu_rst = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__student_top_inst__DOT__rst_sync_d1 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(96, vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_curr = VL_RAND_RESET_I(32);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_valid = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(271, vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl = VL_RAND_RESET_I(22);
    VL_RAND_RESET_W(271, vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_valid = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(262, vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data);
    VL_RAND_RESET_W(262, vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl = VL_RAND_RESET_I(19);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_valid = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(165, vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data);
    VL_RAND_RESET_W(165, vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_ctrl = VL_RAND_RESET_I(4);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_ctrl = VL_RAND_RESET_I(4);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_valid = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_hold = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_hold = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_hold = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_hold = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_flush = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_flush = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_flush = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_pred_taken = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_pred_taken = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_pred_target = VL_RAND_RESET_I(32);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__wb_rd_wdata = VL_RAND_RESET_I(32);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__reg_rdata1 = VL_RAND_RESET_I(32);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__reg_rdata2 = VL_RAND_RESET_I(32);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mispredict = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT____Vcellinp__u_bp__mem_is_branch_i = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__cycle_cnt = VL_RAND_RESET_I(32);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_cnt = VL_RAND_RESET_I(32);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_cnt = VL_RAND_RESET_I(32);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_miss = VL_RAND_RESET_I(32);
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace[__Vi0] = VL_RAND_RESET_I(32);
    }
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_pc_reg__DOT__rst_done = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_pc_reg__DOT__next_pc_val = VL_RAND_RESET_I(32);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs2_sel_o = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs1_sel_o = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__jump_o = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__rd_valid_o = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__load_o = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__exec_o = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_imm_gen__imm_o = VL_RAND_RESET_I(32);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT__u_decoder__DOT__use_alt = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_actual_taken = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_actual_target = VL_RAND_RESET_I(32);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT____VdfgTmp_h3c815916__0 = 0;
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd = VL_RAND_RESET_I(5);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd_valid = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__mem_wait_q = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd = VL_RAND_RESET_I(5);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd_valid = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__we = VL_RAND_RESET_I(1);
    for (int __Vi0 = 0; __Vi0 < 32; ++__Vi0) {
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag[__Vi0] = VL_RAND_RESET_I(8);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid[__Vi0] = VL_RAND_RESET_I(1);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state[__Vi0] = VL_RAND_RESET_I(2);
    }
    vlSelf->top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__jump_flush = VL_RAND_RESET_I(3);
    for (int __Vi0 = 0; __Vi0 < 4096; ++__Vi0) {
        vlSelf->top__DOT__student_top_inst__DOT__IROM_inst__DOT__rom_array[__Vi0] = VL_RAND_RESET_I(32);
    }
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__LED = VL_RAND_RESET_I(32);
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_wdata = VL_RAND_RESET_I(32);
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__cnt_rdata = VL_RAND_RESET_I(32);
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_rdata = VL_RAND_RESET_I(32);
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__cnt_enable_cpu = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans = VL_RAND_RESET_I(8);
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__count = VL_RAND_RESET_I(5);
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit1 = VL_RAND_RESET_I(4);
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit2 = VL_RAND_RESET_I(4);
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit3 = VL_RAND_RESET_I(4);
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit4 = VL_RAND_RESET_I(4);
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__actual_wea = VL_RAND_RESET_I(4);
    for (int __Vi0 = 0; __Vi0 < 65536; ++__Vi0) {
        vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram[__Vi0] = VL_RAND_RESET_I(32);
    }
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms = VL_RAND_RESET_I(16);
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin = VL_RAND_RESET_I(32);
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_enable_cnt_d1 = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_enable_cnt_d2 = VL_RAND_RESET_I(1);
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_gray_cpu_d1 = VL_RAND_RESET_I(32);
    vlSelf->top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_gray_cpu_d2 = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cycle_cnt = VL_RAND_RESET_I(32);
    vlSelf->__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_cnt = VL_RAND_RESET_I(32);
    vlSelf->__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_cnt = VL_RAND_RESET_I(32);
    vlSelf->__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_miss = VL_RAND_RESET_I(32);
    vlSelf->__Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_pc_reg__DOT__rst_done = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(271, vlSelf->__Vtrigrprev__TOP__top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data);
    vlSelf->__VstlDidInit = 0;
    vlSelf->__Vtrigrprev__TOP__i_sys_clk_p = VL_RAND_RESET_I(1);
    vlSelf->__Vtrigrprev__TOP__top__DOT__w_clk_rst = VL_RAND_RESET_I(1);
    vlSelf->__Vtrigrprev__TOP__top__DOT__student_top_inst__DOT__safe_cpu_rst = VL_RAND_RESET_I(1);
    vlSelf->__VactDidInit = 0;
}
