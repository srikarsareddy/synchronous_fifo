`timescale 1ns/1ps
module sync_fifo #(
  parameter int DATA_WIDTH = 8, FIFO_DEPTH = 16,
  localparam int ADDR_WIDTH = FIFO_DEPTH >= 2 ? $clog2(FIFO_DEPTH) : 1,
  localparam int COUNT_WIDTH = FIFO_DEPTH >= 2 ? $clog2(longint'(FIFO_DEPTH)+1) : 1
)(
  input logic clk, rst_n, wr_en, rd_en,
  input logic [DATA_WIDTH-1:0] din,
  output logic [DATA_WIDTH-1:0] dout,
  output logic full, empty
);
  if (FIFO_DEPTH < 2 || DATA_WIDTH < 1) begin : invalid_parameters
    initial $fatal(1,"FIFO_DEPTH >= 2 and DATA_WIDTH >= 1 required");
  end
  logic [DATA_WIDTH-1:0] mem [0:FIFO_DEPTH-1];
  logic [ADDR_WIDTH-1:0] wr_ptr, rd_ptr;
  logic [COUNT_WIDTH-1:0] count;
  localparam logic [ADDR_WIDTH-1:0] LAST = ADDR_WIDTH'(FIFO_DEPTH-1);
  assign full = count == COUNT_WIDTH'(FIFO_DEPTH);
  assign empty = count == '0;
  wire wr_accept = rst_n && wr_en && !full;
  wire rd_accept = rst_n && rd_en && !empty;

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      wr_ptr <= '0;
      rd_ptr <= '0;
      count <= '0;
      dout <= '0;
    end else begin
      if (wr_accept) begin
        mem[wr_ptr] <= din;
        wr_ptr <= wr_ptr == LAST ? '0 : wr_ptr + 1'b1;
      end
      if (rd_accept) begin
        dout <= mem[rd_ptr];
        rd_ptr <= rd_ptr == LAST ? '0 : rd_ptr + 1'b1;
      end
      case ({wr_accept,rd_accept})
        2'b10: count <= count + 1'b1;
        2'b01: count <= count - 1'b1;
        default: count <= count;
      endcase
    end
  end
endmodule
