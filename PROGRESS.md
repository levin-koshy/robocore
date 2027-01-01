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
- Toolchain: Icarus Verilog compiler and runtime verified as 13.0 (stable), with executables in `/opt/homebrew/bin`. The user-generated synthesis JSON identifies Yosys 0.72+post. nextpnr-ice40 was located in `/opt/homebrew/bin` and successfully run on 2026-12-31; its `--version` output leaves the version number blank. IceStorm installation and version remain unchecked.

## Experiment 01 — AND gate

Path: `01-digital-logic/and_gate/`

Current status: **Complete — including physical hardware verification, confirmed by the user on 2026-12-30.** Earlier checkpoints below retain the information available at the time. Detailed hardware measurements and remaining terminal commands were not supplied; no additional results are inferred.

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

### Switch-input command recorded — 2026-12-28

- The user supplied their nextpnr command using `and_gate_switches.pcf` and producing `build/and_gate_switches.asc`. Added it to COMMANDS.md with normalized shell line continuations and an explanation of the changed input/output files.
- The corresponding ASC file was confirmed during the previous artifact inspection. Terminal output, exit status, warnings, and timing results remain unverified.
- No circuit changes, toolchain reruns, or programming were performed. Commands that created the `.bin` files and any physical board test results are still needed to complete the record.

## Experiment 02 — Half Adder

Path: `02-arithmetic/half_adder/`

Current status: **RTL simulation, placement/routing, and bitstream creation completed. Direct SRAM programming with `iceprog -S` succeeded according to the user. Physical half-adder truth-table verification remains pending.**

### RTL design checkpoint — 2026-12-30

Status: **RTL written and reviewed by inspection; testbench and simulation awaiting explicit user approval.** The user authorized starting Experiment 02 after confirming Experiment 01 complete.

### Implementation

- Created `half_adder.v`, defining a `half_adder` module with one-bit inputs `a` and `b` and one-bit outputs `sum` and `carry`.
- `assign sum = a ^ b;` describes the XOR logic for the sum bit.
- `assign carry = a & b;` describes the AND logic for the carry bit.
- Both outputs are continuous combinational functions of the inputs; there is no clock, stored state, or carry input.
- Preserved all files in Experiment 01.

### Commands executed

From the RoboCore repository root:

```sh
mkdir -p 02-arithmetic/half_adder
```

This creates the experiment directory and any missing parent directory. The source file and this checkpoint were written with the editor's patch tool, not generated by a compiler. See COMMANDS.md for the command reference.

### Results

The RTL expresses the expected binary addition relation `a + b = 2 * carry + sum`:

| a | b | sum | carry |
|---|---|-----|-------|
| 0 | 0 | 0 | 0 |
| 0 | 1 | 1 | 0 |
| 1 | 0 | 1 | 0 |
| 1 | 1 | 0 | 1 |

These are expected results from source inspection, not simulated or measured results. No testbench, pin constraints, or build outputs were created for this experiment.

### Errors

No file-creation errors occurred. Compiler, simulator, synthesis, and hardware checks have not been run for Experiment 02.

### Concepts covered

- Module declarations, one-bit input/output wires, and named signal interfaces.
- Continuous assignments and concurrent combinational logic.
- Bitwise XOR for the sum and bitwise AND for the carry.
- Two-bit addition result: `carry` is the high bit and `sum` is the low bit.
- A half adder adds two input bits without a carry-in input.

### Next step

Stop at RTL design. Wait for the user's explicit approval before creating a testbench or running simulation. No synthesis, placement and routing, or programming is authorized by this checkpoint.

### RTL simulation checkpoint — 2026-12-30

Status: **Passed — four input combinations, both sum and carry checked.** The user authorized testbench creation and simulation; synthesis remains outside the approved scope.

### Implementation

- Added `half_adder_tb.v` with a `half_adder` device-under-test instance; the circuit RTL is unchanged.
- The `check` task accepts inputs `a`, `b`, and explicit expected values for `sum` and `carry`.
- Each call drives the inputs, waits 1 simulated ns, and checks both outputs using case inequality (`!==`). Logical OR (`||`) makes a mismatch on either output fail the case.
- `$fatal(1, ...)` prints actual and expected outputs and stops on failure. Successful cases increment a counter and print their outputs; after four passes, `$finish` ends the simulation normally.
- Preserved the previous experiment files.

### Commands executed

Working directory: `02-arithmetic/half_adder/`.

```sh
mkdir -p build
iverilog -g2012 -s half_adder_tb -o build/half_adder_tb.vvp half_adder.v half_adder_tb.v
vvp build/half_adder_tb.vvp
```

Each command was explained before execution. The compiler builds a simulation program from the circuit and testbench; `vvp` runs it. Full option explanations are in COMMANDS.md. The generated `build/` directory is ignored by Git.

### Results

Compilation and simulation both returned exit status 0. Simulation output:

```text
PASS: a=0 b=0 sum=0 carry=0
PASS: a=0 b=1 sum=1 carry=0
PASS: a=1 b=0 sum=1 carry=0
PASS: a=1 b=1 sum=0 carry=1
PASS: all 4 half-adder test cases passed (sum and carry checked).
half_adder_tb.v:49: $finish called at 4000 (1ps)
```

This covers every binary input combination and checks both output bits for each case. Termination at 4,000 ps (4 ns) reflects the four sampling waits, not measured FPGA propagation delay. These are RTL simulation results, not hardware measurements.

### Errors

No compilation warnings/errors or simulation failures were reported. `$finish called` is normal termination.

### Concepts covered

- Testbench variables, DUT-driven wires, and named port connections.
- Explicit truth-table expectations for two outputs.
- Case inequality to catch incorrect, unknown, or high-impedance outputs.
- Logical OR to fail when either output mismatches.
- Sequential stimulus with settling waits around concurrent combinational logic.
- Compile versus execute; simulated time; failure versus normal termination.

### Next step

Stop after successful RTL simulation. Wait for explicit user approval before Yosys synthesis. No synthesis, placement and routing, bitstream generation, or programming was run for Experiment 02.

### Physical pin constraints checkpoint — 2026-12-31

Status: **PCF created and checked against the official Revision A schematic. No nextpnr run.**

### Implementation and verification

- Created `02-arithmetic/half_adder/half_adder.pcf` with the user's four proposed assignments, unchanged.
- Source: [Lattice iCE40 UltraPlus Breakout Board User Guide, FPGA-UG-02001-1.2](https://www.latticesemi.com/api/document/download?id=51987), Appendix A, Figure A.3 (DUT Connection, page 27) and Figure A.4 (RGB, PMOD and HEADERS, page 28). Both schematic sheets identify Board Rev A.

| Port | Package pin | Schematic net | Physical connection | I/O bank |
|---|---|---|---|---|
| a | 23 | IOT_37A | SW2 switch 1, contacts 1-8; also J2-3 | 0 |
| b | 25 | IOT_36B | SW2 switch 2, contacts 2-7; also J2-5 | 0 |
| sum | 48 | IOB_4A | J3-7 (4A) | 2 |
| carry | 45 | IOB_5B | J3-9 (5B) | 2 |

- SW2 connects closed switches to ground. Internal pull-ups requested by `-pullup yes` make open/OFF inputs high and closed/ON inputs low once the design is configured. The optional external input pull-ups R80/R79 are marked DNI in the schematic.
- Both banks are supplied from the board's 3.3 V rail. The PCF does not set the physical supply voltage. Outputs are ordinary GPIOs; they do not directly connect to onboard LEDs.
- Header positions and FPGA package numbers are documented separately. J3-19 is ground; J3 is marked DNI, so physical header population/orientation must be checked before wiring.
- Preserved all AND-gate files and the half-adder RTL/testbench. No circuit logic was inverted to compensate for switch polarity.

### Commands and results

The PCF was written with the editor's patch tool. Read-only source/document inspection and a static PCF consistency check were used; no FPGA toolchain command was executed. All four assignments match the schematic and the RTL port names. No toolchain command was added to COMMANDS.md because none ran.

### Errors and limits

No pin conflicts or mapping discrepancies were found. Documentation verification does not establish the current physical wiring, jumper state, or measured voltage of the board. No routing, timing, or hardware result is claimed for this checkpoint.

### Concepts covered

- Internal pull-ups and active-low mechanical switches.
- Package pins versus connector positions and schematic net names.
- I/O banks and their board-supplied voltage.
- Physical constraints assign pins; RTL defines the circuit and port directions.

### Next step

Stop after PCF creation and verification. Wait for the user's explicit approval before running nextpnr. No synthesis, placement and routing, bitstream packing, or programming was performed during this step.

### Placement-and-routing checkpoint — 2026-12-31

Status: **Passed — nextpnr finished normally with exit status 0.** The user approved proceeding from the PCF checkpoint.

### Implementation and input verification

- Used the existing `build/half_adder.json`; synthesis was not rerun. Its creator identifies Yosys 0.72+post. The exact command that created this half-adder netlist was not supplied in this conversation.
- Checked the four netlist ports against `half_adder.pcf`. The netlist contains two `SB_LUT4` cells: XOR for sum (`LUT_INIT=16'h0FF0`) and AND for carry (`LUT_INIT=16'hF000`). Both use `I3=a`, `I2=b`, with `I0=I1=0`.
- Ran nextpnr for UP5K/SG48 with the verified PCF, creating `build/half_adder.asc` and saving the complete run log to `build/half_adder_pnr.log`.
- Preserved all source, testbench, constraint, and previous-experiment files.

### Commands executed

Working directory: `02-arithmetic/half_adder/`.

```sh
command -v nextpnr-ice40
nextpnr-ice40 --version
nextpnr-ice40 --help
nextpnr-ice40 \
  --up5k \
  --package sg48 \
  --json build/half_adder.json \
  --pcf half_adder.pcf \
  --asc build/half_adder.asc \
  --log build/half_adder_pnr.log
```

Each command's purpose was explained before execution. The version banner was `"nextpnr-ice40" -- Next Generation Place and Route (Version )`; no numeric version was available from it.

### Results

- All four ports were constrained: `a` at `X19/Y31/io0`, `b` at `X19/Y31/io1`, `sum` at `X7/Y0/io0`, and `carry` at `X7/Y0/io1`. These are internal FPGA I/O locations corresponding to the PCF package pins.
- Packing reported 2 logic cells used as LUT4 only, with no flip-flops or dedicated carry cells. Overall device utilization reported 4/5280 `ICESTORM_LC` resources and 4/39 `SB_IO` resources; the functional LUT count and overall resource count are recorded separately as reported by the tool. No RAM, DSP, PLL, or global buffer resources were used.
- Routing completed for all 6 arcs, with none remaining.
- Reported longest asynchronous path: `b` to `carry`, 10.30 ns total (1.21 ns logic plus 9.09 ns routing). This is a static timing estimate, not measured board timing or a check against an externally specified timing requirement.
- `No Fmax available; no interior timing paths found in design.` is expected for this combinational circuit, which has no clocked register-to-register paths.
- Confirmed `build/half_adder.asc` exists (705,097 bytes), with `.comment from next-pnr` and `.device 5k` headers. The saved log is 3,771 bytes and reports `Program finished normally.`

### Errors and warnings

No warnings or errors were reported in the terminal or saved log. The blank version number is a reporting limitation of this installed build, not a placement/routing failure.

### Concepts covered

- Packing synthesized cells into device resources, placing logic, and routing interconnect.
- Package pin constraints versus internal I/O locations.
- Functional LUT count versus overall implementation resource utilization.
- Logic delay plus routing delay; static timing estimates versus hardware measurements.
- No clock-frequency result for a purely combinational circuit.
- ASC configuration output versus programming the FPGA.

### Next step

Stop after successful placement and routing. Review the result with the user before proceeding to binary bitstream packing. No `icepack`, programming command, or physical board action was performed in this step. Physical wiring and programming-jumper checks remain required before programming Experiment 02.

### Binary bitstream checkpoint — 2026-12-31

- Implementation/command: the user ran `icepack build/half_adder.asc build/half_adder.bin` from `02-arithmetic/half_adder/` and reported completion. Recorded the command in COMMANDS.md.
- Results: read-only inspection confirmed `build/half_adder.bin` exists (104,090 bytes); the source ASC is 705,097 bytes. Generated files remain in the ignored build directory.
- Errors: no failure was reported by the user; the original terminal output and exit status were not captured. File presence does not establish physical hardware operation.
- Concepts covered: packing the routed text configuration into a binary bitstream is separate from transferring it to the board.
- Next step: verify the physical board's current wiring and programming-jumper configuration before discussing/executing programming. No packing command was rerun by the assistant, and no programming or physical board action was performed during this checkpoint.

### Flash communication failure checkpoint — 2026-12-31

- Command: the user ran `iceprog build/half_adder.bin`; recorded their supplied terminal output in COMMANDS.md.
- Result/error: flash-ID read returned `0xFF 0xFF 0xFF 0xFF`, accompanied by an extended-device-string read warning. The user reported more than two minutes waiting at `erase 64kB sector at 0x000000..`. No successful erase, write, or verification was established.
- Interpretation: the flash is not responding correctly. An all-FF status response can keep the programmer's flash-ready polling loop waiting. Jumper routing/isolation and physical connections must be checked; a specific root cause has not been confirmed. The initial `cdone: low` messages alone are not the diagnosis.
- Action advised: Ctrl+C once to stop the attempt; after the prompt returns, disconnect USB before inspecting/changing jumpers. Process termination has not yet been confirmed by the user.
- Next step: confirm J6 connects 1-3 and 2-4 for SPI-flash programming, inspect J7's state and external wiring, then plan a flash-ID-only diagnostic. Do not retry a flash write until communication is established. The assistant has not programmed or changed the board.

### SRAM programming success — recorded 2027-01-01

- The user clarified the intended mode and reported success with `iceprog -S build/half_adder.bin`. Added this exact command to COMMANDS.md; the assistant did not rerun it.
- Correction: the earlier plain `iceprog` command selected SPI-flash programming. The assistant should have clarified the intended programming target before recommending that mode. The user's working command selects direct FPGA SRAM programming instead.
- Result: programming success is user-reported; its terminal output and numeric exit status were not supplied. This supersedes the earlier programming-pending status. The failed flash attempt remains documented as part of the learning history.
- Configuration loaded into SRAM is volatile and is lost when power is removed. This successful command does not write the external SPI flash or establish what the earlier failed attempt did to it.
- The user reported that J7 had been removed for the previous experiment and later reconnected it while troubleshooting. The final physical jumper arrangement at the successful run was not independently inspected; no exact final configuration is inferred.
- Concepts covered: selecting SRAM versus SPI-flash programming, volatile configuration, and distinguishing successful loading from functional hardware verification.
- Next step: verify all four input combinations on the physical half adder, observing both sum and carry. Do not mark Experiment 02 complete until those hardware results are confirmed. No FPGA toolchain or programming command was executed during this documentation update.
