`timescale 1ns/1ps
module tb_keyexp;
    reg  [127:0] key_in;
    reg  [7:0]   rcon;
    wire [127:0] key_out;
    reg  [1407:0] sched [0:15];
    reg  [7:0]   rcon_tbl [0:9];
    integer i, r, errors;
    reg [127:0] exp_key;

    keyexp dut (.key_in(key_in), .rcon(rcon), .key_out(key_out));

    initial begin
        rcon_tbl[0]=8'h01; rcon_tbl[1]=8'h02; rcon_tbl[2]=8'h04; rcon_tbl[3]=8'h08;
        rcon_tbl[4]=8'h10; rcon_tbl[5]=8'h20; rcon_tbl[6]=8'h40; rcon_tbl[7]=8'h80;
        rcon_tbl[8]=8'h1b; rcon_tbl[9]=8'h36;
        $readmemh("tb/keyexp_vectors.hex", sched);
        errors = 0;
        for (i = 0; i < 16; i = i + 1) begin
            for (r = 0; r < 10; r = r + 1) begin
                // round key r is at bits [1407-128*r -: 128]
                key_in  = sched[i][1407 - 128*r -: 128];
                exp_key = sched[i][1279 - 128*r -: 128];
                rcon    = rcon_tbl[r];
                #1;
                if (key_out !== exp_key) begin
                    $display("FAIL sched=%0d step=%0d got=%h expected=%h", i, r, key_out, exp_key);
                    errors = errors + 1;
                end
            end
        end
        if (errors == 0) $display("KEYEXP TEST PASSED (16 schedules x 10 steps)");
        else             $display("KEYEXP TEST FAILED: %0d errors", errors);
        $finish;
    end
endmodule
