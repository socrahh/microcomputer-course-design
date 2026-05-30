# Course Plan Extract

## Topic

智能温度监测与风扇调速系统设计

## Main Technical Requirements

- Potentiometer simulates temperature sensor voltage.
- `0-5V` corresponds to `0-50 deg C`.
- `ADC0809` performs analog-to-digital conversion.
- CPU periodically samples temperature and performs digital filtering.
- `8255` handles ADC control, data reading, display, LED status, and fan output.
- Two-digit seven-segment display shows temperature.
- Green/yellow/red LEDs indicate normal/high/too-high temperature.
- Fan speed is controlled in three duty-cycle levels.
- Required diagram includes `8086`, memory, `74LS138`, `ADC0809/ADC0808`, `8253`, and `8255`.

## Report Content

- Design task
- Design requirements
- Hardware and software design
- Program result description
- System block diagram and circuit schematic
- Program flowchart
- Design summary
- References
- Appendix materials

## Scoring

- Hardware design and Proteus simulation: 30 points
- Software flowchart and program comments: 30 points
- Report format and summary: 40 points

