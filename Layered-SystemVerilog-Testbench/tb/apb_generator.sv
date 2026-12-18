class apb_generator;
	mailbox #(apb_transaction) gen2drv;
	apb_transaction tr;
  int generated_count = 0;
	
  function new(mailbox #(apb_transaction) gen2drv);
		this.gen2drv = gen2drv;
	endfunction
	

	task send_write(
	input logic [31:0] addr,
	input logic [31:0] data,
	input logic	[3:0] strb);
	
		tr=new();
	
		tr.rw = 1;
		tr.addr = addr;
		tr.wdata = data;
		tr.strb = strb;
	
		gen2drv.put(tr);
		generated_count++;
	
	endtask
	
	
	task send_read(
		input logic [31:0] addr);
	
		tr=new();
	
		tr.rw = 0;
		tr.addr = addr;
	
		gen2drv.put(tr);
		generated_count++;
	
	endtask
  task random_test(int num_txns);

    repeat(num_txns)
    begin

        tr = new();

        assert(tr.randomize())
        else
            $fatal("Transaction randomization failed");

        gen2drv.put(tr);
		generated_count++;

    end

endtask
	
	task run();
   
      random_test(500);     
endtask


endclass


