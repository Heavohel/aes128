# Results

## Simulation (Icarus Verilog)
| Test        | Result                  |
|-------------|-------------------------|
| sbox        | 256/256 PASS            |
| mixcol      | 64/64 PASS              |
| keyexp      | 16 schedules x 10 steps PASS |
| round       | 64/64 PASS              |
| aes_top     | 18/18 PASS, 10 cycles/block  |

## Physical design (LibreLane, sky130A, clock period 20 ns)
| Metric                     | Value |
|----------------------------|-------|
| Instance count             | 58236 |
| Instance area (um^2)       | {:.0f} |
| Core area (um^2)           | {:.0f} |
| Die area (um^2)            | {:.0f} |
| Utilization                | {:.3f} |
| Setup WNS, worst corner (ns) | {:.2f} |
| Setup TNS (ns)             | 0 |
| Hold WNS (ns)              | {:.2f} |
| Total power (mW)           | 70.6 |
| Route DRC errors           | 0 |
| Max slew violations        | 7885 |
| Max cap violations         | 3 |

Throughput: 128 bits per 10 cycles. Slow-corner critical path is about
18.4 ns (ss_100C_1v60).

## Notes
- Timing met in all corners at 20 ns; no setup/hold violations.
- Max slew/cap violations remain; not yet optimized.
- Power is an estimate with default switching activity.

## Layout
![Layout](screenshots/layout.png)

## Layout
![Layout](screenshots/layout.png)

## Layout
![Layout](screenshots/layout.png)
