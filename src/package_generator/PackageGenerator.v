module packageGenerator (CLOCK_50, pulse, reset, conveyor_free, run_enable, package_type, package_status);
	input CLOCK_50, pulse, reset, run_enable, conveyor_free;
	output reg package_status;
	output package_type;
	wire [15:0] lfsr1, lfsr2;
	wire random1, random2;
	
	lfsr_16bit1 l1(CLOCK_50, reset, random1, lfsr1);
	lfsr_16bit2 l2(CLOCK_50, reset, random2, lfsr2);
	
	always@(*)begin
	package_status = 1'b0;
		if(~reset & pulse & run_enable & conveyor_free)
			package_status = random1;
	end
	
	assign package_type=random2;

	
endmodule


module lfsr_16bit1(clk, reset, random, lfsr);
	input clk, reset;
	output reg [15:0] lfsr;
	output random;
	always @(posedge clk) begin
		if(reset==1)
			lfsr<=16'b1010110100011111;
		else
			lfsr<={lfsr[14:0], lfsr[15]^lfsr[13]^lfsr[6]^lfsr[7]};
	end
	
	assign random=lfsr[15];
endmodule

module lfsr_16bit2(clk, reset, random, lfsr);
	input clk, reset;
	output reg [15:0] lfsr;
	output random;
	always @(posedge clk) begin
		if(reset==1)
			lfsr<=16'b1010111101011011;
		else
			lfsr<={lfsr[14:0], lfsr[15]^lfsr[12]^lfsr[3]^lfsr[7]};
	end
	
	assign random=lfsr[15];
endmodule