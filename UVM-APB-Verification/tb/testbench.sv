
`include "apb_if.sv"
`include "apb_assertions.sv"
`include "apb_pkg.sv"

import uvm_pkg::*;
import apb_pkg::*;

module apb_tb;

    logic PCLK;
    logic PRESETn;

    // APB Interface
    apb_if vif(PCLK, PRESETn);


    // APB Master
    apb_master master(
        .PCLK      (PCLK),
        .PRESETn   (PRESETn),

        .rw        (vif.rw),
        .transfer  (vif.transfer),
        .addr      (vif.addr),
        .wdata     (vif.wdata),
        .strb      (vif.strb),
        .txn_done  (vif.txn_done),
        .rdata     (vif.rdata),

        .PSEL      (vif.PSEL),
        .PENABLE   (vif.PENABLE),
        .PWRITE    (vif.PWRITE),
        .PWDATA    (vif.PWDATA),
        .PADDR     (vif.PADDR),
        .PPROT     (vif.PPROT),
        .PSTRB     (vif.PSTRB),
        .PRDATA    (vif.PRDATA),
        .PREADY    (vif.PREADY),
        .PSLVERR   (vif.PSLVERR)
    );


    // APB Slave
    apb_slave slave(
        .PCLK      (PCLK),
        .PRESETn   (PRESETn),

        .PSEL      (vif.PSEL),
        .PENABLE   (vif.PENABLE),
        .PWRITE    (vif.PWRITE),
        .PWDATA    (vif.PWDATA),
        .PADDR     (vif.PADDR),
        .PPROT     (vif.PPROT),
        .PSTRB     (vif.PSTRB),

        .PRDATA    (vif.PRDATA),
        .PREADY    (vif.PREADY),
        .PSLVERR   (vif.PSLVERR)
    );


    // APB Protocol Assertions
	apb_assertions assertions(vif);


    // Clock Generation
    initial begin
        PCLK = 0;
        forever #5 PCLK = ~PCLK;
    end


    // Reset Generation
    initial begin
        PRESETn = 0;

        repeat (2)
            @(posedge PCLK);

        PRESETn = 1;
    end


    // UVM Startup
    initial begin

        uvm_config_db #(virtual apb_if)::set(
            null,
            "*",
            "vif",
            vif
        );

        run_test("apb_test");

    end

endmodule
