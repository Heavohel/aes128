// AES MixColumns on a full 128-bit state (combinational).
// Byte 0 is in [127:120], matching the hex-string order of the block.
module mixcol (
    input  wire [127:0] in,
    output wire [127:0] out
);
    // multiply by 2 in GF(2^8)
    function [7:0] xtime;
        input [7:0] a;
        begin
            xtime = {a[6:0], 1'b0} ^ (a[7] ? 8'h1b : 8'h00);
        end
    endfunction

    // multiply by 3 = (2*a) ^ a
    function [7:0] x3;
        input [7:0] a;
        begin
            x3 = xtime(a) ^ a;
        end
    endfunction

    genvar c;
    generate
        for (c = 0; c < 4; c = c + 1) begin : col
            wire [7:0] a0 = in[127 - 32*c -: 8];
            wire [7:0] a1 = in[119 - 32*c -: 8];
            wire [7:0] a2 = in[111 - 32*c -: 8];
            wire [7:0] a3 = in[103 - 32*c -: 8];

            assign out[127 - 32*c -: 8] = xtime(a0) ^ x3(a1)    ^ a2         ^ a3;
            assign out[119 - 32*c -: 8] = a0         ^ xtime(a1) ^ x3(a2)    ^ a3;
            assign out[111 - 32*c -: 8] = a0         ^ a1        ^ xtime(a2) ^ x3(a3);
            assign out[103 - 32*c -: 8] = x3(a0)     ^ a1        ^ a2        ^ xtime(a3);
        end
    endgenerate
endmodule
