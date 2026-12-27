class fifo_transaction;
  rand bit wr_en, rd_en;
  rand bit [W-1:0] din;
  rand op_t op;
  int weights[4]='{10,35,35,20}; // indexed by op encoding
  constraint requests {
    {wr_en,rd_en} == op;
    op dist {IDLE := weights[0], READ := weights[1],
             WRITE := weights[2], SIMULTANEOUS := weights[3]};
    solve op before wr_en,rd_en;
  }
  logic rst_n=1, we, re, pre_full, pre_empty, full, empty;
  word_t observed_din, pre_dout, dout;
  int cycle;
  time stamp;
  string id;
  function new(string id="");
    this.id=id;
  endfunction
  function fifo_transaction clone();
    fifo_transaction snapshot=new this;
    return snapshot;
  endfunction
  function string convert2string();
    return $sformatf("rst=%b wr=%b rd=%b din=%h pre(full,empty,dout)=%b%b/%h",
      rst_n,we,re,observed_din,pre_full,pre_empty,pre_dout);
  endfunction
endclass
