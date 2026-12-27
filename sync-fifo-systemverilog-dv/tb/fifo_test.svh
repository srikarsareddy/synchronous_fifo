class fifo_test;
  fifo_generator g;
  function new(fifo_generator g);
    this.g=g;
  endfunction
  task fill(int n);
    for(int i=0;i<n;i++) g.send(WRITE,word_t'(i+1));
  endtask
  task drain(int n);
    repeat(n) g.send(READ);
  endtask
  task wraps(int laps);
    repeat(laps) begin fill(D); drain(D); end
  endtask
  task round_trip(word_t data);
    g.send(WRITE,data);
    g.send(READ);
  endtask
  task patterns();
    word_t alternating='0;
    for(int i=0;i<W;i+=2) alternating[i]=1;
    round_trip('0);
    round_trip('1);
    round_trip(alternating);
    round_trip(~alternating);
  endtask
  task scenario(string id,int n,string profile);
    g.id=id;
    g.send(IDLE,'0,0);
    case(id)
      `include "fifo_directed_tests.svh"
      `include "fifo_random_tests.svh"
      `include "fifo_corner_tests.svh"
      default: $fatal(1,"unknown test %s",id);
    endcase
    // D reads reveal any remaining payload and check hold after early empty.
    drain(D);
    g.send(IDLE);
  endtask
endclass
