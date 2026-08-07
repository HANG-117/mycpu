#!/usr/bin/env python3
# 恢复 FINSH_THREAD_PRIORITY = 6
path = "mycpu_rtthread_nano/rtconfig.h"
with open(path) as f:
    c = f.read()
old = "#define FINSH_THREAD_PRIORITY       1"
new = "#define FINSH_THREAD_PRIORITY       6"
count = c.count(old)
assert count == 1, f"expected 1, got {count}"
c = c.replace(old, new)
with open(path, "w") as f:
    f.write(c)
print("FINSH_THREAD_PRIORITY 1 -> 6")
