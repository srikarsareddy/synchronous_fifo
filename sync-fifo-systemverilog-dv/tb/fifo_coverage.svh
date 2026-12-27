class fifo_coverage;
  fifo_reference_model model=new;
  tx_box inbox;
  int samples, wp, rp, occ, status, accepted, operation, input_pattern, output_pattern;
  bit we,re,rst,full,empty,wa,ra,wreject,rreject,wwrap,rwrap,conw,conr,both;
  bit previous_w, previous_r, leaves_empty, reaches_empty, reaches_full, leaves_full;

  // Exclusive pattern class with deterministic priority for narrow words.
  static function int pattern(word_t v);
    word_t alt='0;
    for(int i=0;i<W;i+=2) alt[i]=1;
    if (v=='0) return 0;
    if (v=='1) return 1;
    if (v==alt || v==~alt) return 2;
    if ($onehot(v)) return 3;
    if ($onehot(~v)) return 4;
    return 5;
  endfunction
  static function int band(int n);
    if (n==0) return 0;
    if (n==D) return 6;
    if (n==1) return 1;
    if (n==D-1) return 5;
    if (3*longint'(n)<=D) return 2;
    if (3*longint'(n)<=2*longint'(D)) return 3;
    return 4;
  endfunction
  static function bit band_exists(int k);
    for(int i=0;i<=D;i++) if(band(i)==k) return 1;
    return 0;
  endfunction
  static function bit pattern_exists(int k);
    if(W>=5) return 1;
    for(int i=0;i<16;i++) if(pattern(word_t'(i))==k) return 1;
    return 0;
  endfunction

  covergroup cg;
    option.per_instance=1;
    option.cross_num_print_missing=256;
    CP01: coverpoint we;
    CP02: coverpoint re;
    CP03: coverpoint operation { bins op[]= {[0:3]}; }
    CP04: coverpoint full;
    CP05: coverpoint empty;
    CP06: coverpoint occ { bins level[]= {[0:6]} with (band_exists(item)); }
    CP07: coverpoint input_pattern { bins kind[]= {[0:5]} with (pattern_exists(item)); }
    CP08: coverpoint output_pattern iff(ra) { bins kind[]= {[0:5]} with (pattern_exists(item)); }
    CP09: coverpoint rst;
    CP10: coverpoint wa;
    CP11: coverpoint ra;
    CP12: coverpoint wreject;
    CP13: coverpoint rreject;
    CP14: coverpoint wwrap;
    CP15: coverpoint rwrap;
    CP16: coverpoint conw;
    CP17: coverpoint conr;
    CP18: coverpoint both;
    fifo_status: coverpoint status { bins state[]= {[0:2]}; }
    accepted_op: coverpoint accepted { bins op[]= {[0:3]}; }
    X1: cross CP01,CP02;
    X2: cross CP04,CP01;
    X3: cross CP05,CP02;
    X4: cross CP06,CP03;
    X5: cross CP09,fifo_status;
    X6: cross fifo_status,CP18;
    X7: cross CP03,CP07;
    X8: cross CP06,accepted_op {
      ignore_bins impossible_read = binsof(CP06) intersect {0} && binsof(accepted_op) intersect {1,3};
      ignore_bins impossible_write = binsof(CP06) intersect {6} && binsof(accepted_op) intersect {2,3};
    }
    X9: cross CP09,CP06;
    empty_exit: coverpoint leaves_empty { bins hit={1}; }
    empty_entry: coverpoint reaches_empty { bins hit={1}; }
    full_entry: coverpoint reaches_full { bins hit={1}; }
    full_exit: coverpoint leaves_full { bins hit={1}; }
  endgroup
  function new(tx_box inbox);
    this.inbox=inbox;
    cg=new;
  endfunction
  task run(int n);
    repeat(n) begin
      fifo_transaction t;
      inbox.get(t);
      model.step(t);
      {rst,we,re}={t.rst_n,t.we,t.re};
      {wa,ra}={model.write_ok,model.read_ok};
      occ=band(model.before_size);
      status=model.before_size==0 ? 0 : model.before_size==D ? 2 : 1;
      full=t.pre_full;
      empty=t.pre_empty;
      accepted=int'({wa,ra});
      operation=int'({we,re});
      both=we && re;
      wreject=rst && we && !wa;
      rreject=rst && re && !ra;
      wwrap=wa && wp==D-1;
      rwrap=ra && rp==D-1;
      conw=wa && previous_w;
      conr=ra && previous_r;
      previous_w=wa;
      previous_r=ra;
      wp=rst ? (wp+int'(wa))%D : 0;
      rp=rst ? (rp+int'(ra))%D : 0;
      input_pattern=pattern(t.observed_din);
      output_pattern=pattern(t.dout);
      leaves_empty=rst && model.before_size==0 && model.q.size()>0;
      reaches_empty=rst && model.before_size>0 && model.q.size()==0;
      reaches_full=rst && model.before_size==D-1 && model.q.size()==D;
      leaves_full=rst && model.before_size==D && model.q.size()<D;
      // The pre-state of the first reset edge has never been initialized.
      if (samples>0) cg.sample();
      samples++;
    end
  endtask
endclass
