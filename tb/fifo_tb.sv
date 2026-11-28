/*
testbench for fifo module
tests reset, writing to the buffer, writing to full buffer,
reading from empty buffer, reading full buffer, and reading and writing at the
same time 
*/
module fifo_tb();

	logic clk, reset, rd, wr;
   logic [23:0] w_data;
   logic empty, full;
   logic [23:0] r_data;
	
	// calls fifo module to test
   fifo #(.N(4)) dut2 (.*);

	// creates simulation clock
   parameter CLOCK_PERIOD=100;	
   initial begin	
       clk = 0;	
       forever #(CLOCK_PERIOD/2) clk = ~clk;
   end

   initial begin
		reset <= 1; rd <= 0; wr <= 0; w_data <= 0; @(posedge clk); // test reset
      reset <= 0; @(posedge clk);
      
		// fill the buffer up until full
      wr <= 1; w_data <= 24'd0; @(posedge clk); 
      w_data <= 24'd1; @(posedge clk); 
      w_data <= 24'd2; @(posedge clk); 
      w_data <= 24'd3; @(posedge clk); 
      wr <= 0; @(posedge clk); 
		
		// write to full fifo buffer -> can't do that 
		wr <= 1; w_data <= 24'd4; @(posedge clk);
      wr <= 0; @(posedge clk); 
        
      // read all of the thigns we wrote
      rd <= 1; @(posedge clk); // should be 0
      rd <= 1; @(posedge clk); //1
      rd <= 1; @(posedge clk); // 2
      rd <= 1; @(posedge clk); // 3 there should be no 4
      rd <= 0; @(posedge clk); 
		
      rd <= 1; @(posedge clk); // shouldn't read because already empty
      rd <= 0; @(posedge clk); 
		
		// write data into the buffer to for the read while writing porition
      wr <= 1; w_data <= 24'd0; @(posedge clk); 
      w_data <= 24'd1; @(posedge clk); 
      w_data <= 24'd2; @(posedge clk); 
      w_data <= 24'd3; @(posedge clk); 
      
		// read while writing
      wr <= 1; rd <= 1; w_data <= 24'd10; @(posedge clk);
      wr <= 0; rd <= 0; @(posedge clk);
		
		// test that it could actually read and write at same time by checking reading/ things that are left
      rd <= 1; @(posedge clk); // 1
      rd <= 1; @(posedge clk); // 2
      rd <= 1; @(posedge clk); // 3
      rd <= 1; @(posedge clk); //10
      rd <= 0; @(posedge clk);
        
      $stop;
    end

endmodule 