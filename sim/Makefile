# Makefile for GuardianGate RTL Simulation
# Tools: iverilog, vvp

# Source Files
RTL_FILES = ../rtl/io/cdc_sync.v \
            ../rtl/io/debouncer.v \
            ../rtl/io/seg_mux.v \
            ../rtl/core/tamper_timer.v \
            ../rtl/core/guardian_fsm.v \
            ../rtl/guardian_top.v

TB_FILES = tb_guardian_top.sv

# Simulation Target
SIM_TARGET = guardian_sim

# Build Rules
all: build run

build:
	iverilog -o $(SIM_TARGET) -g2012 $(RTL_FILES) $(TB_FILES)

run:
	vvp $(SIM_TARGET)

clean:
	rm -f $(SIM_TARGET) dump.vcd
