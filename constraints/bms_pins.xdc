# Horloge 100 MHz de la ZedBoard (broche Y9)
set_property PACKAGE_PIN Y9 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]

# Reset (bouton poussoir BTN0, broche P16)
set_property PACKAGE_PIN P16 [get_ports reset]
set_property IOSTANDARD LVCMOS33 [get_ports reset]

# LED de faute (LED LD0, broche T22)
set_property PACKAGE_PIN T22 [get_ports led_fault]
set_property IOSTANDARD LVCMOS33 [get_ports led_fault]