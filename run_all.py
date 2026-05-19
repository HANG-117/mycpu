#!/usr/bin/env python3
import os
import subprocess
from pathlib import Path

def main():
    # 配置路径
    elf_dir = Path("tests/elf")
    log_dir = Path("tests/logs")
    
    # 确保日志文件夹存在
    log_dir.mkdir(parents=True, exist_ok=True)

    if not elf_dir.exists():
        print(f"❌ 错误: 找不到目录 {elf_dir}")
        return

    # 获取所有测试文件名 (忽略隐藏文件)
    tests = sorted([f.name for f in elf_dir.iterdir() if f.is_file() and not f.name.startswith('.')])
    
    if not tests:
        print("⚠️ 没有找到任何测试文件。")
        return

    print("=======================================================")
    print(" 🛠️  第一步: 编译 Verilator 模型 (确保最新)")
    print("=======================================================")
    build_res = subprocess.run(["make", "build"])
    if build_res.returncode != 0:
        print("❌ 编译失败，请检查语法错误！")
        return

    passed_tests = []
    failed_tests = []

    print("\n=======================================================")
    print(f" 🚀 第二步: 开始执行 {len(tests)} 个差分测试...")
    print("=======================================================\n")

    for test in tests:
        # 格式化输出对齐
        print(f"⏳ 正在运行 {test:<20} ... ", end="", flush=True)
        
        # 调用 Makefile 的 run 目标，传入 TEST 参数
        result = subprocess.run(
            ["make", "run", f"TEST={test}"],
            capture_output=True,
            text=True
        )

        # 通过判断标准输出中是否包含 [TEST PASSED] 来判定结果
        if "[TEST PASSED]" in result.stdout:
            print("[\033[92m成功 PASSED\033[0m]")
            passed_tests.append(test)
        else:
            print("[\033[91m失败 FAILED\033[0m]")
            failed_tests.append(test)
            
            # 如果失败，把完整日志保存下来方便排查
            fail_log_path = log_dir / f"fail_{test}.log"
            with open(fail_log_path, "w", encoding="utf-8") as f:
                f.write(result.stdout)
                f.write("\n--- STDERR ---\n")
                f.write(result.stderr)

    # 打印最终统计结果
    print("\n=======================================================")
    print(" 📊 测试总结 (Test Summary)")
    print("=======================================================")
    print(f"总计 (Total)  : {len(tests)}")
    print(f"\033[92m成功 (Passed) : {len(passed_tests)}\033[0m")
    print(f"\033[91m失败 (Failed) : {len(failed_tests)}\033[0m")

    if failed_tests:
        print("\n❌ 失败的测试用例:")
        for t in failed_tests:
            print(f"  - {t}  (详情请查看 tests/logs/fail_{t}.log)")
    else:
        print("\n🎉 恭喜！所有测试用例均已通过！")
    print("=======================================================\n")

if __name__ == "__main__":
    main()