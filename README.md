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

The SystemVerilog FIFO uses an occupancy counter and explicit pointer wrap to support non-power-of-two depths. The class testbench checks observed transfers against an independent queue and collects functional coverage across 28 selectable scenarios. A separate checker binds 25 assertions to the DUT.

[SystemVerilog RTL](sync-fifo-systemverilog-dv/rtl/) · [Class testbench](sync-fifo-systemverilog-dv/tb/) · [Test scenarios](sync-fifo-systemverilog-dv/tests/) · [Bound assertions](sync-fifo-systemverilog-dv/assertions/)

To run the first registered-read scenario in Questa, start at the repository root.

```sh
cd sync-fifo-systemverilog-dv
vlib work
vlog -sv +incdir+tb +incdir+tests tb/fifo_if.sv tb/fifo_pkg.sv rtl/sync_fifo.sv assertions/fifo_assertions.sv assertions/fifo_bind.sv tb/fifo_tb_top.sv
vsim -c -coverage -sv_seed 1 fifo_tb_top +TEST=TC03 +SEED=1 -do "run -all; quit -f"
```

| Local verification run | Result |
|---|---|
| Upgraded RTL against a queue model in Icarus | Passed all nine depth/width configurations, including depths 5 and 10 |
| Original and upgraded RTL against the same queue | Passed all seven compatible configurations |
| Upgraded 16 × 8 RTL stress run in Icarus | Passed ten seeds with 10,000 random cycles per seed |
| Class testbench, assertions and coverage definitions | Passed static elaboration with slang. Questa runtime and coverage measurements are pending. |
