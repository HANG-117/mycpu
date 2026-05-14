// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design internal header
// See Vstudent_top.h for the primary calling header

#ifndef VERILATED_VSTUDENT_TOP___024UNIT_H_
#define VERILATED_VSTUDENT_TOP___024UNIT_H_  // guard

#include "verilated.h"


class Vstudent_top__Syms;

class alignas(VL_CACHE_LINE_BYTES) Vstudent_top___024unit final {
  public:

    // INTERNAL VARIABLES
    Vstudent_top__Syms* vlSymsp;
    const char* vlNamep;

    // CONSTRUCTORS
    Vstudent_top___024unit();
    ~Vstudent_top___024unit();
    void ctor(Vstudent_top__Syms* symsp, const char* namep);
    void dtor();
    VL_UNCOPYABLE(Vstudent_top___024unit);

    // INTERNAL METHODS
    void __Vconfigure(bool first);
};


#endif  // guard
