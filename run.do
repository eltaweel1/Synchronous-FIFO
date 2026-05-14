vlib work
vlog +define+SIM *.sv +cover
vsim -voptargs=+acc top -cover
run 0
view assertions
add wave *
add wave -position insertpoint  \
sim:/top/fifoif/FIFO_WIDTH \
sim:/top/fifoif/FIFO_DEPTH \
sim:/top/fifoif/data_in \
sim:/top/fifoif/data_out \
sim:/top/fifoif/rst_n \
sim:/top/fifoif/wr_en \
sim:/top/fifoif/rd_en \
sim:/top/fifoif/wr_ack \
sim:/top/fifoif/overflow \
sim:/top/fifoif/full \
sim:/top/fifoif/empty \
sim:/top/fifoif/almostfull \
sim:/top/fifoif/almostempty \
sim:/top/fifoif/underflow

add wave -position insertpoint  \
sim:/top/DUT/mem

add wave -position insertpoint  \
sim:/FIFO_scoreboard_pkg::data_out_ref

coverage save top.ucdb -onexit 
run -all
