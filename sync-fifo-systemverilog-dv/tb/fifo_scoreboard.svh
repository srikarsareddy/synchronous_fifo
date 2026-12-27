class fifo_scoreboard;
  fifo_reference_model model=new;
  tx_box inbox;
  int seed, cycles, errors, writes, reads, overflow, underflow, both;
  int resets, data_checks, flag_checks;
  function new(tx_box inbox,int seed);
    this.inbox=inbox;
    this.seed=seed;
  endfunction
  task run(int n);
    repeat(n) begin
      fifo_transaction t;
      bit bad;
      word_t previous;
      inbox.get(t);
      previous=model.expected;
      model.step(t);
      bad=$isunknown({t.rst_n,t.we,t.re}) ||
          (model.write_ok && $isunknown(t.observed_din));
      if(cycles>0) begin
        bad |= {t.pre_full,t.pre_empty,t.pre_dout} !==
               {model.before_size==D,model.before_size==0,previous};
        data_checks++;
        flag_checks+=2;
      end
      bad |= {t.full,t.empty,t.dout} !==
             {model.q.size()==D,model.q.size()==0,model.expected};
      cycles++;
      data_checks++;
      flag_checks+=2;
      resets+=!t.rst_n;
      writes+=model.write_ok;
      reads+=model.read_ok;
      both+=model.write_ok && model.read_ok;
      overflow+=t.rst_n && t.we && !model.write_ok;
      underflow+=t.rst_n && t.re && !model.read_ok;
      if (bad) begin
        errors++;
        $display("MISMATCH %s seed=%0d cycle=%0d t=%0t %s occ=%0d expected_pre_dout=%h expected(full,empty,dout)=%b%b/%h actual=%b%b/%h queue=%p",
          t.id,seed,t.cycle,t.stamp,t.convert2string(),model.before_size,previous,
          model.q.size()==D,model.q.size()==0,model.expected,t.full,t.empty,t.dout,model.q);
      end
      if(t.id=="TC03" && model.read_ok)
        $display("READ_CHECK cycle=%0d expected=%0d actual=%0d errors=%0d",t.cycle,model.expected,t.dout,errors);
    end
  endtask
endclass
