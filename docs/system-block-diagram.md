# 系统框图

本文件保存系统框图源内容，后续可转成报告中的正式图片。

## 系统总体结构框图

```mermaid
flowchart LR
    A["滑动变阻器<br/>0-5V 模拟输入"] --> B["ADC0809 / ADC0808<br/>模数转换"]
    B --> C["8255 Port A<br/>读取 ADC 数据"]
    C --> D["8086 CPU<br/>滤波、换算、阈值判断"]
    D --> E["8255 Port B<br/>数码管段码输出"]
    D --> F["8255 Port C<br/>控制信号输出"]
    E --> G["两位数码管<br/>温度显示"]
    F --> H["ADC START / ALE / OE"]
    F --> I["数码管位选"]
    F --> J["绿/黄/红状态灯"]
    F --> K["风扇 PWM 信号"]
    K --> L["驱动电路<br/>风扇或直流电机"]
    M["8253 定时器"] --> D
    M --> B
```

## 硬件组成框图

```mermaid
flowchart TB
    CPU["8086 CPU"] --- BUS["地址/数据/控制总线"]
    BUS --- LATCH["74LS373<br/>地址锁存"]
    BUS --- TRANS["74LS245<br/>数据总线收发"]
    BUS --- DEC["74LS138<br/>地址译码"]
    BUS --- MEM["ROM / RAM"]
    DEC --> PPI["8255<br/>并行接口"]
    DEC --> PIT["8253<br/>定时器"]
    PPI --> ADC["ADC0809 / ADC0808"]
    PPI --> DISP["两位数码管"]
    PPI --> LED["状态 LED"]
    PPI --> FAN["风扇驱动"]
    PIT --> IRQ["定时节拍 / 可选 NMI"]
    IRQ --> CPU
    PIT --> ADCCLK["可选 ADC 时钟"]
    ADCCLK --> ADC
```

## 报告题注建议

```text
图1  系统总体结构框图
图2  微机控制系统硬件组成框图
```

