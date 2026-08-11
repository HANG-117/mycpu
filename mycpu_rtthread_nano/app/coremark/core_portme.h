#ifndef MYCPU_CORE_PORTME_H__
#define MYCPU_CORE_PORTME_H__

#include <stddef.h>

#ifndef HAS_FLOAT
#define HAS_FLOAT 0
#endif
#ifndef HAS_TIME_H
#define HAS_TIME_H 0
#endif
#ifndef USE_CLOCK
#define USE_CLOCK 0
#endif
#ifndef HAS_STDIO
#define HAS_STDIO 0
#endif
#ifndef HAS_PRINTF
#define HAS_PRINTF 0
#endif

#ifndef COMPILER_VERSION
#ifdef __GNUC__
#define COMPILER_VERSION "GCC " __VERSION__
#else
#define COMPILER_VERSION "unknown compiler"
#endif
#endif

#ifndef COMPILER_FLAGS
#define COMPILER_FLAGS "rv32im_zicsr/ilp32 soft-float-f32"
#endif
#ifndef MEM_LOCATION
#define MEM_LOCATION "RT-Thread static memory"
#endif

typedef signed short       ee_s16;
typedef unsigned short     ee_u16;
typedef signed int         ee_s32;
typedef unsigned int       ee_u32;
typedef unsigned char      ee_u8;
typedef float              ee_f32;
typedef unsigned long long ee_u64;
typedef ee_u32             ee_ptr_int;
typedef size_t             ee_size_t;

#ifndef NULL
#define NULL ((void *)0)
#endif

#define align_mem(x) (void *)(4 + (((ee_ptr_int)(x) - 1) & ~3))

#define CORETIMETYPE ee_u64
typedef ee_u64 CORE_TICKS;

#ifndef SEED_METHOD
#define SEED_METHOD SEED_VOLATILE
#endif
#ifndef MEM_METHOD
#define MEM_METHOD MEM_STATIC
#endif
#ifndef MULTITHREAD
#define MULTITHREAD 1
#define USE_PTHREAD 0
#define USE_FORK    0
#define USE_SOCKET  0
#endif
#ifndef MAIN_HAS_NOARGC
#define MAIN_HAS_NOARGC 1
#endif
#ifndef MAIN_HAS_NORETURN
#define MAIN_HAS_NORETURN 0
#endif

extern ee_u32 default_num_contexts;

typedef struct CORE_PORTABLE_S
{
    ee_u8 portable_id;
} core_portable;

void portable_init(core_portable *portable, int *argc, char *argv[]);
void portable_fini(core_portable *portable);

#if !defined(PROFILE_RUN) && !defined(PERFORMANCE_RUN) && !defined(VALIDATION_RUN)
#if (TOTAL_DATA_SIZE == 1200)
#define PROFILE_RUN 1
#elif (TOTAL_DATA_SIZE == 2000)
#define PERFORMANCE_RUN 1
#else
#define VALIDATION_RUN 1
#endif
#endif

int ee_printf(const char *fmt, ...);
void ee_printf_f32(const char *prefix, ee_f32 value, const char *suffix);

void coremark_port_reset(void);
void coremark_port_set_ticks_per_second(CORE_TICKS ticks_per_second);
CORE_TICKS coremark_port_get_elapsed_ticks(void);
CORE_TICKS coremark_port_get_elapsed_cpu_cycles(void);
ee_u32 coremark_port_get_iterations(void);
ee_u32 coremark_port_is_validated(void);
ee_u32 coremark_port_has_error(void);
ee_u32 coremark_port_duration_too_short(void);

#endif /* MYCPU_CORE_PORTME_H__ */
