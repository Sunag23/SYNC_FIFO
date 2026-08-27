
class write_agent extends uvm_agent;
	`uvm_component_utils(write_agent)

	write_monitor mnr_h;
	write_driver drv_h;
	write_sequencer sqr_h;
	fifo_config_db cnfg_h;

	function new(string name="write_agent",uvm_component parent);
		super.new(name,parent);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		if(!uvm_config_db#(fifo_config_db)::get(this,"","fifo_config_db",cnfg_h))
			`uvm_fatal(get_type_name(),"output agent getting failed");
		if(cnfg_h.write_agent_is_active==UVM_ACTIVE)
		begin
		drv_h=write_driver::type_id::create("drv_h",this);
		sqr_h=write_sequencer::type_id::create("sqr_h",this);
		end
			mnr_h=write_monitor::type_id::create("mnr_h",this);
	endfunction

	
	function void connect_phase(uvm_phase phase);
		if(cnfg_h.write_agent_is_active==UVM_ACTIVE)
		begin
		 drv_h.seq_item_port.connect(sqr_h.seq_item_export);
		end
	endfunction

endclass

