`timescale 1ns/1ps
module tb_sbox;
    reg  [7:0] in;
    wire [7:0] out;
    reg  [7:0] expected [0:255];
    integer i, errors;

    sbox dut (.in(in), .out(out));

    initial begin
        $readmemh("tb/sbox_expected.hex", expected);
        errors = 0;
        for (i = 0; i < 256; i = i + 1) begin
            in = i[7:0];
            #1;
            if (out !== expected[i]) begin
                $display("FAIL in=%02x out=%02x expected=%02x", in, out, expected[i]);
                errors = errors + 1;
            end
        end
        if (errors == 0) $display("SBOX TEST PASSED (256/256)");
        else             $display("SBOX TEST FAILED: %0d errors", errors);
        $finish;
    end
endmodule
