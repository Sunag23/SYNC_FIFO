class env extends uvm_env;
    `uvm_component_utils(env)

    write_agent agnt_h;
    read_agent agnt;
    scoreboard scr;
    fifo_wr_coverage sub; 
    fifo_virtual_sequencer v_seqr; 
    function new(string name = "env", uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        
        agnt_h = write_agent::type_id::create("agnt_h", this);
        agnt   = read_agent::type_id::create("agnt", this);
        scr    = scoreboard::type_id::create("scr", this);
        
        
        v_seqr = fifo_virtual_sequencer::type_id::create("v_seqr", this);
        
        
        sub = fifo_wr_coverage::type_id::create("sub", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        
        
        agnt_h.mnr_h.item_collected_port.connect(scr.inp_mon_fifo.analysis_export);
        agnt.mnr.out_monitor_port.connect(scr.out_mon_fifo.analysis_export);
        
        
       agnt_h.mnr_h.item_collected_port.connect(sub.analysis_export);
        
        
        if (agnt_h.cnfg_h.write_agent_is_active == UVM_ACTIVE) begin
            v_seqr.seq_w = agnt_h.sqr_h;
        end
        
        if (agnt.cnfg_h.read_agent_is_active == UVM_ACTIVE) begin
            v_seqr.seq_r = agnt.sqr;
        end
    endfunction
endclass
