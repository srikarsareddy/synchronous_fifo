`timescale 1ns/1ps
`ifndef FIFO_W
`define FIFO_W 8
`endif
`ifndef FIFO_D
`define FIFO_D 16
`endif
package fifo_pkg;
  parameter int W=`FIFO_W, D=`FIFO_D;
  typedef logic [W-1:0] word_t;
  typedef enum bit [1:0] {IDLE=0, READ=1, WRITE=2, SIMULTANEOUS=3} op_t;
  `include "fifo_transaction.svh"
  typedef mailbox #(fifo_transaction) tx_box;
  `include "fifo_generator.svh"
  `include "fifo_driver.svh"
  `include "fifo_monitor.svh"
  `include "fifo_reference_model.svh"
  `include "fifo_scoreboard.svh"
  `include "fifo_coverage.svh"
  `include "fifo_test.svh"
  `include "fifo_environment.svh"
endpackage
