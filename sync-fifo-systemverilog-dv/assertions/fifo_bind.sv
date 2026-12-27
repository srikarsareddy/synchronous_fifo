bind sync_fifo fifo_assertions #(.W(DATA_WIDTH),.D(FIFO_DEPTH),.A(ADDR_WIDTH),.C(COUNT_WIDTH))
  checks (.head_data(mem[rd_ptr]),.*);
