.PHONY: compile elaborate simulate clean all all-noclean

compile:
	ghdl -a --std=08 fsm.vhd fsm_testbench.vhd

elaborate:
	ghdl -e --std=08 fsm_testbench

simulate:
	ghdl -r --std=08 fsm_testbench --wave=sim.ghw --stop-time=250ns

clean:
	rm -f *.o *.cf fsm

all: compile elaborate simulate clean

all-noclean: compile elaborate simulate

view: fsm_testbench.vcd
	gtkwave sim.ghw