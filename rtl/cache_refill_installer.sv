`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/17/2026 04:41:04 PM
// Design Name: 
// Module Name: cache_refill_installer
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



module cache_refill_installer #(
    parameter ADDR_WIDTH = 32,
    parameter LINE_WIDTH = 128,
    parameter TAG_WIDTH  = 21,
    parameter INDEX_WIDTH = 7
)(
    input logic clk,
    input logic rst,

    // Refill engine outputs
    input logic refill_done,
    input logic [ADDR_WIDTH-1:0] refill_line_address,
    input logic [LINE_WIDTH-1:0] refill_line,

    // Victim way selected by cache controller
    input logic victim_way,

    // Tag array write interface
    output logic tag_write_enable,
    output logic tag_write_way,
    output logic [INDEX_WIDTH-1:0] tag_write_index,
    output logic [TAG_WIDTH-1:0] tag_write_data,
output logic [INDEX_WIDTH-1:0] lru_update_index,
    // Data array write interface
    output logic data_write_enable,
    output logic data_write_way,
    output logic [INDEX_WIDTH-1:0] data_write_index,
    output logic [LINE_WIDTH-1:0] data_write_data,

    // LRU update interface
    output logic lru_update,
    output logic lru_update_way
);

    logic [TAG_WIDTH-1:0] decoded_tag;
    logic [INDEX_WIDTH-1:0] decoded_index;

    // Decode the refill line address
    always_comb begin
        decoded_tag   = refill_line_address[31:11];
        decoded_index = refill_line_address[10:4];
    end

    // Generate synchronized installation controls
    always_comb begin

        tag_write_enable = 1'b0;
        tag_write_way    = victim_way;
        tag_write_index  = decoded_index;
        tag_write_data   = decoded_tag;
lru_update_index = decoded_index;
        data_write_enable = 1'b0;
        data_write_way    = victim_way;
        data_write_index  = decoded_index;
        data_write_data   = refill_line;

        lru_update     = 1'b0;
        lru_update_way = victim_way;

        if (!rst && refill_done) begin
            tag_write_enable  = 1'b1;
            data_write_enable = 1'b1;

            lru_update = 1'b1;
        end

    end

endmodule

