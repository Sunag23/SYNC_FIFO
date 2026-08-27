`include "define.svh"


class fifo_wr_coverage extends uvm_subscriber #(seq_item);
	`uvm_component_utils(fifo_wr_coverage)

	covergroup cg_wr;
		option.per_instance = 1;

		cp_rst: coverpoint t.rst {
			bins rst_deasserted = {1'b0};
			bins rst_asserted   = {1'b1};
		}

		cp_wr: coverpoint {t.wr_cs, t.wr_en} {
			bins wr_idle    = {2'b00};
			bins wr_qual    = {2'b11};
			bins wr_cs_only = {2'b10};
			bins wr_en_only = {2'b01};
		}

		cp_data_in: coverpoint t.data_in {
			bins min    = {0};
			bins max    = {(1 << `DATA_WIDTH) - 1};
			bins mid[8] = {[1 : (1 << `DATA_WIDTH) - 2]};
		}
	endgroup

	seq_item t;

	function new(string name = "fifo_wr_coverage", uvm_component parent = null);
		super.new(name, parent);
		cg_wr = new();
	endfunction

	
	function void write(seq_item xn);
		t = xn;
		cg_wr.sample();
	endfunction

	function void report_phase(uvm_phase phase);
		super.report_phase(phase);
		`uvm_info(get_type_name(), $sformatf("Write-side coverage: %0.2f%%", cg_wr.get_coverage()), UVM_NONE)
	endfunction

endclass


class fifo_rd_coverage extends uvm_subscriber #(seq_item);
	`uvm_component_utils(fifo_rd_coverage)

	covergroup cg_rd;
		option.per_instance = 1;

		cp_rd: coverpoint {t.rd_cs, t.rd_en} {
			bins rd_idle    = {2'b00};
			bins rd_qual    = {2'b11};
			bins rd_cs_only = {2'b10};
			bins rd_en_only = {2'b01};
		}

		cp_full:  coverpoint t.full;
		cp_empty: coverpoint t.empty;

		cp_full_transitions: coverpoint t.full {
			bins goes_full      = (1'b0 => 1'b1);
			bins leaves_full    = (1'b1 => 1'b0);
			bins stays_full     = (1'b1 => 1'b1);
			bins stays_not_full = (1'b0 => 1'b0);
		}

		cp_empty_transitions: coverpoint t.empty {
			bins goes_empty      = (1'b0 => 1'b1);
			bins leaves_empty    = (1'b1 => 1'b0);
			bins stays_empty     = (1'b1 => 1'b1);
			bins stays_not_empty = (1'b0 => 1'b0);
		}

		cp_data_out: coverpoint t.data_out {
			bins min    = {0};
			bins max    = {(1 << `DATA_WIDTH) - 1};
			bins mid[8] = {[1 : (1 << `DATA_WIDTH) - 2]};
		}
	endgroup

	seq_item t;

	function new(string name = "fifo_rd_coverage", uvm_component parent = null);
		super.new(name, parent);
		cg_rd = new();
	endfunction

	function void write(seq_item xn);
		t = xn;
		cg_rd.sample();
	endfunction

	function void report_phase(uvm_phase phase);
		super.report_phase(phase);
		`uvm_info(get_type_name(), $sformatf("Read-side coverage: %0.2f%%", cg_rd.get_coverage()), UVM_NONE)
	endfunction

endclass


`uvm_analysis_imp_decl(_wr)
`uvm_analysis_imp_decl(_rd)

class fifo_cross_coverage extends uvm_component;
	`uvm_component_utils(fifo_cross_coverage)

	uvm_analysis_imp_wr #(seq_item, fifo_cross_coverage) wr_imp;
	uvm_analysis_imp_rd #(seq_item, fifo_cross_coverage) rd_imp;

	seq_item cur_wr;
	seq_item cur_rd;

	covergroup cg_cross;
		option.per_instance = 1;

		cp_wr:    coverpoint {cur_wr.wr_cs, cur_wr.wr_en} {
			bins wr_qual = {2'b11};
			bins other   = default;
		}
		cp_rd:    coverpoint {cur_rd.rd_cs, cur_rd.rd_en} {
			bins rd_qual = {2'b11};
			bins other   = default;
		}
		cp_full:  coverpoint cur_rd.full;
		cp_empty: coverpoint cur_rd.empty;

		cross_wr_vs_full: cross cp_wr, cp_full {
			bins blocked_write = binsof(cp_wr.wr_qual) && binsof(cp_full) intersect {1'b1};
			bins normal_write  = binsof(cp_wr.wr_qual) && binsof(cp_full) intersect {1'b0};
			ignore_bins others = !binsof(cp_wr.wr_qual);
		}

		cross_rd_vs_empty: cross cp_rd, cp_empty {
			bins blocked_read = binsof(cp_rd.rd_qual) && binsof(cp_empty) intersect {1'b1};
			bins normal_read  = binsof(cp_rd.rd_qual) && binsof(cp_empty) intersect {1'b0};
			ignore_bins others = !binsof(cp_rd.rd_qual);
		}

		cross_simultaneous_rw: cross cp_wr, cp_rd {
			bins simul_rw = binsof(cp_wr.wr_qual) && binsof(cp_rd.rd_qual);
		}
	endgroup

	function new(string name = "fifo_cross_coverage", uvm_component parent = null);
		super.new(name, parent);
		cg_cross = new();
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		wr_imp = new("wr_imp", this);
		rd_imp = new("rd_imp", this);
	endfunction

	function void write_wr(seq_item t);
		cur_wr = t;
		try_sample();
	endfunction

	function void write_rd(seq_item t);
		cur_rd = t;
		try_sample();
	endfunction

	function void try_sample();
		if (cur_wr != null && cur_rd != null)
			cg_cross.sample();
	endfunction

	function void report_phase(uvm_phase phase);
		super.report_phase(phase);
		`uvm_info(get_type_name(), $sformatf("Cross coverage: %0.2f%%", cg_cross.get_coverage()), UVM_NONE)
	endfunction

endclass
