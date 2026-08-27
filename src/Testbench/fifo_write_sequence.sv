
class write_sequence extends uvm_sequence#(seq_item);
	`uvm_object_utils(write_sequence)
	function new(string name="write_sequence");
		super.new(name);
	endfunction
	task body();
		seq_item req;
		repeat(300) begin
			req = seq_item::type_id::create("req");
			start_item(req);
			assert(req.randomize() with {
				wr_cs == 1;
				wr_en == 1;
				rd_cs == 0;
				rd_en == 0;
			});
			finish_item(req);
		end
	endtask
endclass


class write_sequence_idle extends uvm_sequence#(seq_item);
	`uvm_object_utils(write_sequence_idle)
	function new(string name="write_sequence_idle");
		super.new(name);
	endfunction
	task body();
		seq_item req;
		repeat(300) begin
			req = seq_item::type_id::create("req");
			start_item(req);
			assert(req.randomize() with {
				wr_cs == 0;
				wr_en == 0;
				rd_cs == 1;
				rd_en == 1;
			});
			finish_item(req);
		end
	endtask
endclass



class write_sequence_en_only extends uvm_sequence#(seq_item);
	`uvm_object_utils(write_sequence_en_only)
	function new(string name="write_sequence_en_only");
		super.new(name);
	endfunction
	task body();
		seq_item req;
		repeat(5) begin
			req = seq_item::type_id::create("req");
			start_item(req);
			assert(req.randomize() with {
				wr_en == 1;
				wr_cs == 0;
				rd_cs == 0;
				rd_en == 0;
			});
			finish_item(req);
		end
	endtask
endclass


class write_sequence_cs_only extends uvm_sequence#(seq_item);
	`uvm_object_utils(write_sequence_cs_only)
	function new(string name="write_sequence_cs_only");
		super.new(name);
	endfunction
	task body();
		seq_item req;
		repeat(5) begin
			req = seq_item::type_id::create("req");
			start_item(req);
			assert(req.randomize() with {
				wr_cs == 1;
				wr_en == 0;
				rd_cs == 0;
				rd_en == 0;
			});
			finish_item(req);
		end
	endtask
endclass



class write_sequence_data_max extends uvm_sequence#(seq_item);
	`uvm_object_utils(write_sequence_data_max)
	function new(string name="write_sequence_data_max");
		super.new(name);
	endfunction
	task body();
		seq_item req;
		repeat(5) begin
			req = seq_item::type_id::create("req");
			start_item(req);
			assert(req.randomize() with {
				wr_cs   == 1;
				wr_en   == 1;
				rd_cs   == 0;
				rd_en   == 0;
				data_in == '1;   
			});
			finish_item(req);
		end
	endtask
endclass
