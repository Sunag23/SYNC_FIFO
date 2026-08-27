class read_sequencer extends uvm_sequencer#(seq_item);
	`uvm_component_utils(read_sequencer)

	function new(string name="read_sequencer",uvm_component parent);
		super.new(name,parent);
	endfunction

endclass
