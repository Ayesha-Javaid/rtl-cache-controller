
`timescale 1ns / 1ps

module tb_cache_tag_comparator;

    logic [20:0] requested_tag;

    logic [20:0] tag_way0;
    logic [20:0] tag_way1;

    logic valid_way0;
    logic valid_way1;

    logic hit_way0;
    logic hit_way1;

    logic cache_hit;
    logic cache_miss;

    // Device Under Test
    cache_tag_comparator dut (
        .requested_tag(requested_tag),

        .tag_way0(tag_way0),
        .tag_way1(tag_way1),

        .valid_way0(valid_way0),
        .valid_way1(valid_way1),

        .hit_way0(hit_way0),
        .hit_way1(hit_way1),

        .cache_hit(cache_hit),
        .cache_miss(cache_miss)
    );

    initial begin

        // Initial values
        requested_tag = 0;
        tag_way0 = 0;
        tag_way1 = 0;

        valid_way0 = 0;
        valid_way1 = 0;

        #10;

        // TEST 1: Hit in Way 0
        requested_tag = 21'h12345;

        tag_way0 = 21'h12345;
        tag_way1 = 21'h54321;

        valid_way0 = 1;
        valid_way1 = 1;

        #10;

        if (hit_way0 !== 1 || hit_way1 !== 0 ||
            cache_hit !== 1 || cache_miss !== 0)
            $fatal(1, "TEST 1 FAILED: Way 0 hit");

        $display("TEST 1 PASSED: Hit in Way 0");


        // TEST 2: Hit in Way 1
        requested_tag = 21'h54321;

        #10;

        if (hit_way0 !== 0 || hit_way1 !== 1 ||
            cache_hit !== 1 || cache_miss !== 0)
            $fatal(1, "TEST 2 FAILED: Way 1 hit");

        $display("TEST 2 PASSED: Hit in Way 1");


        // TEST 3: Neither way contains requested tag
        requested_tag = 21'hABCDE;

        #10;

        if (hit_way0 !== 0 || hit_way1 !== 0 ||
            cache_hit !== 0 || cache_miss !== 1)
            $fatal(1, "TEST 3 FAILED: Cache miss");

        $display("TEST 3 PASSED: Cache miss");


        // TEST 4: Matching tag but invalid entry
        requested_tag = 21'h12345;

        valid_way0 = 0;
        valid_way1 = 1;

        #10;

        if (hit_way0 !== 0 || hit_way1 !== 0 ||
            cache_hit !== 0 || cache_miss !== 1)
            $fatal(1, "TEST 4 FAILED: Invalid entry");

        $display("TEST 4 PASSED: Invalid entry rejected");

        $display("All cache tag comparator tests passed!");

        $finish;

    end

endmodule
