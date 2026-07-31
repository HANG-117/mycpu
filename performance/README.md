# MyCPU 性能实验目录

当前 CSV 与本轮其他验证结果一起写入
`regression/reports/current/performance.csv`，下一轮整体替换。长期有效的
A/B 结论写入 `docs/PERFORMANCE_OPTIMIZATION_LOG.md`，避免报告无限堆积。

默认性能微套件：

```bash
make perf_baseline
```

固定包含：

- `pipeline`：综合流水相关；
- `divtest`：M 扩展、调用/返回和长延迟单元；
- `branch`：条件分支与跳转；
- `linkedlist`：指针访存和调用；
- `sort`：长循环、分支和数据访存。

运行器始终打开 Spike 差分，只有正确通过的结果才可用于性能结论。每次优化必须
使用同一镜像、同一仿真器参数和同一测试集合做修改前后对比。
