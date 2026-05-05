// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See VmyCPU.h for the primary calling header

#include "VmyCPU__pch.h"

void VmyCPU___024root___ctor_var_reset(VmyCPU___024root* vlSelf);

VmyCPU___024root::VmyCPU___024root(VmyCPU__Syms* symsp, const char* namep)
 {
    vlSymsp = symsp;
    vlNamep = strdup(namep);
    // Reset structure values
    VmyCPU___024root___ctor_var_reset(this);
}

void VmyCPU___024root::__Vconfigure(bool first) {
    (void)first;  // Prevent unused variable warning
}

VmyCPU___024root::~VmyCPU___024root() {
    VL_DO_DANGLING(std::free(const_cast<char*>(vlNamep)), vlNamep);
}
