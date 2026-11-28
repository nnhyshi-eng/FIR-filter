/*
Module task2 implements module ROM to read data from the .mif
file every positive clock edge when enable is on
The inputs into the system are a one bit clock(clk) and one bit
read enable signal (enable) and outputs a 24 bit data value (q)
*/
module task2(clk, q, enable);
	input logic clk, enable;
	output logic [23:0] q;
	
	logic [8:0] address = 9'd0;
	
	always_ff @(posedge clk) begin 
		if(enable) begin
		    if (address == 9'd479) // since 2^9 is greater than 479 we make sure it loops back at the
											// maximum file length
				address <= 9'd0;
			else
				address <= address + 1'b1; // increase address when enable is on
		end
	end
	// instantiates wizard ROM module
	ROM rom1(.address(address), .clock(clk),.q(q));
	
endmodule 