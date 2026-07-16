#ifndef MYCPU_CORE_PORTME_H
#define MYCPU_CORE_PORTME_H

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

typedef signed short ee_s16;
typedef unsigned short ee_u16;
typedef signed int ee_s32;
typedef unsigned int ee_u32;
typedef unsigned char ee_u8;
typedef unsigned int ee_ptr_int;
typedef unsigned int ee_size_t;
typedef ee_u32 CORE_TICKS;
#define CORETIMETYPE ee_u32
#define NULL ((void *)0)

#define align_mem(x) ((void *)(4u + (((ee_ptr_int)(x) - 1u) & ~3u)))
#define SEED_METHOD SEED_VOLATILE
#define MEM_METHOD MEM_STATIC
#define MULTITHREAD 1
#define MAIN_HAS_NOARGC 1
#define MAIN_HAS_NORETURN 0
#define MEM_LOCATION "STATIC"
#define COMPILER_VERSION "riscv-gcc"
#define COMPILER_FLAGS "rv32im_zicsr ilp32 freestanding"

typedef struct CORE_PORTABLE_S {
    ee_u8 portable_id;
} core_portable;

extern ee_u32 default_num_contexts;
void portable_init(core_portable *p, int *argc, char *argv[]);
void portable_fini(core_portable *p);
int ee_printf(const char *fmt, ...);

ee_u32 coremark_validation_result(void);
ee_u32 coremark_elapsed_ticks(void);

#endif
