# Component List

This is the preliminary component list for the course design. Update it after the actual Proteus schematic is built.

## Core Microcomputer System

| No. | Component | Quantity | Purpose |
|---:|---|---:|---|
| 1 | `8086` | 1 | CPU |
| 2 | `8284` | 1 | Clock/reset generator for 8086, if needed |
| 3 | `74LS373` | 2-3 | Address latch for multiplexed bus |
| 4 | `74LS245` | 1-2 | Data bus transceiver, if needed |
| 5 | ROM/EPROM | 1 | Program memory |
| 6 | RAM | 1 | Data memory |
| 7 | `74LS138` | 1-2 | Address decoding |

## Interface And Timing

| No. | Component | Quantity | Purpose |
|---:|---|---:|---|
| 8 | `8255` | 1 | Parallel I/O for ADC, display, LEDs, fan |
| 9 | `8253` | 1 | Timer, PWM time base, optional ADC clock |
| 10 | `ADC0809` or `ADC0808` | 1 | Analog-to-digital conversion |

## Input And Output Devices

| No. | Component | Quantity | Purpose |
|---:|---|---:|---|
| 11 | Potentiometer | 1 | Simulated temperature sensor |
| 12 | Two-digit seven-segment display or two single digits | 1 set | Temperature display |
| 13 | Green LED | 1 | Normal temperature indicator |
| 14 | Yellow LED | 1 | High temperature indicator |
| 15 | Red LED | 1 | Over-temperature indicator |
| 16 | DC motor or fan model | 1 | Fan output |
| 17 | NPN transistor or MOSFET | 1 | Fan driver |
| 18 | Diode | 1 | Motor flyback protection |
| 19 | Resistors | several | LED current limiting, driver base/gate resistor |

## Proteus Debug Instruments

| No. | Instrument | Purpose |
|---:|---|---|
| 1 | DC voltmeter | Check potentiometer voltage |
| 2 | Logic probe | Check digital output states |
| 3 | Oscilloscope | Observe PWM waveform |
| 4 | Logic analyzer | Optional timing/debugging |

## Notes

- The final component list in the report should match the actual Proteus schematic.
- If the design adds `8259A`, add it to the interface list.
- If the display uses common-anode components, note the required inverted segment code.
- If the fan is represented only by a logic probe or LED in simulation, explain that it represents the fan drive signal.

