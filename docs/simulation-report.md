# SWYNEX VLSI Design Internship - Task 4
## Document Timing and Results - digital_controller


## 1. Design summary
- Module: `digital_controller` (combinational, no clock, no state)
- Function: `output_y = (~reset) & enable & input_a & input_b`
- Output is 1 only when reset=0, enable=1, input_a=1, input_b=1 (1 of 16
  input combinations); reset has highest priority and forces output 0.

## 2. Simulation timing setup (Task 3 testbench)
- Simulator: Icarus Verilog (`iverilog` + `vvp`), timescale 1 ns / 1 ps.
- Each stimulus case is applied and held for 10 ns, then the output is
  sampled and compared with the expected value.
- 228 checks x 10 ns = 2,280 ns total simulated time
  ($finish at 2,280,000 ps, as printed in the simulation log).
- The RTL is a zero-delay continuous assignment, so in simulation the
  output settles in the same timestep as the inputs and is stable for the
  full 10 ns window before sampling. The 10 ns step is a testbench
  stimulus period, not a measured hardware propagation delay.

## 3. Key timing windows (directed cases)
| Window (ns) | Case | Inputs (reset, enable, a, b) | output_y | Meaning |
|---|---|---|---|---|
| 0-160 | T01-T16 | all 16 combinations, 10 ns each | 1 only at 70-80 (T08) | full truth table |
| 190-200 | S04 both_on | 0,1,1,1 | 1 | normal turn-on |
| 200-210 | S05 reset_assert | 1,1,1,1 | 0 | reset overrides within the same window |
| 210-220 | S06 reset_release | 0,1,1,1 | 1 | output returns when reset releases |
| 220-230 | S07 disable | 0,0,1,1 | 0 | enable low forces output low |
| 230-240 | S08 reenable | 0,1,1,1 | 1 | re-enable restores output |
| 240-260 | S09/S10 drop a/b | 0,1,0,1 / 0,1,1,0 | 0 | either input dropping turns output off |

## 4. Results
- Supplied cases T01-T16: 16/16 PASS (only T08 expects 1).
- Directed scenarios S01-S12: 12/12 PASS.
- Pseudo-random cases (seed 42): 200/200 PASS.
- Total: 228 checks, 0 errors; input-combination coverage 16/16 (100%);
  output_y=1 observed 14 times, output_y=0 observed 214 times.

## 5. Timing interpretation and limitations
- Logic depth: one inverter (on reset) feeding a 4-input AND - two logic
  levels. In real hardware the critical path would be reset -> NOT -> AND
  -> output_y, so reset assertion/release is the slowest input path.
- No clock exists in the supplied data, so there is no setup/hold time,
  clock period, or frequency to report for this design.
- Real propagation delay (t_pd), rise/fall times and maximum operating
  frequency can only come from synthesis with a named standard-cell
  library and stated operating conditions; none was supplied, so no such
  numbers are claimed here. If the Task 4 brief supplies a library or asks
  for assumed gate delays, add a gate-level delay model and re-simulate.
- Zero-delay RTL simulation does not show glitches during simultaneous
  input transitions; that needs a delay-annotated (gate-level) simulation.

## 6. Conclusion
The controller behaves exactly as specified across the full input space,
reset and enable dominate the output as intended, and the output is stable
well within each 10 ns stimulus window in RTL simulation.

## 7. Validation cases (expected, observed, evidence)
| Case | Inputs (reset, enable, a, b) | Expected | Observed | Result |
|---|---|---|---|---|
| T08 normal input | 0,1,1,1 | 1 | 1 | PASS |
| T01 empty input | 0,0,0,0 | 0 | 0 | PASS |
| T16 reset wins | 1,1,1,1 | 0 | 0 | PASS |
| S05 reset asserted while on | 1,1,1,1 | 0 | 0 | PASS |
| S06 reset released | 0,1,1,1 | 1 | 1 | PASS |
| S07 disabled with inputs high | 0,0,1,1 | 0 | 0 | PASS |

Evidence: `evidence/simulation-log.txt` (all 228 checks),
`evidence/validation.csv`, `evidence/waveform.png`, and the VCD dump
`evidence/digital_controller_tb.vcd` for GTKWave.

## 8. Original-to-output workflow
1. Supplied `practice-data.csv` gave the 16-case truth table (Task 1 logic).
2. Task 2 implemented the synthesizable RTL in `src/digital_controller.v`.
3. Task 3 simulated `tb/digital_controller_tb.v` in Icarus Verilog:
   16 supplied + 12 directed + 200 pseudo-random cases.
4. This report documents the waveforms, timing windows, assumptions and
   results from that simulation. No physical signoff is claimed.

Reproduce it from the repository root:

    iverilog -o evidence/sim src/digital_controller.v tb/digital_controller_tb.v
    vvp evidence/sim
