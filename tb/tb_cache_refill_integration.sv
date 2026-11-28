`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/17/2026 04:44:15 PM
// Design Name: 
// Module Name: tb_cache_refill_integration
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

module tb_cache_refill_integration;

    logic clk = 0;
    logic rst;

    // Refill installer inputs
    logic refill_done;
    logic [31:0] refill_line_address;
    logic [127:0] refill_line;
    logic victim_way;

    // Installer -> tag array
    logic tag_write_enable;
    logic tag_write_way;
    logic [6:0] tag_write_index;
    logic [20:0] tag_write_data;

    // Installer -> data array
    logic data_write_enable;
    logic data_write_way;
    logic [6:0] data_write_index;
    logic [127:0] data_write_data;

    // Installer -> LRU
    logic lru_update;
    logic lru_update_way;
    logic [6:0] lru_update_index;

    // Tag array outputs
    logic [20:0] tag_way0, tag_way1;
    logic valid_way0, valid_way1;

    // Data array outputs
    logic [127:0] line_way0, line_way1;

    // LRU
    logic lru_victim;

    // Comparator
    logic [20:0] requested_tag;
    logic hit_way0, hit_way1;
    logic cache_hit, cache_miss;

    logic [6:0] read_index;

    always #5 clk = ~clk;

    // Refill installer
    cache_refill_installer installer (
        .clk(clk),
        .rst(rst),

        .refill_done(refill_done),
        .refill_line_address(refill_line_address),
        .refill_line(refill_line),
        .victim_way(victim_way),

        .tag_write_enable(tag_write_enable),
        .tag_write_way(tag_write_way),
        .tag_write_index(tag_write_index),
        .tag_write_data(tag_write_data),

        .data_write_enable(data_write_enable),
        .data_write_way(data_write_way),
        .data_write_index(data_write_index),
        .data_write_data(data_write_data),

        .lru_update(lru_update),
        .lru_update_way(lru_update_way),
        .lru_update_index(lru_update_index)
    );

    // Actual tag array
    cache_tag_array tag_array (
        .clk(clk),
        .rst(rst),

        .write_enable(tag_write_enable),
        .write_way(tag_write_way),
        .write_index(tag_write_index),
        .write_tag(tag_write_data),

        .read_index(read_index),
        .tag_way0(tag_way0),
        .tag_way1(tag_way1),
        .valid_way0(valid_way0),
        .valid_way1(valid_way1)
    );

    // Actual data array
    cache_data_array data_array (
        .clk(clk),

        .write_enable(data_write_enable),
        .write_way(data_write_way),
        .write_index(data_write_index),
        .write_data(data_write_data),

        .read_index(read_index),
        .line_way0(line_way0),
        .line_way1(line_way1)
    );

    // Actual LRU module
    cache_lru lru (
        .clk(clk),
        .rst(rst),

        .update_enable(lru_update),
//        .update_index(read_index),
        .update_index(lru_update_index),
        .accessed_way(lru_update_way),

        .read_index(read_index),
        .victim_way(lru_victim)
    );

    // Actual tag comparator
    cache_tag_comparator comparator (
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

    // Install one complete cache line
    task automatic install_line(
        input logic way,
        input logic [31:0] address,
        input logic [127:0] data
    );
        begin
            @(negedge clk);
            victim_way = way;
            refill_line_address = address;
            refill_line = data;
            refill_done = 1'b1;

            // Arrays capture installer outputs here
            @(posedge clk);
            #1;

            @(negedge clk);
            refill_done = 1'b0;
        end
    endtask

    initial begin

        rst = 1;
        refill_done = 0;
        refill_line_address = 0;
        refill_line = 0;
        victim_way = 0;
        requested_tag = 0;
        read_index = 7'h23;

        repeat (2) @(posedge clk);
        @(negedge clk);
        rst = 0;

        // TEST 1: Install first line into Way 0
        install_line(
            1'b0,
            32'h0000_1230,
            128'h01234567_89ABCDEF_FEDCBA98_76543210
        );

        if (!valid_way0 || tag_way0 !== 21'h000002)
            $fatal(1, "TEST 1 FAILED: Way 0 tag installation");

        if (line_way0 !==
            128'h01234567_89ABCDEF_FEDCBA98_76543210)
            $fatal(1, "TEST 1 FAILED: Way 0 data installation");

        $display("TEST 1 PASSED: Way 0 tag, valid bit and data installed");

        // TEST 2: Lookup must hit in Way 0
        requested_tag = 21'h000002;
        #1;

        if (!cache_hit || !hit_way0 || hit_way1)
            $fatal(1, "TEST 2 FAILED: Lookup did not hit Way 0");

        $display("TEST 2 PASSED: Installed Way 0 produces a cache hit");

        // TEST 3: Installed Way 0 becomes MRU
        if (lru_victim !== 1'b1)
            $fatal(1, "TEST 3 FAILED: Incorrect LRU after Way 0 install");

        $display("TEST 3 PASSED: Way 1 selected as next victim");

        // TEST 4: Install a different tag into Way 1, same set
        install_line(
            1'b1,
            32'h0000_2A30,
            128'hAAAAAAAA_BBBBBBBB_CCCCCCCC_DDDDDDDD
        );

        if (!valid_way1 || tag_way1 !== 21'h000005)
            $fatal(1, "TEST 4 FAILED: Way 1 tag installation");

        if (line_way1 !==
            128'hAAAAAAAA_BBBBBBBB_CCCCCCCC_DDDDDDDD)
            $fatal(1, "TEST 4 FAILED: Way 1 data installation");

        $display("TEST 4 PASSED: Way 1 installed independently");

        // TEST 5: Way 0 must remain intact
        if (!valid_way0 ||
            tag_way0 !== 21'h000002 ||
            line_way0 !==
            128'h01234567_89ABCDEF_FEDCBA98_76543210)
            $fatal(1, "TEST 5 FAILED: Way 0 was overwritten");

        $display("TEST 5 PASSED: Way 0 preserved after Way 1 install");

        // TEST 6: Lookup must now hit in Way 1
        requested_tag = 21'h000005;
        #1;

        if (!cache_hit || hit_way0 || !hit_way1)
            $fatal(1, "TEST 6 FAILED: Lookup did not hit Way 1");

        $display("TEST 6 PASSED: Installed Way 1 produces a cache hit");

        // TEST 7: Way 1 becomes MRU
        if (lru_victim !== 1'b0)
            $fatal(1, "TEST 7 FAILED: Incorrect LRU after Way 1 install");

        $display("TEST 7 PASSED: Way 0 selected as next victim");

        $display("ALL CACHE REFILL INTEGRATION TESTS PASSED!");

        $finish;
    end

endmodule

