/*
fifo module implements first in first out circular implementaion 
Inputs are one bit clock (clk), one bit reset (reset), one bit read signal (rd),
one bit write signal (wr) and 24 bit write data (w_data)
Outputs are one bit empty signal (empty), one bit full signal (full), and 24 bit 
read data (r_data)
parameter N is for the length of the buffer
*/
module fifo #(parameter N = 4) (clk, reset, rd, wr, empty, full, w_data, r_data);
	// intialize the inputs and outputs
	input logic clk, reset, rd, wr;
	output logic empty, full;
	input logic [23:0] w_data;
	output logic [23:0] r_data;
	
	// create the write and read addresses should be log base 2 of the length of the buffer
	logic [$clog2(N)-1: 0] w_addr, r_addr;
	logic w_en; 
	
	assign w_en = wr & (~full | rd); //only able to write when the write signal is on and (its not full or its reading and writing at the same time).
	
	// calls instantiation of fifo_cntrl
	fifo_cntrl #(N) control(.*);
	// calls instantiation of reg_file
	reg_file #(N) mem (.*);
endmodule 