`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/16/2026 04:08:00 PM
// Design Name: 
// Module Name: tb_cache_controller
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

module tb_cache_controller;

    logic clk, rst;

    logic cpu_req;
    logic [31:0] cpu_address;
    logic cpu_req_ready;
    logic cpu_resp_valid;

    logic [31:0] lookup_address;

    logic hit_way0, hit_way1;
    logic valid_way0, valid_way1;

    logic lru_victim;
    logic victim_way;

    logic refill_req;
    logic refill_done;

    logic lru_update;
    logic lru_update_way;

    logic cache_miss;

    cache_controller dut (
        .clk(clk),
        .rst(rst),

        .cpu_req(cpu_req),
        .cpu_address(cpu_address),
        .cpu_req_ready(cpu_req_ready),
        .cpu_resp_valid(cpu_resp_valid),

        .lookup_address(lookup_address),

        .hit_way0(hit_way0),
        .hit_way1(hit_way1),
        .valid_way0(valid_way0),
        .valid_way1(valid_way1),

        .lru_victim(lru_victim),
        .victim_way(victim_way),

        .refill_req(refill_req),
        .refill_done(refill_done),

        .lru_update(lru_update),
        .lru_update_way(lru_update_way),

        .cache_miss(cache_miss)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin

        rst = 1;

        cpu_req = 0;
        cpu_address = 0;

        hit_way0 = 0;
        hit_way1 = 0;

        valid_way0 = 0;
        valid_way1 = 0;

        lru_victim = 0;
        refill_done = 0;

        // --------------------------------
        // RESET
        // --------------------------------

        @(negedge clk);
        rst = 0;

        #1;

        // --------------------------------
        // TEST 1: Cache hit in Way 0
        // --------------------------------

        @(negedge clk);
        cpu_req = 1;
        cpu_address = 32'h0000_1234;

        @(negedge clk);
        cpu_req = 0;
        hit_way0 = 1;
        hit_way1 = 0;

        #1;

        if (lookup_address === 32'h0000_1234)
            $display("TEST 1A PASSED: CPU address captured");
        else
            $fatal(1, "TEST 1A FAILED");

        if (lru_update && !lru_update_way)
            $display("TEST 1B PASSED: Way 0 access updates LRU");
        else
            $fatal(1, "TEST 1B FAILED");

        @(posedge clk);
        #1;

        if (cpu_resp_valid)
            $display("TEST 1C PASSED: Hit response generated");
        else
            $fatal(1, "TEST 1C FAILED");

        @(negedge clk);
        hit_way0 = 0;

        // --------------------------------
        // TEST 2: Miss, Way 1 invalid
        // --------------------------------


        // --------------------------------
        // TEST 2: Miss, Way 1 invalid
        // --------------------------------

        valid_way0 = 1;
        valid_way1 = 0;
        lru_victim = 0;

        // Wait until controller can accept request
        @(negedge clk);
        while (cpu_req_ready !== 1'b1)
            @(negedge clk);

        cpu_address = 32'h0000_5678;
        cpu_req = 1;

        // Request accepted at rising edge
        @(posedge clk);
        @(negedge clk);
        cpu_req = 0;

        // LOOKUP -> MISS
        @(posedge clk);
        #1;

        if (cache_miss)
            $display("TEST 2A PASSED: Cache miss detected");
        else
            $fatal(1, "TEST 2A FAILED");


        // MISS -> WAIT_REFILL
        @(posedge clk);
        #1;

        if (refill_req && victim_way == 1)
            $display("TEST 2B PASSED: Invalid Way 1 selected");
        else
            $fatal(1, "TEST 2B FAILED");

        // Complete refill
        @(negedge clk);
        refill_done = 1;

        #1;

        if (lru_update && lru_update_way)
            $display("TEST 2C PASSED: Refilled Way 1 updates LRU");
        else
            $fatal(1, "TEST 2C FAILED");

        @(posedge clk);
        #1;

        if (cpu_resp_valid)
            $display("TEST 2D PASSED: Miss request completed");
        else
            $fatal(1, "TEST 2D FAILED");

        @(negedge clk);
        refill_done = 0;

        // --------------------------------
        // TEST 3: Both ways valid
        // LRU selects Way 0
        // --------------------------------


        // --------------------------------
        // TEST 3: Both ways valid
        // LRU selects Way 0
        // --------------------------------

        valid_way0 = 1;
        valid_way1 = 1;
        lru_victim = 0;

        // Wait until controller can accept request
        @(negedge clk);
        while (cpu_req_ready !== 1'b1)
            @(negedge clk);

        cpu_address = 32'h0000_ABCD;
        cpu_req = 1;

        @(posedge clk);
        @(negedge clk);
        cpu_req = 0;

        // LOOKUP -> MISS
        @(posedge clk);
        #1;

        if (cache_miss)
            $display("TEST 3A PASSED: Full-set miss detected");
        else
            $fatal(1, "TEST 3A FAILED");


        @(posedge clk);
        #1;

        if (refill_req && victim_way == 0)
            $display("TEST 3B PASSED: LRU selects Way 0");
        else
            $fatal(1, "TEST 3B FAILED");

        @(negedge clk);
        refill_done = 1;

        @(posedge clk);
        #1;

        if (cpu_resp_valid)
            $display("TEST 3C PASSED: Eviction/refill request completed");
        else
            $fatal(1, "TEST 3C FAILED");

        $display("----------------------------------------");
        $display("ALL CACHE CONTROLLER TESTS PASSED!");
        $display("----------------------------------------");

        $finish;
    end

endmodule
