
`timescale 1ns / 1ps

module tb_cache_lru;

    logic clk;
    logic rst;

    logic update_enable;
    logic [6:0] update_index;
    logic accessed_way;

    logic [6:0] read_index;
    logic victim_way;

    cache_lru dut (
        .clk(clk),
        .rst(rst),
        .update_enable(update_enable),
        .update_index(update_index),
        .accessed_way(accessed_way),
        .read_index(read_index),
        .victim_way(victim_way)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin

        rst = 1;
        update_enable = 0;
        update_index = 0;
        accessed_way = 0;
        read_index = 0;

        // ----------------------------------
        // RESET
        // ----------------------------------

        @(negedge clk);
        rst = 0;

        #1;

        // ----------------------------------
        // TEST 1: Initial state
        // All sets should select Way 0
        // ----------------------------------

        read_index = 7'd5;
        #1;

        if (victim_way === 1'b0)
            $display("TEST 1 PASSED: Initial victim is Way 0");
        else
            $fatal(1, "TEST 1 FAILED");

        // ----------------------------------
        // TEST 2: Access Way 0 in Set 5
        // Way 1 becomes LRU
        // ----------------------------------

        @(negedge clk);
        update_enable = 1;
        update_index = 7'd5;
        accessed_way = 0;

        @(negedge clk);
        update_enable = 0;

        #1;

        if (victim_way === 1'b1)
            $display("TEST 2 PASSED: Way 1 becomes LRU");
        else
            $fatal(1, "TEST 2 FAILED");

        // ----------------------------------
        // TEST 3: Access Way 1 in Set 5
        // Way 0 becomes LRU
        // ----------------------------------

        @(negedge clk);
        update_enable = 1;
        update_index = 7'd5;
        accessed_way = 1;

        @(negedge clk);
        update_enable = 0;

        #1;

        if (victim_way === 1'b0)
            $display("TEST 3 PASSED: Way 0 becomes LRU");
        else
            $fatal(1, "TEST 3 FAILED");

        // ----------------------------------
        // TEST 4: Set independence
        // Set 10 has not been accessed
        // ----------------------------------

        read_index = 7'd10;
        #1;

        if (victim_way === 1'b0)
            $display("TEST 4 PASSED: Set 10 remains independent");
        else
            $fatal(1, "TEST 4 FAILED");

        // ----------------------------------
        // TEST 5: Update Set 10 only
        // ----------------------------------

        @(negedge clk);
        update_enable = 1;
        update_index = 7'd10;
        accessed_way = 0;

        @(negedge clk);
        update_enable = 0;

        #1;

        if (victim_way === 1'b1)
            $display("TEST 5 PASSED: Set 10 updated correctly");
        else
            $fatal(1, "TEST 5 FAILED");

        // ----------------------------------
        // TEST 6: Set 5 remains unchanged
        // ----------------------------------

        read_index = 7'd5;
        #1;

        if (victim_way === 1'b0)
            $display("TEST 6 PASSED: Set 5 state preserved");
        else
            $fatal(1, "TEST 6 FAILED");

        $display("----------------------------------------");
        $display("ALL LRU TESTS PASSED!");
        $display("----------------------------------------");

        $finish;
    end

endmodule
