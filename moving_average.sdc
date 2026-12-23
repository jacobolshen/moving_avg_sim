# Define a 200 MHz clock on the 'clk' port
create_clock -name clk -period 5.0 [get_ports {clk}]

# Account for clock uncertainty (jitter)
derive_clock_uncertainty