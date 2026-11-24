
module cache_data_array #(
    parameter INDEX_WIDTH = 7,
    parameter LINE_WIDTH  = 128,
    parameter NUM_SETS    = 128
)(
    input  logic                   clk,

    // Write interface
    input  logic                   write_enable,
    input  logic                   write_way,
    input  logic [INDEX_WIDTH-1:0] write_index,
    input  logic [LINE_WIDTH-1:0]  write_data,

    // Read interface
    input  logic [INDEX_WIDTH-1:0] read_index,
    output logic [LINE_WIDTH-1:0]  line_way0,
    output logic [LINE_WIDTH-1:0]  line_way1
);

    // Two ways, each containing NUM_SETS cache lines
    logic [LINE_WIDTH-1:0] data_mem [0:1][0:NUM_SETS-1];

    // Synchronous write
    always_ff @(posedge clk) begin
        if (write_enable) begin
            data_mem[write_way][write_index] <= write_data;
        end
    end

    // Combinational read of both ways
    always_comb begin
        line_way0 = data_mem[0][read_index];
        line_way1 = data_mem[1][read_index];
    end

endmodule
