
class apb_scoreboard;

    virtual apb_if vif;
    mailbox #(apb_transaction) mon2sb;
    apb_transaction tr;

    int checked_count = 0;
    int passed_count  = 0;
    int failed_count  = 0;

    logic [31:0] exp_ctrl;
    logic [31:0] exp_status;
    logic [31:0] exp_data;
    logic [31:0] exp_config;

    function new(
        mailbox #(apb_transaction) mon2sb,
        virtual apb_if vif
    );

        this.mon2sb = mon2sb;
        this.vif    = vif;

        exp_ctrl   = 32'h0;
        exp_status = 32'h0;
        exp_data   = 32'h0;
        exp_config = 32'h0;

    endfunction


    task run();

        forever begin

            mon2sb.get(tr);

            if(tr.rw)
begin
    case(tr.addr)

        32'h00: begin
            if(tr.pslverr === 1'b0)
            begin
                exp_ctrl = tr.wdata;
                passed_count++;
            end
            else
                failed_count++;
        end

        32'h08: begin
            if(tr.pslverr === 1'b0)
            begin
                update_strb(exp_data, tr.wdata, tr.strb);
                passed_count++;
            end
            else
                failed_count++;
        end

        32'h0C: begin
            if(tr.pslverr === 1'b0)
            begin
                exp_config = tr.wdata;
                passed_count++;
            end
            else
                failed_count++;
        end

        32'h04:
            check_error("STATUS WRITE", 1'b1);

        default:
            check_error("INVALID WRITE", 1'b1);

    endcase
end

            else
            begin
                case(tr.addr)

                    32'h00:
                        compare("CTRL", exp_ctrl, tr.rdata);

                    32'h04:
                        compare("STATUS", exp_status, tr.rdata);

                    32'h08:
                        compare("DATA", exp_data, tr.rdata);

                    32'h0C:
                        compare("CONFIG", exp_config, tr.rdata);

                    default:
                        check_error("INVALID READ", 1'b1);

                endcase
            end

            checked_count++;

        end

    endtask


    task update_strb(
        ref logic [31:0] expected,
        input logic [31:0] wdata,
        input logic [3:0] strb
    );

        if(strb[0])
            expected[7:0] = wdata[7:0];

        if(strb[1])
            expected[15:8] = wdata[15:8];

        if(strb[2])
            expected[23:16] = wdata[23:16];

        if(strb[3])
            expected[31:24] = wdata[31:24];

    endtask


    task check_error(
        input string test_name,
        input logic expected_error
    );

        $display("\n========== SCOREBOARD ==========");
        $display("Test             : %s", test_name);
        $display("Address          : %h", tr.addr);
        $display("Expected PSLVERR : %0d", expected_error);
        $display("Actual PSLVERR   : %0d", tr.pslverr);

        if(expected_error === tr.pslverr)
        begin
            passed_count++;
            $display("RESULT           : PASS");
        end
        else
        begin
            failed_count++;
            $display("RESULT           : FAIL");
        end

        $display("================================");

    endtask


    task compare(
        input string reg_name,
        input logic [31:0] expected,
        input logic [31:0] actual
    );

        $display("\n========== SCOREBOARD ==========");
        $display("Address  : %h", tr.addr);
        $display("Register : %s", reg_name);
        $display("Expected : %h", expected);
        $display("Actual   : %h", actual);
        $display("PSLVERR  : %0d", tr.pslverr);

        if((expected === actual) && (tr.pslverr === 1'b0))
        begin
            passed_count++;
            $display("RESULT   : PASS");
        end
        else
        begin
            failed_count++;
            $display("RESULT   : FAIL");
        end

        $display("================================");

    endtask


task report_summary(input int generated_count);

    $display("\n");
    $display("========== FINAL TEST SUMMARY ==========");
    $display("Total Transactions Generated : %0d", generated_count);
    $display("Total Transactions Checked   : %0d", checked_count);
    $display("Passed Transactions          : %0d", passed_count);
    $display("Failed Transactions          : %0d", failed_count);
    $display("----------------------------------------");

    if ((failed_count == 0) &&
        (checked_count == generated_count) &&
        (passed_count == checked_count))
        $display("TEST STATUS                  : PASS");
    else
        $display("TEST STATUS                  : FAIL");

    $display("========================================");

endtask

endclass
