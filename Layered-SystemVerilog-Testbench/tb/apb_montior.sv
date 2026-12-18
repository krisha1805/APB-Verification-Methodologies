class apb_monitor;
	virtual apb_if vif;
	mailbox #(apb_transaction) mon2sb;
	apb_transaction tr;
  
  function new(mailbox #(apb_transaction) mon2sb, virtual apb_if vif);
		this.vif = vif;
		this.mon2sb = mon2sb;
	endfunction

task run();
	forever begin
	@(posedge vif.PCLK);


	tr = new();
	if(vif.PSEL && vif.PENABLE && vif.PREADY)
	begin

tr.rw      = vif.PWRITE;
tr.addr    = vif.PADDR;
tr.wdata   = vif.PWDATA;
tr.rdata   = vif.PRDATA;
tr.strb    = vif.PSTRB;
tr.pslverr = vif.PSLVERR;

mon2sb.put(tr);
	 end 
    end
  endtask
endclass