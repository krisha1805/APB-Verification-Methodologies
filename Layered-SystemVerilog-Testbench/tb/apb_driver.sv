  class apb_driver;

      virtual apb_if vif;
      mailbox #(apb_transaction) gen2drv;
      apb_transaction tr;

    function new(mailbox #(apb_transaction) gen2drv,
               virtual apb_if vif);
          this.gen2drv = gen2drv;
          this.vif        = vif;
      endfunction


      task run();

          forever begin

              // Wait for next transaction
              gen2drv.get(tr);



              // Drive transaction inputs
              vif.rw       = tr.rw;
              vif.addr     = tr.addr;
              vif.wdata    = tr.wdata;
              vif.strb     = tr.strb;
              vif.transfer = 1'b1;

              // Hold transfer for one clock
              @(posedge vif.PCLK);

              vif.transfer = 1'b0;

              // Wait until master finishes
              @(posedge vif.txn_done);

              // clearing values
              vif.rw    = 0;
              vif.addr  = '0;
              vif.wdata = '0;
              vif.strb  = '0;

          end

      endtask

  endclass