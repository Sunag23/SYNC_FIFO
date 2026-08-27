package fifo_test_pkg;
	import uvm_pkg::*;
	`include "uvm_macros.svh"
	`include "define.svh"
	`include "config_db.sv"
	`include "seq_item.sv"
	`include "write_sequence.sv"
	`include "read_sequence.sv"
	`include "write_sequencer.sv"
	`include "read_sequencer.sv"
	`include "fifo_virtual_sequencer.sv"
	`include "fifo_virtual_sequence.sv"
	`include "write_driver.sv"
	`include "driver.sv"
	`include "monitor.sv"
	`include "read_monitor.sv"
	`include "agent.sv"
	`include "output_agent.sv"
	`include "scoreboard.sv"
	`include "coverage.sv"
	`include "env.sv"
	`include "test.sv"
	
endpackage
