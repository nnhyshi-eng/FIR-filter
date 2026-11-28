/*
testbench for task 3
Tests reset, average of positive values and negative values,
and what happens when both write and read signals are off,
along with midway reset
*/
module task3_tb();

	logic clk, reset, read, write;
   logic [23:0] data_in;
   logic [23:0] data_out;

   task3 #(.N(4), .logN(2)) dut4 (.*);
	// make simulation clock
   parameter CLOCK_PERIOD=100;	
   initial begin	
		clk = 0;	
      forever #(CLOCK_PERIOD/2) clk = ~clk;
   end

   initial begin
		reset <= 1; read <= 0; write <= 0; data_in <= 24'd0; @(posedge clk); // reset
      reset <= 0; @(posedge clk);
      
      read <= 1; write <= 1; data_in <= 24'd100; @(posedge clk); // output should be 25 since reg file initialized to 0 
      data_in <= 24'd100; @(posedge clk); // average of 100,100,0,0 -> 50
      data_in <= 24'd100; @(posedge clk); // average of 100,100,100,0 -> 75
      data_in <= 24'd100; @(posedge clk); // average of 100,100,100,100 -> 100
     
      data_in <= 24'd100; @(posedge clk); // average of 100,100,100,100 -> 100 should stay at 100 
		
      read <= 0; write <= 0; data_in <= 24'd500; @(posedge clk); // since read it off it shouldn't read the data so output stays at 100
      
		// don't know if audio can be negative but try anyways
      read <= 1; write <= 1; data_in <= -24'd100; @(posedge clk); // av of -100,100,100,100 -> 50 
      data_in <= -24'd100; @(posedge clk); // av -100,-100,100,100 -> 0
      data_in <= -24'd100; @(posedge clk); // av -100, -100,-100,100 -> -50
      data_in <= -24'd100; @(posedge clk); // av -100,-100,-100,-100 -> -100
        
      data_in <= -24'd100; @(posedge clk); // average at -100,-100,-100,-100 -> -100
        
		reset <= 1; @(posedge clk); // reset should get rid of the previous values and set everything to 0
      reset <= 0; read <= 0; write <= 0; data_in <= 24'd0; @(posedge clk); // output of 0
        
      $stop;
    end

endmodule 