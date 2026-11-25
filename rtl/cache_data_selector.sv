
module cache_data_selector #(
    parameter LINE_WIDTH = 128,
    parameter WORD_WIDTH = 32
)(
    // Cache hit information
    input logic hit_way0,
    input logic hit_way1,

    // Word position within the cache line
    input logic [1:0] word_offset,

    // Complete cache lines from both ways
    input logic [LINE_WIDTH-1:0] line_way0,
    input logic [LINE_WIDTH-1:0] line_way1,

    // Selected outputs
    output logic [LINE_WIDTH-1:0] selected_line,
    output logic [WORD_WIDTH-1:0] selected_word,
    output logic selected_way,
    output logic data_valid,
    output logic multiple_hit
);

    // Select the cache line from the matching way
    always_comb begin

        selected_line = '0;
        selected_way  = 1'b0;
        data_valid    = 1'b0;

        multiple_hit = hit_way0 && hit_way1;

        if (hit_way0) begin
            selected_line = line_way0;
            selected_way  = 1'b0;
            data_valid    = 1'b1;
        end
        else if (hit_way1) begin
            selected_line = line_way1;
            selected_way  = 1'b1;
            data_valid    = 1'b1;
        end

    end

    // Select the requested 32-bit word
    always_comb begin

        selected_word = '0;

        if (data_valid) begin
            case (word_offset)

                2'b00:
                    selected_word = selected_line[31:0];

                2'b01:
                    selected_word = selected_line[63:32];

                2'b10:
                    selected_word = selected_line[95:64];

                2'b11:
                    selected_word = selected_line[127:96];

                default:
                    selected_word = '0;

            endcase
        end

    end

endmodule
