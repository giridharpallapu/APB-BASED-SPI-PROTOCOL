module apb_spi_controller_tb();
  reg pclk,preset_n,pwrite,psel,penable;
  reg[2:0]paddr;
  reg[7:0]pwdata;
  reg miso;
  wire pready,spi_interrupt_request,pslverr,sclk,ss,mosi;
  wire[7:0]prdata;
  
apb_spi_controller DUT(.pclk(pclk),.preset_n(preset_n),.pwrite(pwrite),.psel(psel),
                       .penable(penable),.paddr(paddr),.pwdata(pwdata),.miso(miso),.pready(pready),
                       .spi_interrupt_request(spi_interrupt_request),.pslverr(pslverr),.sclk(sclk),
                       .ss(ss),.mosi(mosi),.prdata(prdata));

integer i;

always
  begin 
    pclk=0;
    #5;
   pclk=~pclk;
    #5;
 end

task initialize();
      begin 
       {preset_n,pwrite,psel,penable,paddr,pwdata,miso}=0;
      end
endtask

task reset();
  begin 
  @(negedge pclk)
    preset_n=1'b0;
 @(negedge pclk)
   preset_n=1'b1;
  end 
endtask

task write_stim(input [2:0]pa,input[7:0]pwda);
  begin 
   @(negedge pclk)
    pwdata=pwda;
    paddr=pa;
    pwrite=1'b1;
    psel=1'b1;
    @(negedge pclk)
    penable=1'b1;
	@(negedge pclk)
    psel=1'b0;
	penable=1'b0;
	end
endtask

task miso_input(input [7:0]mi);
   begin 
     for(i=0;i<8;i=i+1)
	   begin 
	    @(posedge sclk)
		 miso=mi[i];
	   end
   end
endtask

task read_stim(input [2:0]pa);
   begin 
   //apb setup phase
   @(negedge pclk)
    paddr=pa;
    pwrite=1'b0;
    psel=1'b1;
    penable=1'b0;
	
	//apb access phase
   @(negedge pclk)
    penable=1'b1;

   //complete the transaction
   @(negedge pclk)
    psel=1'b0;
    penable=1'b0;
   end
endtask

initial
   begin 
  initialize();
  reset();
  //#20;
  write_stim(3'b000,8'b11110010);//cr1
  //#20;
  read_stim(3'b000);
  //#20;
  write_stim(3'b001,8'b1011_0000);//cr2
  //#20;
  write_stim(3'b010,8'b1010_0001);//br
  //#20;
  write_stim(3'b101,8'b0000_0111);//dr //prdata not coming
  //#20;
  read_stim(3'b001);
  
  miso_input(8'b11011100);//lsb not working ,slverr not working
  
  wait(ss);
  @(negedge pclk)
  read_stim(3'b101);
  end
  
initial
  begin 
   $monitor("pwdata=%b,pradata=%b",pwdata,prdata);
  end
endmodule  
  
   	