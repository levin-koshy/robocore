# RoboCore

A hands-on semiconductor engineering learning project working toward an FPGA-based AI accelerator for robotics.

## Hardware and tools

- **Board:** Lattice iCE40UP5K-B-EVN breakout board
- **Computer:** Apple Silicon MacBook Pro
- **Intended toolchain:** Icarus Verilog for simulation, Yosys for synthesis, nextpnr-ice40 for placement and routing, and IceStorm for bitstream generation and programming

Tool installation and versions have not yet been verified.

## Current status

The first experiment is a combinational AND gate in [`01-digital-logic/and_gate/and_gate.v`](01-digital-logic/and_gate/and_gate.v). The source has been reviewed. Simulation, synthesis, netlist inspection, placement and routing, and FPGA programming are still pending.

The next step is to write a testbench covering all four input combinations. Board-specific pin assignments and jumper configuration must be verified before programming.

## Learning workflow

Experiments proceed one step at a time, with commands explained before execution. Starting another experiment requires the project owner's approval. Semiconductor theory and interactive explanations are handled in a separate conversation.

See [`PROGRESS.md`](PROGRESS.md) for implementation details, commands executed, results, errors, concepts covered, and the next step.
