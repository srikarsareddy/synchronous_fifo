# Run from this directory with GNU Make and Icarus Verilog.
CONFIGS := 2x4 8x8 16x16
.PHONY: regression $(CONFIGS)
regression: $(CONFIGS)

$(CONFIGS): %: rtl/synchronous_fifo.v tb/tb_synchronous_fifo.v
	mkdir -p sim/$@
	iverilog -g2005 -s tb_synchronous_fifo \
	  -Ptb_synchronous_fifo.DEPTH=$(word 1,$(subst x, ,$*)) \
	  -Ptb_synchronous_fifo.DATA_WIDTH=$(word 2,$(subst x, ,$*)) \
	  -o sim/$@/fifo.vvp $^
	cd sim/$@ && vvp fifo.vvp
