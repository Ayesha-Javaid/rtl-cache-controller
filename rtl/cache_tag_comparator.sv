
module cache_tag_comparator #(
    parameter TAG_WIDTH = 21
)(
    // Requested address tag
    input logic [TAG_WIDTH-1:0] requested_tag,

    // Tags retrieved from the tag array
    input logic [TAG_WIDTH-1:0] tag_way0,
    input logic [TAG_WIDTH-1:0] tag_way1,

    // Valid bits retrieved from the tag array
    input logic valid_way0,
    input logic valid_way1,

    // Individual way hit signals
    output logic hit_way0,
    output logic hit_way1,

    // Overall cache result
    output logic cache_hit,
    output logic cache_miss
);

    always_comb begin

        // Compare requested tag against both ways
        hit_way0 = valid_way0 &&
                   (requested_tag == tag_way0);

        hit_way1 = valid_way1 &&
                   (requested_tag == tag_way1);

        // Overall hit/miss detection
        cache_hit  = hit_way0 || hit_way1;
        cache_miss = !cache_hit;

    end

endmodule
