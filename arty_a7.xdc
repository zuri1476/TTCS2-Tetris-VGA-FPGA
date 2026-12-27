set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
## ----------------------------------------------------------
## CLOCK 100 MHz
## ----------------------------------------------------------
set_property -dict { PACKAGE_PIN E3 IOSTANDARD LVCMOS33 } [get_ports {clk100}]
create_clock -add -name sys_clk_pin \
    -period 10.00 -waveform {0 5} [get_ports {clk100}]
## ----------------------------------------------------------
## RESET: SW0
## ----------------------------------------------------------
set_property -dict { PACKAGE_PIN A8 IOSTANDARD LVCMOS33 } [get_ports {reset}]
## ----------------------------------------------------------
## PUSH BUTTONS
## ----------------------------------------------------------
## BTN0: MOVE RIGHT
set_property -dict { PACKAGE_PIN D9 IOSTANDARD LVCMOS33 } [get_ports {btn[0]}]
## BTN1: MOVE LEFT
set_property -dict { PACKAGE_PIN C9 IOSTANDARD LVCMOS33 } [get_ports {btn[1]}]
## BTN2: MOVE DOWN
set_property -dict { PACKAGE_PIN B9 IOSTANDARD LVCMOS33 } [get_ports {btn[2]}]
## BTN3: ROTATE
set_property -dict { PACKAGE_PIN B8 IOSTANDARD LVCMOS33 } [get_ports {btn[3]}]

## ==========================================================
## PMOD VGA J1 -> ARTY A7 JB
## ==========================================================
## RED CHANNEL: R0 - R3
set_property -dict { PACKAGE_PIN E15 IOSTANDARD LVCMOS33 } [get_ports {vga_red[0]}]
set_property -dict { PACKAGE_PIN E16 IOSTANDARD LVCMOS33 } [get_ports {vga_red[1]}]
set_property -dict { PACKAGE_PIN D15 IOSTANDARD LVCMOS33 } [get_ports {vga_red[2]}]
set_property -dict { PACKAGE_PIN C15 IOSTANDARD LVCMOS33 } [get_ports {vga_red[3]}]

## BLUE CHANNEL: B0 - B3
set_property -dict { PACKAGE_PIN J17 IOSTANDARD LVCMOS33 } [get_ports {vga_blue[0]}]
set_property -dict { PACKAGE_PIN J18 IOSTANDARD LVCMOS33 } [get_ports {vga_blue[1]}]
set_property -dict { PACKAGE_PIN K15 IOSTANDARD LVCMOS33 } [get_ports {vga_blue[2]}]
set_property -dict { PACKAGE_PIN J15 IOSTANDARD LVCMOS33 } [get_ports {vga_blue[3]}]

## ==========================================================
## PMOD VGA J2 -> ARTY A7 JC
## ==========================================================
## GREEN CHANNEL: G0 - G3
set_property -dict { PACKAGE_PIN U12 IOSTANDARD LVCMOS33 } [get_ports {vga_green[0]}]
set_property -dict { PACKAGE_PIN V12 IOSTANDARD LVCMOS33 } [get_ports {vga_green[1]}]
set_property -dict { PACKAGE_PIN V10 IOSTANDARD LVCMOS33 } [get_ports {vga_green[2]}]
set_property -dict { PACKAGE_PIN V11 IOSTANDARD LVCMOS33 } [get_ports {vga_green[3]}]

## HORIZONTAL AND VERTICAL SYNC
set_property -dict { PACKAGE_PIN U14 IOSTANDARD LVCMOS33 } [get_ports {vga_hsync}]
set_property -dict { PACKAGE_PIN V14 IOSTANDARD LVCMOS33 } [get_ports {vga_vsync}]
