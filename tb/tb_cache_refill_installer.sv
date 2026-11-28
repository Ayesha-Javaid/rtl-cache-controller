`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/17/2026 04:41:38 PM
// Design Name: 
// Module Name: tb_cache_refill_installer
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

module tb_cache_refill_installer;

    logic clk = 0;
    logic rst;

    logic refill_done;
    logic [31:0] refill_line_address;
    logic [127:0] refill_line;
    logic victim_way;

    logic tag_write_enable;
    logic tag_write_way;
    logic [6:0] tag_write_index;
    logic [20:0] tag_write_data;

    logic data_write_enable;
    logic data_write_way;
    logic [6:0] data_write_index;
    logic [127:0] data_write_data;

    logic lru_update;
    logic lru_update_way;

    always #5 clk = ~clk;

    cache_refill_installer dut (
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
        .lru_update_way(lru_update_way)
    );

    initial begin

        rst = 1;
        refill_done = 0;
        refill_line_address = 0;
        refill_line = 0;
        victim_way = 0;

        repeat (2) @(posedge clk);
        @(negedge clk);
        rst = 0;

        // TEST 1: No installation without refill completion
        #1;
        if (tag_write_enable || data_write_enable || lru_update)
            $fatal(1, "TEST 1 FAILED: Unexpected installation");

        $display("TEST 1 PASSED: No installation without refill");

        // TEST 2: Decode tag and set index
        refill_line_address = 32'h0000_1230;
        refill_line = 128'h01234567_89ABCDEF_FEDCBA98_76543210;
        victim_way = 1'b0;
        refill_done = 1'b1;

        #1;

        if (tag_write_data !== 21'h000002)
            $fatal(1, "TEST 2 FAILED: Incorrect tag");

        if (tag_write_index !== 7'h23)
            $fatal(1, "TEST 2 FAILED: Incorrect set index");

        $display("TEST 2 PASSED: Tag and set index decoded");

        // TEST 3: Tag and data writes target the same way
        if (!tag_write_enable || !data_write_enable)
            $fatal(1, "TEST 3 FAILED: Write enables not asserted");

        if (tag_write_way !== 1'b0 ||
            data_write_way !== 1'b0)
            $fatal(1, "TEST 3 FAILED: Incorrect victim way");

        if (tag_write_index !== data_write_index)
            $fatal(1, "TEST 3 FAILED: Index mismatch");

        $display("TEST 3 PASSED: Tag and data target the same location");

        // TEST 4: Verify complete line data
        if (data_write_data !==
            128'h01234567_89ABCDEF_FEDCBA98_76543210)
            $fatal(1, "TEST 4 FAILED: Incorrect line data");

        $display("TEST 4 PASSED: Full 128-bit line forwarded");

        // TEST 5: Verify LRU update
        if (!lru_update || lru_update_way !== 1'b0)
            $fatal(1, "TEST 5 FAILED: Incorrect LRU update");

        $display("TEST 5 PASSED: Installed Way 0 becomes MRU");

        // TEST 6: Verify Way 1 installation
        victim_way = 1'b1;
        #1;

        if (tag_write_way !== 1'b1 ||
            data_write_way !== 1'b1 ||
            lru_update_way !== 1'b1)
            $fatal(1, "TEST 6 FAILED: Way 1 selection incorrect");

        $display("TEST 6 PASSED: Way 1 installation controls");

        // TEST 7: Installation disabled during reset
        rst = 1;
        #1;

        if (tag_write_enable || data_write_enable || lru_update)
            $fatal(1, "TEST 7 FAILED: Writes active during reset");

        $display("TEST 7 PASSED: Installation disabled during reset");

        refill_done = 0;
        rst = 0;

        $display("ALL CACHE REFILL INSTALLER TESTS PASSED!");

        $finish;
    end

endmodule

