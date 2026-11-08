
module cache_address_decoder (
    input  logic [31:0] address,

    output logic [20:0] tag,
    output logic [6:0]  set_index,
    output logic [1:0]  word_offset,
    output logic [1:0]  byte_offset
);
 
// combinational logic because address decoding doesnt need clock
    always_comb begin
        tag         = address[31:11];
        set_index   = address[10:4];
        word_offset = address[3:2];
        byte_offset = address[1:0];
    end

endmodule
