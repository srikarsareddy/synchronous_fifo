`timescale 1ns/1ps
interface fifo_if #(parameter int W=8)(input logic clk);
  logic rst_n, wr_en, rd_en, full, empty;
  logic [W-1:0] din, dout;
  string test_id;
  modport dut(input clk,rst_n,wr_en,rd_en,din, output dout,full,empty);
  modport driver(input clk, output rst_n,wr_en,rd_en,din,test_id);
  modport monitor(input clk,rst_n,wr_en,rd_en,din,dout,full,empty,test_id);
endinterface
