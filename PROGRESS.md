# RoboCore progress

Hands-on FPGA and semiconductor engineering learning project.

## Working agreement

- Work one step at a time. Explain each command and its hardware purpose before executing it.
- Keep this conversation focused on implementation and practical command explanations. Semiconductor theory and interactive explanations take place in a separate ChatGPT conversation.
- Do not start another experiment without the user's explicit approval.
- Update this file after each experiment with implementation, commands executed, results, errors, concepts covered, and the next step. Record intermediate checkpoints when useful, clearly distinguishing unfinished work from completed work.
- Maintain [COMMANDS.md](COMMANDS.md) as a separate FPGA experiment command reference, recording toolchain commands, working directories, purpose, and results. Exclude Git/GitHub operations, repository inspection, and documentation maintenance commands. Keep experiment summaries in this progress log.
- Verify board-specific pin assignments and jumper configuration before programming the FPGA.
- Preserve the hands-on learning process; do not automate away the individual toolchain steps.

## Environment

- Board: Lattice iCE40UP5K-B-EVN breakout board (user supplied; board revision and configuration not yet verified).
- Computer: Apple Silicon MacBook Pro.
- Toolchain: Icarus Verilog compiler and runtime verified as 13.0 (stable), with executables in `/opt/homebrew/bin`. The user-generated synthesis JSON identifies Yosys 0.72+post. nextpnr-ice40 and IceStorm installation and versions remain unchecked.

## Experiment 01 — AND gate

Path: `01-digital-logic/and_gate/`

### Checkpoint — 2026-12-25

Status: **In progress — source reviewed only.**

### Implementation

- Existing `and_gate.v` defines the `and_gate` module with one-bit inputs `a` and `b`, and one-bit output `y`.
- Its continuous assignment is `assign y = a & b;`.
- The source was already present and correct on inspection; no Verilog changes have been made.
- No testbench or physical pin constraints have been added in this session.

### Commands executed

Repository inspection commands, run from `/Users/levinkoshy/Documents/git_repos`:

```sh
pwd
rg --files -g 'AGENTS.md' -g '*and_gate*' -g 'README*' -g '*.pcf' -g 'Makefile' hardware-engineering .agents
cat hardware-engineering/robocore/01-digital-logic/and_gate/and_gate.v
rg --files --hidden -g AGENTS.md -g PROGRESS.md -g '!**/.git/**' hardware-engineering
```

- A shell loop also checked for `AGENTS.md` in the ancestor directories from `/` through the experiment directory, reading any that existed. None were found.
- The source-reading command was repeated when creating this checkpoint.
- `PROGRESS.md` was created using the editor's patch tool.
- No simulation, synthesis, placement-and-routing, bitstream-generation, or FPGA-programming commands have been executed.

### Results

- Source inspection matches the AND truth table: `00 → 0`, `01 → 0`, `10 → 0`, `11 → 1`.
- This is an expected result from reading the source, not a simulation or hardware measurement.
- No existing progress file or repository instructions were found in the inspected locations.
- Physical pins, board jumpers, and hardware behavior remain unverified.

### Errors

- The initial file search included a nonexistent `.agents` directory and returned exit status 2 with `rg: .agents: No such file or directory`. It still located `and_gate.v` under `hardware-engineering`.
- No HDL or toolchain errors have been observed because those tools have not run yet.

### Concepts covered

- Modules, ports, and one-bit wires.
- Bitwise AND and its truth table.
- Continuous assignments and combinational logic.
- No clock or stored state in this circuit.
- Physical propagation delay versus an RTL description with no explicit delay.
- Logical port names versus physical FPGA pin assignments.

### Next step

Within this same experiment, write and explain a testbench that applies all four input combinations and checks the output. Then explain the Icarus Verilog compilation and simulation commands before running them.

Later steps in this experiment remain pending: synthesis, netlist inspection, placement and routing, board pin and jumper verification, bitstream generation, and programming. Starting a different experiment requires explicit user approval.

### Simulation checkpoint — 2026-12-25

Status: **RTL simulation passed — all four binary input combinations.** This checkpoint supersedes the source-only status above; the overall AND-gate experiment is still in progress.

### Implementation

- Added `01-digital-logic/and_gate/and_gate_tb.v`; the original `and_gate.v` is unchanged.
- Instantiated `and_gate` as `dut`, with procedural input variables and an output wire.
- Added a reusable `check` task and four explicit truth-table test cases.
- Each case drives inputs, waits 1 ns, and compares the output against an explicit expected value using `!==` so unknown (`x`) and high-impedance (`z`) outputs also fail.
- A mismatch calls `$fatal(1, ...)`; a successful run prints four case results and a summary before `$finish`.
- Updated the README to reflect the completed simulation step.

### Commands executed

Initial checks from the repository root used `rg --files --hidden` to look for repository instructions, `cat` to read the source and progress log, `git status --short` to check existing changes, and `command -v iverilog` / `command -v vvp` to locate the tools.

The following commands ran from `01-digital-logic/and_gate/`:

```sh
iverilog -V
vvp -V
mkdir -p build
iverilog -g2012 -s and_gate_tb -o build/and_gate_tb.vvp and_gate.v and_gate_tb.v
vvp build/and_gate_tb.vvp
```

- `-V` reports the compiler/runtime version; both are 13.0 (stable).
- `mkdir -p build` creates the output directory if needed. Generated output is ignored by Git.
- `-g2012` enables SystemVerilog 2012 support, including `$fatal`.
- `-s and_gate_tb` selects the simulation top module.
- `-o` specifies the compiled simulation program; both the circuit and testbench are input files.
- `vvp` executes that simulation program on the computer.

### Results

Compilation completed with exit status 0 and no reported warnings or errors. Simulation completed with exit status 0 and the following output:

```text
PASS: a=0 b=0 y=0 expected=0
PASS: a=0 b=1 y=0 expected=0
PASS: a=1 b=0 y=0 expected=0
PASS: a=1 b=1 y=1 expected=1
PASS: all 4 AND-gate test cases passed.
and_gate_tb.v:47: $finish called at 4000 (1ps)
```

- The output is high only when both inputs are high, matching all four rows of the AND truth table.
- The final message reports normal termination at 4,000 ps (4 ns), after four 1 ns sampling waits.
- This verifies binary RTL functionality, not physical propagation delay, board wiring, or FPGA operation.

### Errors

- No compilation or simulation errors occurred.
- `$finish called` is a normal termination message, not a failure.

### Concepts covered

- Testbench versus synthesizable circuit; device-under-test instantiation and named port connections.
- Procedural `reg` stimulus and a DUT-driven `wire`; testbench variables do not imply hardware registers in the circuit.
- Explicit expected values and self-checking comparisons for exhaustive binary input coverage.
- Four-state case inequality (`!==`) and failure on unknown or high-impedance output values.
- Simulation time units and precision (`1ns/1ps`); sampling waits versus physical gate delay.
- Compilation with `iverilog`, execution with `vvp`, and normal versus error termination.

### Next step

Stop after simulation as requested. Synthesis and netlist inspection are the next planned steps within this experiment, pending the user's instruction to proceed. No synthesis, placement and routing, bitstream generation, or programming was performed. Board pin assignments and jumper configuration remain unverified. Starting another experiment still requires explicit approval.

### Documentation checkpoint — 2026-12-25

Added [COMMANDS.md](COMMANDS.md) for FPGA experiment commands, with working directories, explanations, and observed results. Per the user's clarification, removed Git/GitHub operations, repository inspection, and documentation maintenance history. The file currently covers Icarus version checks, compilation, and simulation. Linked it from the README and scoped the ongoing maintenance rule to experiment commands. Clarified that `$fatal` requires SystemVerilog support but is not specific to the 2012 language revision. No experiment or toolchain step was advanced; synthesis remains pending.

### Synthesis review and pin constraints — 2026-12-26

Status: **User-generated netlist inspected; PCF created from official schematic. Placement and routing pending.** This supersedes the earlier synthesis-pending checkpoints.

Implementation and results:

- Recorded the user's Yosys command in [COMMANDS.md](COMMANDS.md). Inspected the existing `build/and_gate.json`: one `SB_LUT4`, initialization `16'hF000`, inputs `I3=a`, `I2=b`, `I1=I0=0`, output `O=y`. No synthesis was rerun.
- Added `01-digital-logic/and_gate/and_gate.pcf`: `a` maps to package pin 4 (J3-3, IOB_8A), `b` to pin 3 (J3-5, IOB_9B), and `y` to pin 48 (J3-7, IOB_4A).
- Verified the connections against [Lattice FPGA-UG-02001-1.2](https://www.latticesemi.com/api/document/download?id=51987), Figures A.3/A.4, pages 27/28, schematic Rev A. All three are Bank 2 GPIOs, supplied by the 3.3 V rail through R74. They have no shared onboard peripheral on those nets. J3 is marked DNI; header population must be checked physically.
- Verified LVCMOS33 levels in [FPGA-DS-02008-2.4](https://www.latticesemi.com/api/document/download?id=51968), tables 4.12/4.13, page 34: VCCIO nominal 3.3 V (recommended 3.14–3.46 V); VIL max 0.8 V; VIH min 2.0 V, max VCCIO+0.2 V. At the specified 8 mA load, VOL max is 0.4 V and VOH min is VCCIO-0.4 V. Use nominal 0 V/3.3 V drive, not 5 V, with common ground and defined input levels.
- PCF comments identify header positions separately from package pins. The voltage is established by board wiring, not `set_io`. Pin directions come from the Verilog ports.

Commands and errors:

- No new FPGA toolchain commands were executed. The PCF was created with the editor's patch tool.
- The synthesis terminal log could not be read because terminal UI access was blocked; synthesis warnings/errors and original exit status remain unverified.
- Documentation inspection required a temporary PDF download and rendering. The sandboxed download failed DNS resolution and succeeded with network access. Poppler was unavailable; native PDFKit rendering encountered a compiler/SDK mismatch. A temporary PyMuPDF installation successfully rendered the relevant schematic pages. These documentation commands are excluded from COMMANDS.md.

Concepts covered: physical constraints, package pins versus header positions, I/O bank supply, logic thresholds, and schematic verification versus physical measurement.

Next step: explain and run nextpnr for the UP5K/SG48 device when the user is ready. No placement and routing, bitstream generation, programming, or jumper changes were performed. Before hardware wiring/programming, confirm the actual board revision, J3 pin orientation/header population, measured supply, and J6/J7 programming configuration. Documentation verification does not establish the current state of the user's physical board.

### Placement-and-routing checkpoint — 2026-12-26

Status: **User ran nextpnr; ASC output confirmed. Terminal results await review.**

- Implementation: the user ran `cat *.pcf` and nextpnr targeting UP5K/SG48 with `build/and_gate.json` and `and_gate.pcf`, requesting `build/and_gate.asc`. Full commands and option explanations are recorded in [COMMANDS.md](COMMANDS.md).
- Results: read-only inspection confirmed an ASC file of 704,673 bytes with `.comment from next-pnr` and `.device 5k`. This establishes that a configuration artifact is present, but is not independent verification of the run's timing results or the physical wiring.
- Errors/warnings: no saved `.log` file was found. Original terminal messages and exit status remain unverified; do not interpret this as a warning-free run.
- Concepts covered: displaying versus applying constraints; device and package selection; placement and routing; text configuration versus a packed binary bitstream; generating a file versus programming hardware.
- Next step: review the user's nextpnr terminal summary, including warnings and timing, before explaining binary bitstream packing. The assistant did not rerun nextpnr or advance the toolchain. No FPGA programming or jumper changes were performed. Physical board checks remain pending.

### Repository update checkpoint — 2026-12-27

- Preserved the user's new `and_gate_switches.pcf`: inputs `a=23`, `b=25` with pull-ups; output `y=48`. This alternative has not undergone a physical board/wiring verification in this conversation.
- Found newer local outputs: `and_gate.bin` (104,090 bytes), `and_gate_switches.asc` (704,857 bytes), and `and_gate_switches.bin` (104,090 bytes). Their presence supersedes the earlier statement that binary output was pending; exact generating commands and run results are still unknown.
- Saved zsh history did not contain the recent FPGA toolchain commands. Requested the missing commands from the user; recorded artifact observations separately from confirmed executed commands in COMMANDS.md.
- Preparing the current source, testbench, both PCFs, and learning documentation for publication. Generated output remains ignored. No hardware toolchain or programming commands were rerun for this repository update.
- Next step: incorporate the user's latest commands and terminal results when supplied. Confirm actual board/jumper state before any assistant-led programming; no physical operation is inferred from the presence of `.bin` files.
