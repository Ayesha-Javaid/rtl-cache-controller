
module cache_lookup_datapath #(
    parameter TAG_WIDTH = 21,
    parameter INDEX_WIDTH = 7,
    parameter NUM_SETS = 128
)(
    input logic clk,
    input logic rst,

    // Processor lookup address
    input logic [31:0] lookup_address,

    // Tag array write interface (temporary preload interface)
    input logic tag_write_enable,
    input logic tag_write_way,
    input logic [INDEX_WIDTH-1:0] tag_write_index,
    input logic [TAG_WIDTH-1:0] tag_write_tag,

    // Decoded address fields
    output logic [TAG_WIDTH-1:0] requested_tag,
    output logic [INDEX_WIDTH-1:0] set_index,
    output logic [1:0] word_offset,
    output logic [1:0] byte_offset,

    // Lookup results
    output logic hit_way0,
    output logic hit_way1,
    output logic cache_hit,
    output logic cache_miss
);

    // Internal tag-array outputs
    logic [TAG_WIDTH-1:0] stored_tag_way0;
    logic [TAG_WIDTH-1:0] stored_tag_way1;

    logic valid_way0;
    logic valid_way1;


    // 1. Address decoder
    cache_address_decoder decoder (
        .address(lookup_address),
        .tag(requested_tag),
        .set_index(set_index),
        .word_offset(word_offset),
        .byte_offset(byte_offset)
    );


    // 2. Tag array
    cache_tag_array #(
        .TAG_WIDTH(TAG_WIDTH),
        .INDEX_WIDTH(INDEX_WIDTH),
        .NUM_SETS(NUM_SETS)
    ) tag_array (
        .clk(clk),
        .rst(rst),

        .write_enable(tag_write_enable),
        .write_way(tag_write_way),
        .write_index(tag_write_index),
        .write_tag(tag_write_tag),

        .read_index(set_index),

        .tag_way0(stored_tag_way0),
        .tag_way1(stored_tag_way1),
        .valid_way0(valid_way0),
        .valid_way1(valid_way1)
    );


    // 3. Tag comparator
    cache_tag_comparator #(
        .TAG_WIDTH(TAG_WIDTH)
    ) comparator (
        .requested_tag(requested_tag),

        .tag_way0(stored_tag_way0),
        .tag_way1(stored_tag_way1),

        .valid_way0(valid_way0),
        .valid_way1(valid_way1),

        .hit_way0(hit_way0),
        .hit_way1(hit_way1),

        .cache_hit(cache_hit),
        .cache_miss(cache_miss)
    );

endmodule
