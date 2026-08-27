module top;
	import uvm_pkg::*;
	import fifo_test_pkg::*;

	bit clk;
	always #5 clk = ~clk;

	fifo_if vif (.clk(clk));

	syn_fifo #(
		.DATA_WIDTH(`DATA_WIDTH),
		.ADDR_WIDTH(`ADDR_WIDTH)
	) dut (
		.clk       (clk),
		.rst       (vif.reset),
		.wr_en     (vif.wr_en),
		.rd_en     (vif.rd_en),
		.wr_cs     (vif.wr_cs),
		.rd_cs     (vif.rd_cs),
		.data_in   (vif.data_in),
		.data_out  (vif.data_out),
		.full      (vif.full),
		.empty     (vif.empty)
	);

	
	bind syn_fifo fifo_assertions #(
		.DATA_WIDTH(DATA_WIDTH),
		.ADDR_WIDTH(ADDR_WIDTH),
		.RAM_DEPTH(RAM_DEPTH)
	)fifo_assert_inst(
		.clk        (clk),
		.rst        (rst),
		.wr_cs      (wr_cs),
		.wr_en      (wr_en),
		.rd_cs      (rd_cs),
		.rd_en      (rd_en),
		.data_in    (data_in),
		.data_out   (data_out),
		.full       (full),
		.empty      (empty),
		.status_cnt (status_cnt)   
	);

	initial begin
		vif.reset = 0;
		repeat (2) @(posedge clk);
		vif.reset = 1;
		repeat (2) @(posedge clk);
		vif.reset = 0;
	end

	initial begin
		fifo_config_db cnfg_h;
		cnfg_h = new();
		cnfg_h.vif = vif;
		uvm_config_db#(fifo_config_db)::set(null, "*", "fifo_config_db", cnfg_h);
		run_test("test1");
	end

endmodule
