`include "define.svh"

class seq_item extends uvm_sequence_item;

	 bit rst;
	rand bit wr_en;
	rand bit rd_en;
	rand bit wr_cs;
	rand bit rd_cs;
	rand bit [`DATA_WIDTH-1:0]data_in;
	logic full;
	logic empty;
	logic [`DATA_WIDTH-1:0]data_out;

	`uvm_object_utils_begin(seq_item)
	`uvm_field_int(wr_en,UVM_ALL_ON)
	`uvm_field_int(rd_en,UVM_ALL_ON)
	`uvm_field_int(data_in,UVM_ALL_ON)
	`uvm_field_int(wr_cs,UVM_ALL_ON)
	`uvm_field_int(rd_cs,UVM_ALL_ON)
	`uvm_field_utils_end

	
	
	constraint c3{data_in inside{[0:255]};}


	function new(string name="seq_item");
		super.new(name);
	endfunction

endclass

	
