class apb_monitor extends uvm_monitor;
	virtual apb_if vif;
	`uvm_component_utils(apb_monitor)
	uvm_analysis_port #(apb_seq_item) ap;
	apb_seq_item tr;
  	int unsigned wait_count = 0;
	
	function new(string name = "apb_monitor", uvm_component parent = null);
		super.new(name,parent);
		ap = new("ap", this);
		
		
	endfunction

	function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	if (!uvm_config_db # (virtual apb_if)::get(this,"","vif",vif))
		begin
			`uvm_fatal("NO INTERFACE","virtual interface not found");
		end

	endfunction
	
	task run_phase(uvm_phase phase);

    forever begin
        @(posedge vif.PCLK);

        if (!vif.PRESETn)
            wait_count = 0;

        else if (vif.PSEL && vif.PENABLE && !vif.PREADY)
            wait_count++;

        else if (vif.PSEL && vif.PENABLE && vif.PREADY)
        begin
            tr = apb_seq_item::type_id::create("tr");

            tr.rw          = vif.PWRITE;
            tr.addr        = vif.PADDR;
            tr.wdata       = vif.PWDATA;
            tr.rdata       = vif.PRDATA;
            tr.strb        = vif.PSTRB;
            tr.pslverr     = vif.PSLVERR;
            tr.wait_cycles = wait_count;

            ap.write(tr);

            wait_count = 0;
        end
    end

endtask


endclass