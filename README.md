# 微机原理课程设计

## 项目题目

**智能温度监测与风扇调速系统设计**

本仓库不是只存最终报告，而是作为一个可迭代、可交接的课程设计工程来维护。仓库中会保存课程要求、设计决策、硬件方案、软件方案、Proteus 搭建步骤、报告草稿和交接说明，方便后续由本人或其他 agent 继续推进。

## 当前阶段

已经完成：

- 原始任务书和报告模板归档
- 课程要求提取
- GitHub 项目结构建立
- 总体设计思路
- 初步硬件规划
- 初步软件规划
- Proteus 第一阶段测试说明

还没有完成：

- 实际 Proteus 电路搭建
- 可运行汇编程序
- 最终报告正文
- 最终电路截图和实验结果分析

## 目录说明

```text
original/      原始任务书、报告模板及其文本提取版
docs/          需求、方案、硬件、软件、Proteus 指南等项目文档
report/        报告草稿和最终报告
circuit/       电路图、Proteus 文件、框图
code/          汇编程序
flowcharts/    程序流程图
assets/        图片和其他资源
agent/         给后续 agent 的交接材料
```

## 推荐阅读顺序

1. `PROJECT_STATUS.md`
2. `TODO.md`
3. `REQUIREMENTS.md`
4. `docs/design-outline.md`
5. `docs/hardware-notes.md`
6. `docs/software-notes.md`
7. `docs/proteus-stage1-8255-test.md`

## 文档语言规则

本项目默认使用中文编写 Markdown 文档；芯片型号、寄存器名、端口名、指令名保留英文/数字写法，例如 `8086`、`8255`、`ADC0809`、`OUT`、`PORTA_8255`。

