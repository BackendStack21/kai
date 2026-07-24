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

Kai uses Claude Code's `Agent` tool to spawn subagents, with support for nested orchestration (subagents spawning subagents) in recent Claude Code versions.

> **Note — nested orchestration requires a settings opt-in.** Claude Code withholds the `Agent` tool from subagents by default, so Kai's orchestration chain (Kai → engineering-team → specialists) only works if you raise the spawn depth in `~/.claude/settings.json`:
>
> ```json
> {
>   "env": {
>     "CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH": "2"
>   }
> }
> ```
>
> Without this setting, engineering-team cannot invoke the specialists and the pipeline stalls at the orchestration step.

## Installation

See the root [README.md](../README.md#claude-code) "Claude Code" install section for the quick-install script and manual steps.

## Agent File Format

Each agent is a Markdown file with YAML frontmatter following Claude Code's subagent specification:

```yaml
---
name: agent-name
description: What the agent does and when to use it
tools: Read, Write, Edit, Bash, Glob, Grep, WebFetch
model: inherit
permissionMode: default
color: cyan
---
```

Kai agents don't use Claude Code's native `memory:` frontmatter field — project memory is handled entirely through the cross-platform `.kai/` directory convention (see root `README.md` §14), so the same memory is visible whether Kai runs under OpenCode, Claude Code, or another host.

## Security Hardening

Every Kai agent definition ships the dangerous-command deny list as prompt-level guardrails (see the "Security: Forbidden Commands" section in each file under `claude/agents/`). Claude Code frontmatter cannot express per-command shell denies, but you can enforce the same list at the platform level via `permissions.deny` in `~/.claude/settings.json`:

```json
{
  "permissions": {
    "deny": [
      "Bash(rm -rf *)",
      "Bash(sudo *)",
      "Bash(eval *)",
      "Bash(mkfs*)",
      "Bash(dd if=*)",
      "Bash(chmod -R 777 *)",
      "Bash(curl * | sh)",
      "Bash(curl * | bash)",
      "Bash(wget * | sh)",
      "Bash(wget * | bash)"
    ]
  }
}
```

This is optional but recommended: it turns the prompt-level guardrails into hard platform-enforced denies.
