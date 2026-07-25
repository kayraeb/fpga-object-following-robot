## Basys3 100 MHz system clock
set_property PACKAGE_PIN W5 [get_ports CLOCK]
set_property IOSTANDARD LVCMOS33 [get_ports CLOCK]
create_clock -add -name sys_clk_pin -period 10.000 -waveform {0.000 5.000} [get_ports CLOCK]

## User LEDs
set_property PACKAGE_PIN U16 [get_ports {LED[0]}]
set_property PACKAGE_PIN E19 [get_ports {LED[1]}]
set_property PACKAGE_PIN U19 [get_ports {LED[2]}]
set_property PACKAGE_PIN V19 [get_ports {LED[3]}]
set_property PACKAGE_PIN W18 [get_ports {LED[4]}]
set_property PACKAGE_PIN U15 [get_ports {LED[5]}]
set_property PACKAGE_PIN U14 [get_ports {LED[6]}]
set_property PACKAGE_PIN V14 [get_ports {LED[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports {LED[*]}]

## HC-SR04 ultrasonic sensor
set_property PACKAGE_PIN A15 [get_ports TRIG]
set_property PACKAGE_PIN C15 [get_ports ECHO]
set_property IOSTANDARD LVCMOS33 [get_ports {TRIG ECHO}]

## Motor-driver control channels
## The raw project assigned lmotors to both J1 and J2. The implemented design's
## I/O report placed it on J2, so only J2 is retained here.
set_property PACKAGE_PIN J2 [get_ports lmotors]
set_property PACKAGE_PIN G2 [get_ports rmotors]
set_property IOSTANDARD LVCMOS33 [get_ports {lmotors rmotors}]

## Servo control
set_property PACKAGE_PIN K17 [get_ports servo]
set_property IOSTANDARD LVCMOS33 [get_ports servo]
