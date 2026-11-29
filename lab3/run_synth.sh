#!/bin/sh
# Синтез для Lattice iCE40 HX8K: GHDL -> Yosys -> nextpnr
set -e
cd "$(dirname "$0")/synth"
S=../src
ghdl --synth --std=08 --out=verilog $S/uart_baud_gen.vhd $S/uart_tx.vhd $S/uart_rx.vhd $S/uart_top.vhd -e uart_top > uart_top_netlist.v
yosys -p "read_verilog uart_top_netlist.v; synth_ice40 -top uart_top -json uart_top.json; stat" | tee yosys.log
nextpnr-ice40 --hx8k --package ct256 --json uart_top.json --freq 25 --pcf-allow-unconstrained --asc uart_top.asc 2>&1 | tee nextpnr.log
