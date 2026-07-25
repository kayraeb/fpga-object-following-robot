# FPGA-Based Object-Following Robot

![Basys3 connection overview](media/basys3-connections.jpg)

An autonomous object-following robot implemented in VHDL on a Digilent Basys3 FPGA. An HC-SR04 ultrasonic sensor measures the distance in front of the robot, the onboard LEDs display an approximate distance bar graph, and motor-control outputs select between searching for an object and moving toward it. A servo-driven mechanism provides a visible indication when an object is detected.

[Watch the original hardware demonstration](https://youtu.be/wEudc_2iyzU)

## System behavior

```mermaid
flowchart LR
    Sensor[HC-SR04] -->|ECHO pulse| Measure[Ultrasonic controller]
    Measure --> Classify[Distance classification]
    Classify --> LEDs[8-bit LED bar graph]
    Classify --> Motors[Search or follow motor control]
    Classify --> Servo[Servo indicator]
    Trigger[10 us trigger every 250 ms] --> Sensor
```

The measured ECHO pulse is divided into eight approximately 5 cm bands. At distances below about 40 cm, both motor channels are asserted and the servo indicator is enabled. Otherwise, only one motor channel is asserted so the robot rotates until it finds an object.

## Repository layout

```text
rtl/          Synthesizable VHDL
constraints/  Basys3 pin and clock constraints
sim/          Behavioral testbench
scripts/      Reproducible Vivado project, build, and simulation scripts
docs/         Hardware and refactor notes, plus a redacted original report
media/        Hardware photographs and connection diagram
```

## Build

Requirements:

- Xilinx Vivado 2023.2 or a compatible newer version
- Target device `xc7a35tcpg236-1`

Create the Vivado project:

```bash
vivado -mode batch -source scripts/create_project.tcl
```

The project is created under `build/`. To synthesize, implement, and generate a bitstream:

```bash
vivado -mode batch -source scripts/build_bitstream.tcl
```

Run the behavioral testbench:

```bash
vivado -mode batch -source scripts/run_simulation.tcl
```

## Design notes

The cleaned implementation uses only the Basys3 100 MHz clock. The asynchronous sensor input passes through a two-flip-flop synchronizer, and microsecond timing is implemented with clock enables rather than generated clocks. The project no longer depends on Clocking Wizard IP and can be recreated entirely from the tracked files.

The original hardware project was demonstrated successfully. This cleaned RTL was reconstructed from that project and reviewed structurally, but it has not yet been revalidated on the physical robot. Review [the refactor notes](docs/refactor-notes.md) and [hardware notes](docs/hardware-notes.md) before rebuilding the hardware.

## Media and report

Additional photographs are available in [`media/`](media/). A version of the original course report with the student number removed is included at [`docs/original-project-report.pdf`](docs/original-project-report.pdf).

## License

This project is available under the [MIT License](LICENSE).
