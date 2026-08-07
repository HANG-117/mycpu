#ifndef MYCPU_COREMARK_HOT_OPT_H__
#define MYCPU_COREMARK_HOT_OPT_H__

#ifndef COREMARK_HOT_UNROLL
#define COREMARK_HOT_UNROLL 0
#endif

#if COREMARK_HOT_UNROLL && defined(__GNUC__)
#pragma GCC optimize ("unroll-loops")
#endif

#endif
