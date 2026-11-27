
module cache_lru #(
    parameter INDEX_WIDTH = 7,
    parameter NUM_SETS = 128
)(
    input logic clk,
    input logic rst,

    // Update replacement state after an access
    input logic update_enable,
    input logic [INDEX_WIDTH-1:0] update_index,
    input logic accessed_way,

    // Select set whose victim is needed
    input logic [INDEX_WIDTH-1:0] read_index,
    output logic victim_way
);

    // One replacement bit per set
    logic lru_mem [0:NUM_SETS-1];

    integer i;

    // Synchronous update
    always_ff @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < NUM_SETS; i = i + 1) begin
                lru_mem[i] <= 1'b0;
            end
        end
        else if (update_enable) begin

            // If Way 0 was accessed, Way 1 becomes LRU
            // If Way 1 was accessed, Way 0 becomes LRU
            lru_mem[update_index] <= ~accessed_way;

        end
    end

    // Combinational victim selection
    always_comb begin
        victim_way = lru_mem[read_index];
    end

endmodule
