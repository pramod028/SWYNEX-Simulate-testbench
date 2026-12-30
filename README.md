# SWYNEX Task 3: Simulate testbench (simulated digital controller)

All data is synthetic practice data.

## Files
| File | Role |
|---|---|
| tb_controller.v | Testbench (main deliverable) |
| controller.v | Design under test, from Task 2 |
| controller_faulty.v | Copy with a deliberate bug |
| practice-data.csv | Supplied input, unchanged (16 rows) |
| synthetic-cases.csv | Added synthetic cases S01 to S03 |
| data-dictionary.csv | Supplied field guide |
| results.csv | Output: expected vs observed per case |
| simulation.log, fault_injection.log | Run logs |
| validation.csv | Three required validation cases |

## Workflow
CSV inputs -> testbench drives the design -> compares output -> results.csv and log

## Run (Icarus Verilog 12.0)
    iverilog -g2012 -o sim controller.v tb_controller.v
    vvp sim

Bug detection check (this also overwrites results.csv, so rerun the commands above after it):

    iverilog -g2012 -o sim_bad controller_faulty.v tb_controller.v
    vvp sim_bad

## Results
- Correct design: 19 passed, 0 failed.
- Faulty design (reset ignored): 17 passed, 2 failed (T16, S02).
- Vivado 2024.1 (XSim, behavioral): 19 passed, 0 failed. See vivado_*.png screenshots.
  
## Changes from Task 2
Adds a results file, empty-field handling, synthetic cases in CSV and a fault check.

## Assumptions
- Combinational design, so each case is held for 10 ns with no clock.
- reset is active high. Valid inputs are 0 or 1.
- An empty field is driven as x, never filled with 0 or 1.

## Limitations
- Expects well-formed six-column rows and IDs of up to 3 characters.
- x and z behaviour is simulation only; no timing or hardware test.
