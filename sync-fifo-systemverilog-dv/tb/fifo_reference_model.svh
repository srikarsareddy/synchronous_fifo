class fifo_reference_model;
  word_t q[$], expected='0;
  int before_size;
  bit write_ok, read_ok;
  function void step(fifo_transaction t);
    before_size=q.size();
    write_ok=t.rst_n && t.we && before_size<D;
    read_ok=t.rst_n && t.re && before_size>0;
    if (!t.rst_n) begin
      q.delete();
      expected='0;
    end else begin
      if (read_ok) expected=q.pop_front();
      if (write_ok) q.push_back(t.observed_din);
    end
  endfunction
endclass
