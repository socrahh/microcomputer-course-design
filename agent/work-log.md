# 工作日志

## 2026-05-30

- 阅读课程设计任务书和报告模板。
- 提取课程题目、功能要求、硬件要求、报告结构、格式要求和评分标准。
- 建立 GitHub 项目目录结构。
- 将原始 .doc 文件和导出的 .txt 文件移动到 original/。
- 创建初始 Markdown 知识库和交接文档。
- 确认项目路线：尽量加分、用户自己完成 Proteus 仿真、最终输出完整格式报告。

## 2026-06-02

- 编写 docs/design-outline.md，完成总体系统方案。
- 确定分阶段加分路线：基础功能 -> PWM -> 8253 -> 可选中断。
- 编写 docs/hardware-notes.md，完成初步硬件规划。
- 编写 docs/software-notes.md，完成初步软件规划。
- 添加元器件清单、Proteus 检查表、系统框图。
- 添加 Proteus 第一阶段 8255 输出测试说明。
- 添加工具链说明。
- 根据用户反馈，将核心 Markdown 文档改为中文。

## 2026-06-04

- 编写 8255 测试汇编程序（stage1_8255_test.asm）。
- 编写数码管测试程序（stage2_display_test.asm）。
- Proteus 第一阶段 8255 测试全速仿真失败：
  - Debug 单步能走，全速不驱动 I/O 总线。
  - 尝试了不同的 LOAD_SEG、DBG_MEM_SIZE 和 CLOCK 设置。
  - 生成了 1MB 启动二进制（Proteus 崩溃）、64KB 启动二进制（不工作）。
  - 改用 27C64 EPROM 方案（CE=GND, OE=RD）：
    - RD/WR 闪烁，CPU 成功外部取指执行。
    - 但 8255 始终不被写入（LED 不受程序控制）。
  - 138 译码始终无法在 I/O 周期中选中 8255。
  - 确认 WR 信号在 I/O 写操作中有脉冲（EPROM 方案下）。
- 经过数小时调试，未能在 Proteus 中实现 8255 全速受控输出。
- 项目状态文件更新，记录所有已尝试的方案和失败原因。

## 2026-06-05

- 整理项目状态文件，为下一个 agent 提供清晰的交接文档。
- 更新 HANDOFF.md、TODO.md、PROJECT_STATUS.md、agent/next-agent-prompt.md。
