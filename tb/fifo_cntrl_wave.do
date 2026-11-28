onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /fifo_cntrl_tb/CLOCK_PERIOD
add wave -noupdate /fifo_cntrl_tb/clk
add wave -noupdate /fifo_cntrl_tb/reset
add wave -noupdate /fifo_cntrl_tb/rd
add wave -noupdate /fifo_cntrl_tb/wr
add wave -noupdate /fifo_cntrl_tb/empty
add wave -noupdate /fifo_cntrl_tb/full
add wave -noupdate /fifo_cntrl_tb/w_addr
add wave -noupdate /fifo_cntrl_tb/r_addr
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {643 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 50
configure wave -gridperiod 100
configure wave -griddelta 2
configure wave -timeline 0
configure wave -timelineunits ps
update
WaveRestoreZoom {0 ps} {1 ns}
