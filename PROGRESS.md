# RoboCore progress

Hands-on FPGA and semiconductor engineering learning project.

## Working agreement

- Work one step at a time. Explain each command and its hardware purpose before executing it.
- Keep this conversation focused on implementation and practical command explanations. Semiconductor theory and interactive explanations take place in a separate ChatGPT conversation.
- Do not start another experiment without the user's explicit approval.
- Update this file after each experiment with implementation, commands executed, results, errors, concepts covered, and the next step. Record intermediate checkpoints when useful, clearly distinguishing unfinished work from completed work.
- Verify board-specific pin assignments and jumper configuration before programming the FPGA.
- Preserve the hands-on learning process; do not automate away the individual toolchain steps.

## Environment

- Board: Lattice iCE40UP5K-B-EVN breakout board (user supplied; board revision and configuration not yet verified).
- Computer: Apple Silicon MacBook Pro.
- Intended toolchain: Icarus Verilog, Yosys, nextpnr-ice40, and IceStorm. Installation and versions have not yet been checked.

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
