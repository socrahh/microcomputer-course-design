# 给下一个 Agent 的提示词

你正在继续一个中文课程设计项目。

项目题目：**智能温度监测与风扇调速系统设计**

课程：微机原理与应用。

## 重要背景（必须先读）

上一轮调试了数小时，核心问题是 Proteus 8086 模型在全速模式下不驱动 I/O 写周期。
**请先阅读 HANDOFF.md 了解所有尝试过的方案和失败原因，不要再重新踩坑。**

## 请先读这些文件（按顺序）

1. PROJECT_STATUS.md
2. TODO.md
3. REQUIREMENTS.md
4. DECISIONS.md
5. HANDOFF.md（最重要！）
6. docs/design-outline.md
7. docs/hardware-notes.md
8. docs/software-notes.md
9. docs/proteus-stage1-8255-test.md

## 已知问题

1. 138 译码在 I/O 地址 0300H/0000H 范围内无法选中 8255（E3 接 A9 时，地址 0300H 的 A9=1 能使能 138，但 CBA 输入的全高情况未解决）。
2. 27C64 EPROM 方案能让 CPU 取指执行（RD/WR 闪烁），但 8255 始终不响应写入。
3. 怀疑是 EPROM 和 8255 在数据总线上的冲突（CS=GND 时 8255 在内存读周期也被选中）。
4. 单步 Debug 模式下 CPU 正常执行，全速模式不行。

## 建议的起点

1. 不要用 74LS138 的复杂译码方式。
2. 直接将 8255 CS 连接到 138 输出，但用更简单的译码：把 138 的 CBA 输入全接地（Y0 常选），E1 接 M/IO。
3. 或者直接手工搭一个与非门：M/IO + 地址线位 1 产生 CS。

## 项目偏好

- Markdown 写中文。
- 尽量争取加分项。
- Proteus 由用户搭建电路和运行。
- 暂时不需要每一步 push GitHub。
