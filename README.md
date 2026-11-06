# AES-128 Encryption Core (Verilog)

Iterative AES-128 encryption core in Verilog, verified against a Python
golden model and taken through the open-source LibreLane/OpenLane flow
(sky130A) to a DRC-clean layout.

## Architecture

```mermaid
flowchart LR
    PT["plaintext"] --> X0["XOR (round 0)"]
    KEY["key"] --> X0
    KEY --> KR["round key register"]
    X0 --> ST["state register"]
    KR --> KE["keyexp"]
    KE --> KR
    KE --> RD["round"]
    ST --> RD
    RD --> ST
    ST --> CT["ciphertext"]
```

One `round` and one `keyexp` are reused for 10 clock cycles per block.
Inside `round`: SubBytes (16 x `sbox`), ShiftRows (wiring), MixColumns
(`mixcol`, skipped in round 10), AddRoundKey.

| Module      | Purpose |
|-------------|---------|
| `sbox.v`    | 256-entry S-box LUT, generated from the Python model |
| `mixcol.v`  | MixColumns on the 128-bit state |
| `keyexp.v`  | One key-expansion step (round key N to N+1) |
| `round.v`   | One AES round, `last` input skips MixColumns |
| `aes_top.v` | Registers and control: start pulse, done flag |

## Interface

| Port                | Dir | Description |
|---------------------|-----|-------------|
| `clk`               | in  | Clock |
| `rst_n`             | in  | Active-low asynchronous reset |
| `start`             | in  | One-cycle pulse; `plaintext` and `key` must be valid |
| `plaintext[127:0]`  | in  | Block to encrypt |
| `key[127:0]`        | in  | AES-128 key |
| `ciphertext[127:0]` | out | Result, valid while `done` is high |
| `done`              | out | High when ciphertext is valid, until next `start` |

Byte 0 of the block is in bits `[127:120]` (same order as the hex string).
Latency is 10 cycles per block.

## Repository layout

```
rtl/        Verilog sources
tb/         Testbenches and test vectors (.hex)
model/      Python golden model
openlane/   LibreLane config
docs/       Notes, results, metrics, screenshots
```

## Running the simulations

Requires Icarus Verilog (`sudo apt install iverilog`). Run from the repo root.

```bash
# Golden model self-check (FIPS-197 vectors)
python3 model/aes_model.py

# Individual modules
iverilog -o sim rtl/sbox.v tb/tb_sbox.v && vvp sim
iverilog -o sim rtl/mixcol.v tb/tb_mixcol.v && vvp sim
iverilog -o sim rtl/sbox.v rtl/keyexp.v tb/tb_keyexp.v && vvp sim
iverilog -o sim rtl/sbox.v rtl/mixcol.v rtl/round.v tb/tb_round.v && vvp sim

# Full core
iverilog -o sim rtl/sbox.v rtl/mixcol.v rtl/keyexp.v rtl/round.v \
    rtl/aes_top.v tb/tb_aes_top.v && vvp sim
```

Each testbench prints `... PASSED` on success.

## Physical design

```bash
nix-shell ~/librelane/shell.nix     # LibreLane environment
cd openlane
librelane config.json
```

Settings: sky130A, 20 ns clock (50 MHz), 35% core utilization.

| Result                        | Value |
|-------------------------------|-------|
| Route DRC errors              | 0 |
| Setup WNS (worst corner)      | +1.63 ns |
| Hold WNS                      | +0.12 ns |
| Estimated total power         | about 70.6 mW |
| Max slew / max cap violations | 7885 / 3 (not optimized) |

Full table and layout image: [docs/results.md](docs/results.md).

![Layout](docs/screenshots/layout.png)

## Limitations

- Encryption only, single block (no decryption, no modes of operation)
- LUT-based S-box, no side-channel countermeasures
- Power figure uses default switching activity, not measured
- Slew/cap violations remain; timing was not pushed below 20 ns

## Verification summary

| Test    | Result |
|---------|--------|
| sbox    | 256/256 |
| mixcol  | 64/64 |
| keyexp  | 16 schedules x 10 steps |
| round   | 64/64 |
| aes_top | 18/18, including FIPS-197 vectors |
