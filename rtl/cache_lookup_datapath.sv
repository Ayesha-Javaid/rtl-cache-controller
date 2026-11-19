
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
endmodule