
module apb_assertions(apb_if vif);

localparam IDLE   = 2'b00;
localparam SETUP  = 2'b01;
localparam ACCESS = 2'b10;

//PHASE 1
// 1. Outputs inactive during reset: PSEL = 0,PENABLE = 0
property output_inactive_during_reset;
@(posedge vif.PCLK)
 !vif.PRESETn |-> (!vif.PSEL && !vif.PENABLE);
 endproperty

 
// 2. FSM ENTERS IDLE AFTER RESET
property fsm_idle_after_reset;
@(posedge vif.PCLK)
!vif.PRESETn |-> (master.present_state == IDLE);
endproperty

// 3. PENABLE IS HIGH, THEN PSEL MUST ALSO BE HIGH
property penable_high_then_psel_high;
@(posedge vif.PCLK)
vif.PENABLE |-> vif.PSEL;  
 endproperty
 
// 4.  ACCESS follows SETUP
property access_follows_setup;
@(posedge vif.PCLK)
(master.present_state == SETUP) |=> (master.present_state == ACCESS);
endproperty 
 
//5.  PSEL high during ACCESS
property psel_high_during_access;
@(posedge vif.PCLK)
(master.present_state == ACCESS) |-> (vif.PSEL==1'b1);
endproperty

//6. PENABLE low during SETUP
property penable_low_during_setup;
@(posedge vif.PCLK)
(master.present_state == SETUP) |-> !vif.PENABLE;
endproperty

//7. PENABLE high during ACCESS
property penable_high_during_access;
@(posedge vif.PCLK)
(master.present_state == ACCESS) |-> (vif.PENABLE==1'b1);
endproperty

//PHASE 2
//8. PADDR stable
property paddr_stable;
@(posedge vif.PCLK)
(master.present_state == ACCESS && vif.PREADY ==0) |-> $stable(vif.PADDR);
endproperty

//9. PWDATA stable
property pwdata_stable;
@(posedge vif.PCLK)
(master.present_state == ACCESS && vif.PREADY ==0) |-> $stable(vif.PWDATA);
endproperty

//10. PWRITE stable
property pwrite_stable;
@(posedge vif.PCLK)
(master.present_state == ACCESS && vif.PREADY ==0) |-> $stable(vif.PWRITE);
endproperty


//11. PSTRB stable
property pstrb_stable;
@(posedge vif.PCLK)
(master.present_state == ACCESS && vif.PREADY ==0) |-> $stable(vif.PSTRB);
endproperty

//phase3
//12. PSLVERR only during ACCESS
property pslverr_during_access_only;
@(posedge vif.PCLK)
(vif.PSLVERR==1'b1 |->(vif.PSEL && vif.PENABLE && vif.PREADY));
endproperty


//13. STATUS register is read-only -> write generates PSLVERR
property status_write_pslverr_high;
    @(posedge vif.PCLK)
    (vif.PSEL && vif.PENABLE && vif.PREADY &&
     vif.PWRITE &&
     vif.PADDR == 32'h04)
    |-> vif.PSLVERR;
endproperty


//14a. Valid READ address -> no PSLVERR
property valid_read_address_pslverr_low;
    @(posedge vif.PCLK)
    (vif.PSEL && vif.PENABLE && vif.PREADY &&
     !vif.PWRITE &&
     (vif.PADDR == 32'h00 ||
      vif.PADDR == 32'h04 ||
      vif.PADDR == 32'h08 ||
      vif.PADDR == 32'h0C))
    |-> !vif.PSLVERR;
endproperty

//14b. Valid WRITE address (CTRL, DATA, CONFIG) -> no PSLVERR
property valid_write_address_pslverr_low;
    @(posedge vif.PCLK)
    (vif.PSEL && vif.PENABLE && vif.PREADY &&
     vif.PWRITE &&
     (vif.PADDR == 32'h00 ||
      vif.PADDR == 32'h08 ||
      vif.PADDR == 32'h0C))
    |-> !vif.PSLVERR;
endproperty


//15.  Read doesn't modify registers
property read_doesnt_modify_registers;
@(posedge vif.PCLK)
!vif.PWRITE && vif.PSEL && vif.PENABLE && vif.PREADY|-> 
($stable(slave.CTRL) && $stable(slave.STATUS) && $stable(slave.DATA) && $stable(slave.CONFIG));
endproperty

//16. Invalid write doesn't modify registers

property invalid_write_doesnt_modify_registers;
@(posedge vif.PCLK)
(vif.PSEL && vif.PENABLE && vif.PREADY && vif.PWRITE && vif.PSLVERR)|-> 
($stable(slave.CTRL) && $stable(slave.STATUS) && $stable(slave.DATA) && $stable(slave.CONFIG));
endproperty


//17. Unselected bytes remain unchanged
//17a
property byte0_unselected_stable;
    @(posedge vif.PCLK)
    (vif.PSEL && vif.PENABLE && vif.PREADY && vif.PWRITE && vif.PADDR == 32'h08 && !vif.PSTRB[0])|-> 
	 $stable(slave.DATA[7:0]);
endproperty

//17b
property byte1_unselected_stable;
    @(posedge vif.PCLK)
    (vif.PSEL && vif.PENABLE && vif.PREADY && vif.PWRITE && vif.PADDR == 32'h08 && !vif.PSTRB[1])|-> 
	 $stable(slave.DATA[15:8]);
endproperty

//17c
property byte2_unselected_stable;
    @(posedge vif.PCLK)
    (vif.PSEL && vif.PENABLE && vif.PREADY && vif.PWRITE && vif.PADDR == 32'h08 && !vif.PSTRB[2])|-> 
	 $stable(slave.DATA[23:16]);
endproperty

//17d
property byte3_unselected_stable;
    @(posedge vif.PCLK)
    (vif.PSEL && vif.PENABLE && vif.PREADY && vif.PWRITE && vif.PADDR == 32'h08 && !vif.PSTRB[3])|-> 
	 $stable(slave.DATA[31:24]);
endproperty

assert property (output_inactive_during_reset)
	else
      $error("ASSERTION FAILED: outputs are ative during reset");
  
assert property (penable_high_then_psel_high)
	else
      $error("ASSERTION FAILED: PSEL is not high even if PENABLE is high");
  
assert property (fsm_idle_after_reset)
	else
      $error("ASSERTION FAILED: fsm did not enter idle state after reset");
  
assert property (access_follows_setup)
	else
      $error("ASSERTION FAILED: setup phase was not followed by access phase");
  
assert property (psel_high_during_access)
	else
      $error("ASSERTION FAILED: PSEL is not high during access phase");
  
assert property (penable_low_during_setup)
	else
      $error("ASSERTION FAILED: PENABLE is not low during setup");
  
assert property (penable_high_during_access)
	else
      $error("ASSERTION FAILED: PENABLE is not high during access");


assert property (paddr_stable)
	else
      $error("ASSERTION FAILED: PADDR changed during the ACCESS phase.");
        
assert property (pwdata_stable)
	else
      $error("ASSERTION FAILED: PWDATA changed during the ACCESS phase.");
        
assert property (pwrite_stable)
	else
      $error("ASSERTION FAILED: PWRITE changed during the ACCESS phase.");
        
assert property (pstrb_stable)
	else
      $error("ASSERTION FAILED: PSTRB changed during the ACCESS phase.");

assert property (pslverr_during_access_only)
	else
      $error("ASSERTION FAILED: PSLVERR should be high in access phase only");
  
assert property (valid_read_address_pslverr_low)
    else $error("Valid read generated PSLVERR.");

assert property (valid_write_address_pslverr_low)
    else $error("Valid write generated PSLVERR.");

assert property (status_write_pslverr_high)
    else $error("STATUS write did not generate PSLVERR.");

assert property (read_doesnt_modify_registers)
	else
      $error("ASSERTION FAILED: Read transaction modified one or more registers.");
 
assert property (invalid_write_doesnt_modify_registers)
	else
      $error("ASSERTION FAILED: Invalid write transaction modified one or more registers.");
  
assert property (byte0_unselected_stable)
    else
        $error("ASSERTION FAILED: Byte 0 of DATA changed even though PSTRB[0] was not asserted.");

assert property (byte1_unselected_stable)
    else
        $error("ASSERTION FAILED: Byte 1 of DATA changed even though PSTRB[1] was not asserted.");

assert property (byte2_unselected_stable)
    else
        $error("ASSERTION FAILED: Byte 2 of DATA changed even though PSTRB[2] was not asserted.");

assert property (byte3_unselected_stable)
    else
        $error("ASSERTION FAILED: Byte 3 of DATA changed even though PSTRB[3] was not asserted.");
endmodule