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

