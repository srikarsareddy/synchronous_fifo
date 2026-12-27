class fifo_environment;
  fifo_generator gen;
  fifo_driver drv;
  fifo_monitor mon;
  fifo_scoreboard sb;
  fifo_coverage cov;
  fifo_test test_seq;
  function new(virtual fifo_if #(W) bus,int seed);
    tx_box drive=new, score=new, cover_box=new;
    gen=new(drive);
    drv=new(bus,drive);
    mon=new(bus,score,cover_box);
    sb=new(score,seed);
    cov=new(cover_box);
    test_seq=new(gen);
  endfunction
  task run(string id,int n,string profile);
    if(id=="ALL") begin
      for(int k=1;k<=28;k++)
        if(k!=28 || (D & (D-1))!=0)
          test_seq.scenario($sformatf("TC%02d",k),n,profile);
    end else test_seq.scenario(id,n,profile);
    fork
      drv.run(gen.generated);
      mon.run(gen.generated);
      sb.run(gen.generated);
      cov.run(gen.generated);
    join
  endtask
endclass
