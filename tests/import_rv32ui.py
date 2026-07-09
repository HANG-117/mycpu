#!/usr/bin/env python3
from pathlib import Path
import shutil
import subprocess


def main():
    repo_root = Path(__file__).resolve().parents[1]
    source_dir = repo_root / "riscv-tests" / "isa"
    elf_dir = repo_root / "tests" / "elf"
    hex_dir = repo_root / "tests" / "hex"
    dram_hex_dir = repo_root / "tests" / "hex_ram"
    bin2hex_script = repo_root / "tests" / "bin2hex.py"

    if not source_dir.exists():
        print(f"ERROR: missing source directory: {source_dir}")
        return 1
    if not bin2hex_script.exists():
        print(f"ERROR: missing converter script: {bin2hex_script}")
        return 1

    elf_dir.mkdir(parents=True, exist_ok=True)
    hex_dir.mkdir(parents=True, exist_ok=True)
    dram_hex_dir.mkdir(parents=True, exist_ok=True)

    sources = sorted(
        path for path in source_dir.iterdir()
        if path.is_file()
        and path.suffix == ""
        and path.name.startswith("rv32ui-p-")
    )

    if not sources:
        print(f"ERROR: no rv32ui test binaries found in {source_dir}")
        return 1

    imported = 0
    for source_file in sources:
        test_name = source_file.name
        elf_target = elf_dir / test_name
        hex_target = hex_dir / f"{test_name}.irom.hex"
        dram_target = dram_hex_dir / f"{test_name}.dram.hex"
        temp_bin = hex_dir / f"{test_name}.irom.bin"

        shutil.copy2(source_file, elf_target)

        objcopy_cmd = [
            "riscv64-unknown-elf-objcopy",
            "-O",
            "binary",
            str(source_file),
            str(temp_bin),
        ]
        result = subprocess.run(objcopy_cmd, capture_output=True, text=True)
        if result.returncode != 0:
            print(f"ERROR: objcopy failed for {test_name}")
            if result.stderr:
                print(result.stderr)
            return result.returncode

        hex_cmd = ["python3", str(bin2hex_script), str(temp_bin), str(hex_target)]
        result = subprocess.run(hex_cmd, capture_output=True, text=True)
        temp_bin.unlink(missing_ok=True)
        if result.returncode != 0:
            print(f"ERROR: bin2hex failed for {test_name}")
            if result.stderr:
                print(result.stderr)
            return result.returncode

        dram_target.write_text("", encoding="utf-8")
        imported += 1
        print(f"imported {test_name}")

    print(f"Imported {imported} rv32ui-p tests into tests/elf, tests/hex, and tests/hex_ram.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())