# Kai on Claude Code

To use Kai as your orchestrator on Claude Code:

## Quick Start

```bash
# Session-wide: Claude IS Kai
claude --agent kai

# Per-task: summon Kai via @-mention
@agent-kai build an auth system
```

See [Installation](#installation) below for the one-time agent setup.

## Architecture

Kai runs as a **subagent** on Claude Code. When invoked (via `--agent kai` or `@agent-kai`), Kai orchestrates a team of 21 specialized subagents:

| Tier | Agents |
|------|--------|
| **Pipeline** | engineering-team, architect, developer, reviewer, tester, docs, devops |
| **Quality** | security-auditor, performance-optimizer, integration-specialist, accessibility-expert |
| **Research** | research, fact-check |
| **Fast-Track** | explorer, doc-fixer, quick-reviewer, dependency-manager |
| **Learning** | postmortem, refactor-advisor |
| **Utility** | executive-summarizer, jira-writer |

Kai calls every specialist directly with Claude Code's `Agent` tool; specialists never call each other. That works with Claude Code's default settings, both with `--agent kai` and with `@agent-kai`.

> **Upgrading from 1.x?** Earlier versions asked you to set `CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH` to `"2"`. Kai no longer needs it, and it is lower than the current default, so you can remove it from `~/.claude/settings.json`.

When you summon Kai with `@agent-kai`, it runs as a subagent and can't open question dialogs, so it ends with its questions instead. For long interactive work, prefer `claude --agent kai`.

## Installation

See the root [README.md](../README.md#claude-code) "Claude Code" install section for the quick-install script and manual steps.

## Agent File Format

The files in `claude/agents/` are generated from `src/agents/`. Don't edit them; see [TEMPLATE.md](../TEMPLATE.md).

```yaml
---
name: agent-name
description: "What the agent does and when to use it"
tools: Read, Glob, Grep, Bash
model: inherit
permissionMode: default
color: cyan
---
```

- **Review-only agents** (reviewer, quick-reviewer, security-auditor, performance-optimizer, accessibility-expert, explorer, engineering-team) have no Write or Edit tool.
- **Fast agents** (explorer, quick-reviewer, doc-fixer) run on `haiku`. The rest inherit your session's model.
- **Project memory** lives in the cross-platform `.kai/` directory (root `README.md`, section 14), not in Claude Code's native `memory:` field, so every platform sees the same memory.

## Security Hardening

Every Kai agent carries the forbidden-command list as instructions. To enforce it, add deny rules to `~/.claude/settings.json`:

```json
{
  "permissions": {
    "deny": [
      "Bash(rm -rf /)",
      "Bash(rm -rf /*)",
      "Bash(rm -rf ~*)",
      "Bash(sudo *)",
      "Bash(eval *)",
      "Bash(mkfs*)",
      "Bash(dd if=*)",
      "Bash(chmod -R 777 *)",
      "Bash(sh)",
      "Bash(bash)",
      "Bash(sh -s *)",
      "Bash(bash -s *)"
    ]
  }
}
```

Claude Code checks each part of a compound command separately, so a rule such as `Bash(curl * | sh)` never sees the whole pipe. The four shell rules at the end block a shell that reads its script from a pipe instead. `Bash(rm -rf /*)` blocks every absolute path, including `/tmp/build`; relative paths still work.

These rules apply to all of Claude Code, not only to Kai.
