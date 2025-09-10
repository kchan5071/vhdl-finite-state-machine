compile:
	ghdl -a fsm.vhd fsm_testbench.vhd
elaborate:
	ghdl -e fsm fsm_testbench
simulate:
	ghdl -r fsm_testbench --vcd=fsm.vcd --stop-time=250ns

clean:
	rm -f *.o *.cf fsm

all: compile elaborate simulate clean

all-noclean: compile elaborate simulate