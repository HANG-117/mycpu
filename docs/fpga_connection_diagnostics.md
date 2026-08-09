# FPGA 远程数字孪生连接诊断

当前 `top` 面向官方远程数字孪生平台。物理 UART 由 `twin_controller` 独占，
不再作为 CPU 文本控制台，也不会输出 `[MYCPU-FPGA-ONLINE]` 等 ASCII 信息。

## Vivado 配置

- 综合顶层：`top`
- 约束：`fpga_build/constrs/digital_twin.xdc`
- FPGA RX：D18 (`i_uart_rx`)
- FPGA TX：D17 (`o_uart_tx`)
- 数字孪生 UART：50 MHz 时钟、9600 baud、8N1

必须加入 Sources 的板级文件包括：

```text
rtl/soc/top.sv
rtl/soc/uart.sv
rtl/soc/twin_controller.sv
rtl/soc/student_top.sv
rtl/soc/perip_bridge.sv
rtl/soc/display_seg.sv
rtl/soc/seg7.sv
rtl/soc/counter.sv
rtl/soc/clint_timer.sv
rtl/soc/dram_backend.sv
```

此外还需要当前 CPU RTL、IROM/DRAM IP 和 PLL IP。不要用旧版 `student_top.sv`、
`perip_bridge.sv` 或 `uart.sv` 覆盖当前版本，因为它们的 CPU/DRAM 接口和计数器宽度已经不同。

## 数字孪生协议

平台发送的单字节命令含义如下：

- `0x80`：查询当前状态；FPGA 返回18个二进制字节。
- bit7 表示开关/按键值，bit6:0 为编号1~72：更新64个 SW 或8个 KEY。

18字节状态帧顺序为：

1. SEG：5字节；
2. KEY：1字节；
3. SW：8字节；
4. LED：4字节。

这些是二进制协议数据，不是可读字符串。普通串口终端可能显示为空白或乱码；应在官方
数字孪生界面观察 SW/KEY 输入和 SEG/LED 输出。

## 快速定位

- 平台完全识别不到设备：检查是否下载了最新 bitstream、顶层是否为 `top`、PLL `locked`
  是否拉高，以及 D17/D18 是否使用正确的 XDC。
- 平台能下发 SW/KEY，但 LED/SEG 不更新：UART RX 已通，检查 CPU/MMIO 输出路径。
- 平台能读 LED/SEG，但 SW/KEY 无效：UART 双向连接正常，检查软件读取的 MMIO 地址。
- 普通终端收不到启动文字：这是数字孪生模式的正常行为，必须由平台先发送 `0x80` 查询。

## RTL 自测

```bash
make test_twin_controller
```

该测试覆盖 SW/KEY 下发和官方18字节状态帧返回。
