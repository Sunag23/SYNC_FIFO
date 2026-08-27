class fifo_config_db extends uvm_object;

	`uvm_object_utils(fifo_config_db)

	virtual fifo_if vif;

	function new(string name="uvm_config_db");
		super.new(name);
	endfunction

	uvm_active_passive_enum write_agent_is_active=UVM_ACTIVE;
	uvm_active_passive_enum read_agent_is_active=UVM_ACTIVE;

endclass
