class apb_transaction;

    rand bit        rw;
    rand bit [31:0] addr;
    rand bit [31:0] wdata;
    rand bit [3:0]  strb;

         bit [31:0] rdata;
         bit        pslverr;
  
  constraint addr_c {
    addr inside {
        32'h00,
        32'h04,
        32'h08,
        32'h0C
    };
}
  
  constraint rw_c {
    rw dist {
        1 := 50,
        0 := 50
    };
}
  
  constraint strb_c {

    if(!rw)
        strb == 4'b0000;

    else if(addr == 32'h08)
        strb inside {[4'b0001 : 4'b1111]};

    else
        strb == 4'b1111;
}
  
  

endclass