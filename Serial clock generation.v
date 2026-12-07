module spi_baud_gen(
	input pclk,preset_n,spiswai_i,cpol_i,cpha_i,ss_i,
	input [1:0]spi_mode_i,
	input [2:0]sppr_i,spr_i,
	output reg sclk_n,
	output reg miso_receive_sclk_o,miso_receive_sclk0_o,
	output reg mosi_send_sclk_o,mosi_send_sclk0_o,
	output [11:0] baudratedivisor);
	
	wire pre_sclk_s;
	reg [11:0] count_s;
	
	assign baudratedivisor=((sppr_i+1)*(2**(spr_i+1)));
	assign pre_sclk_s=(cpol_i)?1:0;
	
	//count and sclk gen
	
	always@(posedge pclk or negedge preset_n)
		begin
			if(!preset_n)
				begin	
					count_s<=12'b0;
					sclk_n<=pre_sclk_s;
				end
			else if((!ss_i&&!spiswai_i)&&(spi_mode_i==2'b00||spi_mode_i==2'b01))
				begin	
					if(count_s==(baudratedivisor/2)-2'b01)
						begin
							count_s<=12'b0;
							sclk_n<=~sclk_n;
						end
					else
						begin
							sclk_n<=sclk_n;
							count_s<=count_s+1;
						end
				end
			else
				begin
					sclk_n<=pre_sclk_s;
					count_s<=12'b0;
				end
		end
		
	// flag generation miso receive
	
	always@(posedge pclk or negedge preset_n)
		begin
			if(!preset_n)
				begin
					miso_receive_sclk_o<=0;
					miso_receive_sclk0_o<=0;
				end
			else 
			  begin
			        miso_receive_sclk_o<=0;
					miso_receive_sclk0_o<=0;
				
				
					if((!cpha_i&&cpol_i)||(cpha_i&&!cpol_i))
						begin
							if(sclk_n)
								begin
									if(count_s==(baudratedivisor/2)-2'b01)
										miso_receive_sclk0_o<=1;
									else
										miso_receive_sclk0_o<=0;
								end
						
							else
								miso_receive_sclk0_o<=0;
						end
					else if((!cpha_i&&!cpol_i)||(cpha_i&&cpol_i))
						begin	
							if(!sclk_n)
								begin
									if(count_s==(baudratedivisor/2)-2'b01)
										miso_receive_sclk_o<=1;
									else
										miso_receive_sclk_o<=0;
								end
							else
								miso_receive_sclk_o<=0;
						end
				end
		end
		
	// flag for mosi send
	
	always@(posedge pclk or negedge preset_n)
		begin
			if(!preset_n)
				begin
					mosi_send_sclk_o<=0;
					mosi_send_sclk0_o<=0;
				end
			else
			 begin
			    mosi_send_sclk_o<=0;
				mosi_send_sclk0_o<=0;
				
					if((!cpha_i&&cpol_i)||(cpha_i&&!cpol_i))
						begin
							if(sclk_n)
								begin
									if(count_s==(baudratedivisor/2)-2'b10)
										mosi_send_sclk0_o<=1;
									else
										mosi_send_sclk0_o<=0;
								end
							else
								mosi_send_sclk0_o<=0;
						end
					else if((!cpha_i&&!cpol_i)||(cpha_i&&cpol_i))
						begin	
							if(!sclk_n)
								begin
									if(count_s==(baudratedivisor/2)-2'b10)
										mosi_send_sclk_o<=1;
									else
										mosi_send_sclk_o<=0;
								end
							else
								mosi_send_sclk_o<=0;
						end
				end
		end
endmodule 


