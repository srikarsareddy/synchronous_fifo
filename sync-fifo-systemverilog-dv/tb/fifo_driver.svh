class fifo_driver;
  virtual fifo_if #(W).driver vif;
  tx_box inbox;
  function new(virtual fifo_if #(W).driver vif,tx_box inbox);
    this.vif=vif;
    this.inbox=inbox;
  endfunction
  task run(int n);
    repeat(n) begin
      fifo_transaction t;
      inbox.get(t);
      vif.rst_n=t.rst_n;
      vif.wr_en=t.wr_en;
      vif.rd_en=t.rd_en;
      vif.din=t.din;
      vif.test_id=t.id;
      @(negedge vif.clk);
    end
    vif.wr_en=0;
    vif.rd_en=0;
    vif.rst_n=1;
    vif.din='0;
  endtask
endclass
