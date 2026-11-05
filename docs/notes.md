# AES-128 design notes

## Architecture
Iterative encryption core: one round + one key-expansion step reused
for 10 clock cycles per block.

- sbox.v    : 256-entry combinational LUT (generated from the Python model)
- mixcol.v  : MixColumns on 128-bit state
- keyexp.v  : one step of key expansion (round key N -> N+1)
- round.v   : SubBytes, ShiftRows, MixColumns (skipped if last), AddRoundKey
- aes_top.v : FSM/registers; start pulse -> done after 10 cycles

## Conventions
- State is 128 bits, byte 0 in [127:120] (same order as the hex string)
- Byte index = row + 4*col (column-major, as in FIPS-197)

## Verification
- model/aes_model.py is the golden model, checked against FIPS-197
  Appendix B and C.1
- Every module has a testbench driven by vectors generated from the model
- Run from the repo root, e.g.:
  iverilog -o sim rtl/sbox.v rtl/mixcol.v rtl/keyexp.v rtl/round.v rtl/aes_top.v tb/tb_aes_top.v && vvp sim
