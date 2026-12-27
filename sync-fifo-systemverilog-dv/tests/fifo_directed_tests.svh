"TC01": begin // Initial reset
  g.send(IDLE);
end
"TC02": begin // Single write
  g.send(WRITE,'h71);
end
"TC03": begin // Single read
  g.send(WRITE,'hA5); g.send(READ);
end
"TC04": begin // Multiple writes
  fill(D);
end
"TC05": begin // Multiple reads
  fill(D); drain(D);
end
"TC06": begin // Fill FIFO
  fill(D); g.send(IDLE);
end
"TC07": begin // Read from full
  fill(D); g.send(READ);
end
"TC08": begin // Read empty
  g.send(READ);
end
"TC09": begin // Write full
  fill(D); g.send(WRITE,'1);
end
"TC10": begin // Simultaneous read/write
  g.send(WRITE,'hA5); g.send(SIMULTANEOUS,'h5A);
end
"TC11": begin // Pointer wraparound
  wraps(2);
end
"TC13": begin // Reset during traffic
  g.send(WRITE,'1); g.send(READ); g.send(WRITE,'0); g.send(WRITE,'1,0); g.send(READ);
end
"TC14": begin // Repeated reset
  repeat(3) begin g.send(WRITE,'1); g.send(IDLE,'0,0); g.send(IDLE,'0,0); end
end
"TC15": begin // Boundary patterns
  patterns();
end
