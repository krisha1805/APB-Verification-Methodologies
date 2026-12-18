interface apb_if(
    input logic PCLK,
    input logic PRESETn
);

    // Driver -> Master signals
    logic        rw;
    logic        transfer;
    logic [31:0] addr;
    logic [31:0] wdata;
  logic [31:0] rdata;
    logic [3:0]  strb;
    logic        txn_done;

    // APB Bus signals
    logic        PSEL;
    logic        PENABLE;
    logic        PWRITE;
    logic [31:0] PWDATA;
    logic [31:0] PADDR;
    logic [2:0]  PPROT;
    logic [3:0]  PSTRB;
    logic [31:0] PRDATA;
    logic        PREADY;
    logic        PSLVERR;

endinterface