class read_agent extends uvm_agent;
 read_driver dvr;
 read_sequencer sqr;
 read_monitor mnr;
 fifo_config_db cnfg_h;

	`uvm_component_utils(read_agent)

	function new(string name="read_agent",uvm_component parent);
		super.new(name,parent);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		if(!uvm_config_db#(fifo_config_db)::get(this,"","fifo_config_db",cnfg_h))
			`uvm_fatal(get_type_name(),"output agent getting failed");
		
		mnr=read_monitor::type_id::create("mnr",this);
		if(cnfg_h.read_agent_is_active==UVM_ACTIVE)
		begin
			dvr=read_driver::type_id::create("dvr",this);
			sqr=read_sequencer::type_id::create("sqr",this);
		end
	endfunction

	function void connect_phase(uvm_phase phase);
		if(cnfg_h.read_agent_is_active==UVM_ACTIVE)
		begin
		 dvr.seq_item_port.connect(sqr.seq_item_export);
		end
	endfunction

endclass
