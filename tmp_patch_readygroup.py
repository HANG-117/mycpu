#!/usr/bin/env python3


# 在 finsh_system_init 的 rt_thread_startup 后打印 ready_priority_group，验证 finsh 是否就绪。
path = "mycpu_rtthread_nano/components/finsh/shell.c"
with open(path) as f:
    c = f.read()

old = """    rt_kprintf("[FINSH-DIAG] shell=%p tid=%p result=%d\\n",
               (void*)shell, (void*)tid, (int)result);
    if (tid != NULL && result == RT_EOK)
        rt_thread_startup(tid);
    return 0;
}
INIT_APP_EXPORT(finsh_system_init);"""

new = """    rt_kprintf("[FINSH-DIAG] shell=%p tid=%p result=%d ready_group=0x%x\\n",
               (void*)shell, (void*)tid, (int)result, (unsigned int)rt_thread_ready_priority_group);
    if (tid != NULL && result == RT_EOK)
        rt_thread_startup(tid);
    rt_kprintf("[FINSH-STARTED] ready_group=0x%x tick=%u\\n",
               (unsigned int)rt_thread_ready_priority_group, (unsigned int)rt_tick_get());
    return 0;
}
INIT_APP_EXPORT(finsh_system_init);"""

# 需要确保 rt_thread_ready_priority_group 和 rt_tick_get 可见
# shell.c 已 include rthw.h(->rthw.h) 和 rtthread.h；rt_thread_ready_priority_group 在 scheduler.c 定义，需 extern
# 但通过 rtthread.h 未必声明。改用外部变量：rthw.h 里没有。稳妥起见用 rt_kprintf 不引用外部符号时直接用 shell/tid。
# 实际上 rt_thread_ready_priority_group 是全局非 static，声明即可。我们加 extern。

# 先插入 extern 声明（若无）
ext_decl = "extern volatile rt_uint32_t rt_thread_ready_priority_group;\n"
if "extern volatile rt_uint32_t rt_thread_ready_priority_group" not in c:
    # 在静态函数区之前插入一个声明位置，放在 includes 之后
    anchor = "#include \"msh.h\"\n"
    assert c.count(anchor) >= 1, "anchor msh.h not found"
    c = c.replace(anchor, anchor + "\n" + ext_decl + "\n", 1)

count = c.count(old)
print("old match count:", count)
assert count == 1, f"expected exactly 1 match, got {count}"
c = c.replace(old, new)
with open(path, "w") as f:
    f.write(c)
print("patched ready_group diagnostics")
