`timescale 1ns/1ps
module tb_aes_top;
    reg          clk = 0, rst_n = 0, start = 0;
    reg  [127:0] plaintext, key;
    wire [127:0] ciphertext;
    wire         done;
    reg  [383:0] vec [0:17];   // key, plaintext, expected
    integer i, errors, cycles;

    aes_top dut (.clk(clk), .rst_n(rst_n), .start(start),
                 .plaintext(plaintext), .key(key),
                 .ciphertext(ciphertext), .done(done));

    always #5 clk = ~clk;

    initial begin
        $readmemh("tb/top_vectors.hex", vec);
        errors = 0;
        #22 rst_n = 1;
        for (i = 0; i < 18; i = i + 1) begin
            @(negedge clk);
            key       = vec[i][383:256];
            plaintext = vec[i][255:128];
            start     = 1;
            @(negedge clk);
            start     = 0;
            cycles    = 0;
            while (!done && cycles < 50) begin
                @(negedge clk);
                cycles = cycles + 1;
            end
            if (!done || ciphertext !== vec[i][127:0]) begin
                $display("FAIL #%0d got=%h expected=%h (cycles=%0d)",
                         i, ciphertext, vec[i][127:0], cycles);
                errors = errors + 1;
            end else if (i < 2)
                $display("vector %0d OK: %h  (%0d cycles)", i, ciphertext, cycles);
        end
        if (errors == 0) $display("AES TOP TEST PASSED (18/18)");
        else             $display("AES TOP TEST FAILED: %0d errors", errors);
        $finish;
    end
endmodule
