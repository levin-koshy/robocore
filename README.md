# RoboCore

A hands-on semiconductor engineering learning project working toward an FPGA-based AI accelerator for robotics.

## Hardware and tools

- **Board:** Lattice iCE40UP5K-B-EVN breakout board
- **Computer:** Apple Silicon MacBook Pro
- **Intended toolchain:** Icarus Verilog for simulation, Yosys for synthesis, nextpnr-ice40 for placement and routing, and IceStorm for bitstream generation and programming

Icarus Verilog compiler and runtime version 13.0 (stable) have been verified. The user-generated synthesis netlist identifies Yosys 0.72+post. The user has run nextpnr-ice40 and its ASC output is present; its version and terminal results remain unverified. IceStorm has not yet been checked.

## Current status

The first experiment is a combinational AND gate in [`01-digital-logic/and_gate/and_gate.v`](01-digital-logic/and_gate/and_gate.v). Its [self-checking testbench](01-digital-logic/and_gate/and_gate_tb.v) passes all four binary input combinations using Icarus Verilog.

The user ran synthesis, and the resulting netlist contains one `SB_LUT4`. The [pin constraints](01-digital-logic/and_gate/and_gate.pcf) were checked against Lattice's official board schematic. The user also ran nextpnr, producing `build/and_gate.asc`; terminal warnings and timing results await review.

An alternative [switch-input constraint file](01-digital-logic/and_gate/and_gate_switches.pcf) is also present. Local build output includes ASC and BIN files for both variants; their latest generating commands and any programming activity have not yet been confirmed. Generated files are excluded from Git. The physical board revision, wiring, supply, and programming jumpers still need verification before assistant-led programming.

## Learning workflow

Experiments proceed one step at a time, with commands explained before execution. Starting another experiment requires the project owner's approval. Semiconductor theory and interactive explanations are handled in a separate conversation.

See [`PROGRESS.md`](PROGRESS.md) for implementation details, commands executed, results, errors, concepts covered, and the next step.

See [`COMMANDS.md`](COMMANDS.md) for FPGA experiment commands, their working directories, explanations, and results, including how to compile and run the AND-gate simulation.
