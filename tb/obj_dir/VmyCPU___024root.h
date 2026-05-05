// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design internal header
// See VmyCPU.h for the primary calling header

#ifndef VERILATED_VMYCPU___024ROOT_H_
#define VERILATED_VMYCPU___024ROOT_H_  // guard

#include "verilated.h"


class VmyCPU__Syms;

class alignas(VL_CACHE_LINE_BYTES) VmyCPU___024root final {
  public:

    // DESIGN SPECIFIC STATE
    // Anonymous structures to workaround compiler member-count bugs
    struct {
        VL_IN8(cpu_clk,0,0);
        VL_IN8(cpu_rst,0,0);
        VL_OUT8(perip_wen,0,0);
        VL_OUT8(perip_be,3,0);
        VL_OUT8(dbg_wb_addr,4,0);
        VL_OUT8(dbg_wb_wen,0,0);
        VL_OUT8(dbg_wb_valid,0,0);
        CData/*0:0*/ myCPU__DOT__if_id_valid;
        CData/*0:0*/ myCPU__DOT__id_ex_valid;
        CData/*0:0*/ myCPU__DOT__ex_mem_valid;
        CData/*3:0*/ myCPU__DOT__mem_wb_ctrl;
        CData/*0:0*/ myCPU__DOT__mem_wb_valid;
        CData/*0:0*/ myCPU__DOT__if_id_hold;
        CData/*0:0*/ myCPU__DOT__id_ex_hold;
        CData/*0:0*/ myCPU__DOT__if_id_pred_taken;
        CData/*0:0*/ myCPU__DOT____Vcellinp__u_bp__mem_is_branch_i;
        CData/*0:0*/ myCPU__DOT__u_pc_reg__DOT__ex_mispredict_i;
        CData/*0:0*/ myCPU__DOT__u_pc_reg__DOT__if_pred_taken_i;
        CData/*0:0*/ myCPU__DOT__u_pc_reg__DOT__rst_done;
        CData/*0:0*/ myCPU__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs2_sel_o;
        CData/*0:0*/ myCPU__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs1_sel_o;
        CData/*0:0*/ myCPU__DOT__u_id__DOT__u_decoder__DOT__exec_o;
        CData/*0:0*/ myCPU__DOT__u_id__DOT__u_decoder__DOT__load_o;
        CData/*0:0*/ myCPU__DOT__u_id__DOT__u_decoder__DOT__rd_valid_o;
        CData/*0:0*/ myCPU__DOT__u_id__DOT__u_decoder__DOT__jump_o;
        CData/*0:0*/ myCPU__DOT__u_id__DOT__u_decoder__DOT__use_alt;
        CData/*0:0*/ myCPU__DOT__u_ex_stage__DOT__ex_actual_taken;
        CData/*0:0*/ myCPU__DOT__u_ex_stage__DOT____VdfgRegularize_h20fff292_0_0;
        CData/*4:0*/ myCPU__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd;
        CData/*0:0*/ myCPU__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd_valid;
        CData/*3:0*/ myCPU__DOT__u_mem__DOT__ctrl_o;
        CData/*0:0*/ myCPU__DOT__u_mem__DOT__mem_stall_o;
        CData/*0:0*/ myCPU__DOT__u_mem__DOT__mem_wait_q;
        CData/*7:0*/ myCPU__DOT__u_mem__DOT__selected_byte;
        CData/*4:0*/ myCPU__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd;
        CData/*0:0*/ myCPU__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd_valid;
        CData/*0:0*/ myCPU__DOT__u_regfile__DOT__u_regfile__DOT__reg_rd_wen_i;
        CData/*0:0*/ myCPU__DOT__u_regfile__DOT__u_regfile__DOT__we;
        CData/*3:0*/ myCPU__DOT__u_control__DOT__fwd_ctrl;
        CData/*0:0*/ __VdfgRegularize_h6e95ff9d_0_6;
        CData/*0:0*/ __Vdly__myCPU__DOT__u_pc_reg__DOT__rst_done;
        CData/*0:0*/ __VstlFirstIteration;
        CData/*0:0*/ __VstlPhaseResult;
        CData/*0:0*/ __VicoFirstIteration;
        CData/*0:0*/ __VicoPhaseResult;
        CData/*0:0*/ __Vtrigprevexpr___TOP__cpu_clk__0;
        CData/*0:0*/ __Vtrigprevexpr___TOP__cpu_rst__0;
        CData/*0:0*/ __VactPhaseResult;
        CData/*0:0*/ __VnbaPhaseResult;
        SData/*15:0*/ myCPU__DOT__u_mem__DOT__selected_half;
        VL_OUT(irom_addr,31,0);
        VL_IN(irom_data,31,0);
        VL_OUT(perip_addr,31,0);
        VL_OUT(perip_wdata,31,0);
        VL_IN(perip_rdata,31,0);
        VL_OUT(dbg_pc,31,0);
        VL_OUT(dbg_wb_pc,31,0);
        VL_OUT(dbg_wb_wdata,31,0);
        IData/*31:0*/ myCPU__DOT__pc_curr;
        IData/*21:0*/ myCPU__DOT__id_ex_ctrl;
        IData/*18:0*/ myCPU__DOT__ex_mem_ctrl;
        IData/*31:0*/ myCPU__DOT__u_pc_reg__DOT__if_pred_target_i;
        IData/*31:0*/ myCPU__DOT__u_pc_reg__DOT__next_pc_val;
        IData/*21:0*/ myCPU__DOT__u_id__DOT__id_ctrl_o;
    };
    struct {
        IData/*31:0*/ myCPU__DOT__u_id__DOT__u_imm_gen__DOT__imm_o;
        IData/*31:0*/ myCPU__DOT__u_ex_stage__DOT__ex_rs1_val_i;
        IData/*31:0*/ myCPU__DOT__u_ex_stage__DOT__ex_rs2_val_i;
        IData/*31:0*/ myCPU__DOT__u_ex_stage__DOT__ex_actual_target;
        IData/*31:0*/ myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_a;
        IData/*31:0*/ myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_b;
        IData/*31:0*/ myCPU__DOT__u_ex_stage__DOT__u_alu__DOT__alu_result;
        IData/*31:0*/ myCPU__DOT__u_regfile__DOT__u_regfile__DOT__reg_rd_wdata_i;
        IData/*31:0*/ myCPU__DOT__u_bp__DOT__unnamedblk1__DOT__i;
        IData/*31:0*/ __VactIterCount;
        VlWide<3>/*95:0*/ myCPU__DOT__if_id_data;
        VlWide<9>/*270:0*/ myCPU__DOT__id_ex_data;
        VlWide<9>/*261:0*/ myCPU__DOT__ex_mem_data;
        VlWide<6>/*164:0*/ myCPU__DOT__mem_wb_data;
        VlWide<9>/*261:0*/ myCPU__DOT__u_ex_stage__DOT__data_o;
        VlWide<6>/*164:0*/ myCPU__DOT__u_mem__DOT__data_o;
        VlUnpacked<IData/*31:0*/, 32> myCPU__DOT__u_regfile__DOT__u_regfile__DOT__rf;
        VlUnpacked<IData/*31:0*/, 64> myCPU__DOT__u_bp__DOT__btb_target;
        VlUnpacked<CData/*7:0*/, 64> myCPU__DOT__u_bp__DOT__btb_tag;
        VlUnpacked<CData/*0:0*/, 64> myCPU__DOT__u_bp__DOT__btb_valid;
        VlUnpacked<CData/*1:0*/, 64> myCPU__DOT__u_bp__DOT__bht_state;
        VlUnpacked<QData/*63:0*/, 1> __VstlTriggered;
        VlUnpacked<QData/*63:0*/, 1> __VicoTriggered;
        VlUnpacked<QData/*63:0*/, 1> __VactTriggered;
        VlUnpacked<QData/*63:0*/, 1> __VnbaTriggered;
        VlUnpacked<CData/*0:0*/, 6> __Vm_traceActivity;
    };

    // INTERNAL VARIABLES
    VmyCPU__Syms* vlSymsp;
    const char* vlNamep;

    // CONSTRUCTORS
    VmyCPU___024root(VmyCPU__Syms* symsp, const char* namep);
    ~VmyCPU___024root();
    VL_UNCOPYABLE(VmyCPU___024root);

    // INTERNAL METHODS
    void __Vconfigure(bool first);
};


#endif  // guard
