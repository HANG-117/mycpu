// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design internal header
// See Vstudent_top.h for the primary calling header

#ifndef VERILATED_VSTUDENT_TOP___024ROOT_H_
#define VERILATED_VSTUDENT_TOP___024ROOT_H_  // guard

#include "verilated.h"


class Vstudent_top__Syms;

class alignas(VL_CACHE_LINE_BYTES) Vstudent_top___024root final {
  public:

    // DESIGN SPECIFIC STATE
    // Anonymous structures to workaround compiler member-count bugs
    struct {
        VL_IN8(w_cpu_clk,0,0);
        VL_IN8(w_clk_50Mhz,0,0);
        VL_IN8(w_clk_rst,0,0);
        VL_IN8(virtual_key,7,0);
        VL_OUT8(virtual_wb_valid,0,0);
        CData/*0:0*/ student_top__DOT__perip_wen;
        CData/*0:0*/ student_top__DOT__safe_cpu_rst;
        CData/*0:0*/ student_top__DOT__rst_sync_d1;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__if_id_valid;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__id_ex_valid;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__ex_mem_valid;
        CData/*5:0*/ student_top__DOT__Core_cpu__DOT__mem_wb_ctrl;
        CData/*5:0*/ student_top__DOT__Core_cpu__DOT__mem_ctrl;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__mem_wb_valid;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__if_id_hold;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__ex_mem_hold;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__if_pred_taken;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__if_id_pred_taken;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__mem_stall_w;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__div_stall;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT____Vcellinp__u_bp__mem_is_branch_i;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__u_pc_reg__DOT__rst_done;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs2_sel_o;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs1_sel_o;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__div_rem_o;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__div_o;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__mul_sel_hign_o;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__mul_rs1_sign_o;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__mul_o;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__load_o;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__u_id__DOT__u_decoder__DOT__use_alt;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__u_id__DOT__u_decoder__DOT__is_jump;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__mul_valid_in;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__div_valid_in;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT____Vcellout__u_jump_check__actual_taken;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__sel_high_e1;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__valid_e1;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__valid_e2;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__valid_e3;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__dividend_neg;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__divisor_neg;
        CData/*5:0*/ student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__state;
        CData/*5:0*/ student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__next_state;
        CData/*5:0*/ student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__iter_cnt;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__is_rem_r;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__result_neg_r;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__valid_r;
        CData/*4:0*/ student_top__DOT__Core_cpu__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd_valid;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__u_mem__DOT__mem_wait_q;
        CData/*4:0*/ student_top__DOT__Core_cpu__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd_valid;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__we;
        CData/*0:0*/ student_top__DOT__Core_cpu__DOT__u_control__DOT__jump_req;
        CData/*0:0*/ student_top__DOT__bridge_inst__DOT__cnt_enable_cpu;
        CData/*7:0*/ student_top__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans;
        CData/*4:0*/ student_top__DOT__bridge_inst__DOT__seg_driver__DOT__count;
        CData/*3:0*/ student_top__DOT__bridge_inst__DOT__seg_driver__DOT__digit1;
        CData/*3:0*/ student_top__DOT__bridge_inst__DOT__seg_driver__DOT__digit2;
        CData/*3:0*/ student_top__DOT__bridge_inst__DOT__seg_driver__DOT__digit3;
        CData/*3:0*/ student_top__DOT__bridge_inst__DOT__seg_driver__DOT__digit4;
        CData/*3:0*/ student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__actual_wea;
        CData/*0:0*/ student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_enable_cnt_d1;
        CData/*0:0*/ student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_enable_cnt_d2;
    };
    struct {
        CData/*0:0*/ __VdfgRegularize_hebeb780c_0_11;
        CData/*0:0*/ __VdfgRegularize_hebeb780c_0_12;
        CData/*0:0*/ __VdfgRegularize_hebeb780c_0_14;
        CData/*0:0*/ __VdfgRegularize_hebeb780c_0_19;
        CData/*1:0*/ __VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__0__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*4:0*/ __VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__0__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*0:0*/ __VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__0__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*1:0*/ __VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__1__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*4:0*/ __VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__1__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*0:0*/ __VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__1__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*1:0*/ __VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__2__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*4:0*/ __VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__2__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*0:0*/ __VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__2__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*1:0*/ __VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__3__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*4:0*/ __VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__3__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*0:0*/ __VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__3__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*1:0*/ __VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__4__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*4:0*/ __VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__4__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*0:0*/ __VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__4__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*1:0*/ __VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__5__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*4:0*/ __VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__5__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*0:0*/ __VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__5__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*1:0*/ __VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__6__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*4:0*/ __VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__6__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*0:0*/ __VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__6__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*1:0*/ __VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__7__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*4:0*/ __VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__7__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*0:0*/ __VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__7__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*1:0*/ __VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__8__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*4:0*/ __VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__8__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*0:0*/ __VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__8__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*1:0*/ __VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__9__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*4:0*/ __VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__9__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*0:0*/ __VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__9__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*1:0*/ __VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__10__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*4:0*/ __VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__10__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*0:0*/ __VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__10__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*1:0*/ __VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__11__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*4:0*/ __VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__11__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*0:0*/ __VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__11__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*1:0*/ __VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__12__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*4:0*/ __VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__12__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*0:0*/ __VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__12__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*1:0*/ __VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__13__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*4:0*/ __VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__13__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*0:0*/ __VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__13__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*1:0*/ __VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__14__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*4:0*/ __VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__14__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*0:0*/ __VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__14__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*1:0*/ __VdlyVal__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__15__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*4:0*/ __VdlyDim0__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__15__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*0:0*/ __VdlySet__student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__15__KET____DOT__u_ram32m__DOT__mem__v0;
        CData/*0:0*/ __VstlFirstIteration;
        CData/*0:0*/ __VstlPhaseResult;
        CData/*0:0*/ __VicoFirstIteration;
        CData/*0:0*/ __VicoPhaseResult;
        CData/*0:0*/ __Vtrigprevexpr___TOP__w_cpu_clk__0;
        CData/*0:0*/ __Vtrigprevexpr___TOP__student_top__DOT__safe_cpu_rst__0;
        CData/*0:0*/ __Vtrigprevexpr___TOP__w_clk_rst__0;
        CData/*0:0*/ __Vtrigprevexpr___TOP__w_clk_50Mhz__0;
        CData/*0:0*/ __VactPhaseResult;
        CData/*0:0*/ __VnbaPhaseResult;
        SData/*15:0*/ student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms;
        VL_OUT(virtual_led,31,0);
    };
    struct {
        VL_OUT(virtual_pc,31,0);
        VL_OUT(virtual_instr,31,0);
        VL_OUT(virtual_wb_pc,31,0);
        VL_OUT(virtual_wb_instr,31,0);
        IData/*31:0*/ student_top__DOT__perip_wdata;
        IData/*31:0*/ student_top__DOT__Core_cpu__DOT__pc_curr;
        IData/*28:0*/ student_top__DOT__Core_cpu__DOT__id_ex_ctrl;
        IData/*20:0*/ student_top__DOT__Core_cpu__DOT__ex_mem_ctrl;
        IData/*20:0*/ student_top__DOT__Core_cpu__DOT__ex_ctrl;
        IData/*31:0*/ student_top__DOT__Core_cpu__DOT__if_pred_target;
        IData/*31:0*/ student_top__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_imm_gen__imm_o;
        VlWide<3>/*65:0*/ student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__mul_result;
        IData/*31:0*/ student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__stage2_res;
        IData/*31:0*/ student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__stage3_res;
        IData/*31:0*/ student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__dividend_signed;
        IData/*31:0*/ student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__divisor_signed;
        IData/*31:0*/ student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__divisor_r;
        IData/*31:0*/ student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_jump_check__DOT__real_target_pc;
        IData/*31:0*/ student_top__DOT__Core_cpu__DOT__u_wbu__DOT__wb_data;
        IData/*31:0*/ student_top__DOT__bridge_inst__DOT__LED;
        IData/*31:0*/ student_top__DOT__bridge_inst__DOT__seg_wdata;
        IData/*31:0*/ student_top__DOT__bridge_inst__DOT__cnt_rdata;
        IData/*31:0*/ student_top__DOT__bridge_inst__DOT__dram_rdata;
        IData/*31:0*/ student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin;
        IData/*31:0*/ student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_gray_cpu_d1;
        IData/*31:0*/ student_top__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_gray_cpu_d2;
        IData/*31:0*/ __Vdly__student_top__DOT__Core_cpu__DOT__pc_curr;
        IData/*31:0*/ __VactIterCount;
        VL_IN64(virtual_sw,63,0);
        VL_OUT64(virtual_seg,39,0);
        VlWide<3>/*95:0*/ student_top__DOT__Core_cpu__DOT__if_id_data;
        VlWide<9>/*270:0*/ student_top__DOT__Core_cpu__DOT__id_ex_data;
        VlWide<11>/*327:0*/ student_top__DOT__Core_cpu__DOT__ex_mem_data;
        VlWide<11>/*327:0*/ student_top__DOT__Core_cpu__DOT__ex_data;
        VlWide<8>/*230:0*/ student_top__DOT__Core_cpu__DOT__mem_wb_data;
        VlWide<8>/*230:0*/ student_top__DOT__Core_cpu__DOT__mem_data;
        QData/*32:0*/ student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__rs1_reg_e1;
        QData/*32:0*/ student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_mul__DOT__rs2_reg_e1;
        QData/*63:0*/ student_top__DOT__Core_cpu__DOT__u_ex_stage__DOT__u_div__DOT__acc;
        QData/*39:0*/ student_top__DOT__bridge_inst__DOT__seg_output;
        VlUnpacked<CData/*1:0*/, 32> student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__0__KET____DOT__u_ram32m__DOT__mem;
        VlUnpacked<CData/*1:0*/, 32> student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__1__KET____DOT__u_ram32m__DOT__mem;
        VlUnpacked<CData/*1:0*/, 32> student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__2__KET____DOT__u_ram32m__DOT__mem;
        VlUnpacked<CData/*1:0*/, 32> student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__3__KET____DOT__u_ram32m__DOT__mem;
        VlUnpacked<CData/*1:0*/, 32> student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__4__KET____DOT__u_ram32m__DOT__mem;
        VlUnpacked<CData/*1:0*/, 32> student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__5__KET____DOT__u_ram32m__DOT__mem;
        VlUnpacked<CData/*1:0*/, 32> student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__6__KET____DOT__u_ram32m__DOT__mem;
        VlUnpacked<CData/*1:0*/, 32> student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__7__KET____DOT__u_ram32m__DOT__mem;
        VlUnpacked<CData/*1:0*/, 32> student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__8__KET____DOT__u_ram32m__DOT__mem;
        VlUnpacked<CData/*1:0*/, 32> student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__9__KET____DOT__u_ram32m__DOT__mem;
        VlUnpacked<CData/*1:0*/, 32> student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__10__KET____DOT__u_ram32m__DOT__mem;
        VlUnpacked<CData/*1:0*/, 32> student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__11__KET____DOT__u_ram32m__DOT__mem;
        VlUnpacked<CData/*1:0*/, 32> student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__12__KET____DOT__u_ram32m__DOT__mem;
        VlUnpacked<CData/*1:0*/, 32> student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__13__KET____DOT__u_ram32m__DOT__mem;
        VlUnpacked<CData/*1:0*/, 32> student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__14__KET____DOT__u_ram32m__DOT__mem;
        VlUnpacked<CData/*1:0*/, 32> student_top__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__gen_regfile__BRA__15__KET____DOT__u_ram32m__DOT__mem;
        VlUnpacked<IData/*31:0*/, 64> student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_target;
        VlUnpacked<CData/*7:0*/, 64> student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag;
        VlUnpacked<CData/*0:0*/, 64> student_top__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid;
        VlUnpacked<CData/*1:0*/, 64> student_top__DOT__Core_cpu__DOT__u_bp__DOT__bht_state;
        VlUnpacked<IData/*31:0*/, 4096> student_top__DOT__IROM_inst__DOT__mem;
        VlUnpacked<IData/*31:0*/, 65536> student_top__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__mem;
        VlUnpacked<QData/*63:0*/, 1> __VstlTriggered;
        VlUnpacked<QData/*63:0*/, 1> __VicoTriggered;
    };
    struct {
        VlUnpacked<QData/*63:0*/, 1> __VactTriggered;
        VlUnpacked<QData/*63:0*/, 1> __VnbaTriggered;
    };

    // INTERNAL VARIABLES
    Vstudent_top__Syms* vlSymsp;
    const char* vlNamep;

    // CONSTRUCTORS
    Vstudent_top___024root(Vstudent_top__Syms* symsp, const char* namep);
    ~Vstudent_top___024root();
    VL_UNCOPYABLE(Vstudent_top___024root);

    // INTERNAL METHODS
    void __Vconfigure(bool first);
};


#endif  // guard
