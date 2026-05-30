# Handoff For Future Agents

## Read This First

This repository is for a Chinese undergraduate course design project in **Microcomputer Principles and Applications**.

The user wants the project to be maintainable in GitHub and easy for another agent to continue. At this point, the task is project organization and knowledge preservation only. Do **not** jump directly into concrete circuit design unless the user asks for the next design stage.

## User Intent

The user wants:

- A GitHub-based iterative workflow.
- Clear project files that preserve context.
- A Markdown document that future agents can read before continuing.
- A bonus-friendly implementation where practical.
- A Proteus simulation path that the user can personally build and run.
- Step-by-step assistant guidance for Proteus wiring and debugging.
- A complete, format-compliant final course design report.
- Cover-page personal information to be filled in by the user at the end.

## Course Topic

**Intelligent Temperature Monitoring and Fan Speed Control System Design**

The system should use a potentiometer as a simulated temperature sensor, convert analog voltage through ADC0809/ADC0808, process data with an 8086 CPU, display temperature with two seven-segment digits, show status using three LEDs, and control fan speed with several duty-cycle levels.

## Source Files

Original files are archived in `original/`:

- `202605_微机原理_课程设计计划书.doc`
- `202605_微机原理_课程设计计划书.txt`
- `课程设计报告模板.doc`
- `课程设计报告模板.txt`

Use the `.txt` files for quick reading and the `.doc` files as authoritative original documents.

## Current Project State

Completed:

- Original documents read.
- Requirements extracted.
- Report format requirements summarized.
- GitHub-friendly folder structure created.
- Handoff documents created.
- User confirmed bonus-friendly direction, runnable Proteus requirement, and complete final report requirement.

Not completed:

- No system design yet.
- No circuit diagram yet.
- No 8255/8253/ADC port plan yet.
- No assembly program yet.
- No report draft yet.
- No Proteus simulation yet.

## Must Respect

- Do not overwrite original documents.
- Keep future work traceable in Markdown.
- Update `PROJECT_STATUS.md` after meaningful progress.
- Update `DECISIONS.md` when making design choices.
- Update `TODO.md` as stages are completed.
- Prefer small, meaningful Git commits.
- If unsure, add the uncertainty to `REQUIREMENTS.md` or `TODO.md` rather than silently guessing.

## Suggested Next Agent Workflow

1. Read `REQUIREMENTS.md`.
2. Read `PROJECT_STATUS.md`.
3. Read `DECISIONS.md`.
4. Read `TODO.md`.
5. Begin `docs/design-outline.md` with a high-level scheme.
6. Keep the design suitable for timer-based PWM and possible interrupt bonus.
7. Explain future Proteus steps in a way the user can perform manually.

## Recommended Commit Strategy

Use commits like:

```text
docs: initialize project knowledge base
docs: extract course requirements
design: draft overall system outline
hardware: add 8255 and ADC interface plan
software: add initial assembly program structure
report: draft hardware design section
```

## Agent Continuation Prompt

Use `agent/next-agent-prompt.md` as a ready-to-copy prompt for another agent.
