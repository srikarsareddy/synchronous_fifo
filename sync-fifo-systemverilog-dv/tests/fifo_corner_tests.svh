"TC17": begin // Both requests at full
  fill(D); g.send(SIMULTANEOUS,'1);
end
"TC18": begin // Both requests at empty
  g.send(SIMULTANEOUS,'hA5);
end
"TC19": begin // Continuous simultaneous requests
  g.send(WRITE,1); for(int i=0;i<3*D;i++) g.send(SIMULTANEOUS,word_t'(i+2));
end
"TC20": begin // Consecutive wraps
  wraps(5);
end
"TC21": begin // Reset at full
  fill(D); g.send(IDLE,'0,0);
end
"TC22": begin // Reset with both requests
  g.send(WRITE,'1); g.send(SIMULTANEOUS,'1,0);
end
"TC23": begin // Repeated overflow
  fill(D); repeat(4) g.send(WRITE,'1);
end
"TC24": begin // Repeated underflow
  repeat(4) g.send(READ);
end
"TC25": begin // Alternating traffic
  repeat(2*D) begin g.send(WRITE,word_t'($urandom)); g.send(READ); end
end
"TC26": begin // Identical payloads
  repeat(D) g.send(WRITE,'h55); drain(D);
end
"TC27": begin // Walking patterns
  for(int i=0;i<W;i++) begin round_trip(word_t'(1)<<i); round_trip(~(word_t'(1)<<i)); end
end
"TC28": begin // Non-power-of-two wrap
  if((D & (D-1))==0) $fatal(1,"TC28 requires non-power-of-two D"); wraps(4);
end
