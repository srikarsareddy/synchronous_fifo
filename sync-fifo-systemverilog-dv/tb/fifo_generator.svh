class fifo_generator;
  tx_box outbox;
  int generated;
  string id;
  function new(tx_box outbox);
    this.outbox=outbox;
  endfunction
  task send(op_t op, word_t data='0, bit rst_n=1);
    fifo_transaction t=new(id);
    t.op=op;
    {t.wr_en,t.rd_en}=op;
    t.din=data;
    t.rst_n=rst_n;
    outbox.put(t);
    generated++;
  endtask
  task traffic(int n,string profile);
    op_t burst_op=WRITE;
    int burst_left=0;
    for (int i=0;i<n;i++) begin
      fifo_transaction t=new(id);
      case (profile)
        "balanced": ;
        "write": t.weights='{5,10,75,10};
        "read": t.weights='{5,75,10,10};
        "simultaneous": t.weights='{5,5,5,85};
        "burst","boundary": begin
          if (burst_left==0) begin
            burst_left=(profile=="boundary") ? D+3 : $urandom_range(D+2,2);
            burst_op=(burst_op==WRITE) ? READ : WRITE;
          end
          burst_left--;
          t.weights=(burst_op==WRITE) ? '{0,0,1,0} : '{0,1,0,0};
        end
        default: $fatal(1,"unknown profile %s",profile);
      endcase
      if (!t.randomize()) $fatal(1,"randomize failed %s item %0d",id,i);
      if ($urandom_range(63)==0) t.rst_n=0;
      case ($urandom_range(15))
        0: t.din='0;
        1: t.din='1;
        default: ;
      endcase
      outbox.put(t);
      generated++;
    end
  endtask
endclass
