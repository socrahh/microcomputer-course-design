# Design Outline

## Purpose

This file defines the high-level design route for the course project before detailed circuit wiring, port allocation, or assembly implementation begins.

Project topic: **Intelligent Temperature Monitoring and Fan Speed Control System Design**

The final system should simulate temperature input, acquire analog data through an ADC, process the result with an 8086-based microcomputer system, display the temperature, indicate the temperature state, and control fan speed according to temperature ranges.

## Design Direction

The project should use a bonus-friendly route:

- Use `ADC0809` or `ADC0808` for analog-to-digital conversion.
- Use `8255` as the main parallel I/O interface.
- Use `8253` as the timing source.
- Prefer a timer-interrupt time base for periodic sampling, display refresh, and software PWM.
- Keep a polling-based fallback plan for Proteus debugging if interrupt simulation becomes unstable.

This route supports the required functions and also gives room to claim the timer and interrupt bonus items in the report.

## Overall Architecture

The system can be divided into seven modules:

1. Temperature input module
2. ADC acquisition module
3. 8086 minimum system and address decoding module
4. 8255 parallel I/O control module
5. 8253 timing and PWM time-base module
6. Display and status indication module
7. Fan drive module

High-level data flow:

```text
Potentiometer
  -> ADC0809/ADC0808
  -> 8255 input port
  -> 8086 processing
  -> 8255 output ports
  -> seven-segment display / status LEDs / fan drive signal
```

High-level timing flow:

```text
8253 periodic timing
  -> interrupt or polling time base
  -> ADC sampling schedule
  -> display refresh schedule
  -> PWM duty-cycle update
```

## Module Ideas

## 1. Temperature Input Module

Use a sliding potentiometer to generate an adjustable analog voltage.

The voltage range is:

```text
0-5V -> 0-50 deg C
```

In Proteus, the user should first verify that the potentiometer output can smoothly change from `0V` to `5V`. This module is the easiest first checkpoint before connecting the ADC.

## 2. ADC Acquisition Module

Use `ADC0809` or `ADC0808`.

The ADC converts the potentiometer voltage into an 8-bit digital value. The 8086 controls ADC start and channel selection through `8255`, then reads the conversion result through an `8255` input port.

Conceptual conversion:

```text
ADC value range: 0-255
Temperature range: 0-50 deg C
Temperature ~= ADC_value * 50 / 255
```

For the assembly program, integer approximation is acceptable. The report can explain that the ADC resolution is about:

```text
50 / 255 ~= 0.196 deg C per count
```

The display can show integer temperature values.

## 3. 8086 System And Address Decoding Module

The hardware diagram should include:

- `8086`
- memory
- `74LS138` address decoder
- `8255`
- `8253`
- `ADC0809/ADC0808`

Detailed address allocation is not fixed in this outline. It should be defined in the hardware design stage, then recorded in `docs/hardware-notes.md`.

The address plan should be simple and report-friendly. A later stage can assign continuous I/O address blocks to `8255` and `8253`.

## 4. 8255 Parallel I/O Module

The `8255` should act as the bridge between the 8086 and external devices.

Candidate responsibilities:

- Read ADC conversion data.
- Output ADC control signals.
- Output seven-segment display segment code and digit selection.
- Output green/yellow/red LED state.
- Output fan control signal.

The exact port allocation should be chosen later based on Proteus wiring convenience and program clarity.

Recommended principle:

- Put ADC digital data on one full 8-bit port.
- Put seven-segment segment data on one full 8-bit port.
- Put control signals, digit selection, LEDs, and fan output on the remaining port bits.

This keeps the program easier to explain in the report.

## 5. 8253 Timing And PWM Module

The preferred bonus-friendly plan is:

- Use one `8253` channel to generate a periodic time base.
- Use that time base to trigger periodic software tasks.
- Use software PWM to control the fan output through `8255`.

The time base can support:

- ADC sampling every fixed interval.
- Seven-segment display dynamic refresh.
- PWM counter update for fan duty cycle.

Duty-cycle targets:

```text
Temperature < 25 deg C: fan off
25-30 deg C: about 30%
30-35 deg C: about 60%
>35 deg C: about 90%
```

Proteus debugging should be staged:

1. First run the fan output as simple on/off.
2. Then add three duty-cycle levels.
3. Finally add timer interrupt control if the base circuit is stable.

## 6. Display And Status Indication Module

Use two seven-segment digits to display integer temperature.

Recommended display plan:

- Dynamic scanning of two digits.
- One digit displays tens.
- One digit displays ones.

Status LEDs:

```text
Temperature < 25 deg C: green
25-35 deg C: yellow
Temperature > 35 deg C: red
```

The report should explain that the display module and LED module make system status visible during simulation.

## 7. Fan Drive Module

The fan can be represented in Proteus by:

- A DC motor model, if convenient.
- Or an LED/logic probe/oscilloscope signal during early debugging.

Recommended debugging order:

1. Verify the fan control bit can change between `0` and `1`.
2. Observe PWM waveform using a virtual oscilloscope or logic analyzer.
3. Connect the fan or motor model after the PWM signal is stable.

The final report should describe the output as a fan drive signal. If a transistor or driver circuit is used in the schematic, include it in the component list.

## Software Structure

The assembly program should be modular:

```text
MAIN
  -> initialize stack/data
  -> initialize 8255
  -> initialize 8253
  -> initialize interrupt vector if interrupt mode is used
  -> main loop

ADC_SAMPLE
  -> select ADC channel
  -> start conversion
  -> wait for conversion completion
  -> read ADC value

FILTER
  -> smooth sampled values

TEMP_CONVERT
  -> convert ADC value to integer temperature

DISPLAY_UPDATE
  -> split temperature into tens and ones
  -> output seven-segment code

STATE_UPDATE
  -> compare temperature thresholds
  -> update LED state
  -> update fan duty level

PWM_UPDATE
  -> compare PWM counter with duty threshold
  -> output fan signal

TIMER_ISR
  -> update software counters
  -> trigger display/PWM/sampling tasks
```

For reliability, the project can be implemented in layers:

1. Basic polling version.
2. Add dynamic display.
3. Add fan duty control.
4. Add `8253` timer.
5. Add interrupt service routine.

This staged route makes Proteus debugging less painful and gives the report a clear development process.

## Threshold Policy

Use this threshold rule unless later changed:

```text
T < 25: normal, green, fan off
25 <= T < 30: high, yellow, low speed
30 <= T <= 35: high, yellow, medium speed
T > 35: too high, red, high speed
```

This reconciles the LED requirement and the fan-speed requirement.

## Proteus Work Strategy

The user will personally build and run Proteus. The assistant should provide step-by-step wiring and debugging guidance.

Recommended Proteus milestones:

1. Place 8086 minimum system and verify clock/reset basics.
2. Add memory and address decoder.
3. Add `8255` and verify simple output to LEDs.
4. Add seven-segment display and verify static or dynamic output.
5. Add ADC and potentiometer, then verify ADC value reading.
6. Add temperature threshold logic.
7. Add fan output as a simple logic signal.
8. Add PWM waveform and observe it.
9. Add `8253` timing.
10. Add interrupt mode if the earlier stages are stable.

Each milestone should produce either a screenshot, a short note, or a confirmed result for the final report.

## Report Integration

This design outline maps directly into the report:

- `设计要求`: use `REQUIREMENTS.md`.
- `设计方案`: use this outline.
- `系统硬件设计方案`: use future `docs/hardware-notes.md` and circuit screenshots.
- `系统软件实现`: use future `docs/software-notes.md` and code.
- `实验结果与分析`: use Proteus milestone screenshots and observations.
- `总结`: discuss ADC precision, PWM stability, display refresh, Proteus debugging, and possible improvements.

## Next Step

The next stage should create `docs/hardware-notes.md` with:

- Preliminary I/O address plan.
- `8255` port allocation.
- `8253` channel allocation.
- ADC control signal plan.
- Display and LED output plan.
- Proteus wiring order.

