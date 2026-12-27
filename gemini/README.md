# Kai on Gemini CLI

To use Kai as your orchestrator on Gemini CLI:

## Quick Start

```bash
# Kai is always active — just start Gemini CLI
gemini

# Or go straight to a specialist
@architect design the API
@explorer how does auth work?
```

## Architecture

Kai runs as the **main agent persona** via `GEMINI.md`. Unlike Claude Code where Kai is a subagent, on Gemini CLI Kai IS the main agent — this is because Gemini CLI subagents cannot spawn other subagents (recursion protection).

> **Note:** This means installing Kai makes it the **default persona for every Gemini CLI session**, not an opt-in agent you select. If Kai ran as a subagent instead, it wouldn't be able to call any other subagent — Gemini CLI's subagent registration doesn't allow subagent-to-subagent calls — so it has to load as the main persona via `GEMINI.md`. Contrast with OpenCode, where Kai installs as one of several selectable primary agents.

Kai has access to 21 specialized subagents:

| Tier | Agents |
|------|--------|
| **Pipeline** | engineering-team, architect, developer, reviewer, tester, docs, devops |
| **Quality** | security-auditor, performance-optimizer, integration-specialist, accessibility-expert |
| **Research** | research, fact-check |
| **Fast-Track** | explorer, doc-fixer, quick-reviewer, dependency-manager |
| **Learning** | postmortem, refactor-advisor |
| **Utility** | executive-summarizer, jira-writer |

The main agent (Kai) classifies every request using the routing table and delegates to the appropriate specialist subagent directly.

## Installation

See the root [README.md](../README.md#gemini-cli) "Gemini CLI" install section for the quick-install script and manual steps.

## Agent File Format

The files in `gemini/agents/` and `gemini/KAI.md` are generated from `src/agents/`. Don't edit them; see [TEMPLATE.md](../TEMPLATE.md).

```yaml
---
name: agent-name
description: "What the agent does and when to use it"
kind: local
tools:
  - read_file
  - list_directory
  - glob
  - grep_search
  - run_shell_command
temperature: 0.1
max_turns: 30
timeout_mins: 15
---
```

Gemini CLI's schema is strict: one unknown field and the agent doesn't load.

**Review-only agents** (reviewer, quick-reviewer, security-auditor, performance-optimizer, accessibility-expert, explorer, engineering-team) have no write tools.

## Security Hardening

Every Kai agent carries the forbidden-command list as instructions. To enforce it, install the [policy file](policies/kai-guardrails.toml) that ships with Kai:

```bash
mkdir -p ~/.gemini/policies
curl -fsSL https://raw.githubusercontent.com/BackendStack21/kai/v2.0.0/gemini/policies/kai-guardrails.toml \
  -o ~/.gemini/policies/kai-guardrails.toml
```

It denies `sudo`, `eval`, `mkfs`, `dd if=`, `chmod -R 777`, recursive deletes of system and home directories, and running a downloaded script unread (`curl … | sh`, `bash -c "$(curl …)"`, `bash <(curl …)`), in every approval mode including YOLO. The installer doesn't add it for you, because it applies to all of Gemini CLI, not only to Kai.
