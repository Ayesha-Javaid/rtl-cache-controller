
`timescale 1ns / 1ps

module tb_cache_lookup_datapath;

    logic clk;
    logic rst;

    logic [31:0] lookup_address;

    logic tag_write_enable;
    logic tag_write_way;
    logic [6:0] tag_write_index;
    logic [20:0] tag_write_tag;

    logic [20:0] requested_tag;
    logic [6:0] set_index;
    logic [1:0] word_offset;
    logic [1:0] byte_offset;

    logic hit_way0;
    logic hit_way1;
    logic cache_hit;
    logic cache_miss;


    // Device Under Test
    cache_lookup_datapath dut (
        .clk(clk),
        .rst(rst),

        .lookup_address(lookup_address),

        .tag_write_enable(tag_write_enable),
        .tag_write_way(tag_write_way),
        .tag_write_index(tag_write_index),
        .tag_write_tag(tag_write_tag),

        .requested_tag(requested_tag),
        .set_index(set_index),
        .word_offset(word_offset),
        .byte_offset(byte_offset),

        .hit_way0(hit_way0),
        .hit_way1(hit_way1),
        .cache_hit(cache_hit),
        .cache_miss(cache_miss)
    );


    // 10 ns clock
    initial clk = 0;
    always #5 clk = ~clk;


    initial begin

        // Initialise signals
        rst = 1;
        lookup_address = 0;

        tag_write_enable = 0;
        tag_write_way = 0;
        tag_write_index = 0;
        tag_write_tag = 0;

        // Reset
        @(posedge clk);
        #1;
        @(negedge clk);
        rst = 0;


        // ---------------------------------
        // PRELOAD WAY 0, SET 5
        // ---------------------------------

        tag_write_enable = 1;
        tag_write_way = 0;
        tag_write_index = 7'd5;
        tag_write_tag = 21'h12345;

        @(posedge clk);
        #1;

        // ---------------------------------
        // PRELOAD WAY 1, SET 5
        // ---------------------------------

        @(negedge clk);

        tag_write_way = 1;
        tag_write_tag = 21'h54321;

        @(posedge clk);
        #1;

        @(negedge clk);
        tag_write_enable = 0;


        // ---------------------------------
        // TEST 1: HIT IN WAY 0
        // ---------------------------------

        lookup_address = {21'h12345, 7'd5, 4'b0000};

        #1;

        if (cache_hit !== 1 ||
            cache_miss !== 0 ||
            hit_way0 !== 1 ||
            hit_way1 !== 0)
            $fatal(1, "TEST 1 FAILED: Way 0 hit");

        $display("TEST 1 PASSED: Way 0 hit");


        // ---------------------------------
        // TEST 2: HIT IN WAY 1
        // ---------------------------------

        lookup_address = {21'h54321, 7'd5, 4'b1100};

        #1;

        if (cache_hit !== 1 ||
            cache_miss !== 0 ||
            hit_way0 !== 0 ||
            hit_way1 !== 1)
            $fatal(1, "TEST 2 FAILED: Way 1 hit");

        if (word_offset !== 2'b11 ||
            byte_offset !== 2'b00)
            $fatal(1, "TEST 2 FAILED: Address offsets");

        $display("TEST 2 PASSED: Way 1 hit and offsets");


        // ---------------------------------
        // TEST 3: MISS - TAG NOT PRESENT
        // ---------------------------------

        lookup_address = {21'hABCDE, 7'd5, 4'b0000};

        #1;

        if (cache_hit !== 0 || cache_miss !== 1)
            $fatal(1, "TEST 3 FAILED: Expected cache miss");

        $display("TEST 3 PASSED: Cache miss");


        // ---------------------------------
        // TEST 4: MISS - EMPTY SET
        // ---------------------------------

        lookup_address = {21'h12345, 7'd10, 4'b0000};

        #1;

        if (cache_hit !== 0 || cache_miss !== 1)
            $fatal(1, "TEST 4 FAILED: Expected miss in empty set");

        $display("TEST 4 PASSED: Empty set miss");


        $display("--------------------------------");
        $display("ALL CACHE LOOKUP TESTS PASSED!");
        $display("--------------------------------");

        $finish;

    end

endmodule
