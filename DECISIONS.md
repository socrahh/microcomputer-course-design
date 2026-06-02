# Decisions

This file records project decisions so future agents do not accidentally redo or reverse them.

## D001: Treat The Work As A Versioned Project

Decision: Organize the course design as a GitHub-friendly engineering project rather than only a final Word report.

Reason: The user wants iterative versioning and wants other agents to be able to continue the work.

Status: Accepted.

## D002: Do Not Start Concrete Design Yet

Decision: Do not begin hardware design, interface allocation, assembly programming, or Proteus simulation during the initial repository setup.

Reason: The user explicitly requested project-level thinking and handoff preparation first.

Status: Accepted.

## D003: Preserve Original Assignment Files

Decision: Store the original `.doc` files and text extracts in `original/`.

Reason: Future agents need access to the original source material and a readable extracted version.

Status: Accepted.

## D004: Use Markdown As The Working Knowledge Base

Decision: Use Markdown files for requirements, project status, decisions, TODOs, and handoff notes.

Reason: Markdown is easy for GitHub, humans, and agents to read and diff.

Status: Accepted.

## D005: Aim For Bonus-Friendly Implementation

Decision: Prefer a design route that can pursue extra credit where practical, especially timer-based PWM and interrupt-related control/output.

Reason: The user wants to gain as many points as possible while keeping the project feasible for course design completion.

Status: Accepted.

## D006: Proteus Simulation Must Be Runnable By The User

Decision: The project should guide the user to build and run the Proteus simulation themselves. The assistant does not need to provide the final Proteus project file, but must give clear, actionable connection and debugging steps.

Reason: The user must personally complete the Proteus circuit connection and simulation, and wants guided instruction rather than only a finished simulation file.

Status: Accepted.

## D007: Final Deliverable Includes A Complete Formatted Report

Decision: The final project should include a complete, format-compliant course design report.

Reason: The user must submit a full, well-formatted experiment/course design report.

Status: Accepted.

## D008: Cover Personal Information Will Be Added By The User

Decision: The assistant should leave cover-page personal fields ready to fill, but the user will add their own personal information after the report is completed.

Reason: The user confirmed the information is determined but prefers to add it themselves.

Status: Accepted.

## D009: Use A Staged Bonus-Friendly Design Route

Decision: Use `8253` as the timing source and prefer timer-interrupt-based software PWM for fan control, while keeping a polling-based fallback path for Proteus debugging.

Reason: This route supports the timer and interrupt bonus items, but still gives the user a practical way to first verify basic functions in Proteus.

Status: Accepted.

## D010: Use A Single 8255 With Fixed ADC Channel For The Base Design

Decision: Use one `8255` in mode 0. Port A reads ADC data, Port B outputs seven-segment segment codes, and Port C controls ADC start/output enable, digit selection, status LEDs, and fan PWM. The ADC channel is fixed to `IN0` by tying address lines to `000`.

Reason: The project only needs one analog temperature input. Fixing the ADC channel keeps the circuit compact and leaves enough `8255` bits for display, LEDs, and fan control. If the instructor strictly requires CPU-controlled ADC channel selection, an enhanced version can add an external latch, decoder, or second `8255`.

Status: Accepted.

## D011: Prefer NMI For The Optional Timer Interrupt Path

Decision: For the bonus interrupt route, prefer connecting an `8253` periodic output to the 8086 `NMI` input instead of adding `8259A` immediately.

Reason: `NMI` uses interrupt type 2 and avoids the extra complexity of interrupt-vector hardware. This is more practical for a course-level Proteus simulation. If the instructor requires a standard interrupt controller, `8259A` can be added as an enhanced design.

Status: Accepted.
