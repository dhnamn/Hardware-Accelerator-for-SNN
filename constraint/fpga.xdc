#set_property -dict {LOC H9 IOSTANDARD LVDS} [get_ports clk_p]
#set_property -dict {LOC G9 IOSTANDARD LVDS} [get_ports clk_n]
#set_property DONT_TOUCH true [get_nets dut/output_nums]

#74.25MHz
set_property -dict {LOC D15 IOSTANDARD LVDS} [get_ports clk_p]
set_property -dict {LOC D14 IOSTANDARD LVDS} [get_ports clk_n]
set_property -dict {LOC G13 IOSTANDARD LVCMOS18} [get_ports reset_n]
set_property -dict {LOC A17 IOSTANDARD LVCMOS18} [get_ports start]
set_property -dict {LOC AL11 IOSTANDARD LVCMOS12 SLEW SLOW DRIVE 8} [get_ports done]
set_property -dict {LOC AL13 IOSTANDARD LVCMOS12 SLEW SLOW DRIVE 8} [get_ports load_done]
## ============================================================
## Clock input: 125MHz (SI5341 → FPGA)
## ============================================================

create_clock -period 13.468 -name clk_7425mhz [get_ports clk_p]

## ============================================================
## Reset button (SW11 BTN0 → pin G13, active-low)
## ============================================================
set_input_delay 0.000 [get_ports reset_n]

## ============================================================
## Start signal (mapped to DIP switch SW0 → A17)
## ============================================================
set_input_delay 0.000 [get_ports start]

## ============================================================
## Done LED (LED0 → AL11)
## ============================================================
set_output_delay 0.000 [get_ports done]

## ============================================================
## Load_done LED (LED1 → AL13)
## ============================================================
set_output_delay 0.000 [get_ports load_done]



