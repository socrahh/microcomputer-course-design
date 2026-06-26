# 微机原理课程设计

## 项目题目

**智能温度监测与风扇调速系统设计**

本仓库不是只存最终报告，而是作为一个可迭代、可交接的课程设计工程来维护。仓库中保存课程要求、设计决策、硬件方案、软件方案、Proteus 搭建步骤、报告草稿和交接说明。

## 当前阶段

**软件部分已完成。** 完整汇编程序在 Proteus 中运行正常。

已完成：

- 原始任务书和报告模板归档
- 课程要求提取
- GitHub 项目结构建立
- 总体设计思路
- 硬件规划（8255 + ADC0809 + 8253 + 74LS138 + 数码管 + LED + 风扇）
- 软件设计（ADC滤波、温度转换、数码管显示、LED状态、PWM调速）
- Proteus 电路搭建 + 全速仿真验证
- 汇编程序：TEST_BASIC → TEST_DISP_SLOW → TEMP_MONITOR（最终版）

待完成：

- 课程设计报告正文
- 电路截图和实验结果分析

## 目录说明

```text
original/      原始任务书、报告模板及其文本提取版
docs/          需求、方案、硬件、软件、Proteus 指南等项目文档
report/        报告草稿和最终报告
circuit/       电路图、Proteus 文件、框图
code/          汇编程序
  asm/         .ASM 源文件 + .COM 编译产物
flowcharts/    程序流程图
assets/        图片和其他资源
agent/         给后续 agent 的交接材料
```

## 推荐阅读顺序

1. [PROJECT_STATUS.md](PROJECT_STATUS.md) — 最新项目状态
2. [TODO.md](TODO.md) — 待办清单
3. [REQUIREMENTS.md](REQUIREMENTS.md) — 课程要求
4. [docs/design-outline.md](docs/design-outline.md) — 总体方案
5. [docs/hardware-notes.md](docs/hardware-notes.md) — 硬件规划
6. [docs/software-notes.md](docs/software-notes.md) — 软件规划
7. [code/asm/TEMP_MONITOR.ASM](code/asm/TEMP_MONITOR.ASM) — 最终程序源码

## 文档语言规则

本项目默认使用中文编写 Markdown 文档；芯片型号、寄存器名、端口名、指令名保留英文/数字写法，例如 `8086`、`8255`、`ADC0809`、`OUT`、`PORTA_8255`。
