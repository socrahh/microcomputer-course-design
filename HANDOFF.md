# 后续 Agent 交接说明

## 先读这里

这是一个中文本科课程设计项目，课程为**微机原理与应用**。**软件部分已完成**，后续重点在报告编写和实验结果整理。

## 用户意图

- 尽量争取加分项（8253 定时、可选中断）。
- Proteus 仿真由用户自己搭建电路。
- 最终需要完整、格式工整的课程设计报告。
- 封面信息由用户最后自行填写。

## 课程题目

**智能温度监测与风扇调速系统设计**

## 当前完成情况

### 已完成
- 项目目录、GitHub 仓库、交接文档 ✅
- 课程要求、功能要求、评分标准、格式要求提取 ✅
- 总体设计思路 ✅
- 硬件规划（I/O 地址、8255 端口分配、ADC、8253 通道）✅
- 软件规划（ADC采样、温度换算、数字滤波、PWM算法）✅
- 元器件清单 ✅
- 系统框图 ✅
- Proteus 完整电路（8086 + 373 + 138 + 8255 + 8253 + ADC0809 + 数码管 + LED + 风扇）✅
- 汇编程序：TEST_BASIC → TEST_DISP_SLOW → TEMP_MONITOR（最终版）✅
- 所有外设功能 Proteus 全速仿真验证 ✅
  - ADC0809 采样 + 16 样本滑动平均滤波 ✅
  - 温度转换（0~50℃）✅
  - 两位数码管动态扫描 ✅
  - 三色 LED 温度状态指示（带回差）✅
  - 风扇三挡 PWM 调速（40%/70%/100%）✅
  - 8253 Timer0 时基初始化 ✅
- 双频 PWM 指示（风扇 25Hz + 小数点 ~10Hz 闪烁）✅

### 历史记录：Codex 阶段（前期探索）

在进入 Claude Code 阶段之前，项目在另一个 AI 工具（Codex）中进行了大量 Proteus 加载尝试，**均未成功**。以下是该阶段尝试过的方案和失败原因记录：

| # | 方案 | 现象 / 失败原因 |
|---|------|----------------|
| 1 | .COM 文件 + 8086 PROGRAM 属性加载 | Debug 单步能执行，全速模式 8086 不驱动总线 |
| 2 | 1MB 启动二进制 + DBG_MEM_SIZE=1048576 | Proteus 直接崩溃 |
| 3 | 64KB 启动二进制 + LOAD_SEG=0xF000 | RD/WR 不活动，复位向量不在内存范围 |
| 4 | 27C64 EPROM + CE=GND + OE=RD | RD/WR 闪烁（CPU 在跑），但 8255 始终不被写入 |
| 5 | 8255 CS 直接接 GND | WR 有脉冲，但 LED 全亮不受控（EPROM 总线冲突） |
| 6 | 74LS138 译码多种组合尝试 | CS 始终高电平或 I/O 周期中不输出有效 CS |
| 7 | 各种 CLOCK 频率（1Hz/100Hz/1kHz） | 只有 5MHz 下 CPU 正常运行 |
| 8 | 怀疑 EPROM 和 8255 总线冲突 | CE=GND 导致数据总线被 EPROM 持续驱动，产生竞争 |

**关键发现**：Codex 阶段确认了以下事实，这些经验帮助 Claude Code 后续快速定位问题：

- Debug 单步模式下 CPU 正常执行程序（CS=0020, IP=000C）
- EPROM 方案能让 CPU 在外部取指执行（RD 闪烁 WR 闪烁）
- WR 确实能产生 I/O 写脉冲
- 138 的组合逻辑在 I/O 周期中表现与理论不符
- 8255 CS 直接接地时它始终被选中，可能和 EPROM 在总线冲突

**最终结论**：Codex 阶段未能让 Proteus 全速仿真正常运行。Claude Code 阶段采用简化片选方案（8255 CS 接地 + 软件地址匹配），并在 EMU8086 中完成程序验证，最终通过全速仿真。

### 尚未完成

- 课程设计报告正文
- Proteus 电路截图和各工作状态截图
- 程序流程图
- 实验结果与分析
- 可选加分项：8253 中断方式输出


## 已解决的问题（无需重试）

1. **EMU8086 兼容性**
   - 不支持 `LOOP $` → 全部替换为带标签的 LOOP
   - 不支持 `NOT`/`OR`/`AND` 汇编时运算符 → 预计算 EQU 常量
   - 不支持 `PROC NEAR` → 改为 `PROC`
   - 数据标签前向引用报错 → 数据定义移到代码前面（JMP 跳过）
   - 中文注释可能导致编码问题 → 使用英文注释

2. **Proteus .COM 加载**
   - IP 从 0000H 开始，非 DOS 标准的 0100H → 必须使用 `ORG 0000H`

3. **ADC 数据线位反转**
   - ADC0809 D0~D7 与 8255 PA0~PA7 接线可能反了 → 软件 `REVERSE_BITS` 补偿

4. **数码管位选映射**
   - PC2 实际控制十位（左），PC3 控制个位（右），与测试程序注释相反

5. **LED 初始状态不亮**
   - 带回差的状态机初始不触发任何切换分支 → 末尾无条件同步 LED_BITS

---

## 下一步建议
### 编写报告
1. 阅读 `REQUIREMENTS.md` 了解报告格式要求
2. 参考 `docs/report-template-notes.md` 和 `original/` 中的模板
3. 从 Proteus 截取：
   - 完整电路图
   - 不同温度下的工作状态（绿灯+风扇停、黄灯+低速、黄灯+中速、红灯+高速）
   - 数码管显示不同温度值
4. 在 `report/` 目录编写报告草稿

### 可选加分项
- 8253 OUT0 接 8086 NMI，编写 ISR 实现定时中断采集 ADC
- 在报告中对中断实现加以说明

> 注：Claude Code 阶段已采用简化片选方案并通过全速仿真。目前软件部分已全部完成，后续 agent 可直接进入报告编写阶段。若要实现中断加分项，需使用现成的 TEMP_MONITOR.ASM 基础上修改。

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
| 硬件规划 | [docs/hardware-notes.md](docs/hardware-notes.md) |
| 软件规划 | [docs/software-notes.md](docs/software-notes.md) |
| 总体方案 | [docs/design-outline.md](docs/design-outline.md) |
| 系统框图 | [docs/system-block-diagram.md](docs/system-block-diagram.md) |
| 元器件清单 | [docs/component-list.md](docs/component-list.md) |
| Proteus 电路 | circuit/ |
| 报告模板 | original/ |

## 附：Codex 阶段历史参考

在 Claude Code 接手前，Codex 阶段曾尝试以下加载方案，全部未能在 Proteus 全速仿真下驱动 8255：

| 方案 | 结果 |
|------|------|
| .COM 文件 + 8086 PROGRAM 加载 | 单步可执行，全速下总线无活动 |
| 1MB 启动二进制 + DBG_MEM_SIZE | Proteus 崩溃 |
| 64KB 启动二进制 + LOAD_SEG=0xF000 | RD/WR 不活动 |
| 27C64 EPROM + CE=GND + OE=RD | CPU 取指正常但 8255 不受控 |
| 8255 CS 直连 GND | LED 全亮，疑似总线冲突 |
| 74LS138 译码（多种组合尝试） | I/O 周期中 CS 始终无效 |
| 各种 CLOCK 频率（1Hz~5MHz） | 仅 5MHz 下 CPU 正常运行 |

这些尝试确认了以下事实：Debug 单步能执行、EPROM 方案能使 CPU 取指、WR 能产生 I/O 写脉冲、138 组合逻辑在 I/O 周期中表现与理论不符。

**Claude Code 阶段**已采用简化片选方案 + ORG 0000H 解决上述问题。
