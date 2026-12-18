class apb_env;
  
virtual apb_if vif;  
  
mailbox #(apb_transaction) gen2drv;
mailbox #(apb_transaction) mon2sb;

apb_generator gen;
apb_driver drv;
apb_monitor mon; 
apb_scoreboard sb;

	
	
function new (virtual apb_if vif);

	this.vif = vif;
	
    gen2drv = new();
    mon2sb= new();

    gen = new(gen2drv);
    drv = new(gen2drv, vif);
    mon = new(mon2sb, vif);
    sb = new(mon2sb, vif);

endfunction

task run();

    @(posedge vif.PRESETn);

    fork
        drv.run();
        mon.run();
        sb.run();
    join_none

    gen.run();

    $display("[%0t] ENV: Generator completed", $time);
    $display("Generated transactions = %0d",
             gen.generated_count);

    // Wait until scoreboard checks all generated transactions
    wait(sb.checked_count == gen.generated_count);

    $display("[%0t] ENV: Scoreboard completed", $time);
    $display("Checked transactions = %0d",
             sb.checked_count);

    $display("All transactions completed.");

    // Print final scoreboard summary
    sb.report_summary(gen.generated_count);

endtask



endclass