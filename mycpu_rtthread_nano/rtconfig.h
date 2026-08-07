/* RT-Thread config file for RISC-V MyCPU */

#ifndef __RTTHREAD_CFG_H__
#define __RTTHREAD_CFG_H__

/* ------------------ 基础内核配置 ------------------ */

// 最大线程优先级（0~7，越小优先级越高）
#define RT_THREAD_PRIORITY_MAX  8

// OS Tick 频率：1000Hz (1ms 一次 tick)
#define RT_TICK_PER_SECOND      1000

// CPU 数据对齐字节数 (32位 CPU 填 4)
#define RT_ALIGN_SIZE           4

// 内核对象名称最大长度
#define RT_NAME_MAX             8

// 开启组件自动初始化机制 (Components Init)
#define RT_USING_COMPONENTS_INIT

// 开启 main 线程作为应用入口
#define RT_USING_USER_MAIN

// main 线程栈大小（建议设为 1024 字节，256 太小容易溢出）
#define RT_MAIN_THREAD_STACK_SIZE     1024


/* ------------------ 内存管理配置（核心修复） ------------------ */

// 开启动态内存堆管理 (解决 rt_malloc / rt_free 报错)
#define RT_USING_HEAP

// 使用小内存堆管理算法 (Small Memory)
#define RT_USING_SMALL_MEM


/* ------------------ IPC 进程间通信配置 ------------------ */

#define RT_USING_SEMAPHORE       // 信号量
#define RT_USING_MUTEX           // 互斥锁
#define RT_USING_MAILBOX         // 邮箱


/* ------------------ 控制台与 MSH 命令行配置 ------------------ */

// 开启系统控制台
#define RT_USING_CONSOLE
#define RT_CONSOLEBUF_SIZE      128

// 显式开启 FinSH / MSH 命令行
#define RT_USING_FINSH

#if defined(RT_USING_FINSH)
    #define FINSH_USING_MSH
    #define FINSH_USING_MSH_ONLY     // 只使用 MSH 模式

    // Shell 线程优先级与栈大小
    #define FINSH_THREAD_PRIORITY       6
    #define FINSH_THREAD_STACK_SIZE     1024   // 栈大小建议至少 1024

    // 历史命令条数与符号表支持
    #define FINSH_HISTORY_LINES         5
    #define FINSH_USING_SYMTAB
#endif

#endif /* __RTTHREAD_CFG_H__ */