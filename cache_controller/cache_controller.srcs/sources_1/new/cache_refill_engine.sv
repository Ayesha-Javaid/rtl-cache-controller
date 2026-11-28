`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/17/2026 04:37:09 PM
// Design Name: 
// Module Name: cache_refill_engine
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



module cache_refill_engine #(
    parameter ADDR_WIDTH = 32,
    parameter LINE_WIDTH = 128
)(
    input  logic                  clk,
    input  logic                  rst,

    // Cache-side request
    input  logic                  start,
    output logic                  start_ready,
    input  logic [ADDR_WIDTH-1:0] miss_address,

    // Memory request channel
    output logic                  mem_req_valid,
    input  logic                  mem_req_ready,
    output logic [ADDR_WIDTH-1:0] mem_req_addr,

    // Memory response channel
    input  logic                  mem_resp_valid,
    output logic                  mem_resp_ready,
    input  logic [LINE_WIDTH-1:0] mem_resp_data,

    // Refill result
    output logic                  refill_done,
    output logic [LINE_WIDTH-1:0] refill_line,
    output logic [ADDR_WIDTH-1:0] refill_line_address,

    output logic                  busy
);

    typedef enum logic [1:0] {
        IDLE,
        SEND_REQUEST,
        WAIT_RESPONSE,
        COMPLETE
    } state_t;

    state_t state;

    logic [ADDR_WIDTH-1:0] address_reg;
    logic [LINE_WIDTH-1:0] line_reg;

    // State and data registers
    always_ff @(posedge clk) begin
        if (rst) begin
            state               <= IDLE;
            address_reg         <= '0;
            line_reg            <= '0;
        end
        else begin
            case (state)

                IDLE: begin
                    if (start && start_ready) begin
                        // Align address to a 16-byte cache line
                        address_reg <= {
                            miss_address[ADDR_WIDTH-1:4], 4'b0000
                        };
                        state <= SEND_REQUEST;
                    end
                end

                SEND_REQUEST: begin
                    if (mem_req_valid && mem_req_ready)
                        state <= WAIT_RESPONSE;
                end

                WAIT_RESPONSE: begin
                    if (mem_resp_valid && mem_resp_ready) begin
                        line_reg <= mem_resp_data;
                        state <= COMPLETE;
                    end
                end

                COMPLETE: begin
                    state <= IDLE;
                end

                default: begin
                    state <= IDLE;
                end

            endcase
        end
    end

    // Interface outputs
    always_comb begin
        start_ready         = 1'b0;
        mem_req_valid       = 1'b0;
        mem_req_addr        = address_reg;
        mem_resp_ready      = 1'b0;
        refill_done         = 1'b0;
        refill_line         = line_reg;
        refill_line_address = address_reg;
        busy                = 1'b1;

        case (state)

            IDLE: begin
                start_ready = 1'b1;
                busy        = 1'b0;
            end

            SEND_REQUEST: begin
                mem_req_valid = 1'b1;
            end

            WAIT_RESPONSE: begin
                mem_resp_ready = 1'b1;
            end

            COMPLETE: begin
                refill_done = 1'b1;
            end

            default: begin
                busy = 1'b0;
            end

        endcase
    end

endmodule

