`include "define.svh"
interface fifo_if (input bit clk);
  logic reset;
  logic wr_en;
  logic rd_en;
  logic full;
  logic empty;
  logic wr_cs;
  logic rd_cs;
  logic [`DATA_WIDTH-1:0] data_in;
  logic [`DATA_WIDTH-1:0] data_out;

  clocking drv_cb @(posedge clk);
    default input #1step output #1;
     input reset;
    output wr_en;
    output rd_en;
    output data_in;
    output wr_cs;
    output rd_cs;
    input  full, empty;
  endclocking

  clocking mon_cb @(posedge clk);
    default input #1step output #1;
    input reset;
    input wr_en, rd_en;
    input full, empty;
    input data_in;
    input data_out;
    input wr_cs, rd_cs;
  endclocking

  clocking out_mon_cb @(posedge clk);
    default input #1step output #1;
    input reset;
    input wr_en, rd_en;
    input full, empty;
    input data_in;
    input data_out;
    input wr_cs, rd_cs;
  endclocking
endinterface
