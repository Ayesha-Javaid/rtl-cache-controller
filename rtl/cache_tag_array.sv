
module cache_tag_array #(
    parameter TAG_WIDTH = 21,
    parameter INDEX_WIDTH = 7,
    parameter NUM_SETS = 128
)(
    input  logic                  clk,
    input  logic                  rst,

    // Write interface
    input  logic                  write_enable,
    input  logic                  write_way,
    input  logic [INDEX_WIDTH-1:0] write_index,
    input  logic [TAG_WIDTH-1:0]   write_tag,

    // Read interface
    input  logic [INDEX_WIDTH-1:0] read_index,
    output logic [TAG_WIDTH-1:0]   tag_way0,
    output logic [TAG_WIDTH-1:0]   tag_way1,
    output logic                  valid_way0,
    output logic                  valid_way1
);

    // Tag storage for both ways
    logic [TAG_WIDTH-1:0] tag_mem [0:1][0:NUM_SETS-1];

    // Valid-bit storage for both ways
    logic valid_mem [0:1][0:NUM_SETS-1];

    integer i, j;

    // Synchronous write and reset
    always_ff @(posedge clk) begin

        if (rst) begin
            // Invalidate all cache entries
            for (i = 0; i < 2; i = i + 1) begin
                for (j = 0; j < NUM_SETS; j = j + 1) begin
                    valid_mem[i][j] <= 1'b0;
                end
            end
        end

        else if (write_enable) begin

            tag_mem[write_way][write_index] <= write_tag;
            valid_mem[write_way][write_index] <= 1'b1;

        end
    end

    // Combinational read
    always_comb begin

        tag_way0   = tag_mem[0][read_index];
        tag_way1   = tag_mem[1][read_index];

        valid_way0 = valid_mem[0][read_index];
        valid_way1 = valid_mem[1][read_index];

    end

endmodule
