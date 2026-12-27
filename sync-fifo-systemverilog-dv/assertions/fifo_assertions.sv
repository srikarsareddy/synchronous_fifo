`timescale 1ns/1ps
module fifo_assertions #(parameter int W=8,D=16,A=$clog2(D),C=$clog2(longint'(D)+1))(
  input logic clk,rst_n,wr_en,rd_en,full,empty,wr_accept,rd_accept,
  input logic [A-1:0] wr_ptr,rd_ptr,
  input logic [C-1:0] count,
  input logic [W-1:0] dout,head_data
);
  localparam logic [A-1:0] LAST=A'(D-1);
  bit initialized;
  int failures, sampled_edges, reset_witnesses;
  always @(posedge clk) begin
    sampled_edges++;
    if (!rst_n) initialized<=1;
  end
  function automatic logic [A-1:0] advance(logic [A-1:0] p);
    return p==LAST ? '0 : p+1'b1;
  endfunction
  function automatic void fail(string id);
    failures++;
    $error("ASSERT %s time=%0t count=%0d wr_ptr=%0d rd_ptr=%0d",id,$time,count,wr_ptr,rd_ptr);
  endfunction
  default clocking cb @(posedge clk); endclocking
  // Reset establishes empty, non-full state
  A01: assert property (!rst_n |=> empty && !full) else fail("A01");
  // Reset clears write pointer
  A02: assert property (!rst_n |=> wr_ptr=='0) else fail("A02");
  // Reset clears read pointer
  A03: assert property (!rst_n |=> rd_ptr=='0) else fail("A03");
  // Reset clears occupancy
  A04: assert property (!rst_n |=> count=='0) else fail("A04");
  // Reset clears registered output
  A05: assert property (!rst_n |=> dout=='0) else fail("A05");
  // Mutually exclusive flags
  A06: assert property (initialized |-> !(empty && full)) else fail("A06");
  // Bound occupancy
  A07: assert property (initialized |-> count<=C'(D)) else fail("A07");
  // Empty decode
  A08: assert property (initialized |-> empty==(count=='0)) else fail("A08");
  // Full decode
  A09: assert property (initialized |-> full==(count==C'(D))) else fail("A09");
  // Advance accepted writer
  A10: assert property (wr_accept |=> wr_ptr==advance($past(wr_ptr))) else fail("A10");
  // Advance accepted reader
  A11: assert property (rd_accept |=> rd_ptr==advance($past(rd_ptr))) else fail("A11");
  // Hold inactive writer
  A12: assert property (rst_n && !wr_accept |=> $stable(wr_ptr)) else fail("A12");
  // Hold inactive reader
  A13: assert property (rst_n && !rd_accept |=> $stable(rd_ptr)) else fail("A13");
  // Increment count
  A14: assert property (wr_accept && !rd_accept |=> count==$past(count)+1'b1) else fail("A14");
  // Decrement count
  A15: assert property (rd_accept && !wr_accept |=> count==$past(count)-1'b1) else fail("A15");
  // Both accepted preserve count
  A16: assert property (wr_accept && rd_accept |=> $stable(count)) else fail("A16");
  // Idle holds registers
  A17: assert property (rst_n && !wr_en && !rd_en |=> $stable({wr_ptr,rd_ptr,count,dout})) else fail("A17");
  // Write wraps at last address
  A18: assert property (wr_accept && wr_ptr==LAST |=> wr_ptr=='0) else fail("A18");
  // Read wraps at last address
  A19: assert property (rd_accept && rd_ptr==LAST |=> rd_ptr=='0) else fail("A19");
  // Hold output without read
  A20: assert property (rst_n && !rd_accept |=> $stable(dout)) else fail("A20");
  // Full boundary reads only
  A21: assert property (rst_n && full && wr_en && rd_en |-> rd_accept && !wr_accept) else fail("A21");
  // Empty boundary writes only
  A22: assert property (rst_n && empty && wr_en && rd_en |-> wr_accept && !rd_accept) else fail("A22");
  // Legal pointer addresses
  A23: assert property (initialized |-> wr_ptr<=LAST && rd_ptr<=LAST) else fail("A23");
  // Known controls and state
  A24: assert property (initialized |-> !$isunknown({rst_n,wr_en,rd_en,full,empty,wr_accept,rd_accept,count,wr_ptr,rd_ptr})) else fail("A24");
  // Registered read returns selected pre-edge word
  A25: assert property (rd_accept |=> dout==$past(head_data)) else fail("A25");
  C_reset_release: cover property ($rose(rst_n));
  C_reset_checked: cover property (!rst_n ##1 empty && !full) reset_witnesses++;
  C_fill: cover property (wr_accept ##1 $rose(full));
  C_drain: cover property (rd_accept ##1 $fell(full));
  C_write_wrap: cover property (wr_accept && wr_ptr==LAST);
  C_read_wrap: cover property (rd_accept && rd_ptr==LAST);
  C_overlap: cover property (wr_accept && rd_accept);
  C_wait: cover property (disable iff (!rst_n)
    $fell(empty) ##0 (rst_n throughout first_match(1'b1 ##[0:8] rd_accept)));
endmodule
