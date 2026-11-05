// AES-128 encryption, iterative: 1 round per clock, 10 cycles after start.
// Pulse start for one cycle with plaintext/key valid. done stays high
// (with ciphertext valid) until the next start.
module aes_top (
    input  wire         clk,
    input  wire         rst_n,
    input  wire         start,
    input  wire [127:0] plaintext,
    input  wire [127:0] key,
    output reg  [127:0] ciphertext,
    output reg          done
);
    reg [127:0] state, rkey;
    reg [3:0]   rnd;      // 0 = idle, 1..10 = round being computed
    reg [7:0]   rcon;

    wire [127:0] next_key;
    wire [127:0] next_state;

    keyexp ke (.key_in(rkey), .rcon(rcon), .key_out(next_key));
    round  rd (.state_in(state), .round_key(next_key),
               .last(rnd == 4'd10), .state_out(next_state));

    // rcon update: 01,02,04,08,10,20,40,80,1b,36
    wire [7:0] rcon_next = rcon[7] ? ((rcon << 1) ^ 8'h1b) : (rcon << 1);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state      <= 128'd0;
            rkey       <= 128'd0;
            ciphertext <= 128'd0;
            rnd        <= 4'd0;
            rcon       <= 8'h01;
            done       <= 1'b0;
        end else if (start) begin
            state <= plaintext ^ key;   // round 0: initial AddRoundKey
            rkey  <= key;
            rcon  <= 8'h01;
            rnd   <= 4'd1;
            done  <= 1'b0;
        end else if (rnd != 4'd0) begin
            state <= next_state;
            rkey  <= next_key;
            rcon  <= rcon_next;
            if (rnd == 4'd10) begin
                ciphertext <= next_state;
                done       <= 1'b1;
                rnd        <= 4'd0;
            end else begin
                rnd <= rnd + 4'd1;
            end
        end
    end
endmodule
