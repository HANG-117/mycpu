# MyCPU Project

## 使用说明

```bash
make help
make run TEST=pipeline
make run_all
make run_csr
make rtthread_coremark_run
```

## 项目结构

```mermaid
mindmap
  root((MyCPU))
    优化及其危害.txt
    Readme.md
    coe
      withMext
        coe2hex.py
        disasm.py
        dram.coe
        irom-new.asm
        irom-new.coe
        irom.asm
        irom.coe
      withoutMext
        coe2hex.py
        disasm.py
        dram.coe
        irom-new.asm
        irom-new.coe
        irom.asm
        irom.coe
    fpga_build
      constrs
        digital_twin.xdc
      ip
        DRAM
          DRAM.xci
        IROM
          IROM.xci
        pll
          pll.xci
    rtl
      core
        alu.sv
        branch_predictor.sv
        control.sv
        core_defs.sv
        decoder.sv
        div.sv
        ex_mem.sv
        ex_stage.sv
        hazard_forward_unit.sv
        id_ex_reg.sv
        id_stage.sv
        if_id_reg.sv
        if_stage.sv
        imm_gen.sv
        jump_check.sv
        jump_unit.sv
        mem_stage.sv
        mem_wb_reg.sv
        mul.sv
        pc_reg.sv
        regfile.sv
        riscv_regfile.sv
        riscv_xilinix_2r1w.sv
        wbu.sv
      core_top
        myCPU.sv
      package
        cpu_ctrl_pkg.sv
        cpu_ex_pkg.sv
        cpu_id_pkg.sv
        cpu_if_pkg.sv
        cpu_mem_pkg.sv
      soc
        counter.sv
        display_seg.sv
        dram_driver.sv
        perip_bridge.sv
        seg7.sv
        student_top.sv
        top.sv
        twin_controller.sv
        uart.sv
```
