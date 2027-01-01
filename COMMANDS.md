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

At this checkpoint, the exact generating commands were not available in the conversation or saved shell history. The switch-variant nextpnr command was subsequently supplied below. Commands used to generate the `.bin` files, terminal results, and any board-programming activity remain unverified. Generated build files remain excluded from Git.

## Switch-input placement and routing — user command supplied 2026-12-28

Working directory: `robocore/01-digital-logic/and_gate/`.

```sh
nextpnr-ice40 \
  --up5k \
  --package sg48 \
  --json build/and_gate.json \
  --pcf and_gate_switches.pcf \
  --asc build/and_gate_switches.asc
```

The user supplied this as a command they ran. Formatting was normalized: each continuation backslash must be the final character on its line, with no spaces after it.

This uses the same synthesized AND gate and device/package as the earlier run, but reads `and_gate_switches.pcf` and writes a separate `build/and_gate_switches.asc`. The constraints assign `a` to package pin 23 and `b` to pin 25 with pull-ups, and `y` to pin 48.

Result: the corresponding ASC was already observed locally (704,857 bytes). The original exit status, warnings, and timing results remain unverified because the terminal output was not supplied. The assistant did not rerun the command or program the FPGA.

## Half-adder RTL setup — 2026-12-30

Working directory: `robocore/`.

```sh
mkdir -p 02-arithmetic/half_adder
```

Creates the experiment directory and any missing parent directory. Existing contents are preserved. Result: exit status 0.

`half_adder.v` was authored using the editor's patch tool. No compiler or simulator was run. Testbench creation and simulation await the user's explicit approval.

## Half-adder RTL simulation — 2026-12-30

The user subsequently approved testbench creation and simulation. `half_adder_tb.v` was authored using the editor's patch tool; it was not generated by a terminal command.

Working directory: `robocore/02-arithmetic/half_adder/`.

### Create the output directory

```sh
mkdir -p build
```

Creates the directory for generated simulation output, preserving it if already present. `build/` is ignored by Git. Result: exit status 0.

### Compile

```sh
iverilog -g2012 -s half_adder_tb -o build/half_adder_tb.vvp half_adder.v half_adder_tb.v
```

- `iverilog` compiles the circuit and its self-checking testbench.
- `-g2012` selects SystemVerilog 2012 mode, enabling `$fatal`; this testbench does not require a feature introduced specifically in 2012.
- `-s half_adder_tb` selects the testbench as the simulation's top-level module.
- `-o` names the generated simulation program.
- The final two arguments are the circuit and testbench source files.

Result: exit status 0, with no reported warnings or errors. Compilation does not run the tests or create an FPGA bitstream.

### Execute

```sh
vvp build/half_adder_tb.vvp
```

Runs the compiled simulation program. A mismatch on either output calls `$fatal` and would stop the simulation with a nonzero exit status. Observed result: exit status 0.

```text
PASS: a=0 b=0 sum=0 carry=0
PASS: a=0 b=1 sum=1 carry=0
PASS: a=1 b=0 sum=1 carry=0
PASS: a=1 b=1 sum=0 carry=1
PASS: all 4 half-adder test cases passed (sum and carry checked).
half_adder_tb.v:49: $finish called at 4000 (1ps)
```

All four binary combinations passed both output checks. Normal termination occurred at 4 ns of simulated time. No Yosys synthesis or later toolchain step was run for Experiment 02; synthesis requires explicit user approval.

## Half-adder placement and routing — 2026-12-31

The user approved proceeding after PCF verification. The existing `build/half_adder.json` was inspected and used; Yosys was not rerun and its original invocation is not known from this conversation.

Working directory: `robocore/02-arithmetic/half_adder/`.

### Locate the tool and inspect its options

```sh
command -v nextpnr-ice40
nextpnr-ice40 --version
nextpnr-ice40 --help
```

Locates the executable, requests its version, and checks available command-line options without performing placement/routing. Result: executable found at `/opt/homebrew/bin/nextpnr-ice40`; the version banner contains a blank version number. Help confirmed the device, package, file, and logging options below.

### Place and route

```sh
nextpnr-ice40 \
  --up5k \
  --package sg48 \
  --json build/half_adder.json \
  --pcf half_adder.pcf \
  --asc build/half_adder.asc \
  --log build/half_adder_pnr.log
```

- `--up5k` selects the UltraPlus 5K FPGA.
- `--package sg48` selects the board's 48-pin package.
- `--json` reads the synthesized circuit.
- `--pcf` applies the package-pin constraints and input pull-ups.
- `--asc` writes the routed text configuration.
- `--log` saves all tool messages for review.
- Each trailing backslash continues the same shell command onto the next line.

Observed result: exit status 0, routing complete, and `Program finished normally.` No warnings or errors were reported. Packing used two functional LUT4 cells; overall utilization reported 4/5280 logic cells and 4/39 I/O resources. The longest reported asynchronous path was `b` to `carry`: 10.30 ns (1.21 ns logic, 9.09 ns routing). No Fmax was available because there are no clocked internal paths.

Confirmed output files: `build/half_adder.asc` (705,097 bytes) and `build/half_adder_pnr.log` (3,771 bytes). Both are inside the ignored build directory. No binary packing or FPGA programming command was run.

## Half-adder bitstream packing — run by the user, 2026-12-31

Working directory: `robocore/02-arithmetic/half_adder/`.

```sh
icepack build/half_adder.asc build/half_adder.bin
```

Converts nextpnr's text configuration into a binary bitstream. This does not rerun synthesis or placement/routing and does not program the FPGA.

The user reported completing the command. Read-only inspection confirmed `build/half_adder.bin` exists and is 104,090 bytes. The original terminal output and exit status were not captured by the assistant. No failure was reported by the user. The assistant did not rerun `icepack` or issue any programming command.

## Half-adder flash programming attempt — user-reported, 2026-12-31

Working directory: `robocore/02-arithmetic/half_adder/`.

```sh
iceprog build/half_adder.bin
```

Default operation writes the binary to external SPI flash and then verifies it. The user ran this command; the assistant did not execute it.

User-supplied output:

```text
init..
cdone: low
reset..
cdone: low
Extended Device String Length is 0xFF, this is likely a read error. Ignoring...
flash ID: 0xFF 0xFF 0xFF 0xFF
file size: 104090
erase 64kB sector at 0x000000..
```

Result: the user reported waiting over two minutes. The all-FF ID indicates a failed flash read; the erase message does not establish that an erase completed. No successful write, verification, completion, or exit status was observed. Advised Ctrl+C, then disconnecting USB after the prompt returns before inspecting jumpers. Whether the user has stopped the process is not yet confirmed. No retry was performed; J6/J7 positions and physical wiring require confirmation.

## Half-adder SRAM programming — user-reported success, recorded 2027-01-01

Working directory: `robocore/02-arithmetic/half_adder/`.

```sh
iceprog -S build/half_adder.bin
```

- `-S` selects direct programming of the FPGA's configuration SRAM.
- `build/half_adder.bin` supplies the binary bitstream.
- This command does not write SPI flash; the SRAM configuration is lost when power is removed.

The user reported that this command succeeded. The assistant did not rerun it, and its terminal output/exit status were not supplied. Use this entry as the record of the successful programming mode; the previous plain `iceprog` attempt targeted flash and failed to read its ID. The physical half-adder truth table has not yet been reported as verified.
