# 项目状态
最后更新：2026-06-12

## 当前状态
**软件部分已完成。** 完整汇编程序 [TEMP_MONITOR.ASM](code/asm/TEMP_MONITOR.ASM) 经 EMU8086 编译通过，在 Proteus 中配合 8086 + 8255 + ADC0809 + 8253 + 74LS138 电路运行正常。

> **注意：** 此前 Codex 阶段尝试过多种 8086 程序加载方案均未能在全速仿真下驱动 8255。后转 Claude Code 阶段，采用简化片选方案，最终完成全速仿真验证。以下 Codex 阶段的历史记录供参考。

> 注：本项目最初在另一个 AI 工具（Codex）中开发，经历了大量 Proteus 加载尝试均未成功。后转到 Claude Code 阶段才完成完整的软件功能和全速仿真验证。以下"Codex 阶段"记录该时期的问题。

## 已完成
### 硬件

- 8086 最小模式 + 74LS373 地址锁存 + 74LS138 地址译码
- 8255 PPI（60H~66H）：PORTA 读 ADC 数据，PORTB 驱动数码管段码，PORTC 控制 ADC/位选/LED/风扇
- 8253 定时器（70H~76H）：Timer0 Mode3 方波发生器
- ADC0809：IN0 接电位器模拟温度传感器（0~5V → 0~50℃），START+ALE 接 PC0，OE 接 PC1
- 2 位共阴数码管：段码 PB0~PB6，位选 PC2（十位/左）PC3（个位/右）
- 三色 LED：PC4 绿 / PC5 黄 / PC6 红
- 风扇：PC7 PWM 驱动（经三极管+续流二极管）

### 软件

- [TEMP_MONITOR.ASM](code/asm/TEMP_MONITOR.ASM) — 完整系统程序
- [TEMP_MONITOR_BACKUP.ASM](code/asm/TEMP_MONITOR_BACKUP.ASM) — 工作备份
- 功能模块：
  - ADC 读取 + 16 采样滑动平均滤波
  - ADC 值转温度（T = (ADC×50+128)/256）
  - 带回差的 LED 状态切换（25/35℃ 阈值 ±1℃ 死区）
  - 7 段数码管动态扫描（消隐防鬼影）
  - 软件 PWM 风扇三挡调速（40%/70%/100%）
  - 8253 定时器初始化（备加分项时基）
  - 双频 PWM 指示：风扇快频（25Hz 可见脉冲）+ 小数点慢速闪烁

### 调试中解决的问题（Claude Code 阶段）

1. **EMU8086 兼容性**：不支持 LOOP $、NOT/OR 汇编时运算符、PROC NEAR、中文注释、数据前向引用
2. **Proteus .COM 加载**：IP=0000H 而非 DOS 标准的 0100H，必须用 ORG 0000H 而非 ORG 0100H
3. **ADC 数据线位反转**：ADC0809 D0~D7 → 8255 PA7~PA0 接线反转，软件加入 REVERSE_BITS 补偿
4. **数码管位选映射**：PC2 实际控制十位（左），PC3 实际控制个位（右）
5. **LED 初始化不亮**：带回差的状态机初始状态不设 LED_BITS，改为末尾无条件同步

### Codex 阶段未解决的问题（历史记录）

以下问题在 Codex 阶段尝试了多种方案均未能解决，后转到 Claude Code 阶段才找到根本原因：

1. **.COM 文件 + 8086 PROGRAM 属性加载**：Debug 单步模式能执行，全速模式下 8086 不驱动总线（WR/M/IO 无活动）
2. **1MB 启动二进制 + DBG_MEM_SIZE=1048576**：Proteus 直接崩溃
3. **64KB 启动二进制 + LOAD_SEG=0xF000**：RD 和 WR 不活动，复位向量不在内存范围
4. **27C64 EPROM + CE=GND + OE=RD**：RD 和 WR 闪了说明 CPU 在跑，但 8255 始终不被写入，LED 不受控
5. **8255 CS 直接接 GND**：WR 有脉冲说明 I/O 写周期存在，但 LED 全亮不受程序控制（疑似 EPROM 和 8255 数据总线冲突）
6. **74LS138 译码尝试**：
   - E3 接 A9 译码 0300H-0306H → CS 始终高电平
   - E3 接 VCC 译码 0000H-0006H → CBA 输入电平与预期不符
   - 无论如何组合，138 在 I/O 写周期中都不输出有效 CS
7. **各种 CLOCK 频率尝试**：1Hz/100Hz/1kHz 下 8086 模型不工作，只有 5MHz 下 CPU 正常运行
8. **怀疑 EPROM 和 8255 总线冲突**：EPROM 的 CE=GND 可能导致数据总线一直被 EPROM 驱动，与 8255 产生竞争


### Codex 阶段尝试过的方案（全部未成功）

在转 Claude Code 之前，Codex 阶段曾尝试让 8086 + 8255 基础电路在 Proteus 中全速运行，以下方案均未奏效：

1. **.COM 文件 + 8086 PROGRAM 属性加载**：Debug 单步模式能执行，全速模式下 8086 不驱动总线（WR/M/IO 无活动）
2. **1MB 启动二进制 + DBG_MEM_SIZE=1048576**：Proteus 直接崩溃
3. **64KB 启动二进制 + LOAD_SEG=0xF000**：RD 和 WR 不活动，复位向量不在内存范围
4. **27C64 EPROM + CE=GND + OE=RD**：RD 和 WR 闪了说明 CPU 在外部取指执行，但 8255 始终不被写入，LED 不受控
5. **8255 CS 直接接 GND**：WR 有脉冲说明 I/O 写周期存在，但 LED 全亮不受程序控制（疑似 EPROM 和 8255 数据总线冲突）
6. **74LS138 译码尝试**：
   - E3 接 A9 译码 0300H-0306H → CS 始终高电平
   - E3 接 VCC 译码 0000H-0006H → CBA 输入电平与预期不符
   - 无论如何组合，138 在 I/O 写周期中都不输出有效 CS
7. **各种 CLOCK 频率尝试**：1Hz/100Hz/1kHz 下 8086 模型不工作，只有 5MHz 下 CPU 正常运行
8. **怀疑 EPROM 和 8255 总线冲突**：EPROM 的 CE=GND 可能导致数据总线一直被 EPROM 驱动，与 8255 产生竞争

### Codex 阶段已确认的事实

- Debug 单步模式下 CPU 正常执行程序（CS=0020, IP=000C）
- EPROM 方案能让 CPU 在外部取指执行（RD 闪烁 WR 闪烁）
- WR 确实能产生 I/O 写脉冲
- 138 的组合逻辑在 I/O 周期中表现与理论不符
- 8255 CS 直接接地时它始终被选中，可能和 EPROM 在总线冲突

### Codex 阶段到 Claude Code 阶段的转进

Codex 阶段未能解决的瓶颈在于：8086 加载 .COM 文件后的全速仿真中，CPU 无法正确驱动 I/O 总线。Claude Code 阶段重新审视了电路连接，发现：

- 74LS138 的片选输入（E1/E2/E3）需要匹配 8086 的 I/O 控制信号（M/IO#、RD#、WR#）
- 使用 `ORG 0000H` 而非 `ORG 0100H` 适配 Proteus 的 IP 初始化
- 简化地址译码后 8255 能稳定响应 I/O 写周期

最终 Claude Code 阶段完成了从 TEST_BASIC 到 TEMP_MONITOR 的全流程开发。

## 待完成
- 课程设计报告正文
- Proteus 电路截图和实验结果分析
- 可选加分项：8253 中断方式输出

## 汇编编译说明

在 EMU8086 中打开 code/asm/TEMP_MONITOR.ASM，直接编译生成 .COM 文件。Proteus 中通过 8086 的 PROGRAM 属性加载 .COM 文件即可运行。

## 关键文件

| 文件 | 说明 |
|------|------|
| [code/asm/TEMP_MONITOR.ASM](code/asm/TEMP_MONITOR.ASM) | 最终完整程序 |
| [code/asm/TEMP_MONITOR_BACKUP.ASM](code/asm/TEMP_MONITOR_BACKUP.ASM) | 工作备份 |
| [code/asm/TEST_BASIC.asm](code/asm/TEST_BASIC.asm) | 第一阶段硬件测试 |
| [code/asm/TEST_DISP_SLOW.asm](code/asm/TEST_DISP_SLOW.asm) | 第二阶段数码管测试 |
| [circuit/](circuit/) | Proteus 工程文件 |
| [docs/](docs/) | 设计文档 |
| [report/](report/) | 报告草稿 |




