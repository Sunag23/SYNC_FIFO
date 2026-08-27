class test extends uvm_test;
	`uvm_component_utils(test)

	env env_h;
	

	function new(string name="test",uvm_component parent);
		super.new(name,parent);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		env_h=env::type_id::create("env_h",this);
	endfunction


	function void end_of_elaboration_phase(uvm_phase phase);
		super.end_of_elaboration_phase(phase);

		uvm_top.print_topology();
	endfunction


endclass

class test1 extends test;
	`uvm_component_utils(test1)

	fifo_virtual_sequence v_seq;

	function new(string name="test1",uvm_component parent);
		super.new(name,parent);
	endfunction

	task run_phase(uvm_phase phase);
		fifo_virtual_sequence v_seq;
		phase.raise_objection(this);
		v_seq=fifo_virtual_sequence::type_id::create("v-seq");
		v_seq.start(env_h.v_seqr);	
		phase.drop_objection(this);

	endtask

endclass
