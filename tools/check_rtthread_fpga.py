#!/usr/bin/env python3
"""Pre-flight checks for the RT-Thread CoreMark FPGA image."""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path


REQUIRED_DEFINES = ("CPU_UART_CONSOLE", "BOARD_DIAG_LED")
REQUIRED_RTCONFIG_MACROS = (
    "RT_THREAD_PRIORITY_MAX",
    "RT_TICK_PER_SECOND",
    "RT_ALIGN_SIZE",
    "RT_NAME_MAX",
    "RT_USING_COMPONENTS_INIT",
    "RT_USING_USER_MAIN",
    "RT_MAIN_THREAD_STACK_SIZE",
    "RT_DEBUG_INIT",
    "RT_USING_SEMAPHORE",
    "RT_USING_MAILBOX",
    "RT_USING_HEAP",
    "RT_USING_SMALL_MEM",
    "RT_USING_CONSOLE",
)
REQUIRED_FINSH_MACROS = (
    "RT_USING_FINSH",
    "FINSH_USING_MSH",
    "FINSH_USING_MSH_ONLY",
    "FINSH_USING_MSH_DEFAULT",
    "FINSH_USING_SYMTAB",
    "FINSH_USING_DESCRIPTION",
    "FINSH_THREAD_PRIORITY",
    "FINSH_THREAD_STACK_SIZE",
    "FINSH_CMD_SIZE",
    "FINSH_ARG_MAX",
)


def read_text(path: Path) -> str:
    return path.read_text(encoding="utf-8", errors="replace")


def die(message: str) -> None:
    print(f"ERROR: {message}", file=sys.stderr)
    sys.exit(1)


def warn(message: str) -> None:
    print(f"WARNING: {message}")


def load_xci(path: Path) -> dict:
    try:
        return json.loads(read_text(path))
    except json.JSONDecodeError as exc:
        die(f"{path} is not JSON-formatted XCI: {exc}")


def xci_param(xci: dict, group: str, name: str) -> str | None:
    params = xci.get("ip_inst", {}).get("parameters", {}).get(group, {})
    values = params.get(name)
    if not values:
        return None
    return values[0].get("value")


def normalize_path_text(value: str | None) -> str:
    if value is None:
        return ""
    return value.replace("\\", "/").lower()


def parse_manifest(path: Path) -> dict[str, str]:
    result: dict[str, str] = {}
    for line in read_text(path).splitlines():
        if "=" in line:
            key, value = line.split("=", 1)
            result[key.strip()] = value.strip()
    return result


def parse_util_report(path: Path) -> dict[str, int]:
    text = read_text(path)

    def extract(label: str) -> int | None:
        pattern = re.compile(rf"\|\s*{re.escape(label)}\*?\s*\|\s*([0-9,]+)\s*\|")
        match = pattern.search(text)
        if not match:
            return None
        return int(match.group(1).replace(",", ""))

    return {
        "slice_luts": extract("Slice LUTs") or 0,
        "block_ram_tile": extract("Block RAM Tile") or 0,
        "dsps": extract("DSPs") or 0,
    }


def require_path(path: Path, label: str) -> None:
    if not path.exists():
        die(f"missing {label}: {path}")


def has_xml_define(text: str, name: str, value: str | None = None) -> bool:
    pattern = rf'<Verilog_Define\b[^>]*\bName="{re.escape(name)}"'
    if value is not None:
        pattern += rf'[^>]*\bVal="{re.escape(value)}"'
    pattern += r"[^>]*/>"
    return re.search(pattern, text) is not None


def require_define(text: str, macro: str, label: str) -> None:
    if not re.search(rf"^\s*#\s*define\s+{re.escape(macro)}\b", text, re.MULTILINE):
        die(f"{label} does not define {macro}")


def require_text(text: str, needle: str, label: str) -> None:
    if needle not in text:
        die(f"{label} does not contain {needle}")


def check_rtthread_port(
    rtconfig: Path,
    bsp_makefile: Path,
    linker: Path,
    board_c: Path,
    tick_c: Path,
    startup_s: Path,
    trap_entry_s: Path,
    uart_console_c: Path,
    coremark_app_c: Path,
) -> None:
    for path, label in [
        (rtconfig, "RT-Thread rtconfig.h"),
        (bsp_makefile, "RT-Thread BSP Makefile"),
        (linker, "RT-Thread linker script"),
        (board_c, "RT-Thread board.c"),
        (tick_c, "RT-Thread tick.c"),
        (startup_s, "RT-Thread startup.S"),
        (trap_entry_s, "RT-Thread trap_entry.S"),
        (uart_console_c, "RT-Thread uart_console.c"),
        (coremark_app_c, "RT-Thread coremark_app.c"),
    ]:
        require_path(path, label)

    rtconfig_text = read_text(rtconfig)
    for macro in REQUIRED_RTCONFIG_MACROS:
        require_define(rtconfig_text, macro, "rtconfig.h")
    require_text(rtconfig_text, '#include "finsh_config.h"', "rtconfig.h")

    bsp_finsh = rtconfig.parent / "finsh_config.h"
    require_path(bsp_finsh, "RT-Thread BSP finsh_config.h")
    bsp_finsh_text = read_text(bsp_finsh)
    for macro in REQUIRED_FINSH_MACROS:
        require_define(bsp_finsh_text, macro, "BSP finsh_config.h")
    if not re.search(r"FINSH_THREAD_PRIORITY\s+20\b", bsp_finsh_text):
        die("BSP finsh_config.h should set tshell priority to 20")
    if not re.search(r"FINSH_THREAD_STACK_SIZE\s+8192\b", bsp_finsh_text):
        die("BSP finsh_config.h should reserve an 8192-byte shell stack for CoreMark command input")

    components_finsh = rtconfig.parents[2] / "components" / "finsh" / "finsh_config.h"
    require_path(components_finsh, "RT-Thread component finsh_config.h")
    components_finsh_text = read_text(components_finsh)
    require_text(components_finsh_text, "#include <rtconfig.h>", "component finsh_config.h")
    for macro in ("FINSH_USING_MSH", "FINSH_USING_MSH_ONLY", "FINSH_THREAD_PRIORITY", "FINSH_THREAD_STACK_SIZE"):
        require_text(components_finsh_text, f"#ifndef {macro}", "component finsh_config.h")

    makefile_text = read_text(bsp_makefile).replace("\\", "/")
    for required in [
        "startup.S",
        "trap_entry.S",
        "board.c",
        "tick.c",
        "$(RTTHREAD_ROOT)/include",
        "$(RTTHREAD_ROOT)/libcpu/risc-v/common",
        "$(RTTHREAD_ROOT)/components/finsh",
        "coremark_app.c",
        "uart_console.c",
        "coremark_port_rtthread.c",
        "coremark_main_wrap.c",
        "$(RTTHREAD_ROOT)/components/finsh/shell.c",
        "$(RTTHREAD_ROOT)/components/finsh/msh.c",
    ]:
        require_text(makefile_text, required, "RT-Thread BSP Makefile")

    linker_text = read_text(linker)
    for required in [
        "ORIGIN = 0x80000000",
        "ORIGIN = 0x80100000",
        "KEEP(*(FSymTab))",
        "KEEP(*(VSymTab))",
        "KEEP(*(SORT(.rti_fn*)))",
        "__heap_start__",
        "__heap_end__",
        "__stack_top__",
    ]:
        require_text(linker_text, required, "RT-Thread linker script")

    board_text = read_text(board_c)
    for required in [
        "rt_system_heap_init",
        "rt_hw_tick_init",
        "rt_components_board_init",
        "MYCPU_MMIO_LED",
        "MYCPU_MMIO_SEG",
    ]:
        require_text(board_text, required, "board.c")

    tick_text = read_text(tick_c)
    for required in [
        "MYCPU_CLINT_MTIMECMP",
        "MYCPU_CLINT_MTIME",
        "RT_TICK_PER_SECOND",
        "MIE_MTIE",
        "rt_tick_increase",
        "handle_trap",
    ]:
        require_text(tick_text, required, "tick.c")

    startup_text = read_text(startup_s)
    for required in [
        "csrw mtvec",
        "trap_entry",
        "__data_load_start__",
        "__bss_start__",
        "rtthread_startup",
    ]:
        require_text(startup_text, required, "startup.S")

    trap_text = read_text(trap_entry_s)
    for required in [
        "rt_interrupt_enter",
        "handle_trap",
        "rt_interrupt_leave",
        "rt_hw_context_switch_exit",
    ]:
        require_text(trap_text, required, "trap_entry.S")

    uart_text = read_text(uart_console_c)
    for required in [
        "rt_hw_console_output",
        "rt_hw_console_getchar",
        "MYCPU_MMIO_UART_TXDATA",
        "MYCPU_MMIO_UART_RXDATA",
        "MYCPU_MMIO_UART_STATUS",
        "MYCPU_UART_STATUS_RX_VALID",
        "MYCPU_UART_STATUS_TX_READY",
    ]:
        require_text(uart_text, required, "uart_console.c")

    coremark_text = read_text(coremark_app_c)
    for required in [
        "MSH_CMD_EXPORT(coremark",
        "RT-Thread CoreMark shell ready",
        "RTTHREAD_COREMARK_AUTORUN",
        "crc_valid",
    ]:
        require_text(coremark_text, required, "coremark_app.c")

    print("rtthread_port: OK")


def check_defines(project: Path, setup_tcl: Path | None, expected_uart_baud: int) -> None:
    project_text = read_text(project)
    setup_text = read_text(setup_tcl) if setup_tcl and setup_tcl.exists() else ""

    project_has_all = all(has_xml_define(project_text, define) for define in REQUIRED_DEFINES)
    setup_has_all = all(define in setup_text for define in REQUIRED_DEFINES)
    baud_define = f"CPU_UART_BAUD_RATE={expected_uart_baud}"
    project_has_xml_baud = has_xml_define(project_text, "CPU_UART_BAUD_RATE", str(expected_uart_baud))
    setup_has_parameterized_baud = (
        "CPU_UART_BAUD_RATE=$uart_baud" in setup_text
        or "CPU_UART_BAUD_RATE=${uart_baud}" in setup_text
    )
    setup_has_baud = setup_has_parameterized_baud or baud_define in setup_text

    if not setup_has_all or not setup_has_baud:
        die("OS setup Tcl no longer writes the required RT-Thread CoreMark defines")
    if not project_has_all:
        die("mycpu.xpr does not contain CPU_UART_CONSOLE/BOARD_DIAG_LED; run rtthread_coremark_fpga_setup again")
    if not project_has_xml_baud:
        die(f"mycpu.xpr does not contain {baud_define}; run rtthread_coremark_fpga_setup with the requested baud")

    if has_xml_define(project_text, "USE_TWIN_CONTROLLER_CONSOLE"):
        die("mycpu.xpr selects USE_TWIN_CONTROLLER_CONSOLE; this legacy path disconnects CPU UART output")

    print("defines: OK")


def check_irom_xci(path: Path) -> None:
    xci = load_xci(path)
    depth = xci_param(xci, "component_parameters", "depth")
    width = xci_param(xci, "component_parameters", "data_width")
    addr_width = xci_param(xci, "model_parameters", "C_ADDR_WIDTH")
    coeff = normalize_path_text(xci_param(xci, "component_parameters", "coefficient_file"))

    if depth != "16384":
        die(f"IROM depth must be 16384, got {depth}")
    if width != "32":
        die(f"IROM data_width must be 32, got {width}")
    if addr_width not in (None, "14"):
        die(f"IROM C_ADDR_WIDTH must be 14, got {addr_width}")
    if "rtthread_coremark.irom.coe" not in coeff:
        die(f"IROM coefficient_file must point to rtthread_coremark.irom.coe, got {coeff}")

    print("irom_xci: OK")


def check_bram_xci(path: Path) -> None:
    xci = load_xci(path)
    depth = xci_param(xci, "component_parameters", "Write_Depth_A")
    write_width = xci_param(xci, "component_parameters", "Write_Width_A")
    read_width = xci_param(xci, "component_parameters", "Read_Width_A")
    coeff = normalize_path_text(xci_param(xci, "component_parameters", "Coe_File"))

    if depth != "65536":
        die(f"BRAM Write_Depth_A must be 65536, got {depth}")
    if write_width != "32" or read_width != "32":
        die(f"BRAM width must be 32/32, got write={write_width} read={read_width}")
    if "rtthread_coremark.dram.coe" not in coeff:
        die(f"BRAM Coe_File must point to rtthread_coremark.dram.coe, got {coeff}")

    print("bram_xci: OK")


def check_manifest(path: Path, expected_cpu_freq: int) -> dict[str, str]:
    manifest = parse_manifest(path)
    if manifest.get("image") != "rtthread_coremark":
        die(f"manifest image must be rtthread_coremark, got {manifest.get('image')}")
    freq = manifest.get("cpu_freq_hz")
    if freq != str(expected_cpu_freq):
        die(f"manifest cpu_freq_hz must be {expected_cpu_freq}, got {freq}")
    if manifest.get("uart_baud") != "rtl_define_only":
        die(f"manifest uart_baud must be rtl_define_only, got {manifest.get('uart_baud')}")
    if manifest.get("fpga_console") != "cpu_uart_default":
        die(f"manifest fpga_console must be cpu_uart_default, got {manifest.get('fpga_console')}")
    if manifest.get("fpga_top_define") != "CPU_UART_CONSOLE":
        die(f"manifest fpga_top_define must be CPU_UART_CONSOLE, got {manifest.get('fpga_top_define')}")
    if "rtthread_coremark.irom.coe" not in normalize_path_text(manifest.get("irom_coe")):
        die(f"manifest irom_coe must point to rtthread_coremark.irom.coe, got {manifest.get('irom_coe')}")
    if "rtthread_coremark.dram.coe" not in normalize_path_text(manifest.get("dram_coe")):
        die(f"manifest dram_coe must point to rtthread_coremark.dram.coe, got {manifest.get('dram_coe')}")
    if not manifest.get("irom_words", "").endswith("/16384"):
        die(f"manifest irom_words must use /16384 limit, got {manifest.get('irom_words')}")
    if not manifest.get("dram_words", "").endswith("/65536"):
        die(f"manifest dram_words must use /65536 limit, got {manifest.get('dram_words')}")

    print("manifest: OK")
    return manifest


def check_top_rtl(path: Path, expected_cpu_freq: int) -> None:
    text = read_text(path)
    expected = str(expected_cpu_freq)
    if "CPU_CLK_FREQ_HZ" not in text:
        die("top RTL should define CPU_CLK_FREQ_HZ for the CPU UART branch")
    if expected not in text:
        die(f"top RTL should use CPU frequency {expected} for UART")
    if "CPU_UART_BAUD_RATE" not in text:
        die("top RTL should use CPU_UART_BAUD_RATE for the CPU UART branch")
    if "USE_TWIN_CONTROLLER_CONSOLE" not in text:
        die("top RTL should keep the legacy twin-controller path behind USE_TWIN_CONTROLLER_CONSOLE")
    if "`ifdef CPU_UART_CONSOLE" in text:
        die("top RTL must not gate the CPU UART console behind CPU_UART_CONSOLE")

    print("top_rtl: OK")


def normalized_hex_lines(path: Path) -> list[str]:
    return [line.strip().lower() for line in read_text(path).splitlines() if line.strip()]


def manifest_count(value: str | None, label: str) -> int:
    if not value or "/" not in value:
        die(f"manifest {label} must have used/limit form, got {value}")
    used, _limit = value.split("/", 1)
    try:
        return int(used)
    except ValueError:
        die(f"manifest {label} used count is not an integer, got {value}")


def check_fpga_hex_image(
    latest_irom_hex: Path | None,
    latest_dram_hex: Path | None,
    fpga_irom_hex: Path | None,
    fpga_dram_hex: Path | None,
    manifest: dict[str, str],
) -> None:
    paths = [latest_irom_hex, latest_dram_hex, fpga_irom_hex, fpga_dram_hex]
    if any(path is None for path in paths):
        warn("FPGA hex freshness check skipped; pass all --*-hex paths to enable it")
        return

    for path, label in [
        (latest_irom_hex, "latest IROM hex"),
        (latest_dram_hex, "latest DRAM hex"),
        (fpga_irom_hex, "FPGA IROM hex"),
        (fpga_dram_hex, "FPGA DRAM hex"),
    ]:
        require_path(path, label)

    latest_irom = normalized_hex_lines(latest_irom_hex)
    latest_dram = normalized_hex_lines(latest_dram_hex)
    fpga_irom = normalized_hex_lines(fpga_irom_hex)
    fpga_dram = normalized_hex_lines(fpga_dram_hex)

    if latest_irom != fpga_irom:
        die("FPGA IROM hex is stale or differs from the latest build hex; run make rtthread_coremark_coe")
    if latest_dram != fpga_dram:
        die("FPGA DRAM hex is stale or differs from the latest build hex; run make rtthread_coremark_coe")

    if manifest_count(manifest.get("irom_words"), "irom_words") != len(fpga_irom):
        die("manifest irom_words does not match FPGA IROM hex word count")
    if manifest_count(manifest.get("dram_words"), "dram_words") != len(fpga_dram):
        die("manifest dram_words does not match FPGA DRAM hex word count")

    print("fpga_hex_image: OK")


def check_util(path: Path) -> None:
    util = parse_util_report(path)
    print(
        "utilization: "
        f"LUT={util['slice_luts']} BRAM_TILE={util['block_ram_tile']} DSP={util['dsps']}"
    )

    if util["slice_luts"] < 10000:
        die("routed utilization LUT count is too small; CPU may have been optimized away")
    if util["block_ram_tile"] < 8:
        die("routed utilization has no BRAM; DRAM/IP image is not present")
    if util["dsps"] < 4:
        die("routed utilization has no DSP; RV32M datapath may have been optimized away")

    print("utilization: OK")


def check_timing_report(path: Path) -> None:
    text = read_text(path)
    if "twin_controller_inst" in text:
        die("routed timing report still contains twin_controller_inst; CPU UART console was not selected")

    print("timing_report: OK")


def check_clock_report(path: Path) -> None:
    text = read_text(path)
    if not re.search(r"clk_out2|clkout2|cpu_clk", text, re.IGNORECASE):
        die("routed clock report does not show the CPU clock output; CPU domain may have been optimized away")

    print("clock_report: OK")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--project", required=True, type=Path)
    parser.add_argument("--setup-tcl", type=Path)
    parser.add_argument("--irom-xci", required=True, type=Path)
    parser.add_argument("--bram-xci", required=True, type=Path)
    parser.add_argument("--manifest", required=True, type=Path)
    parser.add_argument("--top-rtl", required=True, type=Path)
    parser.add_argument("--util-report", type=Path)
    parser.add_argument("--timing-report", type=Path)
    parser.add_argument("--clock-report", type=Path)
    parser.add_argument("--expected-cpu-freq", required=True, type=int)
    parser.add_argument("--expected-uart-baud", required=True, type=int)
    parser.add_argument("--irom-hex", type=Path)
    parser.add_argument("--dram-hex", type=Path)
    parser.add_argument("--fpga-irom-hex", type=Path)
    parser.add_argument("--fpga-dram-hex", type=Path)
    parser.add_argument("--rtconfig", type=Path)
    parser.add_argument("--bsp-makefile", type=Path)
    parser.add_argument("--linker-script", type=Path)
    parser.add_argument("--board-c", type=Path)
    parser.add_argument("--tick-c", type=Path)
    parser.add_argument("--startup-s", type=Path)
    parser.add_argument("--trap-entry-s", type=Path)
    parser.add_argument("--uart-console-c", type=Path)
    parser.add_argument("--coremark-app-c", type=Path)
    parser.add_argument("--skip-util", action="store_true")
    args = parser.parse_args()

    require_path(args.project, "Vivado project")
    require_path(args.irom_xci, "IROM XCI")
    require_path(args.bram_xci, "BRAM XCI")
    require_path(args.manifest, "image manifest")
    require_path(args.top_rtl, "top RTL")

    check_defines(args.project, args.setup_tcl, args.expected_uart_baud)
    check_irom_xci(args.irom_xci)
    check_bram_xci(args.bram_xci)
    manifest = check_manifest(args.manifest, args.expected_cpu_freq)
    check_top_rtl(args.top_rtl, args.expected_cpu_freq)
    port_args = [
        args.rtconfig,
        args.bsp_makefile,
        args.linker_script,
        args.board_c,
        args.tick_c,
        args.startup_s,
        args.trap_entry_s,
        args.uart_console_c,
        args.coremark_app_c,
    ]
    if any(port_args):
        if any(path is None for path in port_args):
            die("all RT-Thread port file arguments are required when enabling the port check")
        check_rtthread_port(
            args.rtconfig,
            args.bsp_makefile,
            args.linker_script,
            args.board_c,
            args.tick_c,
            args.startup_s,
            args.trap_entry_s,
            args.uart_console_c,
            args.coremark_app_c,
        )
    check_fpga_hex_image(
        args.irom_hex,
        args.dram_hex,
        args.fpga_irom_hex,
        args.fpga_dram_hex,
        manifest,
    )

    if args.skip_util:
        print("utilization: SKIPPED")
    else:
        if not args.util_report:
            die("--util-report is required unless --skip-util is used")
        require_path(args.util_report, "routed utilization report")
        check_util(args.util_report)
        if args.timing_report:
            require_path(args.timing_report, "routed timing report")
            check_timing_report(args.timing_report)
        if args.clock_report:
            require_path(args.clock_report, "routed clock report")
            check_clock_report(args.clock_report)

    print("RT-Thread CoreMark FPGA pre-flight: OK")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
