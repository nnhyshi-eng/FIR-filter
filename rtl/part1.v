/*
Top level module for finite impulse filter
*/
module part1 (CLOCK_50, CLOCK2_50, KEY, FPGA_I2C_SCLK, FPGA_I2C_SDAT, AUD_XCK, 
		        AUD_DACLRCK, AUD_ADCLRCK, AUD_BCLK, AUD_ADCDAT, AUD_DACDAT, SW);

	input CLOCK_50, CLOCK2_50;
	input [0:0] KEY;
	input [9:8] SW;
	// I2C Audio/Video config interface
	output FPGA_I2C_SCLK;
	inout FPGA_I2C_SDAT;
	// Audio CODEC
	output AUD_XCK;
	input AUD_DACLRCK, AUD_ADCLRCK, AUD_BCLK;
	input AUD_ADCDAT;
	output AUD_DACDAT;
	
	// Local wires.
	wire read_ready, write_ready, read, write;
	wire [23:0] readdata_left, readdata_right;
	wire [23:0] writedata_left, writedata_right;
	wire reset = ~KEY[0];
	
	
	/////////////////////////////////
	// Your code goes here 
	/////////////////////////////////
	
	// ponly read and write when both read and write are ready
	assign read = read_ready & write_ready;
	assign write = read_ready & write_ready;
	
	// create wire to store output of C4 tone
	wire [23:0] q;
	// call task 2 module
	task2 tk2 (.clk(CLOCK_50), .q(q), .enable(read));
	
	// create wire to store filtered right and left data
	// eventhough they should be the same sound we are splitting it up just in case it isn't
	wire [23:0] filtered_data_right, filtered_data_left;
	
	// calls task 3 module to create filtered version of mp3 for both left and right sounds
	task3 #(.N(16), .logN(4)) right (.clk(CLOCK_50), .reset(reset), .read(read), .write(write), .data_in(readdata_right), .data_out(filtered_data_right));
	task3 #(.N(16), .logN(4)) left (.clk(CLOCK_50), .reset(reset), .read(read), .write(write), .data_in(readdata_left), .data_out(filtered_data_left));
	
	// assign the C4 tone when switch 9 is true and regular sound when switch 9 is off
	// if switch 9 is off and switch 8 is on set the output sound to the filtered data 
	// if not just play the original mp3
	assign writedata_left = SW[9] ? q: (SW[8] ? filtered_data_left : readdata_left);
	assign writedata_right = SW[9] ? q: (SW[8] ? filtered_data_right : readdata_right);
	
	
	
	
	
/////////////////////////////////////////////////////////////////////////////////
// Audio CODEC interface. 
//
// The interface consists of the following wires:
// read_ready, write_ready - CODEC ready for read/write operation 
// readdata_left, readdata_right - left and right channel data from the CODEC
// read - send data from the CODEC (both channels)
// writedata_left, writedata_right - left and right channel data to the CODEC
// write - send data to the CODEC (both channels)
// AUD_* - should connect to top-level entity I/O of the same name.
//         These signals go directly to the Audio CODEC
// I2C_* - should connect to top-level entity I/O of the same name.
//         These signals go directly to the Audio/Video Config module
/////////////////////////////////////////////////////////////////////////////////
	clock_generator my_clock_gen(
		// inputs
		CLOCK2_50,
		reset,

		// outputs
		AUD_XCK
	);

	audio_and_video_config cfg(
		// Inputs
		CLOCK_50,
		reset,

		// Bidirectionals
		FPGA_I2C_SDAT,
		FPGA_I2C_SCLK
	);

	audio_codec codec(
		// Inputs
		CLOCK_50,
		reset,

		read,	write,
		writedata_left, writedata_right,

		AUD_ADCDAT,

		// Bidirectionals
		AUD_BCLK,
		AUD_ADCLRCK,
		AUD_DACLRCK,

		// Outputs
		read_ready, write_ready,
		readdata_left, readdata_right,
		AUD_DACDAT
	);

endmodule


