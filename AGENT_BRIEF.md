# Agent 入场简报
本文档是所有关键信息的唯一入口。读完此文件即可了解整个项目的全部现状，无需翻阅聊天记录。

---

## 项目概况

**课程：** 微机原理与应用课程设计
**题目：** 智能温度监测与风扇调速系统设计
**仓库：** https://github.com/socrahh/microcomputer-course-design.git

使用 8086 + 8255 + ADC0809 + 8253 + 74LS138 + 数码管 + LED + 风扇，实现温度监测与调速系统。

---

## 当前状态：软件已完成
完整汇编程序 `code/asm/TEMP_MONITOR.ASM` 在 Proteus 中经全速仿真验证通过。所有外设（ADC/数码管/LED/风扇PWM）工作正常。

## 开发历史

### Claude Code 阶段（当前，已完成软件）
完成全部软件功能和 Proteus 全速仿真验证。

### Codex 阶段（前期，所有尝试均未成功）
在进入 Claude Code 阶段前，项目在另一个 AI 工具中进行了大量 Proteus 加载尝试，全部失败。以下是该阶段的核心问题和已尝试方案。

#### 核心问题
1. **8086 全速模式下不驱动总线**：.COM 文件在 Debug 单步中能执行，全速模式不工作
2. **EPROM 与 8255 数据总线冲突**：CE=GND 导致 EPROM 一直驱动数据总线，8255 写入无效
3. **74LS138 译码在 I/O 周期不输出**：无论怎样组合输入，138 在 I/O 写周期中不产生有效 CS
4. **Proteus 8086 模型频率兼容性**：低于 5MHz 时 CPU 模型不工作

#### 已尝试方案（全部失败）

| # | 方案 | 结果 |
|---|------|------|
| 1 | .COM + 8086 PROGRAM 属性 | Debug 可执行，全速不驱动总线 |
| 2 | 1MB 启动二进制 + DBG_MEM_SIZE | Proteus 崩溃 |
| 3 | 64KB + LOAD_SEG=0xF000 | RD/WR 不活动 |
| 4 | 27C64 EPROM + CE=GND + OE=RD | CPU 执行，但 8255 不受控 |
| 5 | 8255 CS 直接接地 | 总线冲突，LED 全亮 |
| 6 | 74LS138 译码多种组合 | CS 始终高电平 |
| 7 | 低频时钟尝试 | 只有 5MHz 正常 |
| 8 | 调整 EPROM/8255 时序 | 无法解决总线竞争 |

#### 已确认的事实
- Debug 单步模式下 CPU 正常执行程序（CS=0020, IP=000C）
- EPROM 方案能让 CPU 取指执行（RD 闪烁）
- WR 能产生 I/O 写脉冲
- 138 组合逻辑在 I/O 周期中表现异常
- 8255 CS 接地时与 EPROM 存在总线竞争

**最终结论**：Codex 阶段未能让 Proteus 全速仿真正常运行。当前版本已由 Claude Code 完成软件部分和全速仿真验证。

---

## Proteus 编译运行要点

1. **EMU8086 编译**：打开 `code/asm/TEMP_MONITOR.ASM`，编译生成 .COM
2. **ORG 0000H**（非标准 0100H）：Proteus 加载 .COM 时 IP=0000H
3. **EMU8086 限制**：不支持 `LOOP $`、`NOT`/`OR` 表达式运算符、`PROC NEAR`
4. **ADC 数据线**：若 D0-D7 接反，程序有 `REVERSE_BITS` 软件补偿
5. **数码管位选**：PC2=十位（左），PC3=个位（右），均 0=有效

---

## I/O 地址映射

| 芯片 | 地址 | 用途 |
|------|------|------|
| 8255 PORTA | 60H | ADC0809 数据输入 |
| 8255 PORTB | 62H | 7 段数码管段码输出 |
| 8255 PORTC | 64H | ADC控制 + 位选 + LED + 风扇 |
| 8255 CTRL | 66H | 控制字 90H |
| 8253 CNT0 | 70H | Timer0 |
| 8253 CTRL | 76H | 控制字 |

## 8255 PORTC 位分配
| 位 | 功能 | 说明 |
|----|------|------|
| PC0 | ADC START+ALE | 正脉冲启动 |
| PC1 | ADC OE | 高电平读数据 |
| PC2 | 十位（左）位选 | 0=有效 |
| PC3 | 个位（右）位选 | 0=有效 |
| PC4 | 绿色 LED | 1=亮 |
| PC5 | 黄色 LED | 1=亮 |
| PC6 | 红色 LED | 1=亮 |
| PC7 | 风扇 PWM | 1=转 |

---

## 关键文件索引

| 用途 | 文件 |
|------|------|
| 最终程序 | [code/asm/TEMP_MONITOR.ASM](code/asm/TEMP_MONITOR.ASM) |
| 程序备份 | [code/asm/TEMP_MONITOR_BACKUP.ASM](code/asm/TEMP_MONITOR_BACKUP.ASM) |
| 项目状态 | [PROJECT_STATUS.md](PROJECT_STATUS.md) |
| 待办清单 | [TODO.md](TODO.md) |
| 设计决策 | [DECISIONS.md](DECISIONS.md) |
| 课程要求 | [REQUIREMENTS.md](REQUIREMENTS.md) |
| 总体方案 | [docs/design-outline.md](docs/design-outline.md) |
| 硬件规划 | [docs/hardware-notes.md](docs/hardware-notes.md) |
| 软件规划 | [docs/software-notes.md](docs/software-notes.md) |
| Proteus 工程 | circuit/ |
| 报告草稿 | report/ |
| 原始资料 | original/ |

---

## Codex 阶段历史

本项目最初在另一个 AI 工具（Codex）中开发。Codex 阶段的主要目标是让 Proteus 中 8086 + 74LS138 + 8255 基础电路在全速仿真下正常工作，但始终没有成功。

### Codex 阶段尝试过的方案

| 方案 | 结果 |
|------|------|
| .com 文件 + PROGRAM 属性 | 单步能走，全速不驱动总线 |
| 1MB 启动二进制 + DBG_MEM_SIZE=1048576 | Proteus 崩溃 |
| 64KB 启动二进制 + LOAD_SEG=0xF000 | RD/WR 不活动 |
| 27C64 EPROM (CE=GND, OE=RD) | RD/WR 闪烁，但 8255 不受控 |
| 8255 CS 直接 GND | WR 有脉冲，LED 全亮不受控（总线冲突） |
| 74LS138 各种译码组合 | CS 始终不选中 |
| CLOCK 1Hz/100Hz/1kHz | 8086 模型不工作 |

### 已确认的事实

- 单步调试模式下 CPU 能执行程序（CS=0020, IP=000C）
- EPROM 方案能让 CPU 在外部取指执行
- WR 信号确实能产生 I/O 写脉冲
- 138 的译码逻辑在 Proteus I/O 周期中表现与理论不符
- 8255 CS 接地后和 EPROM 在数据总线上产生竞争

### 结局

Codex 阶段未能在全速仿真模式下使 8255 受程序控制。项目转至 Claude Code 后，采用 I/O 地址 60H-66H、138 译码搭配 M/IO 使能、EPROM 和 RAM 地址空间分明的方案，从零重建 Proteus 工程，最终全速仿真通过。当前版本已由 Claude Code 完成软件部分。

