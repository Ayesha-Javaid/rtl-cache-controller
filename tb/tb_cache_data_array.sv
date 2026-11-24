
`timescale 1ns / 1ps

module tb_cache_data_array;

    logic clk;

    logic write_enable;
    logic write_way;
    logic [6:0] write_index;
    logic [127:0] write_data;

    logic [6:0] read_index;
    logic [127:0] line_way0;
    logic [127:0] line_way1;

    cache_data_array dut (
        .clk(clk),
        .write_enable(write_enable),
        .write_way(write_way),
        .write_index(write_index),
        .write_data(write_data),
        .read_index(read_index),
        .line_way0(line_way0),
        .line_way1(line_way1)
    );

    // 10 ns clock period
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin

        write_enable = 0;
        write_way    = 0;
        write_index  = 0;
        write_data   = 0;
        read_index   = 0;

        // ----------------------------------
        // TEST 1: Write and read Way 0
        // ----------------------------------

        @(negedge clk);
        write_enable = 1;
        write_way    = 0;
        write_index  = 7'd5;
        write_data   = 128'h1111_2222_3333_4444_5555_6666_7777_8888;

        @(negedge clk);
        write_enable = 0;
        read_index   = 7'd5;

        #1;

        if (line_way0 === 128'h1111_2222_3333_4444_5555_6666_7777_8888)
            $display("TEST 1 PASSED: Way 0 data read correctly");
        else
            $fatal(1, "TEST 1 FAILED");

        // ----------------------------------
        // TEST 2: Write and read Way 1
        // ----------------------------------

        @(negedge clk);
        write_enable = 1;
        write_way    = 1;
        write_index  = 7'd5;
        write_data   = 128'hAAAA_BBBB_CCCC_DDDD_EEEE_FFFF_1234_5678;

        @(negedge clk);
        write_enable = 0;
        read_index   = 7'd5;

        #1;

        if (line_way1 === 128'hAAAA_BBBB_CCCC_DDDD_EEEE_FFFF_1234_5678)
            $display("TEST 2 PASSED: Way 1 data read correctly");
        else
            $fatal(1, "TEST 2 FAILED");

        // ----------------------------------
        // TEST 3: Verify Way 0 was preserved
        // ----------------------------------

        if (line_way0 === 128'h1111_2222_3333_4444_5555_6666_7777_8888)
            $display("TEST 3 PASSED: Way 0 data preserved");
        else
            $fatal(1, "TEST 3 FAILED");

        // ----------------------------------
        // TEST 4: Verify set isolation
        // ----------------------------------

        @(negedge clk);
        write_enable = 1;
        write_way    = 0;
        write_index  = 7'd10;
        write_data   = 128'hDEAD_BEEF_DEAD_BEEF_DEAD_BEEF_DEAD_BEEF;

        @(negedge clk);
        write_enable = 0;
        read_index   = 7'd10;

        #1;

        if (line_way0 === 128'hDEAD_BEEF_DEAD_BEEF_DEAD_BEEF_DEAD_BEEF)
            $display("TEST 4 PASSED: Different set stores independent data");
        else
            $fatal(1, "TEST 4 FAILED");

        // ----------------------------------
        // TEST 5: Original set remains intact
        // ----------------------------------

        read_index = 7'd5;

        #1;

        if (line_way0 === 128'h1111_2222_3333_4444_5555_6666_7777_8888)
            $display("TEST 5 PASSED: Original set data remains intact");
        else
            $fatal(1, "TEST 5 FAILED");

        $display("----------------------------------------");
        $display("ALL CACHE DATA ARRAY TESTS PASSED!");
        $display("----------------------------------------");

        $finish;
    end

endmodule
