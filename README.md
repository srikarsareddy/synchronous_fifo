# Synchronous FIFO design and verification

This repository contains a parameterized, single-clock FIFO in Verilog-2005 and a self-checking testbench. The default FIFO holds eight 8-bit words. The testbench checks ordering, full and empty flags, and registered read data against an independent reference model.

[Verilog RTL](sync-fifo-verilog/rtl/synchronous_fifo.v) · [Self-checking testbench](sync-fifo-verilog/tb/tb_synchronous_fifo.v) · [Parameter regression and EDA Playground instructions](sync-fifo-verilog/README.md)

## Run the Verilog testbench

From the repository root, run these commands in a shell with Icarus Verilog installed.

```sh
cd sync-fifo-verilog
mkdir -p sim
iverilog -g2005 -s tb_synchronous_fifo -o sim/fifo.vvp rtl/synchronous_fifo.v tb/tb_synchronous_fifo.v
(cd sim && vvp fifo.vvp)
```

A successful run prints `TEST PASSED` and writes `sim/synchronous_fifo.vcd`. The parameter regression passed at depth/width pairs 2/4, 8/8 and 16/16.

## What happens at a FIFO boundary?

Requests are evaluated using the state immediately before the rising edge. If both enables are high while the FIFO is full, only the read succeeds. If both are high while it is empty, only the write succeeds. At intermediate occupancy, the FIFO returns the oldest word and stores the new word on the same edge. An accepted read updates the registered output immediately after the edge. A sampled active-low reset clears the output and empties the FIFO.

The RTL uses an extra phase bit on each pointer to distinguish full from empty and supports power-of-two depths. Directed tests exercise both boundary cases and reset during traffic. Another 1,000 random cycles exercise mixed requests and repeated pointer wraps.

## SystemVerilog verification upgrade

A separate, locally developed SystemVerilog version adds an occupancy counter and explicit address wrap for non-power-of-two depths. Its native class-based testbench includes a queue scoreboard, 28 selectable scenarios, 25 bound assertions and functional coverage. The upgrade sources and their execution logs are currently outside this repository.

| Local verification run | Result |
|---|---|
| Upgraded RTL against a queue model in Icarus | Passed all nine depth/width configurations, including depths 5 and 10 |
| Original and upgraded RTL against the same queue | Passed all seven compatible configurations |
| Upgraded 16 × 8 RTL stress run in Icarus | Passed ten seeds with 10,000 random cycles per seed |
| Class testbench, assertions and coverage definitions | Passed static elaboration with slang. Questa runtime and coverage measurements are pending. |
