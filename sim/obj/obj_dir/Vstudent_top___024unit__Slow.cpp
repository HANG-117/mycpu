// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vstudent_top.h for the primary calling header

#include "Vstudent_top__pch.h"


Vstudent_top___024unit::Vstudent_top___024unit() = default;
Vstudent_top___024unit::~Vstudent_top___024unit() = default;

void Vstudent_top___024unit::ctor(Vstudent_top__Syms* symsp, const char* namep) {
    vlSymsp = symsp;
    vlNamep = strdup(Verilated::catName(vlSymsp->name(), namep));
    // Reset structure values
}

void Vstudent_top___024unit::__Vconfigure(bool first) {
    (void)first;  // Prevent unused variable warning
}

void Vstudent_top___024unit::dtor() {
    VL_DO_DANGLING(std::free(const_cast<char*>(vlNamep)), vlNamep);
}
