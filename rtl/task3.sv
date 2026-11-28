/*
task 3 module implements the logic for finite impulse filter
inputs are one bit clock (clk), one bit read signal (read), one bit write signal (write),
one bit reset (reset) and 24 bit data in (data_in)
Output is 24 bit data out (data_out)
Parameter N is the length of the fifo buffer or the sample size
parameter logN is the log base 2 value of length of fifo buffer
*/
module task3 #(parameter N = 4, parameter logN = 2) (clk, reset, read, write, data_in, data_out);
	// initialize input and output logic
	input logic clk, read, write, reset;
	input logic [23:0] data_in; 
	output logic [23:0] data_out;
	
	// logic to assign data that is divided by sample size
	logic [23:0] new_data;
	assign new_data = {{logN{data_in[23]}}, data_in[23:logN]};
	
	// instantiate logic used for fifo buffer
	logic empty, full; // output signals for fifo buffer
	logic [23:0] old_data; // output of fifo bufer
	
	// call fifo module with parameter N -> same as n in this module
	fifo #(.N(N)) ff (.clk(clk), .reset(reset), .rd(read), .wr(write), .empty(empty), .full(full), .w_data(new_data), .r_data(old_data));
	
	// logic to hold negative version of data that came out of fifo buffer
	logic [23:0] negative_data;
	assign negative_data = ~old_data + 1'b1; // use two's complement to find the negative 
	
	logic [23:0] total; // final average 
	always_ff @(posedge clk) begin
		if(reset) total <= 24'd0; // if reset id pressed set accumulator back to 0
		else if (read & write) total <= total + negative_data + new_data; //if read and write are true calculate the total 
	
	end
	
	assign data_out = total; // assign the average to data out
	
endmodule 
	
