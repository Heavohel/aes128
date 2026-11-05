`timescale 1ns/1ps
module tb_mixcol;
    reg  [127:0] in;
    wire [127:0] out;
    reg  [255:0] vec [0:63];
    integer i, errors;

    mixcol dut (.in(in), .out(out));

    initial begin
        $readmemh("tb/mixcol_vectors.hex", vec);
        errors = 0;
        for (i = 0; i < 64; i = i + 1) begin
            in = vec[i][255:128];
            #1;
            if (out !== vec[i][127:0]) begin
                $display("FAIL #%0d in=%h out=%h expected=%h", i, in, out, vec[i][127:0]);
                errors = errors + 1;
            end
        end
        if (errors == 0) $display("MIXCOL TEST PASSED (64/64)");
        else             $display("MIXCOL TEST FAILED: %0d errors", errors);
        $finish;
    end
endmodule
