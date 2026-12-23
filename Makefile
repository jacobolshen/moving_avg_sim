SIM ?= verilator
TOPLEVEL_LANG ?= verilog

VERILOG_SOURCES += $(PWD)/moving_avg.sv
TOPLEVEL = moving_avg
COCOTB_TEST_MODULES = test_moving_avg

# Generate a VCD waveform dump so you can inspect signals if something fails
EXTRA_ARGS += --trace --trace-structs

include $(shell cocotb-config --makefiles)/Makefile.sim
