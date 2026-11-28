/*
testbench for task2 
tests if ROM is reading correctly,
if address wraps around back to 0 after 479, and
if it only counts up when enable signal is on
*/
`timescale 1 ps / 1 ps
module task2_tb();
	logic clk, enable;
   logic [23:0] q;
	
	// calls task2 module to test
   task2 dut6 (.*);
	
	// creates simuation clock
   parameter CLOCK_PERIOD=100;	
   initial begin	
       clk = 0;	
       forever #(CLOCK_PERIOD/2) clk = ~clk;
   end

   initial begin
		enable <= 0; @(posedge clk); 

      enable <= 1; @(posedge clk); // address is 1 output should be 114892
      @(posedge clk); // address is 2 output should be 229650
      @(posedge clk); // address is 3 output should be 344138
      
      enable <= 0; @(posedge clk); // address stays at 3 output should be 344138
      @(posedge clk); // address still stays at 3  output should be 344138
        
      enable <= 1; repeat(480) @(posedge clk); // make sure that it goes back to 0 after address 479
        
      $stop; // stops simulation
    end

endmodule 