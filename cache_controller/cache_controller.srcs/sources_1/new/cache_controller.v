`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/16/2026 04:06:37 PM
// Design Name: 
// Module Name: cache_controller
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


module cache_controller #(
    parameter ADDR_WIDTH = 32
)(
    input logic clk,
    input logic rst,

    // CPU request interface
    input logic                  cpu_req,
    input logic [ADDR_WIDTH-1:0] cpu_address,
    output logic                 cpu_req_ready,
    output logic                 cpu_resp_valid,

    // Latched lookup address
    output logic [ADDR_WIDTH-1:0] lookup_address,

    // Lookup results
    input logic hit_way0,
    input logic hit_way1,
    input logic valid_way0,
    input logic valid_way1,

    // Replacement information
    input logic lru_victim,
    output logic victim_way,

    // Refill handshake
    output logic refill_req,
    input logic refill_done,

    // LRU update interface
    output logic lru_update,
    output logic lru_update_way,

    // Status
    output logic cache_miss
);

    typedef enum logic [2:0] {
        IDLE,
        LOOKUP,
        MISS,
        WAIT_REFILL,
        RESPOND
    } state_t;

    state_t state, next_state;

    logic [ADDR_WIDTH-1:0] address_reg;
    logic victim_way_reg;
    logic victim_choice;

    // --------------------------------
    // Sequential state and registers
    // --------------------------------

    always_ff @(posedge clk) begin
        if (rst) begin
            state          <= IDLE;
            address_reg    <= '0;
            victim_way_reg <= 1'b0;
        end
        else begin
            state <= next_state;

            // Capture CPU request
            if (state == IDLE && cpu_req)
                address_reg <= cpu_address;

            // Remember victim selected for this miss
            if (state == MISS)
                victim_way_reg <= victim_choice;
        end
    end

    // --------------------------------
    // Choose destination way
    // --------------------------------

    always_comb begin
        if (!valid_way0)
            victim_choice = 1'b0;
        else if (!valid_way1)
            victim_choice = 1'b1;
        else
            victim_choice = lru_victim;
    end

    // --------------------------------
    // Next-state logic
    // --------------------------------

    always_comb begin

        next_state = state;

        case (state)

            IDLE: begin
                if (cpu_req)
                    next_state = LOOKUP;
            end

            LOOKUP: begin
                if (hit_way0 || hit_way1)
                    next_state = RESPOND;
                else
                    next_state = MISS;
            end

            MISS: begin
                next_state = WAIT_REFILL;
            end

            WAIT_REFILL: begin
                if (refill_done)
                    next_state = RESPOND;
            end

            RESPOND: begin
                next_state = IDLE;
            end

            default: begin
                next_state = IDLE;
            end

        endcase
    end

    // --------------------------------
    // Output logic
    // --------------------------------

    always_comb begin

        cpu_req_ready = 1'b0;
        cpu_resp_valid = 1'b0;

        lookup_address = address_reg;

        victim_way = victim_way_reg;

        refill_req = 1'b0;
        cache_miss = 1'b0;

        lru_update = 1'b0;
        lru_update_way = 1'b0;

        case (state)

            IDLE: begin
                cpu_req_ready = 1'b1;
            end

            LOOKUP: begin
                // Update LRU on a successful access
                if (hit_way0 || hit_way1) begin
                    lru_update = 1'b1;
                    lru_update_way = hit_way1;
                end
            end

            MISS: begin
                cache_miss = 1'b1;
            end

            WAIT_REFILL: begin
                refill_req = 1'b1;

                // A newly installed line becomes most recently used
                if (refill_done) begin
                    lru_update = 1'b1;
                    lru_update_way = victim_way_reg;
                end
            end

            RESPOND: begin
                cpu_resp_valid = 1'b1;
            end

            default: begin
            end

        endcase
    end

endmodule

