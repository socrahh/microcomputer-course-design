# 程序目录

## 最终程序

[asm/TEMP_MONITOR.ASM](asm/TEMP_MONITOR.ASM) — 智能温度监测与风扇调速系统完整汇编程序，经 EMU8086 编译 + Proteus 全速仿真验证通过。

备份：[asm/TEMP_MONITOR_BACKUP.ASM](asm/TEMP_MONITOR_BACKUP.ASM)

## 编译方法

在 EMU8086 中打开 .ASM 文件，编译生成 .COM 文件。Proteus 中通过 8086 的 PROGRAM 属性加载。

**注意：** 必须使用 `ORG 0000H`，非 DOS 标准的 `ORG 0100H`（Proteus 加载 .COM 时 IP=0000H）。

## 文件清单

```text
asm/
  TEMP_MONITOR.ASM          — 最终完整程序
  TEMP_MONITOR_BACKUP.ASM    — 工作备份
  TEST_BASIC.asm             — 第一阶段：8255 + LED + 风扇 + 数码管闪烁测试
  TEST_DISP_SLOW.asm         — 第二阶段：数码管"28"显示测试
  *.com / *.com.*            — EMU8086 编译产物
```

## 程序功能模块

| 模块 | 说明 |
|------|------|
| ADC_READ | 单次 ADC0809 转换（START/ALE 脉冲 + OE 读取） |
| REVERSE_BITS | 位反转补偿（ADC 数据线接反时的软件修复） |
| FILTER_ADD | 16 样本滑动平均数字滤波 |
| ADC_TO_TEMP | ADC 值转温度（T = (ADC×50+128)/256） |
| LED_UPDATE | 带回差的三色 LED 状态切换 |
| FAN_UPDATE | 温度→PWM 占空比映射 |
| DISP_SCAN | 数码管动态扫描 + 风扇 PWM + dp 指示 |
| SEG_LOOKUP | 7 段码表查表 |

## I/O 地址

| 端口 | 地址 |
|------|------|
| 8255 PORTA | 60H |
| 8255 PORTB | 62H |
| 8255 PORTC | 64H |
| 8255 CTRL | 66H |
| 8253 CNT0 | 70H |
| 8253 CTRL | 76H |
