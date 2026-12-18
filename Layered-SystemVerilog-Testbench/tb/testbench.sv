
	// Code your testbench here


`include "apb_if.sv"
      
`include "apb_transaction.sv"
`include "apb_generator.sv"
`include "apb_driver.sv"
`include "apb_monitor.sv"
`include "apb_scoreboard.sv"
`include "apb_env.sv"
`include "apb_assertions.sv"
`include "apb_coverage.sv"
	module apb_tb();
logic PCLK;
logic PRESETn;


apb_if vif(PCLK, PRESETn);
apb_assertions assertions(
    .vif(vif)
);
      apb_coverage coverage(.vif(vif));
apb_master master(
    .PCLK(PCLK),
  .PRESETn(PRESETn),

    // Driver -> Master
      .rw(vif.rw),
      .transfer(vif.transfer),
      .addr(vif.addr),
    .wdata(vif.wdata),
    .strb(vif.strb),
    .txn_done(vif.txn_done),
  .rdata(vif.rdata),

    // APB Bus
    .PSEL(vif.PSEL),
    .PENABLE(vif.PENABLE),
    .PWRITE(vif.PWRITE),
    .PWDATA(vif.PWDATA),
    .PADDR(vif.PADDR),
    .PPROT(vif.PPROT),
    .PSTRB(vif.PSTRB),
    .PRDATA(vif.PRDATA),
    .PREADY(vif.PREADY),
    .PSLVERR(vif.PSLVERR)

    
);


apb_slave slave(
    .PCLK(PCLK),
    .PRESETn(PRESETn),

    .PSEL(vif.PSEL),
    .PENABLE(vif.PENABLE),
    .PWRITE(vif.PWRITE),
    .PWDATA(vif.PWDATA),
    .PADDR(vif.PADDR),
    .PPROT(vif.PPROT),
    .PSTRB(vif.PSTRB),

    .PRDATA(vif.PRDATA),
    .PREADY(vif.PREADY),
    .PSLVERR(vif.PSLVERR)
);


apb_env env;


// CLOCK
initial begin
    PCLK = 0;

    forever #5 PCLK = ~PCLK;
end


// RESET
initial begin

    PRESETn = 0;

    vif.rw       = 0;
    vif.transfer = 0;
    vif.addr     = 0;
    vif.wdata    = 0;
    vif.strb     = 0;

    repeat(2) @(posedge PCLK);

    PRESETn = 1;

end


// TEST
initial begin

    env = new(vif);

    env.run();

    coverage.report();

    $finish;

end
//always @(vif.transfer)
  //  $display("[%0t] TB: vif.transfer changed to %0b", $time, vif.transfer);
      

	  initial begin
		$dumpfile("apb_wave.vcd");
		$dumpvars(0, apb_tb);    
	end



	endmodule	