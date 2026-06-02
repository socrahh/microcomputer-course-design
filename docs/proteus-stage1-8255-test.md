# Proteus Stage 1: 8255 Output Test

## Goal

Prove the basic I/O path:

```text
8086 -> address decoding -> 8255 -> LED / logic probe
```

Do not connect ADC, seven-segment display, fan, or 8253 yet.

## Why This Stage Matters

If this stage fails, later modules will also fail. This test confirms:

- CPU program is running.
- I/O address decoding works.
- `8255` chip select works.
- `RD`/`WR` control signals are usable.
- `8255` can output data.

## Components To Place

Minimum components:

- `8086`
- Clock/reset circuit or Proteus-compatible 8086 clock source
- ROM/RAM or program loading method required by your 8086 setup
- `74LS373` address latch, if using a standard demultiplexed bus
- `74LS138` address decoder
- `8255`
- LEDs or logic probes
- Resistors for LEDs

Optional debugging instruments:

- Logic analyzer
- Oscilloscope
- DC logic probes

## 8255 Address Plan For This Test

Use:

```text
8255 Port A   = 300H
8255 Port B   = 302H
8255 Port C   = 304H
8255 Control  = 306H
```

For the first test, use Port B or Port C as LED output.

## 8255 Bus Connections

Basic connection idea:

| 8255 Pin Group | Connect To |
|---|---|
| `D0-D7` | low 8-bit data bus |
| `A0` | system address `A1` |
| `A1` | system address `A2` |
| `RD` | I/O read control |
| `WR` | I/O write control |
| `CS` | decoded chip-select for `300H-306H` |
| `RESET` | system reset |
| `PB0-PB7` | LEDs or logic probes |

Because the 8255 is an 8-bit peripheral on the 8086 bus, its register-select pins use `A1` and `A2`, producing even addresses.

## First Test Program Behavior

The program only needs to do this:

```text
1. Initialize 8255 with control word 90H.
2. Output 55H to Port B.
3. Delay.
4. Output AAH to Port B.
5. Delay.
6. Repeat.
```

Expected LED pattern:

```text
55H = 01010101B
AAH = 10101010B
```

If the LEDs alternate, the basic output path works.

## Debug Checklist

If LEDs do not change:

1. Confirm the CPU program is actually running.
2. Confirm the 8086 clock and reset are correct.
3. Confirm the `8255` control word is written to `306H`.
4. Confirm `8255 CS` becomes active when writing to `300H-306H`.
5. Confirm `WR` pulses during output instructions.
6. Confirm `D0-D7` have changing data.
7. Confirm LEDs are wired with correct polarity and resistors.
8. Temporarily use logic probes instead of LEDs.

## Evidence To Save

Save one screenshot showing:

- `8255`
- LEDs or probes on Port B
- The alternating pattern or a known fixed pattern

This screenshot can later support the report's hardware debugging section.

## When To Move On

Move to Stage 2 only when:

- Port B can output a fixed pattern.
- Port B can alternate between two patterns.
- The address/control wiring is stable.

Next stage:

```text
Proteus Stage 2: seven-segment display test
```

