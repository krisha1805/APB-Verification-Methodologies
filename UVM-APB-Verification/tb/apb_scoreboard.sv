
class apb_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(apb_scoreboard)

    uvm_analysis_imp #(apb_seq_item, apb_scoreboard) analysis_imp;

    // Expected register model
    logic [31:0] exp_ctrl;
    logic [31:0] exp_status;
    logic [31:0] exp_data;
    logic [31:0] exp_config;

    // Scoreboard counters
    int unsigned total_transactions;
    int unsigned read_transactions;
    int unsigned write_transactions;
    int unsigned passed_transactions;
    int unsigned failed_transactions;


    function new(string name = "apb_scoreboard",
                 uvm_component parent = null);

        super.new(name, parent);
        analysis_imp = new("analysis_imp", this);

    endfunction


    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        exp_ctrl   = 32'h0;
        exp_status = 32'h0;
        exp_data   = 32'h0;
        exp_config = 32'h0;

        total_transactions = 0;
        read_transactions = 0;
        write_transactions = 0;
        passed_transactions = 0;
        failed_transactions = 0;

    endfunction


    // Receive completed transactions from monitor
    function void write(apb_seq_item tr);

        total_transactions++;

        if (tr.rw) begin

            write_transactions++;

            case (tr.addr)

                32'h00: begin

                    check_error(
                        "CTRL WRITE",
                        1'b0,
                        tr.addr,
                        tr.pslverr
                    );

                    if (tr.pslverr === 1'b0)
                        exp_ctrl = tr.wdata;

                end


                32'h08: begin

                    check_error(
                        "DATA WRITE",
                        1'b0,
                        tr.addr,
                        tr.pslverr
                    );

                    if (tr.pslverr === 1'b0)
                        update_strb(
                            exp_data,
                            tr.wdata,
                            tr.strb
                        );

                end


                32'h0C: begin

                    check_error(
                        "CONFIG WRITE",
                        1'b0,
                        tr.addr,
                        tr.pslverr
                    );

                    if (tr.pslverr === 1'b0)
                        exp_config = tr.wdata;

                end


                32'h04: begin

                    check_error(
                        "STATUS WRITE",
                        1'b1,
                        tr.addr,
                        tr.pslverr
                    );

                end


                default: begin

                    check_error(
                        "INVALID WRITE",
                        1'b1,
                        tr.addr,
                        tr.pslverr
                    );

                end

            endcase

        end

        else begin

            read_transactions++;

            case (tr.addr)

                32'h00:
                    compare(
                        "CTRL",
                        exp_ctrl,
                        tr.rdata,
                        tr.addr,
                        tr.pslverr
                    );

                32'h04:
                    compare(
                        "STATUS",
                        exp_status,
                        tr.rdata,
                        tr.addr,
                        tr.pslverr
                    );

                32'h08:
                    compare(
                        "DATA",
                        exp_data,
                        tr.rdata,
                        tr.addr,
                        tr.pslverr
                    );

                32'h0C:
                    compare(
                        "CONFIG",
                        exp_config,
                        tr.rdata,
                        tr.addr,
                        tr.pslverr
                    );

                default:
                    check_error(
                        "INVALID READ",
                        1'b1,
                        tr.addr,
                        tr.pslverr
                    );

            endcase

        end

    endfunction


    // Update expected DATA register using PSTRB
    function void update_strb(
        ref logic [31:0] expected,
        input logic [31:0] wdata,
        input logic [3:0] strb
    );

        if (strb[0])
            expected[7:0] = wdata[7:0];

        if (strb[1])
            expected[15:8] = wdata[15:8];

        if (strb[2])
            expected[23:16] = wdata[23:16];

        if (strb[3])
            expected[31:24] = wdata[31:24];

    endfunction


    // Record transaction result
    function void record_result(
        input string test_name,
        input bit result
    );

        if (result) begin

            passed_transactions++;

            `uvm_info("APB_SCOREBOARD",
                      $sformatf("%s : PASS", test_name),
                      UVM_MEDIUM)

        end

        else begin

            failed_transactions++;

            `uvm_error("APB_SCOREBOARD",
                       $sformatf("%s : FAIL", test_name))

        end

    endfunction


    // Check PSLVERR response
    function void check_error(
        input string test_name,
        input logic expected_error,
        input logic [31:0] addr,
        input logic actual_error
    );

        bit result;

        result = (expected_error === actual_error);

        $display("\n========== SCOREBOARD ==========");
        $display("Test             : %s", test_name);
        $display("Address          : %h", addr);
        $display("Expected PSLVERR : %0d", expected_error);
        $display("Actual PSLVERR   : %0d", actual_error);

        if (result)
            $display("RESULT           : PASS");
        else
            $display("RESULT           : FAIL");

        $display("================================");

        record_result(test_name, result);

    endfunction


    // Compare expected and actual read data
    function void compare(
        input string reg_name,
        input logic [31:0] expected,
        input logic [31:0] actual,
        input logic [31:0] addr,
        input logic pslverr
    );

        bit result;

        result = (expected === actual) &&
                 (pslverr === 1'b0);

        $display("\n========== SCOREBOARD ==========");
        $display("Address  : %h", addr);
        $display("Register : %s", reg_name);
        $display("Expected : %h", expected);
        $display("Actual   : %h", actual);
        $display("PSLVERR  : %0d", pslverr);

        if (result)
            $display("RESULT   : PASS");
        else
            $display("RESULT   : FAIL");

        $display("================================");

        record_result(reg_name, result);

    endfunction


    // Final scoreboard summary
    function void report_phase(uvm_phase phase);

        super.report_phase(phase);

        `uvm_info("APB_SCOREBOARD",
                  "========== SCOREBOARD SUMMARY ==========",
                  UVM_NONE)

        `uvm_info("APB_SCOREBOARD",
                  $sformatf("Total Transactions : %0d",
                            total_transactions),
                  UVM_NONE)

        `uvm_info("APB_SCOREBOARD",
                  $sformatf("Read Transactions  : %0d",
                            read_transactions),
                  UVM_NONE)

        `uvm_info("APB_SCOREBOARD",
                  $sformatf("Write Transactions : %0d",
                            write_transactions),
                  UVM_NONE)

        `uvm_info("APB_SCOREBOARD",
                  $sformatf("Passed Transactions: %0d",
                            passed_transactions),
                  UVM_NONE)

        `uvm_info("APB_SCOREBOARD",
                  $sformatf("Failed Transactions: %0d",
                            failed_transactions),
                  UVM_NONE)

        if (failed_transactions == 0 &&
            total_transactions == passed_transactions) begin

            `uvm_info("APB_SCOREBOARD",
                      "FINAL SCOREBOARD STATUS: ALL TESTS PASSED",
                      UVM_NONE)

        end

        else begin

            `uvm_error("APB_SCOREBOARD",
                       "FINAL SCOREBOARD STATUS: TESTS FAILED")

        end

        `uvm_info("APB_SCOREBOARD",
                  "=========================================",
                  UVM_NONE)

    endfunction

endclass
