/*
fifo_cntrl module that implements a circular fifo controller 
it manages the read and write memory pointer and outputs empty and full
status
Inputs are one bit clock (clk), one bit read signal (rd), one bit write signal (wr),
one bit reset (reset)
Outputs are one bit full (full), one bit empty (empty), log base 2 of parameter N bits
write address and read address (w_add, r_add)
paramter N is for the length of the fifo buffer
*/
module fifo_cntrl #(parameter N = 4) (reset, rd, wr, empty, full, w_addr, r_addr, clk);
	// initialize inputs and output logic
	input logic clk, rd, wr, reset; 
	output logic full, empty;
	output logic [$clog2(N) - 1: 0] w_addr, r_addr;
	
	// create read and write pointers and next pointers that go along with them
	logic [$clog2(N) - 1: 0] rd_ptr, rd_ptr_next;
	logic [$clog2(N) - 1: 0] wr_ptr, wr_ptr_next;
	logic empty_next, full_next; 
	
	// set the write points and read pointer to their respective addresses 
	// output logic 
	assign w_addr = wr_ptr;
	assign r_addr = rd_ptr;
	
	// sequential logic updates pointers and flags on positive clock edge
	// if reset if pressed to clear the fifo 
	always_ff @(posedge clk) begin
		if(reset) begin
			wr_ptr <= 0;
			rd_ptr <= 0;
			full <= 0; 
			empty <= 1;
		end
		else begin
			wr_ptr <= wr_ptr_next;
			rd_ptr <= rd_ptr_next;
			full <= full_next;
			empty <= empty_next;
		end
		
	end
	
	// next state logic 
	// determines how pointer should move and when the full and empty flags shoud
	// turn true
	// based on the read and write command
	always_comb begin
		// default behavior hold current state to prevent chagnes we don't want to happen
		rd_ptr_next = rd_ptr;
		wr_ptr_next = wr_ptr;
		empty_next = empty;
		full_next = full;
		
		case ({rd,wr})
			// both write and read on at the same time
			// both pointers should increase by one and mepty and full don't change
			2'b11: begin
				rd_ptr_next = rd_ptr + 1'b1;
				wr_ptr_next = wr_ptr + 1'b1;
				
			end
			// only read signal is on 
			// read signal is increased by one if it isn't already empty
			// if the next space after the read signal is empty turn the empty flage true
			// full flag should be off
			2'b10: begin 
				if(~empty) begin
					rd_ptr_next = rd_ptr + 1'b1;
					if(rd_ptr_next == wr_ptr)
						empty_next = 1;
					full_next = 0;
				end 
			end 
			
			// only write signal is on
			// write signal is increased by one if it isn't already full
			// if the next space after the current writing space isn't empty turn full flag true
			// empty flasg should be off
			2'b01: begin
				if(~full) begin
					wr_ptr_next = wr_ptr + 1'b1;
					empty_next = 0;
					if(wr_ptr_next == rd_ptr)
						full_next = 1;
				end
			end
			// default case
			2'b00: ;
		endcase
	end
	
endmodule 
	