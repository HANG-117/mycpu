# FPGA 远程连接诊断

`top` 现在包含一个不依赖 CPU、IROM、DRAM 和 RT-Thread 的 UART 探针。
它和现有两颗板载 LED 一起，可以把“bitstream 没下载”“时钟没工作”“串口连接错了”
和“CPU/程序没有运行”区分开。

## 重新生成 bitstream 前

远程板工程的综合顶层必须是 `top`，约束使用
`fpga_build/constrs/digital_twin.xdc`。确认工程 Sources 中新增了：

```text
rtl/soc/board_uart_probe.sv
```

该顶层的 UART 约束和参数为：

- FPGA RX：D18 (`i_uart_rx`)
- FPGA TX：D17 (`o_uart_tx`)
- 串口：9600 baud、8 data bits、no parity、1 stop bit

探针直接使用 `top.sv` 自己的 `CPU_CLK_FREQ_HZ` 和 `UART_BAUD_RATE` 参数，
不会套用 `top_alientek_k7` 的板级配置。

## 最直接的确认方法

下载新 bitstream 后约 10 ms，FPGA 会主动发送一次：

```text
[MYCPU-FPGA-ONLINE]
```

如果连接串口时已经错过上电消息，向串口发送一个 Ctrl-E（原始字节 `0x05`）。
FPGA 应直接回复：

```text
[MYCPU-FPGA STATUS=XX]
```

这是硬件 RTL 的应答，不需要 CPU 或软件工作。因此收到它就能确认：

1. 远程 TCP 端口确实转发到了目标 FPGA 的 UART；
2. bitstream 中确实包含当前版本；
3. 板上输入时钟和 PLL 正常；
4. UART TX/RX 两个方向、引脚和 115200 波特率均正确。

对原始 TCP-to-UART 远程端口，可直接运行：

```bash
python3 tools/fpga_uart_probe.py <host> <port>
```

## STATUS 位含义

状态是粘滞位，事件发生后保持为 1，直到 FPGA 重新配置：

| 位 | 含义 |
|---:|---|
| 7 | CPU 已写 UART |
| 6 | CPU 已写 `0x8020_xxxx` MMIO |
| 5 | CPU 已发起任意外设写 |
| 4 | DRAM 返回过响应 |
| 3 | DRAM 请求被接受过 |
| 2 | CPU 发起过 DRAM 请求 |
| 1 | PC 离开过 `0x80000000` |
| 0 | CPU 复位已释放 |

常见判断：

- 完全收不到探针回复，但 TCP 能连接：优先检查远程端口选择、T22/T23 约束、
  是否下载了新 bitstream，以及远端是否为 raw UART 而不是 JTAG console。
- 能收到探针，状态长期只有 bit0：连接没有问题，故障在 CPU 取指/IROM 一侧。
- bit1 已置位、bit2~4 未置位：CPU 已执行，但尚未成功走通 DRAM。
- bit2=1、bit3=0：DRAM 请求握手卡住。
- bit3=1、bit4=0：DRAM 后端没有返回响应。
- bit4=1、bit7=0：CPU/DRAM 已活动，但程序还没有成功写 UART。

如果该远程平台能观察 `virtual_led[31:28]`，现有 `BOARD_DIAG_LED` 编译开关还可以
显示 CPU 心跳、复位释放、取指和 MMIO 写活动。串口探针本身不要求打开该编译开关。

## RTL 自测

```bash
make test_board_uart_probe
```

该测试覆盖上电签名、CPU UART 透传、Ctrl-E 被诊断模块截获，以及状态回复。
