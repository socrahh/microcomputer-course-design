# System Block Diagram

This file stores the current system block diagram source. It can later be converted into a report figure.

## Overall Functional Block Diagram

```mermaid
flowchart LR
    A["Sliding potentiometer<br/>0-5V analog input"] --> B["ADC0809 / ADC0808<br/>A/D conversion"]
    B --> C["8255 Port A<br/>ADC data input"]
    C --> D["8086 CPU<br/>filtering, conversion, threshold logic"]
    D --> E["8255 Port B<br/>segment code output"]
    D --> F["8255 Port C<br/>control output"]
    E --> G["Two-digit seven-segment display<br/>temperature display"]
    F --> H["ADC START / ALE / OE"]
    F --> I["Digit select"]
    F --> J["Green / Yellow / Red LEDs"]
    F --> K["Fan PWM drive signal"]
    K --> L["Driver circuit<br/>fan or DC motor"]
    M["8253 timer"] --> D
    M --> B
```

## Hardware Relationship Diagram

```mermaid
flowchart TB
    CPU["8086 CPU"] --- BUS["Address / Data / Control Bus"]
    BUS --- LATCH["74LS373<br/>address latch"]
    BUS --- TRANS["74LS245<br/>data bus transceiver"]
    BUS --- DEC["74LS138<br/>I/O address decoder"]
    BUS --- MEM["ROM / RAM"]
    DEC --> PPI["8255<br/>parallel interface"]
    DEC --> PIT["8253<br/>timer"]
    PPI --> ADC["ADC0809 / ADC0808"]
    PPI --> DISP["Two-digit seven-segment display"]
    PPI --> LED["Status LEDs"]
    PPI --> FAN["Fan driver"]
    PIT --> IRQ["Timer tick / optional NMI"]
    IRQ --> CPU
    PIT --> ADCCLK["Optional ADC clock"]
    ADCCLK --> ADC
```

## Report Figure Captions

Suggested captions:

```text
图1  系统总体结构框图
图2  微机控制系统硬件组成框图
```

## Notes For Final Report

- The first diagram is better for the `设计方案` section.
- The second diagram is better for the `系统硬件设计方案` section.
- In the final Word report, these should be replaced by clean centered figures with Chinese captions.

