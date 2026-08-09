# FPGA 远程串口控制台连接诊断

当前 `top` 将远程平台提供的物理 UART 直接作为 CPU/RT-Thread 文本控制台。
`twin_controller` 不再由 `top` 例化，LED/SEG 数字孪生协议不占用串口。

## Vivado 配置

- 综合顶层：`top`
- 约束：`fpga_build/constrs/digital_twin.xdc`
- FPGA RX：D18 (`i_uart_rx`)
- FPGA TX：D17 (`o_uart_tx`)
- CPU 控制台 UART：50 MHz 时钟、9600 baud、8N1

必须加入 Sources 的板级文件包括：

```text
rtl/soc/top.sv
rtl/soc/uart.sv
rtl/soc/uart_fifo_wrapper.sv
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

## CPU UART MMIO

RT-Thread BSP 与 `perip_bridge.sv` 使用同一组地址：

```text
0x8020_0060  TXDATA，写低8位发送一个字节
0x8020_0064  RXDATA，读低8位并消费一个接收字节
0x8020_0068  STATUS：bit0 RX_VALID，bit1 TX_BUSY，bit2 TX_READY
```

CPU 可运行在150 MHz，UART仍固定运行在50 MHz。`uart_fifo_wrapper` 使用256字节
异步TX FIFO和64字节异步RX FIFO连接两个时钟域，防止启动输出丢失及终端连续输入丢字节。
启动TX默认缓存2秒；主机发送任意字节时会提前解除等待。

## Windows远程连接

- com0com保留唯一一组 `COM50 <-> COM51`；不要创建重名端口对。
- hub4com打开COM50并连接远程TCP服务器。
- XCOM或比赛平台打开COM51，设置9600、8N1、无流控。
- hub4com RFC2217中的 `37 128` 表示9600；`75 0` 表示19200。
- XCOM发送 `coremark` 时勾选“发送新行”，或在命令后发送回车 `0x0D`。

## 快速定位

- 完全没有启动文字：检查最新bitstream、顶层 `top`、PLL `locked`、D17/D18及COE。
- 文字整体乱码：检查最终RFC2217波特率是否9600，以及UART输入时钟是否确实50 MHz。
- 字母可识别但缺失：确认Vivado使用了最新 `uart_fifo_wrapper.sv`。
- 启动日志缺失：先打开COM51，再下载/复位FPGA；包装器只缓存复位后的前2秒。
- 能看到提示符但命令不执行：发送末尾回车 `0x0D`，不要只发送可见字符。

## RTL 自测

```bash
make test_uart_fifo_wrapper
```

该测试覆盖150 MHz/50 MHz双向FIFO、50 MHz/9600位级UART、启动TX延迟，以及40字节
连续TX/RX突发的逐字节顺序校验。
