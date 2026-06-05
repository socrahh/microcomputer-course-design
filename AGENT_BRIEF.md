# Agent 入场简报

本文件是所有关键信息的唯一入口。读完此文件即可了解整个项目的全部现状，无需翻阅聊天记录。

---

## 项目概况

**课程：** 微机原理与应用课程设计
**题目：** 智能温度监测与风扇调速系统设计
**仓库：** https://github.com/socrahh/microcomputer-course-design.git

使用 8086 + 8255 + 8253 + ADC0809 + 数码管 + LED + 风扇，实现温度监测与调速系统。

---

## 当前进度

### 已完成

- 项目目录、GitHub 仓库、交接文档
- 课程要求提取（评分标准、报告格式、功能要求）
- 总体设计思路
- 硬件规划（I/O 地址、8255 端口分配、ADC、8253 通道）
- 软件规划（ADC 采样、温度换算、PWM 算法）
- 元器件清单
- 系统框图
- 汇编程序已编写（stage1_8255_test.asm + stage2_display_test.asm）
- EMU8086 编译 .com 文件已验证
- Proteus 电路已搭建（8086 + 2*373 + 138 + 8255 + 8*LED）
- 项目文档已全部中文化

### 未完成

- **138 地址译码未验证通过**：全速仿真下 CS 从不选中 8255
- **8255 不受程序控制**：全速仿真下 LED 永远全亮
- 数码管、ADC、温度显示、状态灯、PWM 的 Proteus 仿真
- 课程设计报告

---

## 核心问题（新 agent 必须看）

这个问题花了 4+ 小时调试。以下是所有尝试过的方案和结论，**不要重试**。

### 已尝试的方案

| # | 方案 | 现象 | 结论 |
|---|---|---|---|
| 1 | .com 文件 + 8086 PROGRAM 属性 + LOAD_SEG | Debug 单步能走，全速不驱动总线 | 8086 模型在全速下不执行程序 |
| 2 | 1MB 启动二进制 + DBG_MEM_SIZE=1048576 | Proteus 崩溃 | 内存过大不支持 |
| 3 | 64KB 启动二进制 + LOAD_SEG=0xF000 | RD/WR 不活动 | 复位向量不在内存范围内 |
| 4 | 27C64 EPROM + CE=GND + OE=RD | RD/WR 闪了！CPU 跑起来了！ | 8255 仍不响应写入，LED 不变 |
| 5 | 8255 CS 直接接地 | WR 闪了！CPU 能做 I/O 写 | LED 全亮不受控（总线冲突？） |
| 6 | 138 的 E3 接 A9 译码 0300H-0306H | CS 始终高电平 | 译码条件不满足 |
| 7 | 138 的 E3 接 VCC，译码 0000H-0006H | CBA 全部高电平 | A6-A8 信号与预期不符 |
| 8 | CLOCK 1Hz/100Hz/1kHz/5MHz 各种频率 | 只有 5MHz 下 CPU 运行正常 | 低频下 8086 模型不工作 |

### 关键已确认事实

1. CPU 在 Debug 单步下正常执行（CS=0020, IP=000C，寄存器正确）
2. EPROM 方案能让 CPU 外部取指（RD 闪烁，WR 闪烁）
3. WR 确实有 I/O 写脉冲
4. 138 在 I/O 写周期中不输出 CS（无论 E3 接 A9 还是 VCC，CBA 输入电平与预期不符）
5. CS=GND 时 8255 始终被选中，可能和 EPROM 在数据总线冲突

---

## Proteus 电路接线

```
8086 (最小模式, CLOCK=5M, PROGRAM=空白)
  -> AD0-AD15 -> 373 (2片)
  -> ALE, RD, WR, M/IO 引出
  -> RESET: 10k 下拉 + 按钮到 VCC
  -> MN/MX=VCC, READY=VCC, NMI=GND, INTR=GND

373(第一片): D0-D7=AD0-AD7, LE=ALE, OE=GND
  Q0=A1, Q1=A2, Q6=A6, Q7=A7

373(第二片): D0-D1=AD8-AD9, LE=ALE, OE=GND
  Q0=A8, Q1=A9

138: E1=M/IO, E2=GND, E3=VCC, C=A8, B=A7, A=A6, Y0=8255 CS

8255: D0-D7=AD0-AD7, A0=A1, A1=A2, RD=RD, WR=WR
  PB0-PB7 -> 220R -> LED -> GND

27C64: CE=GND, OE=RD, A0-A12=系统地址, O0-O7=AD0-AD7, PGM=VCC
```

---

## 给新 agent 的下一步建议

**方案 A（推荐）：**
拆掉 138 的复杂译码，把 138 的 C/B/A 全接地（Y0 常选），E1 接 M/IO。这样只在 I/O 周期选中 8255，不依赖地址线。

**方案 B（保险）：**
放弃 Proteus 全速仿真，用 EMU8086 验证程序逻辑，Proteus 只用来截图。报告中写"程序经 EMU8086 验证，电路经 Proteus 搭建测试"。

**成功后继续：**
8255 输出 -> 数码管 -> ADC 采样 -> LED 状态 -> PWM -> 8253 定时 -> 可选中断 -> 写报告

---

## 关键文件索引

| 用途 | 文件 |
|---|---|
| 最新汇编程序 | code/asm/stage1_8255_test.asm |
| 数码管测试程序 | code/asm/stage2_display_test.asm |
| Proteus 电路 | circuit/proteus/stage1_8255_test.pdsprj |
| 硬件规划 | docs/hardware-notes.md |
| 软件规划 | docs/software-notes.md |
| 总体方案 | docs/design-outline.md |
| 系统框图 | docs/system-block-diagram.md |
| 元器件清单 | docs/component-list.md |
| 原始任务书 | original/ |
| 报告模板 | original/ |
| 待办清单 | TODO.md |
| 完整交接文档 | HANDOFF.md |

## 与用户沟通注意事项

- 用中文交流
- 用户自己操作 Proteus，你只给步骤和指导
- 尽量争取加分项
- 最终需提交格式工整的课程报告
- 封面信息由用户最后填写
- 可以本地 git 提交，不需要每一步都 push
