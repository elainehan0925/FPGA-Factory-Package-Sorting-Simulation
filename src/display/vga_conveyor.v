`default_nettype none
module vga_conveyor(CLOCK_50, reset, pulse, move, slot_status, slot_type, count_A, count_B, mode, run_enable, block, error_stop, VGA_R, VGA_G, VGA_B, VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK);
	
	input wire CLOCK_50, reset, pulse, move;
	input wire [7:0] slot_status, slot_type;
	input wire [1:0] count_A, count_B;
	input wire mode, run_enable, block, error_stop;
	output wire [7:0] VGA_R, VGA_G, VGA_B;
	output wire VGA_HS, VGA_VS;
	output wire VGA_BLANK_N, VGA_SYNC_N, VGA_CLK;
	
	wire [nX-1:0] package_x;
	wire [nY-1:0] package_y;
	
	wire [9:0] package_address;
	wire [8:0] package_color_A, package_color_B;
	
	wire package_write;
	wire package_is_B;
	wire [8:0] package_pixel_color;
	wire drawing_slot;
	wire [8:0] fixed_pixel_color;
	
	wire [12:0] slot_background_address;
	wire [8:0] slot_background_color;
	wire package_is_empty;
	
	wire [nX-1:0] belt_local_x;
	wire [nY-1:0] belt_local_y;
	
	wire [14:0] belt_address;
	wire [8:0] belt_pixel_color;
	
	wire [nX-1:0] mode_local_x;
	wire [nY-1:0] mode_local_y; 
	
	wire [13:0] text_address;
	wire [8:0] text_pixel_color;
	wire text_color;
	assign text_pixel_color = text_color ? 9'b111111111 : 9'b001001010;
	
	reg [3:0] text_index;
	
	assign belt_local_x = X -16;
	assign belt_local_y = Y -252;
	
	assign belt_address = {belt_statu, belt_local_y [4:0], belt_local_x [8:0]};
	
	wire drawing_belt;
	regn DB (y_Q == DRAW_BELT, ~reset, 1'b1, CLOCK_50, drawing_belt);
	defparam DB.n=1;
	
	wire drawing_text;
	regn DT (y_Q == DRAW_TEXT, ~reset, 1'b1, CLOCK_50, drawing_text);
	defparam DT.n=1;
	
	assign package_address = {Y[4:0], X[4:0]};
	assign slot_background_address = {slot_index, Y[4:0], X[4:0]};
	assign mode_local_x = (X >= 505) ? X - 505 : X- 380;
	assign mode_local_y = Y - 25;
	assign text_address = {text_index[2:0], mode_local_y[3:0], mode_local_x[6:0]};
	
	always @(*) begin
		if(X < 505) begin 
			if(mode == 1'b1)
				text_index = 4'd1;// manual
			else
				text_index = 4'd0;// auto
		end
		else begin
			if(error_stop)
				text_index = 4'd5;// error
			else if(!run_enable)
				text_index = 4'd3;// paused
			else if(block)
				text_index = 4'd4;// blocked
			else
				text_index = 4'd2;// running
		end
	end
	
   // default resolution. Specify a resolution in top.v
   parameter RESOLUTION = "640x480"; // "640x480" "320x240" "160x120"

   // default color depth. Specify a color in top.v
   parameter COLOR_DEPTH = 9; // 9 6 3

   // specify the number of bits needed for an X (column) pixel coordinate on the VGA display
   parameter nX = (RESOLUTION == "640x480") ? 10 : ((RESOLUTION == "320x240") ? 9 : 8);
   // specify the number of bits needed for a Y (row) pixel coordinate on the VGA display
   parameter nY = (RESOLUTION == "640x480") ? 9 : ((RESOLUTION == "320x240") ? 8 : 7);

   // state codes for FSM that choses which object to draw at a given time
   parameter DRAW_BG = 3'd0, DRAW_SLOT = 3'd1,  DRAW_BELT= 3'd4, DRAW_BIN = 3'd6, DRAW_TEXT = 3'd7;
	
	parameter slot_w = 32, slot_h = 32, slot_start_x = 24, slot_start_y = 220, slot_next = 48;
	parameter belt_x = 16, belt_y = 252, belt_w =392, belt_h = 28;

	reg [2:0] y_Q, Y_D;
	
	reg [2:0] slot_index;
	reg belt_statu;
	
	wire [nX-1:0] X;     //X COUNTER
	wire [nY-1:0] Y;     //Y COUNTER
	
	wire [nX-1:0] slot_x;     //X
	wire [nY-1:0] slot_y;     //Y
	
	assign slot_x = slot_start_x + (slot_index * slot_next);
	assign slot_y = slot_start_y;
	
	reg write, Lxc, Lyc, Exc, Eyc;      // box control signals
	reg [COLOR_DEPTH-1:0] color;
	
	//package_write & ~reset
	vga_adapter VGA( ~reset, CLOCK_50, package_pixel_color, package_x, package_y, package_write & ~reset, VGA_R, VGA_G, VGA_B, VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK);
		defparam VGA.RESOLUTION = RESOLUTION;
		defparam VGA.COLOR_DEPTH = COLOR_DEPTH;
		defparam VGA.BACKGROUND_IMAGE = "./MIF/factory_bg_640_9.mif";
	
	
	up_count Cx ({nX{1'd0}}, CLOCK_50, ~reset, Lxc, Exc, X);
        defparam Cx.n = nX;
   up_count Cy ({nY{1'd0}}, CLOCK_50, ~reset, Lyc, Eyc, Y);
        defparam Cy.n = nY;
	  
	// package address
	object_mem package_A(package_address, CLOCK_50, package_color_A);
		defparam package_A.n = 9;
		defparam package_A.Mn = 10;
		defparam package_A.INIT_FILE = "./MIF/package_A_32_9.mif";
	
	object_mem package_B(package_address, CLOCK_50, package_color_B);
		defparam package_B.n = 9;
		defparam package_B.Mn = 10;
		defparam package_B.INIT_FILE = "./MIF/package_B_32_9.mif";	
		
	object_mem slot_background (slot_background_address, CLOCK_50, slot_background_color);
		defparam slot_background.n =9;
		defparam slot_background.Mn =13;
		defparam slot_background.INIT_FILE = "./MIF/slot_background_32_9.mif";
		
	object_mem belt_image (belt_address, CLOCK_50, belt_pixel_color);
		defparam belt_image.n =9;
		defparam belt_image.Mn =15;
		defparam belt_image.INIT_FILE = "./MIF/belt_frames_9.mif";
		
	object_mem text_image (text_address, CLOCK_50, text_color);
		defparam text_image.n =1;
		defparam text_image.Mn =14;
		defparam text_image.INIT_FILE = "./MIF/hud_top_1.mif";
		
	regn PE (~slot_status[slot_index], ~reset, 1'b1, CLOCK_50, package_is_empty);
		defparam PE.n = 1;
	
	regn PX ((y_Q == DRAW_SLOT) ? slot_x + X: X, ~reset, 1'b1, CLOCK_50, package_x);
		defparam PX.n = nX;
	
	regn PY ((y_Q == DRAW_SLOT) ? slot_y + Y: Y, ~reset, 1'b1, CLOCK_50, package_y);
		defparam PY.n = nY;
		
	regn PD (y_Q == DRAW_SLOT, ~reset, 1'b1, CLOCK_50, drawing_slot);
		defparam PD.n = 1;
		
	regn PC (color, ~reset, 1'b1, CLOCK_50, fixed_pixel_color);
		defparam PC.n = 9;
		
	regn PW (write && ((y_Q == DRAW_SLOT) | (y_Q == DRAW_BIN) | (y_Q == DRAW_BELT) | (y_Q == DRAW_TEXT)), ~reset, 1'b1, CLOCK_50, package_write);
		defparam PW.n = 1;
	
	regn PS (slot_type[slot_index], ~reset, 1'b1, CLOCK_50, package_is_B);
		defparam PS.n = 1;
		
	
	assign package_pixel_color =drawing_slot? (package_is_empty? slot_background_color: (package_is_B ? package_color_B : package_color_A)): drawing_belt ? belt_pixel_color : drawing_text ? text_pixel_color : fixed_pixel_color;
	
	always@(posedge CLOCK_50) begin
		if(reset)
				belt_statu <= 1'b0;
			else if (move)
				belt_statu <= ~belt_statu;
	end
	
	always@(posedge CLOCK_50) begin
		if(reset)
			slot_index <= 3'b000;
		else if (y_Q == DRAW_BG)
			slot_index <= 3'b000;
		else if (y_Q == DRAW_SLOT & X == slot_w - 1 & Y == slot_h - 1) begin
			if(slot_index == 3'd7)
				slot_index <= 3'd0;
			else
				slot_index <= slot_index + 1'b1;
		end
	end
	
	always@(posedge CLOCK_50) begin
		if(reset)
			y_Q <= DRAW_BG;
		else
			y_Q <= Y_D;
	end
	
	always@(*) begin
		Y_D = y_Q;
		
		case(y_Q)
			DRAW_BG: begin
					Y_D = DRAW_SLOT;
			end
			DRAW_SLOT: begin
				if(slot_index == 3'd7 & X == slot_w - 1 & Y == slot_h - 1)
					Y_D = DRAW_BIN;
			end
			DRAW_BIN: begin
				if(X==601 & Y==360)
					Y_D = DRAW_BELT;
			end
			DRAW_BELT: begin
				if (X == 463 && Y == 283)
					Y_D = DRAW_TEXT;
			end
			DRAW_TEXT: begin
				if (X == 616 && Y == 40)
					Y_D = DRAW_SLOT;
			end
			
			default: Y_D = DRAW_BG;
		endcase
	end
	
	always@(*) begin
		color = 0;
		write = 1'b0;
		Lxc = 1'b0;
		Lyc = 1'b0;
		Exc = 1'b0;
		Eyc = 1'b0;
		
		case (y_Q)
			DRAW_BG: begin
				Lxc = 1'b1;
				Lyc = 1'b1;
			end
			DRAW_BELT: begin
				if (X >= 16 && X <= 463 && Y >= 252 && Y <= 283)
					write = 1'b1;

				if (X == 463) begin
					Lxc = 1'b1;
					if (Y == 283)
						Lyc = 1'b1;
					else
						Eyc = 1'b1;
				end
			else
			Exc = 1'b1;
			end
				
			DRAW_SLOT: begin
				write = 1'b1;
				
				if(X == slot_w - 1)begin
					Lxc = 1'b1;
					if(Y==slot_h - 1)
						Lyc = 1'b1;
					else
						Eyc = 1'b1;
				end
				else
					Exc = 1'b1;
			end
			DRAW_BIN: begin
				color = 9'b001001010;
				
				if (Y>=193 & Y<=212) begin
					if(X>=512 & X<=531) begin
						write = 1'b1;
						if(count_A >= 2'd1)
							color = 9'b111000000;
					end
					
					if(X>=547 & X<=566) begin
						write = 1'b1;
						if(count_A >= 2'd2)
							color = 9'b111000000;
					end
					
					if(X>=582 & X<=601) begin
						write = 1'b1;
						if(count_A >= 2'd3)
							color = 9'b111000000;
					end
				end
				
				if (Y>=341 & Y<=360) begin
					if(X>=512 & X<=531) begin
						write = 1'b1;
						if(count_B >= 2'd1)
							color = 9'b000000111;
					end
					
					if(X>=547 & X<=566) begin
						write = 1'b1;
						if(count_B >= 2'd2)
							color = 9'b000000111;
					end
					
					if(X>=582 & X<=601) begin
						write = 1'b1;
						if(count_B >= 2'd3)
							color = 9'b000000111;
					end
				end
				if(X==601)begin
					Lxc = 1'b1;
					
					if(Y==360)
						Lyc = 1'b1;
					else
						Eyc = 1'b1;
				end
				else
					Exc = 1'b1;
			end
			DRAW_TEXT: begin
				if(Y >= 25 & Y <= 40) begin
					if((X >= 380 & X <= 491) | (X >= 505 & X <= 616))
						write = 1'b1;
				end
				if (X==616) begin
					Lxc = 1'b1;
					if(Y == 40)
						Lyc =1'b1;
					else
						Eyc = 1'b1;
				end
				else
					Exc = 1'b1;
			end
			
			
			
		endcase
	end

	
endmodule


// n-bit up-counter with reset, load, and enable
module up_count (R, Clock, Resetn, L, E, Q);
    parameter n = 8;
    input wire [n-1:0] R;
    input wire Clock, Resetn, E, L;
    output reg [n-1:0] Q;

    always @ (posedge Clock)
        if (Resetn == 0)
            Q <= {n{1'b0}};
        else if (L == 1)
            Q <= R;
        else if (E)
            Q <= Q + 1'b1;
endmodule


// n-bit register with enable
module regn(R, Resetn, E, Clock, Q);
    parameter n = 8;
    input wire [n-1:0] R;
    input wire Resetn, E, Clock;
    output reg [n-1:0] Q;

    always @(posedge Clock)
        if (!Resetn)
            Q <= 0;
        else if (E)
            Q <= R;
endmodule