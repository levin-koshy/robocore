# RoboCore experiment commands

Commands used to build and verify RoboCore hardware experiments, grouped by experiment with working directories, explanations, and results.

Keep this file focused on FPGA toolchain setup, simulation, synthesis, netlist inspection, placement and routing, bitstream generation, and programming as those steps are performed. Exclude Git/GitHub operations, repository inspection, and documentation maintenance commands.

Explain commands before execution and record their results afterward. This is a reference for running each step manually. See [PROGRESS.md](PROGRESS.md) for the learning record and next steps.

## AND-gate simulation — 2026-12-25

Working directory: `robocore/01-digital-logic/and_gate/`.

### Check versions

```sh
iverilog -V
vvp -V
```

Reports the compiler and simulation runtime versions. Both reported **13.0 (stable)**.

### Compile the circuit and testbench

```sh
mkdir -p build
iverilog -g2012 -s and_gate_tb -o build/and_gate_tb.vvp and_gate.v and_gate_tb.v
```

- `mkdir -p build` creates the output directory if it does not exist.
- `iverilog` compiles the two source files into a simulation program.
- `-g2012` selects SystemVerilog 2012 mode to support the testbench's `$fatal` check. `$fatal` was introduced in SystemVerilog 2005; this testbench does not require a feature introduced in 2012.
- `-s and_gate_tb` selects the testbench as the top-level module.
- `-o build/and_gate_tb.vvp` names the generated file.

Result: compilation succeeded with exit status 0 and no reported warnings or errors. The `.vvp` file is input to the simulation runtime, not an FPGA bitstream.

### Run the simulation

```sh
vvp build/and_gate_tb.vvp
```

Executes the compiled simulation program. Result: exit status 0.

```text
PASS: a=0 b=0 y=0 expected=0
PASS: a=0 b=1 y=0 expected=0
PASS: a=1 b=0 y=0 expected=0
PASS: a=1 b=1 y=1 expected=1
PASS: all 4 AND-gate test cases passed.
and_gate_tb.v:47: $finish called at 4000 (1ps)
```

All four binary input combinations passed. The final line indicates normal termination at 4 ns of simulated time.

## AND-gate synthesis — run by the user, reviewed 2026-12-26

Working directory: `robocore/01-digital-logic/and_gate/`.

```sh
yosys -p "read_verilog and_gate.v; synth_ice40 -top and_gate -json build/and_gate.json"
```

- `-p` executes the quoted Yosys command sequence.
- `read_verilog` reads the circuit source; the testbench is not synthesized.
- `synth_ice40` maps the circuit to iCE40 hardware primitives.
- `-top and_gate` selects the circuit module.
- `-json` writes the synthesized netlist for nextpnr.

The user ran this command in their terminal. The generated JSON was inspected without rerunning synthesis: one `SB_LUT4`, `LUT_INIT=16'hF000`, `I3=a`, `I2=b`, `I1=0`, `I0=0`, and `O=y`. The original terminal log was unavailable, so warnings, errors, and the command's exit status were not independently verified.

The pin constraints are now in `01-digital-logic/and_gate/and_gate.pcf`. No nextpnr, bitstream-generation, or FPGA-programming command has been run by the assistant.

## AND-gate placement and routing — run by the user, reviewed 2026-12-26

Working directory: `robocore/01-digital-logic/and_gate/`.

```sh
cat *.pcf
nextpnr-ice40 \
  --up5k \
  --package sg48 \
  --json build/and_gate.json \
  --pcf and_gate.pcf \
  --asc build/and_gate.asc
```

- `cat *.pcf` displays the constraint files in the current directory; it does not apply them.
- A trailing backslash continues the same shell command onto the next line.
- `nextpnr-ice40` packs, places, and routes the synthesized circuit for an iCE40 FPGA.
- `--up5k` selects the UltraPlus 5K device; `--package sg48` selects its 48-pin package.
- `--json` reads the synthesized netlist.
- `--pcf` reads the physical pin assignments.
- `--asc` writes the routed configuration in IceStorm's text format; it does not program the FPGA.

Result observed: `build/and_gate.asc` exists (704,673 bytes), beginning with `.comment from next-pnr` and `.device 5k`. No saved `.log` file was found in the experiment directory. The original exit status, warnings/errors, utilization, and timing results have not been verified. The assistant did not rerun nextpnr. Binary bitstream packing and FPGA programming remain pending.

## Latest local artifacts — inspected 2026-12-27

The following newer files were found locally:

- `and_gate_switches.pcf`: user-authored alternative constraints, assigning `a` to pin 23 and `b` to pin 25 with pull-ups, and `y` to pin 48.
- `build/and_gate.bin` (104,090 bytes).
- `build/and_gate_switches.asc` (704,857 bytes).
- `build/and_gate_switches.bin` (104,090 bytes).

The exact commands that generated these newer artifacts have not yet been supplied in this conversation or found in the saved shell history. No inferred commands are recorded as executed. Their terminal results and any board-programming activity remain unverified. Generated build files remain excluded from Git.
