module apb_slave_interface(
	input pclk,preset_n,pwrite_i,psel_i,penable_i,ss_i,receive_data_i,tip_i,
	input [2:0]paddr_i,
	input [7:0]pwdata_i,miso_data_i,
	
	output  mstr_o,cpol_o,cpha_o,lsbfe_o,spiswai_o,pready_o,pslverr_o,
	output reg send_data_o,spi_interrupt_request_o,
	output reg [7:0]prdata_o,
	output  reg [7:0]mosi_data_o,
	output  [2:0]sppr_o,spr_o,
	output  reg [1:0]spi_mode_o);
	
	parameter 	idle=2'b00,
				setup=2'b01,
				enable=2'b10,
				spi_run=2'b00,
				spi_wait=2'b01,
				spi_stop=2'b10;
	
	parameter 	cr2_mask=8'b0001_1011,
				br_mask=8'b0111_0111;
				
	reg [1:0]next_mode,state,next_state;
	reg [7:0]spi_cr_1,spi_cr_2,spi_br,spi_sr,spi_dr;
	
	wire sptef,spif,spe,modfen,modf,ssoe,wr_enb,rd_enb,spie,sptie;
	
	assign sptie =spi_cr_1[5];
	assign mstr_o=spi_cr_1[4];
	assign cpol_o=spi_cr_1[3];
	assign cpha_o=spi_cr_1[2];
	assign lsbfe_o=spi_cr_1[0];
	assign ssoe=spi_cr_1[1];
	assign spie=spi_cr_1[7];
	assign spe=spi_cr_1[6];
	assign modfen=spi_cr_2[4];
	assign spiswai_o=spi_cr_2[1];
	assign sppr_o=spi_br[6:4];
	assign spr_o=spi_br[2:0];
	
	assign wr_enb=pwrite_i&&(state==enable); // it can be this -> wr_enb=pwrite_i&&psel_i&&penable_i;
	assign rd_enb=!pwrite_i&&(state==enable);
	assign pready_o=(state==enable)?1'b1:1'b0;
	assign pslverr_o=(state==enable)?~ tip_i:1'b0;
	
	always@(posedge pclk or negedge preset_n) //to update spi_mode_o
		begin
			if(!preset_n)
				spi_mode_o<=spi_run;
			else
				spi_mode_o<= next_mode;
		end
		
	always@(*) 
		begin
			case(spi_mode_o)
				spi_run:begin
							if(!spe)
								next_mode=spi_wait;
							else 
								 next_mode=spi_run;
						end
				
				spi_wait:begin
							if(spe)
								next_mode=spi_run;
							else if(spiswai_o)
								next_mode=spi_stop;
							else 
								next_mode=spi_wait; //doubt does it should go to spi_run or be in spi_wait
						end
				
				spi_stop:begin
							if(spe)
								next_mode=spi_run;
							else if(!spiswai_o)
								next_mode=spi_wait;
							else
								next_mode=spi_stop;
						end
						
				default:next_mode=spi_run;
			endcase
		end
	
	
	always@(posedge pclk or negedge preset_n) //logic for apb slave interface 
		begin
			if(!preset_n)
				state<=idle;
			else 
				state<=next_state;
		end
		
	always@(*)
		begin
			case(state)
				idle:	begin
							if(psel_i&&!penable_i)
								next_state=setup;
							else
								next_state=idle;
						end
				
				setup:	begin
							if(psel_i&&penable_i)
								next_state=enable;
							else if(psel_i&&!penable_i)
								next_state=setup;
							else
								next_state=idle;
						end
				enable:	begin
							if(psel_i)
								next_state=setup;
							else 
								next_state=idle;
						end
						
				default:next_state=idle;
			endcase
		end
		
	always@(posedge pclk or negedge preset_n) //spi_cr_1
		begin
			if(!preset_n)
				spi_cr_1<=8'h04;
			else if(wr_enb)
				begin
					if(paddr_i==3'b000)
						spi_cr_1<=pwdata_i;
					else
						spi_cr_1<=spi_cr_1;
				end
		end
	
	always@(posedge pclk or negedge preset_n) // spi_cr_2
		begin
			if(!preset_n)
				spi_cr_2<=8'h00;
			else if(wr_enb)
				begin
					if(paddr_i==3'b001)
						spi_cr_2<=(pwdata_i&cr2_mask);
					else
						spi_cr_2<=spi_cr_2;
				end
		end
		
	always@(posedge pclk or negedge preset_n) // spi_br
		begin
			if(!preset_n)
				spi_br<=8'h00;
			else if(wr_enb)
				begin
					if(paddr_i==3'b010)
						spi_br<=(pwdata_i&br_mask);
					else
						spi_br<=spi_br;
				end
		end
	
	
	always@(posedge pclk or negedge preset_n) //for spi_dr
		begin
			if(!preset_n)
				spi_dr<=8'b0;
			else if(wr_enb)
				begin	
					if(paddr_i==3'b101)
						spi_dr<=pwdata_i;
					else	
						spi_dr<=spi_dr;
				end
			else if((spi_dr==pwdata_i)&&(spi_dr!=miso_data_i)&&((spi_mode_o==spi_run)||(spi_mode_o==spi_wait)))
				spi_dr<=8'b0;
			else if(((spi_mode_o==spi_run)||(spi_mode_o==spi_wait))&&receive_data_i)
				spi_dr<=miso_data_i;
			else
				spi_dr<=spi_dr;
		end
		
	always@(*) //for spi_sr
		begin
			if(!preset_n)
				spi_sr=8'b00100000;
			else
				spi_sr=({spif,1'b0,sptef,modf,4'b0});
		end
	
	assign sptef=(spi_dr==8'b0)?1:0;
	assign spif=(spi_dr!=8'b0)?1:0;
	assign modf=(!ss_i&&mstr_o&&modfen&&!ssoe);
	
		
	always@(posedge pclk or negedge preset_n) //for send_data_o
		begin	
			if(!preset_n)
				send_data_o<=1'b0;
			else if(wr_enb)
				send_data_o<=1'b0;
			else if((~wr_enb)&&(spi_dr==pwdata_i)&&(spi_dr!=miso_data_i)&&((spi_mode_o==spi_run)||(spi_mode_o==spi_wait)))
				send_data_o<=1'b1;
			
			else
				send_data_o<=1'b0;
		end
	
	always@(posedge pclk or negedge preset_n) //for receive data
		begin
			if(!preset_n)
				mosi_data_o<=8'b0;
			else if ((spi_dr==pwdata_i)&&(spi_dr!=miso_data_i)&&((spi_mode_o==spi_run)||(spi_mode_o==spi_wait)))
				mosi_data_o<=spi_dr;
			else
				mosi_data_o<=mosi_data_o;
		end
	
	always@(*) //for prdata_o
		begin	
			if(rd_enb)
				begin
					case(paddr_i)
						3'd0:prdata_o=spi_cr_1;
						3'd1:prdata_o=spi_cr_2;
						3'd2:prdata_o=spi_br;
						3'd3:prdata_o=spi_sr;
						3'd5:prdata_o=spi_dr;
						3'd4:prdata_o=8'b0;
						3'd6:prdata_o=8'b0;
						3'd7:prdata_o=8'b0;
					default: prdata_o=8'b0;
					endcase
				end
			else
				prdata_o=8'b0;
		end
	
	always@(*)
		begin
			if(!spie&!sptie)
				spi_interrupt_request_o=1'b0;
			else if(!sptie&spie)
				spi_interrupt_request_o=spif|modf;
			else if(!spie &sptie)
				spi_interrupt_request_o=sptef;
			else 
				spi_interrupt_request_o=spif|modf|sptef;
		end
	
endmodule
