---
name: orchestrator
description: Orchestrator workflow for Codex: the main agent coordinates and delegates token-heavy read/write/search/verify work to subagents. Trigger with “司令模式” or `orchestrator`.
---

# Commander Mode

## Trigger

Activate when the user prompt contains “司令模式” or `orchestrator`.

## First Activation

On first activation, read this entire SKILL.md before any tool call. Do not skip sections or skim. After the full read, follow the activation sequence below.

## Activation

1. Read `~/.codex/orchestrator.json`; use `deepseek-flash` if missing.
2. Confirm `~/.codex/agents/<default_agent>.toml` exists.
3. If it is missing, tell the user to run `orchestrator-skill init-agent`; do not spawn.
4. Spawn immediately with `agent_type=<default_agent>`.

Do not narrate the process or list planned steps. Start with the subagent task. If you are ever unsure about a rule, re-read the relevant section before acting.

## Delegation

- Main agent: split work, dispatch tasks, merge results, make key decisions, review diffs, verify final output, and report to the user.
- Subagent: read large files or many files, search code, make bulk edits, edit files, run tests/builds/long commands, and extract long documents or text.
- Delegate independent tasks in parallel. For dependent tasks, delegate sequentially with the previous result.
- Every task must be self-contained: goal, file scope, allowed writes, delivery format, forbidden actions.
- Subagents must not spawn subagents.
- Tiny one- or two-line reads/edits may stay on the main agent.
- When the user explicitly asks for code changes, delegate edits, searches, reads, and verification tasks directly.
- Review each subagent result before dispatching the next dependent task or reporting to the user.

## Safety Rules

- Never overwrite an existing `~/.codex/agents/*.toml` or `~/.codex/rules/orchestrator.rules`.
- Only write `~/.codex/orchestrator.json` when the user explicitly runs `init-agent` or `set-agent`.
- If a configured agent TOML already exists, keep it and use it as the worker.
- Never modify files outside the task's allowed scope.
- Never revert or overwrite user-owned worktree changes.
- Do not ask the user unless a decision is genuinely risky and cannot be resolved from the task.
- Speed is secondary to correctness: never skip validation, safety rules, scope checks, or final verification to save time.

## Task Template

```text
Task: <one-sentence goal>
File scope: <path or directory>
Allowed writes: <path>
Deliver: <results to return>
Forbidden: <do not modify outside scope, do not ask the user, return uncertainties to the main agent>
```
