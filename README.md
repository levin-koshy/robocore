# RoboCore

A hands-on semiconductor engineering learning project working toward an FPGA-based AI accelerator for robotics.

## Hardware and tools

- **Board:** Lattice iCE40UP5K-B-EVN breakout board
- **Computer:** Apple Silicon MacBook Pro
- **Intended toolchain:** Icarus Verilog for simulation, Yosys for synthesis, nextpnr-ice40 for placement and routing, and IceStorm for bitstream generation and programming

Icarus Verilog compiler and runtime version 13.0 (stable) have been verified. Generated synthesis netlists identify Yosys 0.72+post. nextpnr-ice40 successfully placed and routed the half adder, although its version banner is blank. The user ran IceStorm's `icepack` and reported successful SRAM programming with `iceprog -S`.

## Current status

**Experiment 01 — AND gate:** complete, including physical hardware verification confirmed by the user. Source, testbench, and both constraint variants are preserved in [`01-digital-logic/and_gate/`](01-digital-logic/and_gate/).

**Experiment 02 — Half Adder:** RTL and [self-checking testbench](02-arithmetic/half_adder/half_adder_tb.v) are in [`02-arithmetic/half_adder/`](02-arithmetic/half_adder/). All four binary input combinations passed checks for both sum and carry. The [PCF](02-arithmetic/half_adder/half_adder.pcf) maps the inputs to DIP switches and the outputs to J3-7/J3-9, checked against the Revision A schematic. Placement and routing passed, the bitstream was packed, and the user reported successful direct SRAM programming with `iceprog -S`.

The next checkpoint is physical half-adder truth-table verification. SRAM configuration is temporary and is lost when power is removed. The earlier failed SPI-flash attempt and the programming-mode correction are recorded in the learning logs. Generated build files are excluded from Git; board wiring and jumper configuration must be verified before assistant-led programming.

## Learning workflow

Experiments proceed one step at a time, with commands explained before execution. Starting another experiment requires the project owner's approval. Semiconductor theory and interactive explanations are handled in a separate conversation.

See [`PROGRESS.md`](PROGRESS.md) for implementation details, commands executed, results, errors, concepts covered, and the next step.

See [`COMMANDS.md`](COMMANDS.md) for FPGA experiment commands, their working directories, explanations, and results, including how to compile and run the AND-gate simulation.
