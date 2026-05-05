// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design internal header
// See VmyCPU.h for the primary calling header

#ifndef VERILATED_VMYCPU___024UNIT_H_
#define VERILATED_VMYCPU___024UNIT_H_  // guard

#include "verilated.h"


class VmyCPU__Syms;

class alignas(VL_CACHE_LINE_BYTES) VmyCPU___024unit final {
  public:

    // INTERNAL VARIABLES
    VmyCPU__Syms* vlSymsp;
    const char* vlNamep;

    // CONSTRUCTORS
    VmyCPU___024unit();
    ~VmyCPU___024unit();
    void ctor(VmyCPU__Syms* symsp, const char* namep);
    void dtor();
    VL_UNCOPYABLE(VmyCPU___024unit);

    // INTERNAL METHODS
    void __Vconfigure(bool first);
};


#endif  // guard
