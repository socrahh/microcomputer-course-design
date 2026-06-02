# 软件设计规划

## 目标

本文件规划 `8086` 汇编程序结构。它不是最终源码，而是后续写程序和报告“软件设计”部分的依据。

## 程序实现路线

按阶段实现：

1. `8255` 初始化和输出测试。
2. 数码管固定数字显示。
3. ADC 采样测试。
4. 温度换算。
5. LED 阈值控制。
6. 风扇开关控制。
7. 软件 PWM。
8. `8253` 定时。
9. `NMI` 或其他中断方式实现加分。

## I/O 地址常量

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

## 8255 初始化

工作方式：

```text
Port A：输入
Port B：输出
Port C：输出
方式 0
```

控制字：

```asm
MOV AL, 90H
OUT CTRL_8255, AL
```

## Port C 位定义

由于 `Port C` 同时控制很多信号，程序中应设置一个 `PC_SHADOW` 变量保存当前输出状态，避免改一个位时误改其他位。

```asm
PC_ADC_START  EQU 00000001B ; PC0, ADC START/ALE
PC_ADC_OE     EQU 00000010B ; PC1, ADC OE
PC_DIGIT_ONE  EQU 00000100B ; PC2, 个位
PC_DIGIT_TEN  EQU 00001000B ; PC3, 十位
PC_LED_GREEN  EQU 00010000B ; PC4, 绿灯
PC_LED_YELLOW EQU 00100000B ; PC5, 黄灯
PC_LED_RED    EQU 01000000B ; PC6, 红灯
PC_FAN_PWM    EQU 10000000B ; PC7, 风扇 PWM
```

## 主要变量

```asm
ADC_RAW       DB 00H ; 最新 ADC 值
ADC_FILTERED  DB 00H ; 滤波后 ADC 值
TEMP_VALUE    DB 00H ; 温度整数，0-50
TEMP_TENS     DB 00H ; 温度十位
TEMP_ONES     DB 00H ; 温度个位

PWM_COUNT     DB 00H ; 0-9
PWM_DUTY      DB 00H ; 0,3,6,9
DISPLAY_POS   DB 00H ; 0=个位，1=十位
SAMPLE_FLAG   DB 00H ; 采样标志
PC_SHADOW     DB 00H ; Port C 输出影子变量
```

## 数码管段码表

默认共阴数码管：

```asm
SEG_TABLE DB 3FH,06H,5BH,4FH,66H,6DH,7DH,07H,7FH,6FH
```

如果 Proteus 使用共阳数码管，需要将段码取反。

## 主程序结构

```text
START
  -> 初始化数据段和堆栈
  -> 初始化 8255
  -> 初始化 8253
  -> 若使用中断，则设置中断向量
  -> 清空输出
  -> 进入主循环

MAIN_LOOP
  -> 采样 ADC
  -> 数字滤波
  -> 温度换算
  -> 拆分十位/个位
  -> 更新 LED 状态
  -> 更新风扇 PWM 档位
  -> 刷新数码管
  -> 循环
```

加入中断后，主循环只处理采样和温度计算，定时中断中处理数码管刷新和 PWM。

## ADC 采样程序

流程：

```text
1. 设置 PC0=1，启动 ADC。
2. 短延时。
3. 设置 PC0=0。
4. 等待转换完成。
5. 设置 PC1=1，允许 ADC 输出。
6. 从 Port A 读取数据。
7. 设置 PC1=0。
```

初期版本可用固定延时，后期可改为检测 `EOC`。

## 数字滤波

采用四次采样平均：

```text
连续采样 4 次 -> 求和 -> 除以 4 -> 得到滤波值
```

在汇编中可用右移两位实现除以 4。

## 温度换算

公式：

```text
温度 ≈ ADC值 × 50 / 255
```

汇编思路：

```asm
MOV AL, ADC_FILTERED
MOV AH, 00H
MOV BL, 50
MUL BL
MOV BL, 255
DIV BL
MOV TEMP_VALUE, AL
```

得到 `0-50` 的整数温度。

## 数码管刷新

动态扫描：

```text
显示个位：
  Port B 输出个位段码
  PC2 有效，PC3 无效

显示十位：
  Port B 输出十位段码
  PC3 有效，PC2 无效
```

刷新频率要高于 ADC 采样频率，否则会闪烁。

## LED 和风扇档位判断

```text
T < 25：
  绿灯亮，PWM_DUTY=0

25 <= T < 30：
  黄灯亮，PWM_DUTY=3

30 <= T <= 35：
  黄灯亮，PWM_DUTY=6

T > 35：
  红灯亮，PWM_DUTY=9
```

## 软件 PWM

使用 10 级 PWM：

```text
PWM_COUNT 每个定时节拍加 1
如果 PWM_COUNT >= 10，则清零
如果 PWM_COUNT < PWM_DUTY，则 PC7=1
否则 PC7=0
```

占空比：

```text
0 -> 0%
3 -> 约 30%
6 -> 约 60%
9 -> 约 90%
```

## 8253 与中断策略

推荐加分路线：

- `8253` 计数器 0 产生周期性时基。
- 可将输出接到 `8086 NMI`。
- `NMI` 使用 2 型中断。
- 中断服务程序只做短任务：数码管刷新、PWM 更新、计数节拍。

主循环负责较重任务：ADC 采样、滤波、温度换算、状态判断。

如果 Proteus 中中断不稳定，可退回轮询/软件延时版本，保证最终仿真能跑。

## 调试顺序

1. Port B 输出 `55H/AAH`。
2. 数码管显示固定数字。
3. 读取 ADC 值。
4. 显示温度。
5. LED 阈值判断。
6. 风扇开关。
7. 软件 PWM。
8. `8253` 定时。
9. 中断服务程序。

