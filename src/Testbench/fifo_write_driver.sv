`include "define.svh"

class write_driver extends uvm_driver#(seq_item);
	`uvm_component_utils(write_driver)

	virtual fifo_if vif;
	seq_item trans;
	fifo_config_db cnfg_h;

	function new(string name="write_driver",uvm_component parent);
		super.new(name,parent);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		if(!uvm_config_db#(fifo_config_db)::get(this,"","fifo_config_db",cnfg_h))
			`uvm_fatal(get_type_name(),"virtual interface must be set for ");
	endfunction

	function void connect_phase(uvm_phase phase);
	super.connect_phase(phase);
 	vif=cnfg_h.vif;
 	endfunction

	task reset();
	@(vif.drv_cb);
	vif.drv_cb.wr_en<=0;
	vif.drv_cb.wr_cs<=0;
	endtask


	virtual task run_phase(uvm_phase phase);
	reset();
	forever begin
		
		seq_item_port.get_next_item(trans);
		drive();
		seq_item_port.item_done();
	end
	endtask

	virtual task drive();
	@(vif.drv_cb);
	vif.drv_cb.wr_cs<=trans.wr_cs;
	vif.drv_cb.wr_en<=trans.wr_en;

	if(trans.wr_en) begin
		vif.drv_cb.data_in<=trans.data_in;
	end
	endtask
endclass

