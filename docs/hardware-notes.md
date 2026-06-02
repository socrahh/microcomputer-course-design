# Hardware Notes

## Purpose

This file defines the preliminary hardware plan for the 8086-based intelligent temperature monitoring and fan speed control system.

The goal is not to finish a final schematic in this file. The goal is to give the user a clear, staged Proteus construction route and a stable hardware allocation that can later be converted into the report's hardware design section.

## Hardware Design Route

Use a staged route:

1. Build a basic 8086 I/O system.
2. Verify `8255` output first.
3. Add seven-segment display.
4. Add ADC and potentiometer input.
5. Add LED status output.
6. Add fan control output.
7. Add `8253` timing.
8. Add interrupt-based timing if the polling version is already stable.

This order avoids debugging everything at once.

## Main Chips

Required or recommended chips:

- `8086`: CPU.
- `8284`: clock generator for 8086, if Proteus model requires it.
- `74LS373`: address latch for multiplexed 8086 address/data bus.
- `74LS245`: data bus transceiver, if the schematic needs a standard 8086 bus interface.
- ROM and RAM: memory devices for a complete 8086 minimum system.
- `74LS138`: address decoder.
- `8255`: parallel I/O interface.
- `8253`: programmable interval timer.
- `ADC0809` or `ADC0808`: analog-to-digital converter.
- Two seven-segment displays.
- Three LEDs: green, yellow, red.
- Fan or DC motor model.
- Transistor/MOSFET driver and flyback diode, if a DC motor is used.

## 8086 System Assumptions

Use an 8086 minimum-mode style system for the course design explanation.

Assumptions:

- The 8086 provides address, data, read, write, and I/O control signals.
- `74LS373` latches the low address bits from the multiplexed bus.
- I/O devices are mapped in I/O address space.
- `74LS138` decodes high address lines to generate chip-select signals.
- `8255` and `8253` use the low 8-bit data bus.

Because `8255` and `8253` are 8-bit peripherals on an 8086 bus, connect their internal register select pins to `A1` and `A2` rather than `A0` and `A1`. This gives even I/O addresses.

## Preliminary I/O Address Plan

Use simple even addresses:

| Device | Register | Address |
|---|---:|---:|
| `8255` | Port A | `300H` |
| `8255` | Port B | `302H` |
| `8255` | Port C | `304H` |
| `8255` | Control | `306H` |
| `8253` | Counter 0 | `310H` |
| `8253` | Counter 1 | `312H` |
| `8253` | Counter 2 | `314H` |
| `8253` | Control | `316H` |

This address plan is report-friendly and easy to remember. If Proteus wiring or an instructor requirement forces another address range, update this table and the assembly constants together.

## 8255 Port Allocation

Recommended single-`8255` allocation:

| Port/Bit | Direction | Function |
|---|---|---|
| PA0-PA7 | Input | ADC digital data `D0-D7` |
| PB0-PB7 | Output | Seven-segment segment code `a,b,c,d,e,f,g,dp` |
| PC0 | Output | ADC `START` and `ALE` control |
| PC1 | Output | ADC `OE` control |
| PC2 | Output | Ones digit enable |
| PC3 | Output | Tens digit enable |
| PC4 | Output | Green LED |
| PC5 | Output | Yellow LED |
| PC6 | Output | Red LED |
| PC7 | Output | Fan PWM output |

`8255` mode:

```text
Mode 0
Port A: input
Port B: output
Port C: output
```

Corresponding control word:

```text
10010000B = 90H
```

Explanation:

- `D7=1`: mode set.
- Group A mode: mode 0.
- Port A: input.
- Port C upper: output.
- Group B mode: mode 0.
- Port B: output.
- Port C lower: output.

## ADC0809/ADC0808 Plan

Use only channel `IN0` for the potentiometer temperature signal.

Recommended simplified connection:

- Potentiometer output -> `IN0`
- ADC channel address lines `A`, `B`, `C` -> `0`
- ADC `D0-D7` -> `8255` Port A
- ADC `START` and `ALE` -> `8255` `PC0`
- ADC `OE` -> `8255` `PC1`
- ADC `EOC` -> optional logic probe, or later hardware input if needed
- ADC clock -> external clock source or `8253` Counter 1 output

Reason for fixing the ADC channel:

Only one analog input is used in this project, so tying the channel select lines to `000` keeps the circuit simple and leaves enough `8255` bits for display, LEDs, and fan control.

If the instructor strictly requires CPU-controlled channel selection, use the enhanced plan:

- Move digit selection or LED output through an external latch/decoder.
- Free three `8255` bits for ADC channel address lines.
- Or add a second `8255`.

For the current route, the single-channel plan is more stable for Proteus debugging and enough for the required temperature sensor input.

## ADC Sampling Timing

Basic software sequence:

1. Set `PC0=1` to pulse `START/ALE`.
2. Delay briefly.
3. Set `PC0=0`.
4. Wait for conversion time by software delay.
5. Set `PC1=1` to enable ADC output.
6. Read `8255` Port A.
7. Set `PC1=0` after reading.

For early Proteus debugging, using a fixed conversion delay is acceptable. Later, `EOC` can be observed with a logic probe or connected through additional hardware if needed.

## 8253 Channel Allocation

Recommended channel usage:

| Channel | Use | Notes |
|---|---|---|
| Counter 0 | Periodic time base | Main timing source for display refresh, sampling schedule, and software PWM |
| Counter 1 | ADC clock | Optional stable clock for `ADC0809/ADC0808` |
| Counter 2 | Spare/test PWM | Optional waveform test or future extension |

Recommended implementation path:

1. First use software delay and polling to verify basic functions.
2. Then initialize `8253` Counter 0 for periodic timing.
3. Use Counter 0 output as a time base.
4. For bonus implementation, connect Counter 0 output to `8086` `NMI` or to an interrupt path.

Why `NMI` can be useful:

8086 maskable interrupt `INTR` usually needs interrupt-vector hardware such as `8259A`. For a course-level Proteus implementation, connecting a periodic signal to `NMI` is simpler because `NMI` uses interrupt type 2. If this route is used, the software must set the type-2 interrupt vector and provide a timer service routine.

If the instructor expects a standard interrupt controller, add `8259A` as an enhanced design, but this increases Proteus complexity.

## Seven-Segment Display Plan

Use two common-cathode seven-segment displays unless Proteus availability or wiring convenience suggests otherwise.

Recommended plan:

- `8255` Port B outputs segment code.
- `PC2` enables the ones digit.
- `PC3` enables the tens digit.
- Dynamic scanning alternates the two digits.

Display process:

1. Convert temperature to integer.
2. Split into tens and ones.
3. Output segment code for ones, enable ones digit.
4. Delay or wait one display tick.
5. Output segment code for tens, enable tens digit.
6. Repeat quickly.

If common-anode displays are used, segment codes and digit-enable polarity must be inverted.

## LED Status Plan

LED outputs:

- `PC4`: green LED
- `PC5`: yellow LED
- `PC6`: red LED

Threshold rule:

```text
T < 25: green on
25 <= T <= 35: yellow on
T > 35: red on
```

Only one status LED should be on at a time.

## Fan Drive Plan

Fan output:

- `PC7`: PWM signal.

Debug plan:

1. First connect `PC7` to an LED or logic probe.
2. Verify low, medium, and high duty-cycle waveforms with a virtual oscilloscope.
3. After the waveform is stable, connect `PC7` to a transistor/MOSFET driver.
4. Use the driver to control a fan or DC motor model.

Recommended driver idea:

```text
PC7 -> base/gate driver resistor -> transistor/MOSFET -> fan/motor -> power
```

Add a flyback diode across the motor if using an inductive motor model.

## PWM Policy

Use software PWM based on a periodic tick.

Example PWM counter range:

```text
0-9
```

Duty mapping:

| Temperature | PWM threshold | Approximate duty |
|---|---:|---:|
| `T < 25` | `0/10` | `0%` |
| `25 <= T < 30` | `3/10` | `30%` |
| `30 <= T <= 35` | `6/10` | `60%` |
| `T > 35` | `9/10` | `90%` |

On each timer tick:

1. Increment `PWM_COUNT`.
2. Wrap at 10.
3. If `PWM_COUNT < PWM_DUTY`, output `PC7=1`.
4. Otherwise output `PC7=0`.

This is simple enough for assembly and easy to explain in the report.

## Proteus Construction Milestones

Build and test in this order.

## Milestone 1: 8255 Output Test

Goal:

Verify that the 8086 can write to `8255`.

Suggested test:

- Connect several LEDs to Port B or Port C.
- Write a simple pattern such as `55H` and `AAH`.
- Confirm LEDs change.

Do not add ADC, display, or motor before this works.

## Milestone 2: Seven-Segment Display Test

Goal:

Verify segment code and digit selection.

Suggested test:

- Display fixed values such as `25`, `30`, `35`.
- Confirm the segment polarity is correct.
- Confirm the two digits do not ghost severely.

## Milestone 3: ADC Input Test

Goal:

Verify that the potentiometer value can be read.

Suggested test:

- Connect potentiometer to ADC `IN0`.
- Read ADC value through Port A.
- Temporarily display raw high-level result or use debugger/watch window.
- Check that increasing voltage increases ADC value.

## Milestone 4: Temperature Display

Goal:

Display calculated integer temperature.

Suggested test:

- `0V` should show near `00`.
- `2.5V` should show near `25`.
- `5V` should show near `50`.

## Milestone 5: LED Threshold Test

Goal:

Verify state judgment.

Suggested test:

- Below `25 deg C`: green.
- Between `25 deg C` and `35 deg C`: yellow.
- Above `35 deg C`: red.

## Milestone 6: Fan On/Off Test

Goal:

Verify `PC7` output.

Suggested test:

- Before PWM, make `PC7` simply turn on when temperature is above `25 deg C`.
- Confirm the output pin responds.

## Milestone 7: Software PWM Test

Goal:

Verify duty-cycle levels.

Suggested test:

- Use oscilloscope or logic analyzer.
- At `25-30 deg C`, observe about `30%`.
- At `30-35 deg C`, observe about `60%`.
- Above `35 deg C`, observe about `90%`.

## Milestone 8: 8253 Timing Test

Goal:

Move timing away from pure software delay.

Suggested test:

- Configure Counter 0.
- Observe its output waveform.
- Use it as the tick source for PWM/display refresh.

## Milestone 9: Interrupt Test

Goal:

Claim the interrupt-related bonus if stable.

Suggested test:

- Connect Counter 0 output to `NMI`, or use a standard interrupt path if adding `8259A`.
- Confirm the timer service routine runs.
- Keep the main loop simple and move periodic tasks into the service routine.

## Report Notes

In the report, present the hardware design as modular:

1. 8086 minimum system
2. Address decoding
3. 8255 interface
4. ADC0809 acquisition
5. 8253 timing/PWM
6. Display circuit
7. LED and fan drive circuit

For each module, include:

- Function
- Main signals
- Why this chip is used
- How it connects to the system
- What was verified in Proteus

## Current Open Hardware Questions

- Whether Proteus provides stable 8086 simulation in the user's installed version.
- Whether the instructor accepts fixed ADC channel selection for a single sensor input.
- Whether the final interrupt implementation should use `NMI` directly or add `8259A`.
- Whether the final display should use common-cathode or common-anode seven-segment components.

