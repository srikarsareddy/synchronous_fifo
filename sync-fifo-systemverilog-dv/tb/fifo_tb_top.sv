`timescale 1ns/1ps
module fifo_tb_top;
  import fifo_pkg::*;
  bit clk;
  always #5ns clk=~clk;
  fifo_if #(W) bus(clk);
  sync_fifo #(.DATA_WIDTH(W),.FIFO_DEPTH(D)) dut(.clk(clk),.rst_n(bus.rst_n),
    .wr_en(bus.wr_en),.rd_en(bus.rd_en),.din(bus.din),.dout(bus.dout),
    .full(bus.full),.empty(bus.empty));
  fifo_environment env;
  int scoreboard_errors;
  // Mirror class state into a static object supported by waveform viewers.
  always @(negedge clk) if(env!=null) scoreboard_errors=env.sb.errors;
  initial begin
    string id,profile;
    int n,seed;
    bit passed;
    if(!$value$plusargs("TEST=%s",id)) id="TC03";
    if(!$value$plusargs("PROFILE=%s",profile)) profile="balanced";
    if(!$value$plusargs("NUM_TXNS=%d",n)) n=1000;
    if(!$value$plusargs("SEED=%d",seed)) seed=1;
    if(n<1) $fatal(1,"NUM_TXNS must be positive");
    if($test$plusargs("VCD")) begin
      $dumpfile("fifo.vcd");
      $dumpvars(0,dut,scoreboard_errors);
    end
    env=new(bus,seed);
    env.run(id,n,profile);
    // One extra sampling edge resolves final non-overlapping SVA obligations.
    @(posedge clk);
    #1ps;
    passed=env.gen.generated>0 && env.sb.cycles==env.gen.generated &&
      env.cov.samples==env.sb.cycles && env.sb.resets>0 && env.sb.errors==0 &&
      env.sb.model.q.size()==0 && dut.checks.failures==0 &&
      dut.checks.sampled_edges==env.sb.cycles+1 && dut.checks.reset_witnesses>0;
    $display("RESULT test=%s seed=%0d depth=%0d width=%0d generated=%0d cycles=%0d writes=%0d reads=%0d rejected_writes=%0d rejected_reads=%0d both=%0d data_checks=%0d flag_checks=%0d resets=%0d mismatches=%0d assertions=%0d functional_pct=%0.3f status=%s",
      id,seed,D,W,env.gen.generated,env.sb.cycles,env.sb.writes,env.sb.reads,
      env.sb.overflow,env.sb.underflow,env.sb.both,env.sb.data_checks,env.sb.flag_checks,
      env.sb.resets,env.sb.errors,dut.checks.failures,env.cov.cg.get_inst_coverage(),
      passed ? "PASSED" : "FAILED");
    if(!passed) $fatal(1,"verification failed");
    $finish;
  end
endmodule
