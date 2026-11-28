/*
module reg_file to read and write data to multidimensional memory array from fifo buffer
INputs are one bit reset(reset), one bit clock(clk), one bit write enable (w_en),
log base 2 of length of fifo buffer bit of write and read address (w_add,r_add),
and 24 bits or write data (w_data)
output is 24 bits read data (r_data)
paramter N is the length of fifo buffer
*/
module reg_file #(parameter N = 4) (reset, clk, w_data, w_en, w_addr, r_addr, r_data);
	// initialize all input and output logic
	input logic clk, w_en, reset;
	input logic [$clog2(N)-1 :0] w_addr, r_addr;
	input logic [23:0] w_data;
	output logic [23:0] r_data;
	
	// create multidimensional array to store written values of buffer 
	logic [23:0] array_reg[0: 2**$clog2(N)-1];
	
	// initialize register file to 0 to not make inital values
	// like a "don't care" 
	always_ff @(posedge clk) begin 
		if(reset) begin // if reset is pressed set all values of array to 0
			for (int i = 0; i < N; i++) begin
				array_reg[i] <= 24'd0;
			end
		end
		
		else if (w_en) array_reg[w_addr] <= w_data; // if write enable is on write the data into the write address 
	end
	
	assign r_data = array_reg[r_addr]; // reading form register file is not on a clock so when yopu update the
												  // read address it instantly give output
	
endmodule  

