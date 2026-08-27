`include "define.svh"

class scoreboard extends uvm_scoreboard;
	`uvm_component_utils(scoreboard)

	
	uvm_tlm_analysis_fifo #(seq_item) inp_mon_fifo;
	uvm_tlm_analysis_fifo #(seq_item) out_mon_fifo;

	seq_item inp_mon_xn;
	seq_item out_mon_xn;

	
	bit [`DATA_WIDTH-1:0] mem_q[$];

	bit                   pend_dout_valid_q[$];
	bit                   exp_full_q[$];
	bit                   exp_empty_q[$];

	
	int unsigned exp_status_cnt;

	
	bit [`DATA_WIDTH-1:0] last_exp_dout;

	localparam int RAM_DEPTH   = (1 << `ADDR_WIDTH);
	localparam int DELAY_DEPTH = 1;   

	int pass_count = 0;
	int fail_count = 0;
	int file_handle;

	function new(string name="fifo_scoreboard", uvm_component parent=null);
		super.new(name,parent);
		inp_mon_fifo = new("inp_mon_fifo", this);
		out_mon_fifo = new("out_mon_fifo", this);
	endfunction

	
	function void seed_queues();
		repeat (DELAY_DEPTH) begin
			exp_full_q.push_back(1'b0);
			exp_empty_q.push_back(1'b1);
			pend_dout_q.push_back('0);
			pend_dout_valid_q.push_back(1'b0);
		end
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		file_handle = $fopen("fifo_reports.txt", "w");
		if (file_handle == 0) begin
			`uvm_fatal(get_type_name(), "Failed to open fifo_reports.txt for writing!")
		end

		exp_status_cnt = 0;
		last_exp_dout  = '0;
		seed_queues();

		$fdisplay(file_handle, "==============================================================================================");
		$fdisplay(file_handle, "                                   FIFO TRANSACTION REPORT                                    ");
		$fdisplay(file_handle, "==============================================================================================");
		$fdisplay(file_handle, " TIME      | STATUS |	WR_EN	|	WR_CS	|	RD_EN	|	RD_CS	|	DATA_IN	|	DATA_OUT(EXP/ACT)	|	FULL(EXP/ACT)	|	EMPTY(EXP/ACT)");
		$fdisplay(file_handle, "----------------------------------------------------------------------------------------------");
	endfunction

	task run_phase(uvm_phase phase);
		forever begin
			
			fork
				inp_mon_fifo.get(inp_mon_xn);
				out_mon_fifo.get(out_mon_xn);
			join

			
			check_data(inp_mon_xn, out_mon_xn);
			ref_model(inp_mon_xn, out_mon_xn);
		end
	endtask

	
	task ref_model(seq_item wr_xn, seq_item rd_xn);
		bit exp_full, exp_empty;
		bit wr_valid, rd_valid;
		bit [`DATA_WIDTH-1:0] rd_data;

		if (wr_xn.rst || rd_xn.rst) begin
			
			mem_q.delete();
			exp_status_cnt = 0;
			last_exp_dout  = '0;
			exp_full_q.push_back(1'b0);
			exp_empty_q.push_back(1'b1);
			pend_dout_q.push_back('0);
			pend_dout_valid_q.push_back(1'b0);
			return;
		end

		exp_full  = (exp_status_cnt == RAM_DEPTH);
		exp_empty = (exp_status_cnt == 0);

		
		wr_valid = wr_xn.wr_cs && wr_xn.wr_en && !exp_full;
		rd_valid = rd_xn.rd_cs && rd_xn.rd_en && !exp_empty;

		if (wr_valid)
			mem_q.push_back(wr_xn.data_in);

		if (rd_valid) begin
			rd_data = mem_q.pop_front();
			pend_dout_q.push_back(rd_data);
			pend_dout_valid_q.push_back(1'b1);
		end
		else begin
			
			pend_dout_q.push_back('0);
			pend_dout_valid_q.push_back(1'b0);
		end

		
		if (rd_valid && !wr_valid)
			exp_status_cnt = exp_status_cnt - 1;
		else if (wr_valid && !rd_valid)
			exp_status_cnt = exp_status_cnt + 1;

		exp_full_q.push_back(exp_status_cnt == RAM_DEPTH);
		exp_empty_q.push_back(exp_status_cnt == 0);
	endtask

	
	task check_data(seq_item wr_xn, seq_item rd_xn);
		bit exp_full, exp_empty;
		bit [`DATA_WIDTH-1:0] exp_dout;
		bit data_check_valid;
		bit have_exp;
		string status;
		bit match;

		exp_full  = 1'b0;
		exp_empty = 1'b1;
		exp_dout  = '0;
		data_check_valid = 0;
		have_exp = 0;

		if (exp_full_q.size() > 0) begin
			exp_full         = exp_full_q.pop_front();
			exp_empty        = exp_empty_q.pop_front();
			exp_dout         = pend_dout_q.pop_front();
			data_check_valid = pend_dout_valid_q.pop_front();
			have_exp = 1;
		end

		
		if (wr_xn.rst || rd_xn.rst) begin
			$fdisplay(file_handle,
			          "%t | %s |	%b	 |	%b	|	%b	|	%b	|	%d	|	%8d/%8d	|	%b/%b	|	%b/%b",
			          $time, "[RESET]",
			          wr_xn.wr_en, wr_xn.wr_cs, rd_xn.rd_en, rd_xn.rd_cs,
			          wr_xn.data_in,
			          0, rd_xn.data_out,
			          1'b0, rd_xn.full,
			          1'b1, rd_xn.empty);
			return;
		end

		
		if (!have_exp) return;

		if (data_check_valid)
			last_exp_dout = exp_dout;

		
		match = (rd_xn.full  === exp_full)  &&
		        (rd_xn.empty === exp_empty) &&
		        (!data_check_valid || (rd_xn.data_out === exp_dout));

		if (!match) begin
			status = "[FAIL]";
			fail_count++;
			`uvm_error("SCB_FAIL", $sformatf("Mismatch at Time: %0t | wr_en:%0b wr_cs:%0b rd_en:%0b rd_cs:%0b", $time, wr_xn.wr_en, wr_xn.wr_cs, rd_xn.rd_en, rd_xn.rd_cs))
		end
		else begin
			status = "[PASS]";
			pass_count++;
			`uvm_info("SCB_PASS", $sformatf("Time: %0t", $time), UVM_LOW)
		end

		$fdisplay(file_handle,
		          "%t | %s |	%b	 |	%b	|	%b	|	%b	|	%d	|	%8d/%8d	|	%b/%b	|	%b/%b",
		          $time, status,
		          wr_xn.wr_en, wr_xn.wr_cs, rd_xn.rd_en, rd_xn.rd_cs,
		          wr_xn.data_in,
		          (data_check_valid ? exp_dout : last_exp_dout), rd_xn.data_out,
		          exp_full, rd_xn.full,
		          exp_empty, rd_xn.empty);
	endtask

	function void report_phase(uvm_phase phase);
		super.report_phase(phase);

		`uvm_info(get_type_name(), $sformatf("Total Passed : %0d", pass_count), UVM_NONE)
		`uvm_info(get_type_name(), $sformatf("Total Failed : %0d", fail_count), UVM_NONE)

		$fdisplay(file_handle, "==============================================================================================");
		$fdisplay(file_handle, "                                   FIFO SCOREBOARD FINAL REPORT                               ");
		$fdisplay(file_handle, "==============================================================================================");
		$fdisplay(file_handle, " Total Passed : %0d", pass_count);
		$fdisplay(file_handle, " Total Failed : %0d", fail_count);
		$fdisplay(file_handle, "==============================================================================================");

		$fclose(file_handle);
	endfunction

endclass
