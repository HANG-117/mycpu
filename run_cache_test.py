#!/usr/bin/env python3
"""
Cache 命中率测试脚本
=====================
运行所有测试并收集 Cache 命中率统计信息，生成报告。

用法:
    python3 run_cache_test.py              # 运行所有测试并生成报告
    python3 run_cache_test.py --test sort  # 只运行指定测试
    python3 run_cache_test.py --no-build   # 跳过编译，直接运行测试
    python3 run_cache_test.py --no-difftest # 以 RTL-only 模式运行
"""

import os
import re
import sys
import subprocess
import argparse
from pathlib import Path

# ============================================================
# 配置
# ============================================================
ELF_DIR = Path("tests/elf")
LOG_DIR = Path("tests/logs")
CACHE_REPORT_FILE = Path("tests/logs/cache_report.md")

# 用于从仿真输出中提取 Cache 统计信息的正则表达式
CACHE_STATS_PATTERN = re.compile(
    r"Cache 统计报告.*?\n"
    r".*?总访问次数.*?:\s*(\d+)\s*\n"
    r".*?命中次数.*?:\s*(\d+)\s*\n"
    r".*?缺失次数.*?:\s*(\d+)\s*\n"
    r".*?命中率.*?:\s*([\d.]+%)?\s*\n"
    r".*?缺失率.*?:\s*([\d.]+%)?\s*",
    re.DOTALL
)

# 简化版正则（逐行匹配）
RE_ACCESS = re.compile(r"总访问次数.*?:\s*(\d+)")
RE_HITS   = re.compile(r"命中次数.*?:\s*(\d+)")
RE_MISSES = re.compile(r"缺失次数.*?:\s*(\d+)")
RE_HIT_RATE = re.compile(r"命中率.*?:\s*([\d.]+%)")


def parse_cache_stats(output: str) -> dict:
    """从仿真输出中解析 Cache 统计信息"""
    stats = {
        "accesses": None,
        "hits": None,
        "misses": None,
        "hit_rate": "N/A",
    }

    for line in output.split('\n'):
        m = RE_ACCESS.search(line)
        if m:
            stats["accesses"] = int(m.group(1))
        m = RE_HITS.search(line)
        if m:
            stats["hits"] = int(m.group(1))
        m = RE_MISSES.search(line)
        if m:
            stats["misses"] = int(m.group(1))
        m = RE_HIT_RATE.search(line)
        if m:
            stats["hit_rate"] = m.group(1)

    return stats


def run_single_test(test_name: str, no_difftest: bool = False) -> tuple:
    """
    运行单个测试，返回 (passed: bool, output: str, stats: dict)
    """
    cmd = ["make", "run", f"TEST={test_name}"]
    if no_difftest:
        cmd.append("DIFFTEST=0")

    result = subprocess.run(cmd, capture_output=True, text=True)
    output = result.stdout + result.stderr

    passed = "[TEST PASSED]" in result.stdout
    stats = parse_cache_stats(output)

    return passed, output, stats


def build_project() -> bool:
    """编译 Verilator 仿真模型"""
    print("=" * 60)
    print("  🛠️  编译 Verilator 模型...")
    print("=" * 60)
    result = subprocess.run(["make", "build"], capture_output=True, text=True)
    if result.returncode != 0:
        print("❌ 编译失败！")
        print(result.stderr)
        return False
    print("✅ 编译成功！\n")
    return True


def main():
    parser = argparse.ArgumentParser(description="Cache 命中率测试脚本")
    parser.add_argument("--test", type=str, default=None,
                        help="指定运行单个测试 (例如: sort)")
    parser.add_argument("--no-build", action="store_true",
                        help="跳过编译步骤")
    parser.add_argument("--no-difftest", action="store_true",
                        help="以 RTL-only 模式运行 (不进行差分测试)")
    args = parser.parse_args()

    # 1. 编译
    if not args.no_build:
        if not build_project():
            sys.exit(1)

    # 2. 确定要运行的测试列表
    if args.test:
        tests = [args.test]
    else:
        if not ELF_DIR.exists():
            print(f"❌ 错误: 找不到目录 {ELF_DIR}")
            sys.exit(1)
        tests = sorted([f.name for f in ELF_DIR.iterdir()
                       if f.is_file() and not f.name.startswith('.')])

    if not tests:
        print("⚠️ 没有找到任何测试文件。")
        return

    # 3. 确保日志目录存在
    LOG_DIR.mkdir(parents=True, exist_ok=True)

    # 4. 运行测试并收集结果
    print("=" * 60)
    print(f"  🚀 开始运行 {len(tests)} 个测试...")
    print(f"  模式: {'RTL-Only' if args.no_difftest else 'Difftest'}")
    print("=" * 60)

    results = []  # [(test_name, passed, stats)]

    for test in tests:
        print(f"\n⏳ 正在运行 {test:<20} ... ", end="", flush=True)

        passed, output, stats = run_single_test(test, args.no_difftest)

        if passed:
            print("✅ 通过", end="")
        else:
            print("❌ 失败", end="")

        if stats["accesses"] is not None:
            print(f"  | Cache: {stats['accesses']}次访问, "
                  f"命中率: {stats['hit_rate']}")
        else:
            print("  | Cache: 无统计数据")

        results.append((test, passed, stats))

        # 保存完整日志
        log_path = LOG_DIR / f"{'pass' if passed else 'fail'}_{test}.log"
        with open(log_path, "w", encoding="utf-8") as f:
            f.write(output)

    # 5. 生成报告
    print("\n" + "=" * 60)
    print("  📊 生成 Cache 命中率报告...")
    print("=" * 60)

    # 按命中率排序
    sorted_results = sorted(
        [r for r in results if r[2]["accesses"] is not None],
        key=lambda x: float(x[2]["hit_rate"].rstrip('%')) if x[2]["hit_rate"] != "N/A" else 0,
        reverse=True
    )

    # 写入 Markdown 报告
    with open(CACHE_REPORT_FILE, "w", encoding="utf-8") as f:
        f.write("# Cache 命中率测试报告\n\n")
        f.write(f"**测试时间**: {subprocess.run(['date'], capture_output=True, text=True).stdout.strip()}\n")
        f.write(f"**运行模式**: {'RTL-Only' if args.no_difftest else 'Difftest'}\n")
        f.write(f"**测试总数**: {len(results)}\n\n")

        f.write("| 测试名称 | 状态 | 总访问次数 | 命中次数 | 缺失次数 | 命中率 |\n")
        f.write("|---------|------|-----------|---------|---------|-------|\n")

        for test, passed, stats in results:
            status = "✅ 通过" if passed else "❌ 失败"
            acc = stats["accesses"] if stats["accesses"] is not None else "-"
            hits = stats["hits"] if stats["hits"] is not None else "-"
            misses = stats["misses"] if stats["misses"] is not None else "-"
            rate = stats["hit_rate"] if stats["hit_rate"] != "N/A" else "-"
            f.write(f"| {test} | {status} | {acc} | {hits} | {misses} | {rate} |\n")

        f.write("\n---\n\n")
        f.write("## 按命中率排序 (从高到低)\n\n")
        f.write("| 排名 | 测试名称 | 命中率 | 总访问次数 |\n")
        f.write("|-----|---------|-------|-----------|\n")
        for i, (test, _, stats) in enumerate(sorted_results, 1):
            rate = stats["hit_rate"]
            acc = stats["accesses"]
            f.write(f"| {i} | {test} | {rate} | {acc} |\n")

        # 统计摘要
        f.write("\n---\n\n")
        f.write("## 统计摘要\n\n")
        total_accesses = sum(s["accesses"] for _, _, s in results if s["accesses"] is not None)
        total_hits = sum(s["hits"] for _, _, s in results if s["hits"] is not None)
        total_misses = sum(s["misses"] for _, _, s in results if s["misses"] is not None)
        passed_count = sum(1 for _, p, _ in results if p)
        failed_count = sum(1 for _, p, _ in results if not p)

        f.write(f"- **通过/失败**: {passed_count} / {failed_count}\n")
        f.write(f"- **总 Cache 访问次数**: {total_accesses}\n")
        f.write(f"- **总命中次数**: {total_hits}\n")
        f.write(f"- **总缺失次数**: {total_misses}\n")
        if total_accesses > 0:
            overall_hit_rate = 100.0 * total_hits / total_accesses
            f.write(f"- **总体命中率**: {overall_hit_rate:.2f}%\n")

    print(f"\n✅ 报告已生成: {CACHE_REPORT_FILE}")
    print(f"\n📋 快速查看报告: cat {CACHE_REPORT_FILE}")

    # 6. 打印汇总表格
    print("\n" + "=" * 80)
    print(f"  📊 Cache 命中率汇总")
    print("=" * 80)
    print(f"  {'测试名称':<20} {'状态':<8} {'访问次数':<10} {'命中率':<10}")
    print(f"  {'-'*20} {'-'*8} {'-'*10} {'-'*10}")
    for test, passed, stats in results:
        status = "✅" if passed else "❌"
        acc = str(stats["accesses"]) if stats["accesses"] is not None else "-"
        rate = stats["hit_rate"] if stats["hit_rate"] != "N/A" else "-"
        print(f"  {test:<20} {status:<8} {acc:<10} {rate:<10}")
    print("=" * 80)


if __name__ == "__main__":
    main()
