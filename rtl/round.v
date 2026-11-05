// One AES round (combinational).
// last = 1 skips MixColumns (final round).
// Byte i is at [127-8*i -: 8]; byte index = row + 4*col.
module round (
    input  wire [127:0] state_in,
    input  wire [127:0] round_key,
    input  wire         last,
    output wire [127:0] state_out
);
    // SubBytes
    wire [127:0] sb;
    genvar i;
    generate
        for (i = 0; i < 16; i = i + 1) begin : sub
            sbox s (.in(state_in[127 - 8*i -: 8]), .out(sb[127 - 8*i -: 8]));
        end
    endgenerate

    // ShiftRows (wiring only)
    wire [127:0] sr;
    genvar r, c;
    generate
        for (c = 0; c < 4; c = c + 1) begin : shc
            for (r = 0; r < 4; r = r + 1) begin : shr
                assign sr[127 - 8*(r + 4*c) -: 8] =
                       sb[127 - 8*(r + 4*((c + r) % 4)) -: 8];
            end
        end
    endgenerate

    // MixColumns
    wire [127:0] mc;
    mixcol mix (.in(sr), .out(mc));

    // AddRoundKey
    assign state_out = (last ? sr : mc) ^ round_key;
endmodule
