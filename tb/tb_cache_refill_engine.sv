`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/17/2026 04:37:31 PM
// Design Name: 
// Module Name: tb_cache_refill_engine
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////



`timescale 1ns / 1ps

module tb_cache_refill_engine;

    logic clk = 0;
    logic rst;

    logic start;
    logic start_ready;
    logic [31:0] miss_address;

    logic mem_req_valid;
    logic mem_req_ready;
    logic [31:0] mem_req_addr;

    logic mem_resp_valid;
    logic mem_resp_ready;
    logic [127:0] mem_resp_data;

    logic refill_done;
    logic [127:0] refill_line;
    logic [31:0] refill_line_address;

    logic busy;

    always #5 clk = ~clk;

    cache_refill_engine dut (
        .clk(clk),
        .rst(rst),

        .start(start),
        .start_ready(start_ready),
        .miss_address(miss_address),

        .mem_req_valid(mem_req_valid),
        .mem_req_ready(mem_req_ready),
        .mem_req_addr(mem_req_addr),

        .mem_resp_valid(mem_resp_valid),
        .mem_resp_ready(mem_resp_ready),
        .mem_resp_data(mem_resp_data),

        .refill_done(refill_done),
        .refill_line(refill_line),
        .refill_line_address(refill_line_address),

        .busy(busy)
    );

    initial begin

        rst = 1;
        start = 0;
        miss_address = 0;
        mem_req_ready = 0;
        mem_resp_valid = 0;
        mem_resp_data = 0;

        repeat (2) @(posedge clk);
        @(negedge clk);
        rst = 0;

        // TEST 1: Request acceptance and address alignment
        wait (start_ready);
        @(negedge clk);
        miss_address = 32'h0000_123C;
        start = 1;

        @(posedge clk);
        @(negedge clk);
        start = 0;

        if (!mem_req_valid)
            $fatal(1, "TEST 1 FAILED: Memory request not asserted");

        if (mem_req_addr !== 32'h0000_1230)
            $fatal(1, "TEST 1 FAILED: Incorrect aligned address");

        $display("TEST 1 PASSED: Request address aligned correctly");

        // TEST 2: Request must remain valid while memory is not ready
        repeat (2) begin
            @(posedge clk);
            #1;
            if (!mem_req_valid)
                $fatal(1, "TEST 2 FAILED: Request was not held");
        end

        $display("TEST 2 PASSED: Request held during memory stall");

        // Memory accepts request
        @(negedge clk);
        mem_req_ready = 1;

        @(posedge clk);
        @(negedge clk);
        mem_req_ready = 0;

        if (!mem_resp_ready)
            $fatal(1, "TEST 3 FAILED: Response channel not ready");

        $display("TEST 3 PASSED: Engine waiting for memory response");

        // TEST 4: Return a complete cache line
        mem_resp_data = 128'h01234567_89ABCDEF_FEDCBA98_76543210;
        mem_resp_valid = 1;

        @(posedge clk);
        @(negedge clk);
        mem_resp_valid = 0;

        #1;
        if (!refill_done)
            $fatal(1, "TEST 4 FAILED: Refill completion not asserted");

        if (refill_line !==
            128'h01234567_89ABCDEF_FEDCBA98_76543210)
            $fatal(1, "TEST 4 FAILED: Incorrect refill data");

        if (refill_line_address !== 32'h0000_1230)
            $fatal(1, "TEST 4 FAILED: Incorrect refill address");

        $display("TEST 4 PASSED: Refill data and address captured");

        // TEST 5: Completion pulse and return to idle
        @(posedge clk);
        @(negedge clk);
        #1;

        if (refill_done)
            $fatal(1, "TEST 5 FAILED: Completion was not a one-cycle pulse");

        if (!start_ready || busy)
            $fatal(1, "TEST 5 FAILED: Engine did not return to idle");

        $display("TEST 5 PASSED: Engine returned to idle");
        $display("ALL CACHE REFILL ENGINE TESTS PASSED!");

        $finish;
    end

endmodule

