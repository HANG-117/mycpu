# ALIENTEK K7 xc7k325tffg900-2 constraints for RT-Thread CoreMark.
# Top module: top_alientek_k7.

create_clock -period 10.000 -name sys_clk_p [get_ports sys_clk_p]
set_property -dict {PACKAGE_PIN AE10 IOSTANDARD DIFF_SSTL15_DCI} [get_ports sys_clk_p]
set_property -dict {PACKAGE_PIN AF10 IOSTANDARD DIFF_SSTL15_DCI} [get_ports sys_clk_n]

set_property -dict {PACKAGE_PIN AB25 IOSTANDARD LVCMOS33} [get_ports sys_rst_n]

set_property -dict {PACKAGE_PIN T23 IOSTANDARD LVCMOS33} [get_ports uart_rxd]
set_property PULLUP true [get_ports uart_rxd]
set_property -dict {PACKAGE_PIN T22 IOSTANDARD LVCMOS33} [get_ports uart_txd]

set_property -dict {PACKAGE_PIN E28 IOSTANDARD LVCMOS33} [get_ports fan_pwm]

set_property -dict {PACKAGE_PIN C24 IOSTANDARD LVCMOS33} [get_ports i2c_sda]
set_property PULLUP true [get_ports i2c_sda]
set_property -dict {PACKAGE_PIN B24 IOSTANDARD LVCMOS33} [get_ports i2c_scl]
set_property PULLUP true [get_ports i2c_scl]

set_property -dict {PACKAGE_PIN R24 IOSTANDARD LVCMOS33} [get_ports {led[0]}]
set_property -dict {PACKAGE_PIN R23 IOSTANDARD LVCMOS33} [get_ports {led[1]}]

set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
