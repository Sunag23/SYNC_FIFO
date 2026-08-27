`include "define.svh"

class read_driver extends uvm_driver#(seq_item);
    `uvm_component_utils(read_driver)

    virtual fifo_if vif;
    seq_item trans;
    fifo_config_db cnfg_h;

    function new(string name="read_driver",uvm_component parent);
        super.new(name,parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(fifo_config_db)::get(this,"","fifo_config_db",cnfg_h))
            `uvm_fatal("NO_VIF",{"virtual interface must be set for :",get_full_name(),"vif"});
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        vif = cnfg_h.vif;
    endfunction

	task reset();
	@(vif.drv_cb);
	vif.drv_cb.rd_en<=0;
	vif.drv_cb.rd_cs<=0;
	vif.drv_cb.data_in<=0;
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
	    
	    vif.drv_cb.rd_cs <= trans.rd_cs;
	        vif.drv_cb.rd_en <= trans.rd_en; 
	    
	
	endtask
endclass
