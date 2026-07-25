# Refactor notes

This repository was reconstructed from the original Vivado 2023.2 student project archive. The raw archive contained generated runs, caches, hardware-manager state, crash dumps, machine-specific absolute paths, unused experiments, and a clock-wizard dependency.

## Functional intent retained

- A 10 microsecond HC-SR04 trigger pulse is emitted every 250 milliseconds.
- The ECHO high time is measured in microseconds.
- Eight distance bands reproduce the original LED bar graph at approximately 5 cm increments.
- An object is considered detected below the original 40 cm threshold.
- In search mode, only one motor-control channel is asserted so the robot rotates.
- In follow mode, both motor-control channels are asserted.
- The servo output is active only while an object is detected.

## RTL cleanup

- Replaced generated and data-derived clocks with one 100 MHz clock plus clock-enable logic.
- Added a two-flip-flop synchronizer for the asynchronous ECHO input.
- Replaced `std_logic_unsigned` with `numeric_std`.
- Changed output-only ports from `inout` to `out`.
- Removed the unused `motion_switch` input.
- Replaced ambiguous relational comparisons on `std_logic` with explicit control logic.
- Removed the unused second clock wizard and inactive servo implementations.
- Removed all generated Vivado output and the machine-specific `.xpr` file.
- Added reproducible Tcl scripts, a focused testbench, documentation, and Git metadata.

## Hardware-validation status

The original implementation was demonstrated successfully on the physical robot. The cleaned RTL preserves its intended behavior but has not been reprogrammed onto the original hardware after refactoring. In particular, verify motor polarity, the servo pulse requirement, and external pin wiring before operating the robot.

## Verification performed during cleanup

- Removed generated files, machine-specific paths, crash dumps, and inactive source variants.
- Checked all VHDL files with a VHDL-aware lexer and found no lexical errors.
- Added a behavioral testbench for trigger timing and ECHO pulse measurement.
- Verified local README links and redacted the student number from the included report.
- A Vivado or GHDL compiler was not available in the cleanup environment, so the refactored RTL was not synthesized or executed there.
