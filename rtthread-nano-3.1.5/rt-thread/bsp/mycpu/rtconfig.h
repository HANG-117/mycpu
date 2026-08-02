/* RT-Thread Nano config for MyCPU RV32IM_Zicsr M-mode. */

#ifndef __RTTHREAD_CFG_H__
#define __RTTHREAD_CFG_H__

#define RT_THREAD_PRIORITY_MAX 32
#define RT_TICK_PER_SECOND 1000
#define RT_ALIGN_SIZE 4
#define RT_NAME_MAX 8

#define RT_USING_COMPONENTS_INIT
#define RT_USING_USER_MAIN
#define RT_MAIN_THREAD_STACK_SIZE 1024
#define RT_MAIN_THREAD_PRIORITY 10

#define RT_DEBUG_INIT 0

#define RT_USING_SEMAPHORE
#define RT_USING_MAILBOX

#define RT_USING_HEAP
#define RT_USING_SMALL_MEM

/* No UART is mapped in the current SoC, so keep console/device/FinSH off. */

#endif
