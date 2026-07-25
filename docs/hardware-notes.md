# Hardware notes

## Target platform

- Digilent Basys3
- Xilinx Artix-7 XC7A35T-1CPG236C
- 100 MHz onboard clock
- Original development environment: Vivado 2023.2

## Connected devices

- HC-SR04 ultrasonic distance sensor
- Dual-channel DC motor driver controlling left and right wheel groups
- Servo mechanism used as a visible detection indicator
- Eight onboard LEDs used as a distance bar graph

## Electrical caution

The Basys3 I/O uses 3.3 V logic. A standard HC-SR04 ECHO output can be approximately 5 V and should not be connected directly to an FPGA input without appropriate level shifting or a resistor divider. The historical project wiring is documented for reference, but reproduce it only after independently checking the electrical interface.

The motor and servo must be powered through suitable external drivers and power supplies. Do not drive motors directly from FPGA pins, and ensure the FPGA and external power system share a common ground.

## Pin map

| Signal | Basys3 package pin | Purpose |
| --- | --- | --- |
| `CLOCK` | W5 | 100 MHz system clock |
| `TRIG` | A15 | Ultrasonic trigger output |
| `ECHO` | C15 | Ultrasonic echo input |
| `servo` | K17 | Servo-control output |
| `lmotors` | J2 | Left motor-driver control |
| `rmotors` | G2 | Right motor-driver control |
| `LED[7:0]` | V14, U14, U15, W18, V19, U19, E19, U16 | Distance display |

The raw constraints assigned `lmotors` to both J1 and J2. The final implementation report placed the signal on J2, so the cleaned constraints retain J2 only.
