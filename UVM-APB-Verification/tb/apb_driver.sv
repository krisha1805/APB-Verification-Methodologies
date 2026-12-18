class apb_driver extends uvm_driver#(apb_seq_item);
	`uvm_component_utils(apb_driver)
	virtual apb_if vif;
	
	function new(string name = "apb_driver", uvm_component parent = null);
		super.new(name,parent);
	endfunction
	
	function void build_phase (uvm_phase phase);
		super.build_phase(phase);
		
        if (!uvm_config_db #(virtual apb_if)::get(this,"","vif",vif))
        begin
            `uvm_fatal("NO_VIF","Virtual interface not found")
        end
		
	endfunction
	
	task run_phase(uvm_phase phase);
		forever begin
		seq_item_port.get_next_item(req);
			@(negedge vif.PCLK);
            // Drive transaction inputs
            vif.rw       = req.rw;
            vif.addr     = req.addr;
            vif.wdata    = req.wdata;
            vif.strb     = req.strb;
            vif.transfer = 1'b1;

            // Hold transfer for one clock
            @(posedge vif.PCLK);
			@(posedge vif.PCLK);
            vif.transfer = 1'b0;

            // Wait until master finishes
            @(posedge vif.txn_done);


			`uvm_info("APB_DRIVER","Transaction Complete",UVM_MEDIUM)

            // Optional cleanup
            vif.rw    = 0;
            vif.addr  = '0;
            vif.wdata = '0;
			vif.strb = '0;
		seq_item_port.item_done();
		end
	endtask
	
endclass