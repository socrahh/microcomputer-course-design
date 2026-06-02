# Toolchain Notes

## Purpose

The final assembly program must match the way Proteus loads and runs the 8086 program.

Before writing the final `.asm`, confirm the actual toolchain.

## Possible Routes

## Route A: DOS/EMU8086-Style Program

Features:

- Easier to write and test as an `.asm` program.
- Can use `.MODEL SMALL`, `.DATA`, `.CODE`, and DOS-style setup.
- Good for explaining program logic.

Limitations:

- A DOS-style `.EXE` or `.COM` does not directly represent a bare 8086 hardware system unless Proteus is configured to load it appropriately.

## Route B: Bare-Metal 8086 ROM Program

Features:

- More realistic for a Proteus 8086 hardware simulation.
- Program is assembled into binary/hex and loaded into ROM/EPROM.
- Reset vector and interrupt vector setup must be handled carefully.

Limitations:

- More setup work.
- Toolchain and memory map must be known.

## Recommended Project Strategy

Use two layers:

1. Write modular assembly logic that is easy to read in the report.
2. Adapt the final source to the actual Proteus loading method once the user's Proteus environment is known.

## Must Confirm Before Final Code

- Which assembler will be used: MASM, TASM, EMU8086, or another tool.
- Whether Proteus will load `.EXE`, `.COM`, `.BIN`, `.HEX`, or ROM image.
- The memory address where the program starts.
- Whether the design uses DOS-like execution or bare-metal reset execution.
- Whether the interrupt route uses `NMI`, `INTR + 8259A`, or polling fallback.

## Current Recommendation

Do not write the final runnable assembly source until the first Proteus 8086 project is created and its program-loading method is known.

However, it is safe to write staged test programs conceptually:

- Stage 1: `8255` LED pattern test.
- Stage 2: seven-segment fixed-number display.
- Stage 3: ADC read test.
- Stage 4: temperature display.
- Stage 5: PWM/timer implementation.

