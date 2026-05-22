# RISC-V LSU UVM Verification

Full UVM testbench for the Load/Store Unit (LSU) of an Ibex-style RISC-V processor.

## Project Structure

```
risc_v_lsu_uvm/
├── design/
│   └── ibex_lsu.sv          # Simplified behavioural LSU model (DUT)
├── tb/
│   ├── lsu_pkg.sv            # Enums and parameters
│   ├── lsu_if.sv             # SystemVerilog interface + clocking blocks
│   ├── lsu_transaction.sv    # Sequence item
│   ├── lsu_driver.sv         # Drives CPU-side + acts as memory model
│   ├── lsu_monitor.sv        # Passive observer → analysis port
│   ├── lsu_scoreboard.sv     # Checks BE / address / sign extension
│   ├── lsu_coverage.sv       # Functional coverage groups
│   ├── lsu_sequences.sv      # Six stimulus sequences
│   ├── lsu_agent.sv          # Bundles Driver + Sequencer + Monitor
│   ├── lsu_env.sv            # Connects Agent → Scoreboard + Coverage
│   ├── lsu_tests.sv          # Four test classes
│   ├── lsu_assertions.sv     # SVA protocol checkers
│   └── top_tb.sv             # Top-level TB entry point
└── scripts/
    ├── compile.do             # Questa / ModelSim script
    └── run_regression.py      # Python regression runner
```

## What is Verified

| Check | Description |
|---|---|
| Byte Enable | SW→4'b1111, SH→4'b0011, SB→4'b0001 |
| Address | Pass-through and alignment |
| Sign Extension | LB / LH / LW correct sign-extension |
| Protocol (SVA) | req stability, gnt legality, rvalid pulse |

## Tests

| Test | Purpose |
|---|---|
| `lsu_smoke_test` | Basic WORD read/write — quick sanity check |
| `lsu_coverage_test` | All 6 op×size combos + error paths |
| `lsu_stress_test` | Back-to-back + random back-pressure |
| `lsu_regression_test` | Full suite — used by regression runner |

## Running

**Questa / ModelSim:**
```bash
cd scripts
vsim -do compile.do
```

**VCS:**
```bash
cd scripts
python3 run_regression.py
```

**Single test:**
```bash
./simv +UVM_TESTNAME=lsu_stress_test +ntb_random_seed=9999
```
