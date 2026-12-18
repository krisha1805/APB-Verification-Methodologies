//apb_coverage
module apb_coverage (apb_if vif);
covergroup paddr_rw_coverage @(posedge vif.PCLK iff(vif.PSEL && vif.PENABLE && vif.PREADY));

    cp_addr : coverpoint vif.PADDR
    {
        bins ctrl   = {32'h00};
        bins status = {32'h04};
        bins data   = {32'h08};
        bins config = {32'h0C};
        bins invalid = default;
    }

    cp_rw : coverpoint vif.PWRITE
    {
        bins read  = {1'b0};
        bins write = {1'b1};
    }

    cp_addr_x_cp_rw : cross cp_addr, cp_rw;

endgroup



          covergroup partial_writes_coverage @ (posedge vif.PCLK iff(vif.PSEL && vif.PENABLE && vif.PREADY && vif.PWRITE && vif.PADDR == 32'h08));
	cp_pstrb: coverpoint vif.PSTRB
	{
      bins all_patterns[] = {[4'b0001 : 4'b1111]};
	}	
endgroup

covergroup pslverr_coverage @(posedge vif.PCLK iff(vif.PSEL && vif.PENABLE && vif.PREADY));
	cp_pslverr: coverpoint vif.PSLVERR
	{
	bins no_error = {0};
	bins error = {1};
	}
endgroup

covergroup wait_state_coverage
  @(posedge vif.PCLK iff(vif.PSEL && vif.PENABLE));

    cp_wait : coverpoint slave.wait_count
    {
        bins zero = {0};
        bins one  = {1};
        bins two  = {2};
    }

endgroup



paddr_rw_coverage cg_cross = new();
partial_writes_coverage cg_pstrb = new();
pslverr_coverage cg_pslverr = new();
wait_state_coverage cg_wait = new();
          
task report();

    $display("\n========== COVERAGE REPORT ==========");

    $display("PADDR x PWRITE COVERAGE : %0.2f",
             cg_cross.get_coverage());

    $display("PSTRB COVERAGE           : %0.2f",
             cg_pstrb.get_coverage());

    $display("PSLVERR COVERAGE         : %0.2f",
             cg_pslverr.get_coverage());

    $display("=====================================\n");

endtask          
          
          
endmodule