/*
testbench for fifo_cntrl
Tests reset, incrementation of write and read address
incrementation of read and write address when full or empty
and incrementation of read and write address when write and read at same time
*/
module fifo_cntrl_tb();
	logic clk, reset, rd, wr;
   logic empty, full;
   logic [1:0] w_addr, r_addr;

	// calls fifo_cntrl to test
   fifo_cntrl #(.N(4)) dut3 (.*);

	// creates simulation clock
   parameter CLOCK_PERIOD=100;	
   initial begin	
		clk = 0;	
      forever #(CLOCK_PERIOD/2) clk = ~clk;
   end

   initial begin
		reset <= 1; rd <= 0; wr <= 0; @(posedge clk); // reset empty is true and full is false
      reset <= 0; @(posedge clk);
        
		wr <= 1; @(posedge clk); // write address becomes 1 and mepty is false
		wr <= 1; @(posedge clk); // w_add at 2
      wr <= 1; @(posedge clk); // w_add at 3 
      wr <= 1; @(posedge clk); // w_add at 0 wrap around and full shuld be true
     
      wr <= 1; @(posedge clk); // write is still one but w_addr should not move since already full
      wr <= 0; @(posedge clk); // turn off write
    
      rd <= 1; @(posedge clk); // read address becomes 1 and full is false
      rd <= 1; @(posedge clk); // read address becomes 2 and full is false
      rd <= 1; @(posedge clk); // read address becomes 3 and full is false
      rd <= 1; @(posedge clk); // read address wraps around to 0 and empty is true
      
      rd <= 1; @(posedge clk); // read is still on but read address shouldn't increment because already empty
      rd <= 0; @(posedge clk); // trun off read 
		
		// make it partially full
      wr <= 1; @(posedge clk); // write address at 1
      wr <= 1; @(posedge clk); // write address at 2 
      wr <= 0; @(posedge clk);
        
      // read and write at the same time full and empty should both stay 0
      rd <= 1; wr <= 1; @(posedge clk); // read address at 1 write address at 3
      rd <= 1; wr <= 1; @(posedge clk); // read address at 2 write addres at 0
      rd <= 0; wr <= 0; @(posedge clk);

      reset <= 1; @(posedge clk); // checks reset to make sure it goes back to being empty and not full correctly
											 // even if there is something in the buffer before
      reset <= 0; @(posedge clk);
        
      $stop; // end simulation
    end

endmodule