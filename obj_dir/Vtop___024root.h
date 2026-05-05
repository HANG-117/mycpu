// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design internal header
// See Vtop.h for the primary calling header

#ifndef VERILATED_VTOP___024ROOT_H_
#define VERILATED_VTOP___024ROOT_H_  // guard

#include "verilated.h"

class Vtop__Syms;

class Vtop___024root final : public VerilatedModule {
  public:

    // DESIGN SPECIFIC STATE
    // Anonymous structures to workaround compiler member-count bugs
    struct {
        VL_IN8(i_sys_clk_p,0,0);
        CData/*0:0*/ top__DOT__w_clk_rst;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__safe_cpu_rst;
        VL_IN8(i_sys_clk_n,0,0);
        VL_IN8(i_uart_rx,0,0);
        VL_OUT8(o_uart_tx,0,0);
        CData/*7:0*/ top__DOT__virtual_key;
        CData/*7:0*/ top__DOT__rx_data;
        CData/*0:0*/ top__DOT__rx_ready;
        CData/*0:0*/ top__DOT__tx_start;
        CData/*7:0*/ top__DOT__tx_data;
        CData/*0:0*/ top__DOT__tx_busy;
        CData/*1:0*/ top__DOT__uart_inst__DOT__rx_state;
        CData/*7:0*/ top__DOT__uart_inst__DOT__rx_shift;
        CData/*0:0*/ top__DOT__uart_inst__DOT__rx_d0;
        CData/*0:0*/ top__DOT__uart_inst__DOT__rx_d1;
        CData/*0:0*/ top__DOT__uart_inst__DOT__rx_d2;
        CData/*3:0*/ top__DOT__uart_inst__DOT__rx_bit_cnt;
        CData/*0:0*/ top__DOT__uart_inst__DOT__rx_ready_pulse;
        CData/*3:0*/ top__DOT__uart_inst__DOT__tx_state;
        CData/*3:0*/ top__DOT__uart_inst__DOT__tx_bit_cnt;
        CData/*4:0*/ top__DOT__twin_controller_inst__DOT__send_cnt;
        CData/*7:0*/ top__DOT__twin_controller_inst__DOT__tx_data_next;
        CData/*0:0*/ top__DOT__twin_controller_inst__DOT__tx_start_next;
        CData/*0:0*/ top__DOT__twin_controller_inst__DOT__current_state;
        CData/*0:0*/ top__DOT__twin_controller_inst__DOT__next_state;
        CData/*0:0*/ top__DOT__twin_controller_inst__DOT__tx_start_d;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__perip_wen;
        CData/*3:0*/ top__DOT__student_top_inst__DOT__perip_be;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__rst_sync_d1;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_valid;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_valid;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_valid;
        CData/*3:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_ctrl;
        CData/*3:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_ctrl;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_valid;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_hold;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_hold;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_hold;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_hold;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_flush;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_flush;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_flush;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_pred_taken;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_pred_taken;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_stall_w;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mispredict;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT____Vcellinp__u_bp__mem_is_branch_i;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_pc_reg__DOT__rst_done;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs2_sel_o;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__alu_rs1_sel_o;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__jump_o;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__rd_valid_o;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__load_o;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_decoder__exec_o;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT__u_decoder__DOT__use_alt;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_actual_taken;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT____VdfgTmp_h3c815916__0;
        CData/*4:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_mem_reg__DOT__shadow_ex_mem_rd_valid;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem__DOT__mem_wait_q;
        CData/*4:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_mem_wb_reg__DOT__shadow_mem_wb_rd_valid;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__we;
    };
    struct {
        CData/*2:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_control__DOT__jump_flush;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT__cnt_enable_cpu;
        CData/*7:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT____Vcellout__seg_driver__ans;
        CData/*4:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__count;
        CData/*3:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit1;
        CData/*3:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit2;
        CData/*3:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit3;
        CData/*3:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_driver__DOT__digit4;
        CData/*3:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__actual_wea;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_enable_cnt_d1;
        CData/*0:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_enable_cnt_d2;
        CData/*0:0*/ __Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_pc_reg__DOT__rst_done;
        CData/*0:0*/ __VstlDidInit;
        CData/*0:0*/ __Vtrigrprev__TOP__i_sys_clk_p;
        CData/*0:0*/ __Vtrigrprev__TOP__top__DOT__w_clk_rst;
        CData/*0:0*/ __Vtrigrprev__TOP__top__DOT__student_top_inst__DOT__safe_cpu_rst;
        CData/*0:0*/ __VactDidInit;
        CData/*0:0*/ __VactContinue;
        SData/*12:0*/ top__DOT__uart_inst__DOT__rx_cnt;
        SData/*15:0*/ top__DOT__uart_inst__DOT__rx_ready_cnt;
        SData/*12:0*/ top__DOT__uart_inst__DOT__tx_cnt;
        SData/*9:0*/ top__DOT__uart_inst__DOT__tx_shift;
        SData/*15:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_1ms;
        VL_OUT(virtual_led,31,0);
        IData/*31:0*/ top__DOT__student_top_inst__DOT__perip_wdata;
        IData/*31:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_curr;
        IData/*21:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_ctrl;
        IData/*18:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_ctrl;
        IData/*31:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_pred_target;
        IData/*31:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__wb_rd_wdata;
        IData/*31:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__reg_rdata1;
        IData/*31:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__reg_rdata2;
        IData/*31:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__cycle_cnt;
        IData/*31:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_cnt;
        IData/*31:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_cnt;
        IData/*31:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_miss;
        IData/*31:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_pc_reg__DOT__next_pc_val;
        IData/*31:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_id__DOT____Vcellout__u_imm_gen__imm_o;
        IData/*31:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_ex_stage__DOT__ex_actual_target;
        IData/*31:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT__LED;
        IData/*31:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT__seg_wdata;
        IData/*31:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT__cnt_rdata;
        IData/*31:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_rdata;
        IData/*31:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_ms_bin;
        IData/*31:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_gray_cpu_d1;
        IData/*31:0*/ top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__cnt_gray_cpu_d2;
        IData/*31:0*/ __Vfunc_top__DOT__student_top_inst__DOT__bridge_inst__DOT__counter_inst__DOT__gray_to_bin__0__Vfuncout;
        IData/*31:0*/ __Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cycle_cnt;
        IData/*31:0*/ __Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_cnt;
        IData/*31:0*/ __Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_cnt;
        IData/*31:0*/ __Vdly__top__DOT__student_top_inst__DOT__Core_cpu__DOT__cond_branch_miss;
        IData/*31:0*/ __VstlIterCount;
        IData/*31:0*/ __VactIterCount;
        VL_OUT64(virtual_seg,39,0);
        QData/*63:0*/ top__DOT__virtual_sw;
        VlWide<3>/*95:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__if_id_data;
        VlWide<9>/*270:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_ex_data;
        VlWide<9>/*270:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data;
        VlWide<9>/*261:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_mem_data;
        VlWide<9>/*261:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__ex_data;
        VlWide<6>/*164:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_wb_data;
        VlWide<6>/*164:0*/ top__DOT__student_top_inst__DOT__Core_cpu__DOT__mem_data;
        VlWide<9>/*270:0*/ __Vtrigrprev__TOP__top__DOT__student_top_inst__DOT__Core_cpu__DOT__id_data;
        VlUnpacked<CData/*7:0*/, 18> top__DOT__twin_controller_inst__DOT__status_buffer;
    };
    struct {
        VlUnpacked<IData/*31:0*/, 16> top__DOT__student_top_inst__DOT__Core_cpu__DOT__pc_trace;
        VlUnpacked<IData/*31:0*/, 16> top__DOT__student_top_inst__DOT__Core_cpu__DOT__inst_trace;
        VlUnpacked<IData/*31:0*/, 32> top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_regfile__DOT__u_regfile__DOT__rf;
        VlUnpacked<IData/*31:0*/, 64> top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_target;
        VlUnpacked<CData/*7:0*/, 64> top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_tag;
        VlUnpacked<CData/*0:0*/, 64> top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__btb_valid;
        VlUnpacked<CData/*1:0*/, 64> top__DOT__student_top_inst__DOT__Core_cpu__DOT__u_bp__DOT__bht_state;
        VlUnpacked<IData/*31:0*/, 4096> top__DOT__student_top_inst__DOT__IROM_inst__DOT__rom_array;
        VlUnpacked<IData/*31:0*/, 65536> top__DOT__student_top_inst__DOT__bridge_inst__DOT__dram_driver_inst__DOT__Mem_BRAM__DOT__ram;
    };
    VlTriggerVec<2> __VstlTriggered;
    VlTriggerVec<4> __VactTriggered;
    VlTriggerVec<4> __VnbaTriggered;

    // INTERNAL VARIABLES
    Vtop__Syms* const vlSymsp;

    // CONSTRUCTORS
    Vtop___024root(Vtop__Syms* symsp, const char* v__name);
    ~Vtop___024root();
    VL_UNCOPYABLE(Vtop___024root);

    // INTERNAL METHODS
    void __Vconfigure(bool first);
} VL_ATTR_ALIGNED(VL_CACHE_LINE_BYTES);


#endif  // guard
