
`timescale 1ns / 1ps

module tb_cache_tag_array;

    logic clk;
    logic rst;

    logic write_enable;
    logic write_way;
    logic [6:0] write_index;
    logic [20:0] write_tag;

    logic [6:0] read_index;

    logic [20:0] tag_way0;
    logic [20:0] tag_way1;
    logic valid_way0;
    logic valid_way1;

    // DUT
    cache_tag_array dut (
        .clk(clk),
        .rst(rst),

        .write_enable(write_enable),
        .write_way(write_way),
        .write_index(write_index),
        .write_tag(write_tag),

        .read_index(read_index),

        .tag_way0(tag_way0),
        .tag_way1(tag_way1),
        .valid_way0(valid_way0),
        .valid_way1(valid_way1)
    );

    // Clock generation: 10 ns period
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin

        // Initial values
        rst = 1;
        write_enable = 0;
        write_way = 0;
        write_index = 0;
        write_tag = 0;
        read_index = 0;

        // Apply reset
        @(posedge clk);
        #1;

        if (valid_way0 !== 0 || valid_way1 !== 0)
            $fatal(1, "TEST 1 FAILED: Reset did not invalidate entries");

        $display("TEST 1 PASSED: Reset");

        rst = 0;

        // Write tag into Way 0, Set 5
        @(negedge clk);
        write_enable = 1;
        write_way = 0;
        write_index = 7'd5;
        write_tag = 21'h12345;

        @(posedge clk);
        #1;

        write_enable = 0;
        read_index = 7'd5;
        #1;

        if (tag_way0 !== 21'h12345 || valid_way0 !== 1)
            $fatal(1, "TEST 2 FAILED: Way 0 write");

        $display("TEST 2 PASSED: Way 0 write");

        // Write another tag into Way 1, Set 5
        @(negedge clk);
        write_enable = 1;
        write_way = 1;
        write_index = 7'd5;
        write_tag = 21'h54321;

        @(posedge clk);
        #1;

        write_enable = 0;
        #1;

        if (tag_way1 !== 21'h54321 || valid_way1 !== 1)
            $fatal(1, "TEST 3 FAILED: Way 1 write");

        $display("TEST 3 PASSED: Way 1 write");

        // Check that Way 0 was not overwritten
        if (tag_way0 !== 21'h12345)
            $fatal(1, "TEST 3 FAILED: Way 0 data corrupted");

        // Write to a different set
        @(negedge clk);
        write_enable = 1;
        write_way = 0;
        write_index = 7'd10;
        write_tag = 21'hABCDE;

        @(posedge clk);
        #1;

        write_enable = 0;
        read_index = 7'd10;
        #1;

        if (tag_way0 !== 21'hABCDE || valid_way0 !== 1)
            $fatal(1, "TEST 4 FAILED: Set 10 write");

        $display("TEST 4 PASSED: Independent set storage");

        // Recheck Set 5
        read_index = 7'd5;
        #1;

        if (tag_way0 !== 21'h12345 || tag_way1 !== 21'h54321)
            $fatal(1, "TEST 4 FAILED: Set 5 data corrupted");

        $display("All cache tag array tests passed!");

        $finish;

    end

endmodule
