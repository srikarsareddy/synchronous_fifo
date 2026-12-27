class fifo_monitor;
  virtual fifo_if #(W).monitor vif;
  tx_box score, coverage;
  function new(virtual fifo_if #(W).monitor vif,tx_box score,coverage);
    this.vif=vif;
    this.score=score;
    this.coverage=coverage;
  endfunction
  task run(int n);
    for(int i=1;i<=n;i++) begin
      fifo_transaction t=new;
      @(posedge vif.clk);
      t.id=vif.test_id;
      t.cycle=i;
      t.stamp=$time;
      {t.rst_n,t.we,t.re,t.pre_full,t.pre_empty}=
        {vif.rst_n,vif.wr_en,vif.rd_en,vif.full,vif.empty};
      t.observed_din=vif.din;
      t.pre_dout=vif.dout;
      #1ps;
      {t.full,t.empty,t.dout}={vif.full,vif.empty,vif.dout};
      score.put(t);
      coverage.put(t.clone());
    end
  endtask
endclass
