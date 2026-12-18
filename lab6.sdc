create_clock -name clk -period 20.000 [get_ports {clk}]
create_generated_clock -name clk_1hz -source [get_ports {clk}] -divide_by 50000000 [get_registers {*|div|sync}]
