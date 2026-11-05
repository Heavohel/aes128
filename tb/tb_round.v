`timescale 1ns/1ps
module tb_round;
    reg  [127:0] state_in, round_key;
    reg          last;
    wire [127:0] state_out;
    reg  [391:0] vec [0:63];   // state(128) key(128) last(8) expected(128)
    integer i, errors;

    round dut (.state_in(state_in), .round_key(round_key),
               .last(last), .state_out(state_out));

    initial begin
        $readmemh("tb/round_vectors.hex", vec);
        errors = 0;
        for (i = 0; i < 64; i = i + 1) begin
            state_in  = vec[i][391:264];
            round_key = vec[i][263:136];
            last      = vec[i][128];
            #1;
            if (state_out !== vec[i][127:0]) begin
                $display("FAIL #%0d last=%b got=%h expected=%h", i, last, state_out, vec[i][127:0]);
                errors = errors + 1;
            end
        end
        if (errors == 0) $display("ROUND TEST PASSED (64/64)");
        else             $display("ROUND TEST FAILED: %0d errors", errors);
        $finish;
    end
endmodule
