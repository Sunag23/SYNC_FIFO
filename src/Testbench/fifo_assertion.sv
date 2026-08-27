module fifo_assertions #(
	parameter DATA_WIDTH = 8,
	parameter ADDR_WIDTH = 8,
	parameter RAM_DEPTH  = (1 << ADDR_WIDTH)
) (
	input logic                    clk,
	input logic                    rst,
	input logic                    wr_cs,
	input logic                    wr_en,
	input logic                    rd_cs,
	input logic                    rd_en,
	input logic [DATA_WIDTH-1:0]   data_in,
	input logic [DATA_WIDTH-1:0]   data_out,
	input logic                    full,
	input logic                    empty,
	input logic [ADDR_WIDTH:0]     status_cnt
);

	property p1;
		@(posedge clk) disable iff (rst)
		full == (status_cnt == RAM_DEPTH);
	endproperty
	a1: assert property (p1)
		else $error("[ASSERT] full flag mismatch: status_cnt=%0d full=%0d", status_cnt, full);

	property p2;
		@(posedge clk) disable iff (rst)
		empty == (status_cnt == 0);
	endproperty
	a2: assert property (p2)
		else $error("[ASSERT] empty flag mismatch: status_cnt=%0d empty=%0d", status_cnt, empty);

	property p3;
		@(posedge clk) disable iff (rst)
		!(full && empty);
	endproperty
	a3: assert property (p3)
		else $error("[ASSERT] full and empty asserted simultaneously");

	property p4;
		@(posedge clk)
		rst |-> (status_cnt == 0);
	endproperty
	a4: assert property (p4)
		else $error("[ASSERT] status_cnt not cleared on reset");

	property p5;
		@(posedge clk)
		rst |-> empty;
	endproperty
	a5: assert property (p5)
		else $error("[ASSERT] empty not asserted on reset");

	property p6;
		@(posedge clk)
		rst |-> !full;
	endproperty
	a6: assert property (p6)
		else $error("[ASSERT] full incorrectly asserted on reset");

	property p7;
		@(posedge clk)
		rst |-> (data_out == '0);
	endproperty
	a7: assert property (p7)
		else $error("[ASSERT] data_out not cleared on reset");

	property p8;
		@(posedge clk) disable iff (rst)
		(rd_cs && rd_en && empty) |=> (data_out == $past(data_out));
	endproperty
	a8: assert property (p8)
		else $error("[ASSERT] data_out changed on read-while-empty (stale data risk)");

	property p9;
		@(posedge clk) disable iff (rst)
		(wr_cs && wr_en && !full && !(rd_cs && rd_en && !empty))
		|=> (status_cnt == $past(status_cnt) + 1);
	endproperty
	a9: assert property (p9)
		else $error("[ASSERT] status_cnt did not increment on qualified write");

	property p10;
		@(posedge clk) disable iff (rst)
		(rd_cs && rd_en && !empty && !(wr_cs && wr_en && !full))
		|=> (status_cnt == $past(status_cnt) - 1);
	endproperty
	a10: assert property (p10)
		else $error("[ASSERT] status_cnt did not decrement on qualified read");

	property p11;
		@(posedge clk) disable iff (rst)
		(wr_cs && wr_en && !full && rd_cs && rd_en && !empty)
		|=> (status_cnt == $past(status_cnt));
	endproperty
	a11: assert property (p11)
		else $error("[ASSERT] status_cnt changed on simultaneous qualified read+write");

	property p12;
		@(posedge clk) disable iff (rst)
		status_cnt <= RAM_DEPTH;
	endproperty
	a12: assert property (p12)
		else $error("[ASSERT] status_cnt exceeded RAM_DEPTH: %0d", status_cnt);

endmodule
