#!/usr/bin/env python3
# 在 finsh_system_init 里加诊断打印，确认 finsh 线程创建/调度状态
path = "mycpu_rtthread_nano/components/finsh/shell.c"
with open(path) as f:
    c = f.read()

old = """    if (tid != NULL && result == RT_EOK)
        rt_thread_startup(tid);
    return 0;
}
INIT_APP_EXPORT(finsh_system_init);"""

new = """    rt_kprintf("[FINSH-DIAG] shell=%x tid=%x result=%d\\n",
               (unsigned int)shell, (unsigned int)tid, (int)result);
    if (tid != NULL && result == RT_EOK)
        rt_thread_startup(tid);
    return 0;
}
INIT_APP_EXPORT(finsh_system_init);"""

count = c.count(old)
print("old match count:", count)
assert count == 1, f"expected exactly 1 match, got {count}"
c = c.replace(old, new)
with open(path, "w") as f:
    f.write(c)
print("patched [FINSH-DIAG] into finsh_system_init")
