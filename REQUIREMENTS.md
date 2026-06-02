# Requirements

This file extracts the hard requirements from the course design assignment. Treat this as the current source of truth unless the user provides newer instructor requirements.

## Course Goal

The course design applies microcomputer principles and interface technology to a practical system. The expected abilities include:

- Design a microcomputer application system based on actual functional requirements.
- Design and explain hardware circuits involving CPU and interface chips.
- Write and debug assembly language programs.
- Consider functional extension or performance improvement when possible.

## Assigned Topic

**Intelligent Temperature Monitoring and Fan Speed Control System Design**

## Functional Requirements

1. Use a sliding potentiometer to simulate a temperature sensor output.
2. The analog voltage range is `0-5V`, corresponding to `0-50 deg C`.
3. Use `ADC0809` or `ADC0808` for analog-to-digital conversion.
4. The CPU should periodically collect temperature data.
5. Apply digital filtering to the sampled temperature data.
6. Use `8255` for parallel control.
7. `8255` should support:
   - ADC conversion start control
   - ADC channel selection
   - ADC data reading
   - Two-digit seven-segment display output
   - Three-color status LED control
   - Fan drive signal output
8. Temperature display uses two seven-segment digits.
9. Status LED logic:
   - Green: temperature normal, `<25 deg C`
   - Yellow: temperature high, `25-35 deg C`
   - Red: temperature too high, `>35 deg C`
10. Fan speed control:
   - `<25 deg C`: fan off
   - `25-30 deg C`: low speed, about `30%` duty cycle
   - `30-35 deg C`: medium speed, about `60%` duty cycle
   - `>35 deg C`: high speed, about `90%` duty cycle

## Hardware Requirements

The design diagram should include complete and clear connection lines for:

- `8086` CPU
- Memory
- Address decoder `74LS138`
- `ADC0809` or `ADC0808`
- `8253`
- `8255`
- Seven-segment display
- Three-color status LED
- Fan drive output

## Bonus Requirements

- Using interrupt mode for output/control can receive extra credit.
- Using a timer for PWM or timing can receive extra credit.
- Completing a full circuit design and program can receive extra credit.
- Actual hardware debugging implementation can receive extra credit.

## Report Requirements

The report should include:

- Cover page: student ID, name, class, major, instructor, course design time
- Design task, purpose, and requirements
- Overall scheme
- System block diagram and circuit schematic, described by module
- Program flowchart and process explanation
- Experimental result and analysis
- Design summary, including problems, limitations, improvements, and gains
- References
- Appendix materials:
  - Hardware drawings
  - Program listing with comments
  - Program operation notes
  - Component list

## Grading

- Hardware design, circuit diagram, and Proteus simulation: `30`
- Software flowchart and program, with comments as an assessment point: `30`
- Report format, problem analysis, summary, improvement suggestions, and reflection: `40`

## Formatting Requirements

- Body text: SimSun, small fourth size
- Western letters and Arabic numerals: Times New Roman
- Line spacing: `1.25`
- Body alignment: justified
- Paragraph first-line indent: two Chinese characters
- Main headings: bold SimHei, size 3, Chinese numbering such as `一、设计要求`
- Secondary headings: size 4, numeric numbering such as `4.1 实验结果`
- Images: centered, caption below, numbered sequentially
- Tables: centered, caption above, numbered sequentially
- Formulas: use Word/WPS/MathType/AxMath equation editor; important formulas are centered and numbered on the right
- Delete all red instructional text from the final report
- Reports must not be substantially identical to classmates' reports

## Open Questions

- Proteus simulation must be genuinely runnable by the user, but the assistant does not need to provide the final Proteus file.
- The project should pursue bonus items where practical.
- Whether exact I/O addresses are prescribed by the instructor.
- Whether the seven-segment display should ultimately use common-cathode or common-anode components in Proteus.
- Whether the instructor accepts fixed ADC channel selection for a single temperature input.
- Whether the final interrupt implementation should use `NMI` or add `8259A`.
