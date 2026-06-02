# Proteus Checklist

This checklist is for the user to build and verify the circuit manually in Proteus.

Do not build the whole design at once. Complete one checkpoint, save a copy, then continue.

## Save Versions

Suggested Proteus file names:

```text
v01_8255_led_test.pdsprj
v02_seven_segment_test.pdsprj
v03_adc_read_test.pdsprj
v04_temperature_display.pdsprj
v05_led_threshold.pdsprj
v06_fan_pwm.pdsprj
v07_8253_timing.pdsprj
v08_interrupt_bonus.pdsprj
```

This makes it easy to return to a working version.

## Checkpoint 1: 8255 Output

Goal: prove that the CPU can write to `8255`.

What to connect:

- 8086 system
- address decoder
- `8255`
- LEDs or logic probes on an output port

Expected result:

- Writing `55H` and `AAH` changes the output pattern.

Screenshot to keep:

- LED/probe output showing a known pattern.

## Checkpoint 2: Seven-Segment Display

Goal: prove segment output and digit selection.

What to connect:

- `8255` Port B to segment lines.
- Port C digit-enable bits to the two digits.

Expected result:

- Fixed test numbers such as `25`, `30`, and `35` display correctly.

Things to check:

- Common-cathode or common-anode polarity.
- Segment order `a,b,c,d,e,f,g,dp`.
- Digit-enable polarity.

## Checkpoint 3: Potentiometer And ADC

Goal: prove analog input and ADC conversion.

What to connect:

- Potentiometer output to ADC `IN0`.
- ADC data bus to `8255` Port A.
- ADC `START/ALE` and `OE` to Port C bits.
- ADC channel address lines to `000`.

Expected result:

- Increasing potentiometer voltage increases ADC value.

Things to check:

- ADC reference voltage.
- ADC clock.
- `OE` polarity.
- Whether the conversion delay is long enough.

## Checkpoint 4: Temperature Display

Goal: display integer temperature.

Expected approximate results:

| Input voltage | Expected temperature |
|---:|---:|
| `0V` | `00` |
| `2.5V` | `25` |
| `5V` | `50` |

Minor deviation is acceptable because ADC conversion and integer division are approximate.

## Checkpoint 5: LED Thresholds

Goal: verify temperature state indication.

Expected behavior:

| Temperature | LED |
|---:|---|
| `<25 deg C` | Green |
| `25-35 deg C` | Yellow |
| `>35 deg C` | Red |

Only one LED should be on at a time.

## Checkpoint 6: Fan Output

Goal: verify fan drive signal before PWM.

First test:

- Below `25 deg C`: fan output low.
- Above `25 deg C`: fan output high.

Use an LED or logic probe before connecting the motor model.

## Checkpoint 7: Software PWM

Goal: verify duty-cycle control.

Use oscilloscope or logic analyzer.

Expected behavior:

| Temperature | Duty |
|---:|---:|
| `<25 deg C` | `0%` |
| `25-30 deg C` | about `30%` |
| `30-35 deg C` | about `60%` |
| `>35 deg C` | about `90%` |

Save oscilloscope screenshots for the report if possible.

## Checkpoint 8: 8253 Timing

Goal: prove that `8253` produces a stable periodic signal.

What to check:

- Counter 0 output waveform.
- Counter 1 output if used as ADC clock.

Expected result:

- Oscilloscope shows a stable square wave or pulse waveform.

## Checkpoint 9: Interrupt Bonus

Goal: use timer output to trigger periodic service.

Preferred route:

- Connect `8253` Counter 0 output to 8086 `NMI`.
- Install type-2 interrupt service routine.
- Keep ISR short: display refresh, PWM update, tick counter.

Fallback:

- If interrupt simulation is unstable, keep polling/timer-based software structure and document the limitation.

## Evidence To Save For Report

Save screenshots or notes for:

- Full circuit overview.
- ADC input voltage and displayed temperature.
- Green/yellow/red LED states.
- PWM waveform at different duty levels.
- `8253` output waveform.
- Final running simulation.

