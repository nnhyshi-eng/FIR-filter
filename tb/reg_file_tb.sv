/*
testbench for reg_file 
tests reset, reading of file at specific address,
writing into address, reading and writing at the same time,
writing when write enable is off, and reset half way through
*/
module reg_file_tb();

   logic clk, reset, w_en;
   logic [1:0] w_addr, r_addr;
   logic [23:0] w_data;
   logic [23:0] r_data;

   reg_file #(.N(4)) dut1 (.*);

   parameter CLOCK_PERIOD=100;	
   initial begin	
		clk = 0;	
      forever #(CLOCK_PERIOD/2) clk = ~clk;
   end

	initial begin
		reset <= 1; w_en <= 0; w_addr <= 0; r_addr <= 0; w_data <= 0; @(posedge clk); // test reset
      reset <= 0; @(posedge clk);
		
		// make sure it shows all zeros 
      r_addr <= 2'd0; @(posedge clk);
      r_addr <= 2'd1; @(posedge clk);
      r_addr <= 2'd2; @(posedge clk);
      r_addr <= 2'd3; @(posedge clk);
      
		// reading while writing should just output old data
      w_en <= 1; w_addr <= 2'd0; r_addr <= 2'd0; w_data <= 24'd0; @(posedge clk); 
      w_addr <= 2'd1; r_addr <= 2'd1; w_data <= 24'd1; @(posedge clk);
      w_addr <= 2'd2; r_addr <= 2'd2; w_data <= 24'd2; @(posedge clk);
      w_addr <= 2'd3; r_addr <= 2'd3; w_data <= 24'd3; @(posedge clk);
        
      // make sure all of the write data was stored
		w_en <= 0; r_addr <= 2'd0; @(posedge clk); //0
      r_addr <= 2'd1; @(posedge clk); // 1
      r_addr <= 2'd2; @(posedge clk); // 2
      r_addr <= 2'd3; @(posedge clk); // 3
		
		// try to write when write enable is off
      w_en <= 0; w_addr <= 2'd1; r_addr <= 2'd1; w_data <= 24'd10; repeat(2) @(posedge clk); // should still be 1

      // reset half way through to check if it cleared everything
      reset <= 1; @(posedge clk);
      reset <= 0; r_addr <= 2'd0; @(posedge clk); // all should be 0
		r_addr <= 2'd1; @(posedge clk);
		r_addr <= 2'd2; @(posedge clk);
      r_addr <= 2'd3; @(posedge clk);
		
      $stop;
    end

endmodule 