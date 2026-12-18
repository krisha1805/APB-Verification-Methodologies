
// Code your design here
module apb_master(
    input  logic        PCLK,
    input  logic        PRESETn,

    //from slave
    input  logic [31:0] PRDATA,
    input  logic         PREADY,
    input  logic         PSLVERR,

    //txn inputs
    input  logic         rw,        // 1 = write, 0 = read
    input  logic         transfer,
    input  logic [31:0]  addr,
    input  logic [31:0]  wdata,
	input  logic [3:0]   strb,

    //from master
    output logic         PSEL,
    output logic         PENABLE,
    output logic         PWRITE,
    output logic [31:0]  PWDATA,
    output logic [31:0]  PADDR,
    output logic [31:0]  rdata,     
    output logic [2:0]   PPROT,
  output logic [3:0]   PSTRB,
    output logic txn_done
);
  

    logic        rw_reg;
    logic [31:0] addr_reg;
    logic [31:0] wdata_reg;
    logic [31:0] rdata_reg;
	logic [3:0]  strb_reg;

typedef enum logic [1:0] {
    IDLE,
    SETUP,
    ACCESS
} state_t;

state_t present_state, next_state;

    // Single condition: true whenever a NEW transfer is being captured,
    // whether starting fresh from IDLE or chaining back-to-back from ACCESS.
    logic load_txn;
    assign load_txn = (present_state == IDLE   && transfer) ||
                       (present_state == ACCESS && PREADY && transfer);

always_ff @(posedge PCLK or negedge PRESETn)
begin
    if (!PRESETn)
    begin
        present_state <= IDLE;
        rw_reg        <= 1'b0;
        addr_reg      <= 32'b0;
        wdata_reg     <= 32'b0;
        rdata_reg     <= 32'b0;
        strb_reg      <= 4'b0000;
        txn_done      <= 1'b0;
    end
    else
    begin
        present_state <= next_state;
      //$display("[%0t] STATE: present=%0d next=%0d transfer=%0b",
       //  $time, present_state, next_state, transfer);

        // Default: no completion pulse
        txn_done <= 1'b0;

        if (load_txn)
        begin
            rw_reg    <= rw;
            addr_reg  <= addr;
            wdata_reg <= wdata;
            strb_reg  <= strb;
        end

        if (present_state == ACCESS && PREADY)
        begin
          //$display("[%0t] STATE: present=%0d next=%0d transfer=%0b",
       //  $time, present_state, next_state, transfer);
            txn_done <= 1'b1;

            if (!rw_reg)
            begin
                rdata_reg <= PRDATA;
                //$display("[%0t] MASTER CAPTURE: PRDATA=%h", $time, PRDATA);
            end
        end
    end
end

    always_comb begin
        next_state = present_state;

        // default outputs
        PSEL    = 1'b0;
        PENABLE = 1'b0;
        PWRITE  = rw_reg;
        PPROT   = 3'b000;
		
        PADDR   = addr_reg;
        PWDATA  = wdata_reg;
        rdata   = rdata_reg;
		
		PSTRB = rw_reg ? strb_reg : 4'b0000;
		
        case (present_state)
            IDLE: begin
                if (transfer)
                    next_state = SETUP;
            end

            SETUP: begin
                PSEL    = 1'b1;
                PENABLE = 1'b0;
                next_state = ACCESS;
            end

            ACCESS: begin
                PSEL    = 1'b1;
                PENABLE = 1'b1;
                if (PREADY) begin
					if(PSLVERR) $display("error received from completer");
					
                    if (transfer)
                        next_state = SETUP;  
                    else
                        next_state = IDLE;
                end
            end

            default:
                next_state = IDLE;
        endcase
    end
 // always @(transfer)
   // $display("[%0t] MASTER PORT: transfer changed to %0b", $time, transfer);

endmodule


module apb_slave(
    input  logic        PCLK,
    input  logic        PRESETn,

    // From Master
    input  logic        PSEL,
    input  logic        PENABLE,
    input  logic        PWRITE,
    input  logic [31:0] PWDATA,
    input  logic [31:0] PADDR,
    input  logic [2:0]  PPROT,
    input  logic [3:0]  PSTRB,

    // From Slave
    output logic [31:0] PRDATA,
    output logic        PREADY,
    output logic        PSLVERR
);

	parameter WAIT_CYCLES = 2;
	
    // Internal Registers

    logic [31:0] CTRL;
    logic [31:0] STATUS;
    logic [31:0] DATA;
    logic [31:0] CONFIG;

	logic [1:0] wait_count;

    // Read Logic + Default Outputs
always_comb
begin

        // Default outputs
        PSLVERR = 1'b0;          // No error
        PRDATA  = 32'h00000000;  // Default read value
		
		//wait states
		if(PSEL && PENABLE)
		begin
			if(wait_count < WAIT_CYCLES) PREADY=0;
			else PREADY=1;
		end
		else PREADY=1;

        // Valid Read Transfer
if(PSEL && PENABLE && PREADY &&!PWRITE)
begin
	//$display("[%0t] READ: PADDR=%h",$time, PADDR);
            case(PADDR)

                32'h00: PRDATA = CTRL;
                32'h04: PRDATA = STATUS;
                32'h08: PRDATA = DATA;
				32'h0C: PRDATA = CONFIG;

                default:
					begin
                    PRDATA = 32'h00000000;
					PSLVERR = 1'b1;
					end
            endcase
end

if(PSEL && PENABLE && PREADY && PWRITE )
//checking for write logic errors
	begin
		case(PADDR)
		        32'h00: ;
                32'h04: PSLVERR = 1'b1; 
                32'h08: ;
                32'h0C: ;
                default:
					PSLVERR = 1'b1;	
		endcase
	end

end

//wait count update seq
always_ff @(posedge PCLK or negedge PRESETn)
begin
	if (!PRESETn) wait_count<=0;
	else begin
		if (PSEL && PENABLE)
			begin
			if(wait_count < WAIT_CYCLES) wait_count <= wait_count + 1;
			end 
		else wait_count <= 0;
	end
end


    // Write Logic

always_ff @(posedge PCLK or negedge PRESETn)
begin
    if(!PRESETn)
    begin
        CTRL   <= 32'h0;
        STATUS <= 32'h0;
        DATA   <= 32'h0;
        CONFIG <= 32'h0;
    end
    else
    begin
        if(PSEL && PENABLE && PREADY && PWRITE && !PSLVERR)
        begin
            //$display("[%0t] WRITE: PADDR=%h",$time, PADDR);

            case(PADDR)

                32'h00: CTRL <= PWDATA;

                32'h04: ;
				// STATUS Register is read only

                32'h08: begin
						if (PSTRB[0])  DATA [7:0] <= PWDATA [7:0];
						if (PSTRB[1])  DATA [15:8] <= PWDATA [15:8];
						if (PSTRB[2])  DATA [23:16] <= PWDATA [23:16];
						if (PSTRB[3])  DATA [31:24] <= PWDATA [31:24];
						end

                32'h0C: CONFIG <= PWDATA;
				
				default: ; //invalid addrress and nothing gets written
							

            endcase
        end
    end
end

endmodule