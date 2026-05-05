// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See VmyCPU.h for the primary calling header

#include "VmyCPU__pch.h"

void VmyCPU___024unit___ctor_var_reset(VmyCPU___024unit* vlSelf);

VmyCPU___024unit::VmyCPU___024unit() = default;
VmyCPU___024unit::~VmyCPU___024unit() = default;

void VmyCPU___024unit::ctor(VmyCPU__Syms* symsp, const char* namep) {
    vlSymsp = symsp;
    vlNamep = strdup(Verilated::catName(vlSymsp->name(), namep));
    // Reset structure values
    VmyCPU___024unit___ctor_var_reset(this);
}

void VmyCPU___024unit::__Vconfigure(bool first) {
    (void)first;  // Prevent unused variable warning
}

void VmyCPU___024unit::dtor() {
    VL_DO_DANGLING(std::free(const_cast<char*>(vlNamep)), vlNamep);
}
