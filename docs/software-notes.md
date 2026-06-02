# Software Notes

## Purpose

This file defines the preliminary software plan for the 8086 assembly program.

It is not the final assembly source code. It is the program design map that later code and report sections should follow.

## Software Design Route

Use a staged implementation:

1. Basic `8255` initialization and output test.
2. Seven-segment display test.
3. ADC sampling test.
4. Temperature conversion.
5. LED threshold control.
6. Fan on/off control.
7. Software PWM.
8. `8253` timing.
9. Timer-interrupt or `NMI` service routine for bonus implementation.

This matches the hardware milestones in `docs/hardware-notes.md`.

## I/O Address Constants

Use the preliminary address plan from the hardware notes:

```asm
PORTA_8255   EQU 300H
PORTB_8255   EQU 302H
PORTC_8255   EQU 304H
CTRL_8255    EQU 306H

CNT0_8253    EQU 310H
CNT1_8253    EQU 312H
CNT2_8253    EQU 314H
CTRL_8253    EQU 316H
```

If the hardware address plan changes, update these constants first.

## 8255 Control Word

Use mode 0:

```text
Port A: input
Port B: output
Port C: output
```

Control word:

```asm
MOV AL, 90H
OUT CTRL_8255, AL
```

## Port C Bit Masks

Use a software shadow variable for Port C.

Reason: Port C controls many outputs. The program should update one bit without accidentally changing other bits.

```asm
PC_ADC_START  EQU 00000001B ; PC0, ADC START/ALE
PC_ADC_OE     EQU 00000010B ; PC1, ADC OE
PC_DIGIT_ONE  EQU 00000100B ; PC2
PC_DIGIT_TEN  EQU 00001000B ; PC3
PC_LED_GREEN  EQU 00010000B ; PC4
PC_LED_YELLOW EQU 00100000B ; PC5
PC_LED_RED    EQU 01000000B ; PC6
PC_FAN_PWM    EQU 10000000B ; PC7
```

Recommended variable:

```asm
PC_SHADOW DB 00H
```

Whenever a Port C bit changes:

1. Modify `PC_SHADOW`.
2. Output `PC_SHADOW` to `PORTC_8255`.

## Main Variables

Recommended variables:

```asm
ADC_RAW      DB 00H ; latest ADC value
ADC_FILTERED DB 00H ; filtered ADC value
TEMP_VALUE   DB 00H ; integer temperature, 0-50
TEMP_TENS    DB 00H
TEMP_ONES    DB 00H

PWM_COUNT    DB 00H ; 0-9
PWM_DUTY     DB 00H ; 0,3,6,9

DISPLAY_POS  DB 00H ; 0=ones, 1=tens
SAMPLE_FLAG  DB 00H ; set by timer tick when ADC should be sampled
```

For a simple filter:

```asm
SAMPLE0 DB 00H
SAMPLE1 DB 00H
SAMPLE2 DB 00H
SAMPLE3 DB 00H
```

## Segment Code Table

Assume common-cathode seven-segment displays.

```asm
SEG_TABLE DB 3FH,06H,5BH,4FH,66H,6DH,7DH,07H,7FH,6FH
```

Meaning:

```text
0 -> 3FH
1 -> 06H
2 -> 5BH
3 -> 4FH
4 -> 66H
5 -> 6DH
6 -> 7DH
7 -> 07H
8 -> 7FH
9 -> 6FH
```

If common-anode displays are used in Proteus, invert these codes.

## Program Structure

Recommended structure:

```text
START
  -> initialize data segment and stack
  -> initialize 8255
  -> initialize 8253
  -> initialize interrupt vector if using NMI/interrupt
  -> clear outputs
  -> enter MAIN_LOOP

MAIN_LOOP
  -> if polling version:
       sample ADC
       filter
       convert temperature
       update state
       refresh display
       update PWM
  -> if interrupt version:
       process flags set by timer ISR
       keep main loop simple
```

## Initialization Plan

`INIT_8255`:

```text
1. Write 90H to 8255 control port.
2. Clear Port B.
3. Clear Port C shadow.
4. Output Port C shadow.
```

`INIT_8253`:

Counter 0 can be used as a periodic tick source.

If the input clock is `1 MHz` and a `1 ms` tick is wanted:

```text
count = 1000
```

Mode control word for Counter 0:

```asm
MOV AL, 34H ; Counter 0, LSB/MSB, mode 2, binary
OUT CTRL_8253, AL
MOV AX, 1000
OUT CNT0_8253, AL
MOV AL, AH
OUT CNT0_8253, AL
```

Counter 1 may provide ADC clock:

```asm
MOV AL, 74H ; Counter 1, LSB/MSB, mode 2, binary
OUT CTRL_8253, AL
```

The exact count value depends on the actual clock connected in Proteus.

## ADC Sampling Routine

`ADC_SAMPLE`:

```text
1. Set PC0=1 to pulse START/ALE.
2. Short delay.
3. Set PC0=0.
4. Wait fixed conversion delay.
5. Set PC1=1 to enable ADC output.
6. Read Port A into ADC_RAW.
7. Set PC1=0.
```

Polling delay is acceptable in the first runnable version.

If `EOC` is later connected, replace the fixed delay with EOC polling.

## Digital Filtering

Use a four-sample average filter.

Reason:

- Easy to implement in assembly.
- Easy to explain in the report.
- Reduces jitter from ADC input.

Process:

```text
1. Read four ADC samples.
2. Add them into AX.
3. Divide by 4 using SHR AX, 2.
4. Store the low byte as ADC_FILTERED.
```

This is enough for the course design and avoids complicated filter code.

## Temperature Conversion

Use:

```text
Temperature ~= ADC_value * 50 / 255
```

8086-friendly calculation:

```asm
MOV AL, ADC_FILTERED
MOV AH, 00H
MOV BL, 50
MUL BL          ; AX = ADC * 50
MOV BL, 255
DIV BL          ; AL = quotient, AH = remainder
MOV TEMP_VALUE, AL
```

The result is an integer from `0` to `50`.

## Digit Split

`SPLIT_DIGITS`:

```asm
MOV AL, TEMP_VALUE
MOV AH, 00H
MOV BL, 10
DIV BL
MOV TEMP_TENS, AL
MOV TEMP_ONES, AH
```

## Display Refresh

Use dynamic scanning.

`DISPLAY_REFRESH` alternates between ones and tens:

```text
If DISPLAY_POS = 0:
  output ones segment code to Port B
  enable ones digit, disable tens digit
  DISPLAY_POS = 1
Else:
  output tens segment code to Port B
  enable tens digit, disable ones digit
  DISPLAY_POS = 0
```

The display refresh should run much faster than ADC sampling.

Recommended timing idea:

- Display refresh: every timer tick or every few milliseconds.
- ADC sampling: every 100-200 ms.
- PWM update: every timer tick.

## Threshold And State Logic

Use this policy:

```text
T < 25:
  green LED on
  fan duty = 0

25 <= T < 30:
  yellow LED on
  fan duty = 3

30 <= T <= 35:
  yellow LED on
  fan duty = 6

T > 35:
  red LED on
  fan duty = 9
```

`STATE_UPDATE` should:

1. Clear LED bits in `PC_SHADOW`.
2. Compare `TEMP_VALUE`.
3. Set one LED bit.
4. Set `PWM_DUTY`.
5. Output updated `PC_SHADOW`.

## PWM Routine

Use 10-step software PWM.

`PWM_UPDATE`:

```text
1. PWM_COUNT = PWM_COUNT + 1.
2. If PWM_COUNT >= 10, set PWM_COUNT = 0.
3. If PWM_COUNT < PWM_DUTY, set PC7.
4. Else clear PC7.
5. Output PC_SHADOW to Port C.
```

Duty values:

```text
0 -> 0%
3 -> about 30%
6 -> about 60%
9 -> about 90%
```

This is simple, visible on a Proteus oscilloscope, and easy to describe in the report.

## Timer Interrupt Strategy

Preferred bonus route:

- Use `8253` Counter 0 as a periodic tick source.
- Connect Counter 0 output to `8086` `NMI`.
- Use the type-2 interrupt service routine as the timer tick handler.

Reason:

`NMI` avoids the need for a full `8259A` interrupt controller. It is simpler for a course design simulation. The report should explain that the timer output generates an interrupt-like periodic service mechanism.

Timer ISR responsibilities:

```text
TIMER_ISR
  -> refresh one display digit
  -> update PWM output
  -> increment software tick counter
  -> periodically set SAMPLE_FLAG
  -> IRET
```

The main loop can then do heavier work:

```text
MAIN_LOOP
  -> if SAMPLE_FLAG = 1:
       clear SAMPLE_FLAG
       ADC_SAMPLE
       FILTER
       TEMP_CONVERT
       SPLIT_DIGITS
       STATE_UPDATE
  -> repeat
```

This keeps the ISR short and stable.

## NMI Vector Note

8086 `NMI` uses interrupt type `2`.

Interrupt vector table location:

```text
Type 2 offset: 0000:0008
Type 2 segment: 0000:000A
```

In a DOS-style test program, the vector can be installed by writing to the interrupt vector table. In a bare Proteus/ROM-style system, the vector setup depends on how the program is loaded. This should be checked during the actual Proteus/software stage.

Fallback:

If interrupt simulation is unstable, keep `8253` as a polled timing source or use software delay. The report can still present the timer-based design and describe the debugging limitation honestly if needed.

## Debugging Order

Recommended software debugging order:

1. Output fixed patterns to `8255` Port B and Port C.
2. Display fixed numbers on the two seven-segment digits.
3. Read ADC value and watch it change with potentiometer voltage.
4. Convert ADC value to temperature.
5. Display temperature.
6. Turn LEDs on according to threshold.
7. Turn fan output on/off according to threshold.
8. Add 10-step software PWM.
9. Add `8253` timing.
10. Add NMI/interrupt service routine.

Do not start by writing the full final program. Each stage should be independently testable.

## Report Notes

The software section of the report should include:

- Program design idea.
- Main program flowchart.
- ADC sampling routine.
- Digital filtering routine.
- Temperature conversion formula.
- Display refresh routine.
- Threshold judgment routine.
- PWM control routine.
- Timer interrupt routine, if implemented.
- Program listing with comments in the appendix.

## Current Open Software Questions

- Which assembler/toolchain will be used for the final 8086 program.
- How Proteus will load the program into the 8086 system.
- Whether the final simulation will use `NMI`, `INTR + 8259A`, or a polling fallback.
- Whether seven-segment polarity in Proteus will require inverted segment codes.

