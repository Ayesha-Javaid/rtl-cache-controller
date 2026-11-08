
module tb_address_decoder;

    logic [31:0] address;

    logic [20:0] tag;
    logic [6:0]  set_index;
    logic [1:0]  word_offset;
    logic [1:0]  byte_offset;

    cache_address_decoder DUT (
        .address(address),
        .tag(tag),
        .set_index(set_index),
        .word_offset(word_offset),
        .byte_offset(byte_offset)
    );

    initial begin

        // Test 1: Address zero
        address = 32'h00000000;
        #10;

        assert (tag == 21'h000000)
            else $error("Tag mismatch");

        assert (set_index == 7'd0)
            else $error("Index mismatch");

        // Test 2: Change word offset
        address = 32'h0000000C;
        #10;

        assert (word_offset == 2'd3)
            else $error("Word offset mismatch");

        // Test 3: Change set index
        address = 32'h00000070;
        #10;

        assert (set_index == 7'd7)
            else $error("Set index mismatch");

        $display("All address decoder tests passed!");

        $finish;
    end

endmodule
