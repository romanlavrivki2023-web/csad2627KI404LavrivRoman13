#!/bin/sh
# Симуляція в GHDL + рендер осцилограм
set -e
cd "$(dirname "$0")/sim"
ghdl -a --std=08 ../src/uart_baud_gen.vhd ../src/uart_tx.vhd ../src/uart_rx.vhd ../src/uart_top.vhd ../tb/tb_uart.vhd
ghdl -e --std=08 tb_uart
ghdl -r --std=08 tb_uart --vcd=tb_uart.vcd
mkdir -p ../img
python3 plot_waves.py tb_uart.vcd ../img
