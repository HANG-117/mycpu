// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Model implementation (design independent parts)

#include "VmyCPU__pch.h"
#include "verilated_vcd_c.h"

//============================================================
// Constructors

VmyCPU::VmyCPU(VerilatedContext* _vcontextp__, const char* _vcname__)
    : VerilatedModel{*_vcontextp__}
    , vlSymsp{new VmyCPU__Syms(contextp(), _vcname__, this)}
    , cpu_clk{vlSymsp->TOP.cpu_clk}
    , cpu_rst{vlSymsp->TOP.cpu_rst}
    , perip_wen{vlSymsp->TOP.perip_wen}
    , perip_be{vlSymsp->TOP.perip_be}
    , dbg_wb_addr{vlSymsp->TOP.dbg_wb_addr}
    , dbg_wb_wen{vlSymsp->TOP.dbg_wb_wen}
    , dbg_wb_valid{vlSymsp->TOP.dbg_wb_valid}
    , irom_addr{vlSymsp->TOP.irom_addr}
    , irom_data{vlSymsp->TOP.irom_data}
    , perip_addr{vlSymsp->TOP.perip_addr}
    , perip_wdata{vlSymsp->TOP.perip_wdata}
    , perip_rdata{vlSymsp->TOP.perip_rdata}
    , dbg_pc{vlSymsp->TOP.dbg_pc}
    , dbg_wb_pc{vlSymsp->TOP.dbg_wb_pc}
    , dbg_wb_wdata{vlSymsp->TOP.dbg_wb_wdata}
    , rootp{&(vlSymsp->TOP)}
{
    // Register model with the context
    contextp()->addModel(this);
    contextp()->traceBaseModelCbAdd(
        [this](VerilatedTraceBaseC* tfp, int levels, int options) { traceBaseModel(tfp, levels, options); });
}

VmyCPU::VmyCPU(const char* _vcname__)
    : VmyCPU(Verilated::threadContextp(), _vcname__)
{
}

//============================================================
// Destructor

VmyCPU::~VmyCPU() {
    delete vlSymsp;
}

//============================================================
// Evaluation function

#ifdef VL_DEBUG
void VmyCPU___024root___eval_debug_assertions(VmyCPU___024root* vlSelf);
#endif  // VL_DEBUG
void VmyCPU___024root___eval_static(VmyCPU___024root* vlSelf);
void VmyCPU___024root___eval_initial(VmyCPU___024root* vlSelf);
void VmyCPU___024root___eval_settle(VmyCPU___024root* vlSelf);
void VmyCPU___024root___eval(VmyCPU___024root* vlSelf);

void VmyCPU::eval_step() {
    VL_DEBUG_IF(VL_DBG_MSGF("+++++TOP Evaluate VmyCPU::eval_step\n"); );
#ifdef VL_DEBUG
    // Debug assertions
    VmyCPU___024root___eval_debug_assertions(&(vlSymsp->TOP));
#endif  // VL_DEBUG
    vlSymsp->__Vm_activity = true;
    vlSymsp->__Vm_deleter.deleteAll();
    if (VL_UNLIKELY(!vlSymsp->__Vm_didInit)) {
        VL_DEBUG_IF(VL_DBG_MSGF("+ Initial\n"););
        VmyCPU___024root___eval_static(&(vlSymsp->TOP));
        VmyCPU___024root___eval_initial(&(vlSymsp->TOP));
        VmyCPU___024root___eval_settle(&(vlSymsp->TOP));
        vlSymsp->__Vm_didInit = true;
    }
    VL_DEBUG_IF(VL_DBG_MSGF("+ Eval\n"););
    VmyCPU___024root___eval(&(vlSymsp->TOP));
    // Evaluate cleanup
    Verilated::endOfEval(vlSymsp->__Vm_evalMsgQp);
}

//============================================================
// Events and timing
bool VmyCPU::eventsPending() { return false; }

uint64_t VmyCPU::nextTimeSlot() {
    VL_FATAL_MT(__FILE__, __LINE__, "", "No delays in the design");
    return 0;
}

//============================================================
// Utilities

const char* VmyCPU::name() const {
    return vlSymsp->name();
}

//============================================================
// Invoke final blocks

void VmyCPU___024root___eval_final(VmyCPU___024root* vlSelf);

VL_ATTR_COLD void VmyCPU::final() {
    VmyCPU___024root___eval_final(&(vlSymsp->TOP));
}

//============================================================
// Implementations of abstract methods from VerilatedModel

const char* VmyCPU::hierName() const { return vlSymsp->name(); }
const char* VmyCPU::modelName() const { return "VmyCPU"; }
unsigned VmyCPU::threads() const { return 1; }
void VmyCPU::prepareClone() const { contextp()->prepareClone(); }
void VmyCPU::atClone() const {
    contextp()->threadPoolpOnClone();
}
std::unique_ptr<VerilatedTraceConfig> VmyCPU::traceConfig() const {
    return std::unique_ptr<VerilatedTraceConfig>{new VerilatedTraceConfig{false, false, false}};
};

//============================================================
// Trace configuration

void VmyCPU___024root__trace_decl_types(VerilatedVcd* tracep);

void VmyCPU___024root__trace_init_top(VmyCPU___024root* vlSelf, VerilatedVcd* tracep);

VL_ATTR_COLD static void trace_init(void* voidSelf, VerilatedVcd* tracep, uint32_t code) {
    // Callback from tracep->open()
    VmyCPU___024root* const __restrict vlSelf VL_ATTR_UNUSED = static_cast<VmyCPU___024root*>(voidSelf);
    VmyCPU__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    if (!vlSymsp->_vm_contextp__->calcUnusedSigs()) {
        VL_FATAL_MT(__FILE__, __LINE__, __FILE__,
            "Turning on wave traces requires Verilated::traceEverOn(true) call before time 0.");
    }
    vlSymsp->__Vm_baseCode = code;
    tracep->pushPrefix(vlSymsp->name(), VerilatedTracePrefixType::SCOPE_MODULE);
    VmyCPU___024root__trace_decl_types(tracep);
    VmyCPU___024root__trace_init_top(vlSelf, tracep);
    tracep->popPrefix();
}

VL_ATTR_COLD void VmyCPU___024root__trace_register(VmyCPU___024root* vlSelf, VerilatedVcd* tracep);

VL_ATTR_COLD void VmyCPU::traceBaseModel(VerilatedTraceBaseC* tfp, int levels, int options) {
    (void)levels; (void)options;
    VerilatedVcdC* const stfp = dynamic_cast<VerilatedVcdC*>(tfp);
    if (VL_UNLIKELY(!stfp)) {
        vl_fatal(__FILE__, __LINE__, __FILE__,"'VmyCPU::trace()' called on non-VerilatedVcdC object;"
            " use --trace-fst with VerilatedFst object, and --trace-vcd with VerilatedVcd object");
    }
    stfp->spTrace()->addModel(this);
    stfp->spTrace()->addInitCb(&trace_init, &(vlSymsp->TOP));
    VmyCPU___024root__trace_register(&(vlSymsp->TOP), stfp->spTrace());
}
