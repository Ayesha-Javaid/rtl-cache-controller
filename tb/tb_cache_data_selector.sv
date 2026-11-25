
`timescale 1ns / 1ps

module tb_cache_data_selector;

    logic hit_way0;
    logic hit_way1;
    logic [1:0] word_offset;

    logic [127:0] line_way0;
    logic [127:0] line_way1;

    logic [127:0] selected_line;
    logic [31:0] selected_word;
    logic selected_way;
    logic data_valid;
    logic multiple_hit;

    cache_data_selector dut (
        .hit_way0(hit_way0),
        .hit_way1(hit_way1),
        .word_offset(word_offset),
        .line_way0(line_way0),
        .line_way1(line_way1),
        .selected_line(selected_line),
        .selected_word(selected_word),
        .selected_way(selected_way),
        .data_valid(data_valid),
        .multiple_hit(multiple_hit)
    );

    initial begin

        hit_way0 = 0;
        hit_way1 = 0;
        word_offset = 0;

        line_way0 = 128'h11111111_22222222_33333333_44444444;
        line_way1 = 128'hAAAAAAA1_BBBBBBB2_CCCCCCC3_DDDDDDD4;

        #10;

        // ----------------------------------
        // TEST 1: Way 0, Word 0
        // ----------------------------------

        hit_way0 = 1;
        hit_way1 = 0;
        word_offset = 2'b00;

        #1;

        if (selected_word === 32'h44444444 &&
            selected_way === 1'b0 &&
            data_valid === 1'b1)
            $display("TEST 1 PASSED: Way 0, Word 0");
        else
            $fatal(1, "TEST 1 FAILED");

        // ----------------------------------
        // TEST 2: Way 0, Word 1
        // ----------------------------------

        word_offset = 2'b01;

        #1;

        if (selected_word === 32'h33333333)
            $display("TEST 2 PASSED: Way 0, Word 1");
        else
            $fatal(1, "TEST 2 FAILED");

        // ----------------------------------
        // TEST 3: Way 0, Word 2
        // ----------------------------------

        word_offset = 2'b10;

        #1;

        if (selected_word === 32'h22222222)
            $display("TEST 3 PASSED: Way 0, Word 2");
        else
            $fatal(1, "TEST 3 FAILED");

        // ----------------------------------
        // TEST 4: Way 0, Word 3
        // ----------------------------------

        word_offset = 2'b11;

        #1;

        if (selected_word === 32'h11111111)
            $display("TEST 4 PASSED: Way 0, Word 3");
        else
            $fatal(1, "TEST 4 FAILED");

        // ----------------------------------
        // TEST 5: Way 1, Word 0
        // ----------------------------------

        hit_way0 = 0;
        hit_way1 = 1;
        word_offset = 2'b00;

        #1;

        if (selected_word === 32'hDDDDDDD4 &&
            selected_way === 1'b1)
            $display("TEST 5 PASSED: Way 1, Word 0");
        else
            $fatal(1, "TEST 5 FAILED");

        // ----------------------------------
        // TEST 6: Way 1, Word 3
        // ----------------------------------

        word_offset = 2'b11;

        #1;

        if (selected_word === 32'hAAAAAAA1)
            $display("TEST 6 PASSED: Way 1, Word 3");
        else
            $fatal(1, "TEST 6 FAILED");

        // ----------------------------------
        // TEST 7: Cache miss
        // ----------------------------------

        hit_way0 = 0;
        hit_way1 = 0;
        word_offset = 2'b00;

        #1;

        if (selected_word === 32'b0 &&
            data_valid === 1'b0)
            $display("TEST 7 PASSED: No data returned on miss");
        else
            $fatal(1, "TEST 7 FAILED");

        // ----------------------------------
        // TEST 8: Multiple hit detection
        // ----------------------------------

        hit_way0 = 1;
        hit_way1 = 1;

        #1;

        if (multiple_hit === 1'b1)
            $display("TEST 8 PASSED: Multiple hit detected");
        else
            $fatal(1, "TEST 8 FAILED");

        $display("----------------------------------------");
        $display("ALL DATA SELECTOR TESTS PASSED!");
        $display("----------------------------------------");

        $finish;
    end

endmodule
