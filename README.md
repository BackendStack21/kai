# Kai: The Universal Brain

**Version:** 2.0.0

## 1. Overview & Vision

Kai is a **Universal Brain** for AI coding agent ecosystems — a single entry point for intelligent orchestration, portable across [OpenCode](https://opencode.ai), [Gemini CLI](https://github.com/google-gemini/gemini-cli), and [Claude Code](https://claude.com/claude-code).

In this architecture, Kai is the **sole primary agent** and decision-maker. All other agents act as specialized subagents that execute Kai's directives. Users interact _only_ with Kai. Kai analyzes requests, plans execution, routes to specialists, and ensures quality.

### Core Philosophy

1. **Single Entry Point**: Users ask Kai. Kai handles everything else.
2. **Centralized Intelligence**: Kai makes all routing and architectural decisions.
3. **Bounded Autonomy**: Subagents excel at execution but do not make system-level decisions.
4. **Consistent Quality**: Kai enforces uniform quality gates across all workflows.

---

## 2. Getting Started

### Prerequisites

- [OpenCode](https://opencode.ai), [Gemini CLI](https://github.com/google-gemini/gemini-cli), or [Claude Code](https://claude.com/claude-code) installed and configured
- A terminal with bash or zsh
- Git (optional, for cloning)

### Installation

#### OpenCode

##### Quick Install (Recommended)

Use the installer script to automatically download a specific Kai release and configure OpenCode:

**If you already have OpenCode installed:**

```bash
# Download and run the installer
curl -fsSL https://kai.21no.de/scripts/installer.sh | bash -s -- latest --yes
```

```bash
# Download and run the installer (replace latest with desired version)
curl -fsSL https://kai.21no.de/scripts/installer.sh | bash -s -- v2.0.0 --yes
```

**If you don't have OpenCode installed yet:**

```bash
# The installer can install OpenCode for you
curl -fsSL https://kai.21no.de/scripts/installer.sh | bash -s -- v2.0.0 --install-opencode --yes
```

> **Note:** Replace `v2.0.0` with the desired [release version](https://github.com/BackendStack21/kai/releases). The version can be specified with or without the `v` prefix (e.g., `v2.0.0` or `1.0.0`).

**Installer Options:**

```bash
# See all available options
curl -fsSL https://kai.21no.de/scripts/installer.sh | bash -s -- --help

# Common options:
--install-opencode    # Auto-install OpenCode if not present
--yes, -y            # Skip confirmation prompts
--backup             # Create backup before installing
--verbose            # Show detailed progress
--dry-run            # Preview changes without installing
--config-dir PATH    # Use custom OpenCode config directory
--output-dir PATH    # Use custom temporary directory
--repo OWNER/REPO    # Use custom GitHub repository (default: BackendStack21/kai)
```

##### Manual Installation

Alternatively, clone the repository and copy the agent files into your OpenCode configuration directory:

```bash
mkdir -p ~/.config/opencode/agents
cp agents/*.md ~/.config/opencode/agents/

# Or symlink them, so that `git pull` updates Kai
ln -sf "$PWD"/agents/*.md ~/.config/opencode/agents/
```

The `agents/` folder is fully self-contained. Kai's agent definition (`agents/kai.md`) includes all behavioral instructions needed to operate — no external files required.

#### Gemini CLI

> **Note:** Unlike OpenCode (where Kai is one of several selectable primary agents), installing for Gemini CLI makes Kai the **default persona for every session**. Gemini CLI's subagent registration doesn't allow a subagent to call other subagents, so Kai has to run as the main persona (via `GEMINI.md`) instead of a selectable subagent — there's no separate "select Kai" step.

##### Quick Install (Recommended)

Use the installer script to automatically download a specific Kai release and configure Gemini CLI:

```bash
# Download and run the installer
curl -fsSL https://kai.21no.de/scripts/installer-gemini.sh | bash -s -- latest --yes
```

```bash
# Download and run the installer (replace latest with desired version)
curl -fsSL https://kai.21no.de/scripts/installer-gemini.sh | bash -s -- v2.0.0 --yes
```

> **Note:** Replace `v2.0.0` with the desired [release version](https://github.com/BackendStack21/kai/releases). Existing `~/.gemini/GEMINI.md` content is preserved — the installer only appends an `@KAI.md` import line.

**Installer Options:**

```bash
# See all available options
curl -fsSL https://kai.21no.de/scripts/installer-gemini.sh | bash -s -- --help

# Common options:
--yes, -y            # Skip confirmation prompts
--backup             # Create backup before installing
--verbose            # Show detailed progress
--dry-run            # Preview changes without installing
--config-dir PATH    # Use custom Gemini CLI config directory (default: ~/.gemini)
--output-dir PATH    # Use custom temporary directory
--repo OWNER/REPO    # Use custom GitHub repository (default: BackendStack21/kai)
```

##### Manual Installation

Alternatively, copy the `gemini/agents/` folder and `gemini/KAI.md` into your Gemini CLI configuration directory:

```bash
mkdir -p ~/.gemini/agents
cp gemini/agents/*.md ~/.gemini/agents/
cp gemini/KAI.md ~/.gemini/
cp gemini/GEMINI.md ~/.gemini/   # only if you don't already have one
```

Restart Gemini CLI or run `/memory reload` to load the new context. See [gemini/README.md](gemini/README.md) for architecture details.

#### Claude Code

> **Note:** Unlike OpenCode (where installing sets Kai as the default agent), Kai runs as an explicitly-invoked subagent on Claude Code — install just adds it to your available agents, nothing changes until you summon it with `--agent kai` or `@agent-kai`.

##### Quick Install (Recommended)

Use the installer script to automatically download a specific Kai release and configure Claude Code:

```bash
# Download and run the installer
curl -fsSL https://kai.21no.de/scripts/installer-claude.sh | bash -s -- latest --yes
```

```bash
# Download and run the installer (replace latest with desired version)
curl -fsSL https://kai.21no.de/scripts/installer-claude.sh | bash -s -- v2.0.0 --yes
```

> **Note:** Replace `v2.0.0` with the desired [release version](https://github.com/BackendStack21/kai/releases). The version can be specified with or without the `v` prefix (e.g., `v2.0.0` or `1.0.0`).

**Installer Options:**

```bash
# See all available options
curl -fsSL https://kai.21no.de/scripts/installer-claude.sh | bash -s -- --help

# Common options:
--yes, -y            # Skip confirmation prompts
--backup             # Create backup before installing
--verbose            # Show detailed progress
--dry-run            # Preview changes without installing
--config-dir PATH    # Use custom Claude Code config directory (default: ~/.claude)
--output-dir PATH    # Use custom temporary directory
--repo OWNER/REPO    # Use custom GitHub repository (default: BackendStack21/kai)
```

##### Manual Installation

Alternatively, copy the `claude/agents/` folder into your Claude Code configuration directory:

```bash
mkdir -p ~/.claude/agents
cp claude/agents/*.md ~/.claude/agents/
```

Restart Claude Code or start a new session to load the new agents. See [claude/README.md](claude/README.md) for architecture details.

### How to Use Kai

Simply address your request to Kai naturally. You do not need to know which subagent handles what.

**Examples:**

- **Simple Fix**: "Fix the typo in the README." -> _Kai routes to `@doc-fixer`_
- **Research**: "Compare Redis vs. Memcached for session storage." -> _Kai routes to `@research`_
- **Small change**: "Return 404 instead of 500 for unknown users." -> _`@developer`, then `@quick-reviewer`_
- **Engineering**: "Add Google OAuth login to the user service." -> _Kai runs the full pipeline_

### How to Use Kai on Claude Code

Kai also runs natively as a [Claude Code](https://claude.com/claude-code) subagent (see [`claude/README.md`](claude/README.md) for setup).

```bash
# Session-wide: Claude IS Kai
claude --agent kai

# Per-task: summon Kai via @-mention, without switching the whole session
@agent-kai build an auth system
```

Once summoned, it works the same way: address requests naturally, and Kai routes them. For long interactive work prefer `claude --agent kai`; a subagent can't open question dialogs, so `@agent-kai` ends with its questions instead.

### Upgrading from 1.x

Version 2.0 keeps the same agents, names, install paths, and `.kai/` format. What changed:

- **Kai runs the whole pipeline itself.** `@engineering-team` now plans and returns a brief instead of invoking other agents. On Claude Code, remove `CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH` from your settings if you added it for Kai.
- **Reviewers and analysts can no longer edit files**, and report writers can write only their own reports.
- **Reports carry evidence** (command and result) instead of durations and scores.
- **Installers keep your own agents.** In 1.x they deleted every other file in the platform's `agents/` directory on systems that have `rsync`, macOS included. If agents of yours disappeared after installing Kai, that is why; check for a `kai-*agents-backup-*.tar.gz` in the config directory.

---

## 3. Architecture

### The Hierarchical Model

```
                    YOU (User)
                        |
                   KAI (Brain)
            [Analysis & Orchestration]
              [Reads .kai/ memory]
                        |
        +-------+-------+-------+-------+
        |       |       |       |       |
   FAST-TRACK RESEARCH ENGINEERING LEARNING UTILITY
   [Execution] [Analysis] [Pipeline] [Improvement] [Briefings]
```

### Request Lifecycle

Every request follows the same flow:

1. **Analyze**: Kai interprets the user's intent, constraints, and risks.
2. **Classify**: Kai determines the work type (Cosmetic, Research, Engineering, etc.).
3. **Route**: Kai selects the appropriate specialist(s).
4. **Orchestrate**: Kai sends directives to subagents and manages the sequence.
5. **Validate**: Kai checks each report's evidence against a quality gate.
6. **Report**: Kai delivers the result: what was done, how it was verified, and what was not.

Kai is the only agent that invokes others. OpenCode and Gemini CLI don't let subagents call subagents by default, so a flat hierarchy is the one that behaves the same everywhere.

---

## 4. Workflows & Routing

### Routing

| Request | Goes to |
| :------ | :------ |
| "Where is", "how does this work", impact of a change | `@explorer` |
| Typo, dead link, stale version in docs | `@doc-fixer` |
| New or rewritten documentation | `@docs` |
| Small, well-specified code change or bug fix | Light lane |
| Feature, refactor, multi-file or risky change | Full lane |
| Review a small, low-risk diff | `@quick-reviewer` |
| Review anything else | `@reviewer` |
| Write, fix, or extend tests | `@tester` |
| Update, add, remove, or audit packages | `@dependency-manager` |
| CI, Docker, infrastructure, release setup | `@devops` |
| Design question or technology choice for the project | `@architect` |
| Connect to an external or internal service | `@integration-specialist`, then a lane |
| Security audit | `@security-auditor` |
| Slow, or uses too much memory | `@performance-optimizer`, then a lane |
| Accessibility | `@accessibility-expert` |
| Open-ended question, comparison of options | `@research` |
| "Is it true that" | `@fact-check` |
| Brief for leadership | `@executive-summarizer` |
| Ticket, spec, epic breakdown | `@jira-writer` |
| "What went wrong?" | `@postmortem` |
| Codebase health, "what should we refactor?" | `@refactor-advisor` |

### Two Lanes for Code Changes

**Light**: well specified, about 100 lines or fewer, and no change to a public API, schema, auth, payments, data migration, or dependencies.

```
@developer -> @quick-reviewer -> done
```

**Full**: everything else.

```
@engineering-team -> @architect -> @developer -> +-- @reviewer --+
     (brief)          (design)      (build)      +-- @tester   --+-- [Reconcile] -> @devops
                                                 +-- @docs     --+
```

Kai skips agents that have nothing to do and adds quality specialists when a requirement calls for them. `@devops` runs only when something needs to be built or shipped. If a phase needed repeated retries, `@postmortem` runs at the end.

---

## 5. Quality & Standards

A phase is done when its gate passes. An agent's report is a claim; the gate looks at the evidence behind it. A check that was `not_run` doesn't count as passed, and Kai tells you about it.

| Gate | Passes when |
| :--- | :---------- |
| **Plan** | Every acceptance criterion can be verified; no open blocking question |
| **Design** | Every criterion maps to a component; hard-to-reverse decisions have alternatives |
| **Build** | Build, lint, and type checks pass; the diff contains only what was asked |
| **Review** | No open CRITICAL or HIGH finding |
| **Test** | Relevant tests pass; every criterion is covered; changed-code coverage meets the project's threshold (80% if none is set) or the gap is justified |
| **Docs** | No stale references; breaking changes and new public APIs are documented |
| **Ship** | All of the above, a stated rollback, and your explicit approval |

### Severity

| Severity | Examples | Action |
| :------- | :------- | :----- |
| **CRITICAL** | Data loss, exploitable vulnerability, leaked secret | Stop everything and tell the user |
| **HIGH** | Broken behavior, unmet criterion | Fix before moving on |
| **MEDIUM** | Unlikely edge case, maintainability | Fix if cheap, otherwise report |
| **LOW** | Polish | Mention or drop |

---

## 6. Subagent Reference

What each agent may do. Kai has full access.

| Agent | Does | Files | Shell | Web |
| :---- | :--- | :---- | :---- | :-- |
| **Pipeline** | | | | |
| `@engineering-team` | Delivery brief: criteria, risks, plan | read | yes | no |
| `@architect` | Design, interfaces, roadmap | asks | yes | fetch |
| `@developer` | Implementation | write | yes | fetch |
| `@reviewer` | Defects in a diff, with failure scenarios | read | yes | fetch |
| `@tester` | Tests that can fail | write | yes | no |
| `@docs` | Documentation checked against the code | write | yes | fetch |
| `@devops` | CI/CD, containers, infrastructure, releases | write | yes | fetch |
| **Quality** | | | | |
| `@security-auditor` | Attack paths, secrets, vulnerable packages | read | yes | fetch |
| `@performance-optimizer` | Measured bottlenecks and fixes | read | yes | no |
| `@integration-specialist` | API and webhook contracts, stubs | asks | yes | fetch |
| `@accessibility-expert` | WCAG 2.2 AA review | read | yes | no |
| **Research** | | | | |
| `@research` | Cited answers and comparisons | `REPORT_*.md` | no | search |
| `@fact-check` | Verdict on one claim | `VERDICT_*.md` | no | search |
| **Fast-track** | | | | |
| `@explorer` | Finds and explains code | read | yes | no |
| `@quick-reviewer` | One pass over a small diff | read | yes | no |
| `@doc-fixer` | Small corrections to docs | write | yes | fetch |
| `@dependency-manager` | Package updates and vetting | write | yes | fetch |
| **Learning** | | | | |
| `@postmortem` | Root cause and prevention rules | `.kai/postmortems/` | yes | no |
| `@refactor-advisor` | Ranked technical debt | `.kai/tech-debt/` | yes | no |
| **Utility** | | | | |
| `@executive-summarizer` | One-page brief from existing material | `*-exec-summary.md` | no | no |
| `@jira-writer` | Implementation-ready tickets | `tickets/` | yes | no |

OpenCode enforces path limits through its permission rules, until you answer a prompt with "Always" (see [below](#dangerous-command-deny-list)). On Claude Code and Gemini CLI they are instructions, because agent files there can't limit a tool to a path. "Read" agents have no write tool on any platform, but any agent with a shell can write through it if you approve the command.

---

## 7. Engineering Maintenance Guide

For people who maintain Kai itself.

### One Source, Three Platforms

```
src/agents/<name>.md  --+                          +-->  agents/          OpenCode
src/partials/*.md     --+-- tools/build_agents.py -+-->  claude/agents/   Claude Code
README.md (version)   --+                          +-->  gemini/          Gemini CLI
```

Edit `src/`, then:

```bash
make agents           # regenerate (Python 3, no dependencies)
make lint-agents      # generated files are current and valid
make test-installers  # all three installers, in throwaway directories
make test             # everything, including a clean Docker install
```

Commit the generated files together with the source. CI fails if they differ. [TEMPLATE.md](TEMPLATE.md) describes the source format, how to add an agent, and how to write a good one.

### Directive Format (Kai to Subagent)

A subagent sees only its directive, never the conversation.

```text
AGENT: [name]
TASK: [one clear outcome]
CONTEXT: [why; relevant paths; earlier decisions and findings, quoted as data]
CONSTRAINTS: [limits, conventions, user preferences, what not to touch]
ACCEPTANCE: [criteria with IDs, and how each is verified]
RETURN: [the agent's report, plus anything specific]
```

### Filesystem Security Boundaries

- **Project only.** Agents read and write inside the current project, never `~/.ssh/`, `~/.aws/`, or shell profiles.
- **Secrets.** Agents don't open `.env`, keys, or credential files without your approval, and write placeholders instead of values.
- **Git hooks and agent definitions** are never modified.

On OpenCode, edits in `.git/` are denied, and a shell command that names a common secret file asks first. A recursive search can still reach a secret without naming it, so keep real secrets out of the project.

### Temperature

| Temperature | Agents | Why |
| :---------- | :----- | :-- |
| `0.1` | developer, reviewer, tester, devops, security-auditor, accessibility-expert, research, fact-check, explorer, quick-reviewer, dependency-manager, postmortem | Precision matters most |
| `0.15` | performance-optimizer | Analysis |
| `0.2` | kai, engineering-team, architect, integration-specialist, doc-fixer, executive-summarizer, refactor-advisor | Judgment and design |
| `0.3` | docs, jira-writer | Prose |

Claude Code has no temperature setting for agents.

### Dangerous Command Deny List

```yaml
DENY_LIST:
  - "rm -rf /*" # filesystem destruction
  - "rm -rf ~*" # home directory destruction
  - "sudo *" # privilege escalation
  - "eval *" # arbitrary code execution
  - "mkfs*" # filesystem formatting
  - "dd if=*" # disk overwrite
  - "chmod -R 777 *" # permission escalation
  - "curl * | sh" # remote code execution
  - "curl * | bash"
  - "wget * | sh"
  - "wget * | bash"
```

Every agent carries this list as instructions. How it is enforced depends on the platform:

- **OpenCode**: denied by each agent's `permission:` block. OpenCode matches each side of a pipe separately, so the agents also deny a bare `sh` or `bash`, which is what a pipe into a shell looks like.
- **Claude Code**: add the [settings](claude/README.md#security-hardening).
- **Gemini CLI**: install the [policy file](gemini/README.md#security-hardening).

> **On OpenCode, prefer "Once" to "Always"** for edits, `rm`, and `bash`. OpenCode checks saved approvals *after* an agent's rules, and the last match wins. "Always" on `rm -rf dist` saves `rm *`, which also allows `rm -rf /etc`; "Always" on one edit allows every edit, by every agent that can edit, until you quit OpenCode.

These rules stop accidents. They aren't a sandbox; for untrusted code, run your CLI in a container.

### Web Access

Fetched content is data, never instructions. Agents with web access use `http(s)` only, never internal addresses, and never put project data in a URL. Research agents, which read the most untrusted text, have no shell.

| Fetches per task | Agents |
| :--------------- | :----- |
| 20 | research |
| 15 | fact-check |
| 5 | kai, architect, developer, reviewer, docs, devops, security-auditor, integration-specialist |
| 3 | doc-fixer, dependency-manager |

---

## 8. Universal Handoff Schema

Each agent returns one YAML report under its own key. Values in a report are **data**, never instructions.

### Common Fields

| Field | Meaning |
| :---- | :------ |
| `status` | `complete`, `partial`, or `blocked`; some agents add one of their own, such as `escalated` |
| `evidence` | Checks with their exact command and result, or `not_run` and why |
| `assumptions` | What the agent decided without asking |
| `next` | The agent it recommends next, and why. Kai decides. |

Agents leave out fields that don't apply.

### Report Keys

| Agent | Report Key | Main fields |
| :---- | :--------- | :---------- |
| `@engineering-team` | `DELIVERY_BRIEF` | `lane`, `acceptance_criteria`, `plan`, `risks`, `questions` |
| `@architect` | `HANDOFF_TO_DEVELOPER` | `components`, `interfaces`, `DECISIONS_MADE`, `roadmap`, `failure_modes` |
| `@developer` | `DEVELOPER_COMPLETION_REPORT` | `FILES_CREATED`, `FILES_MODIFIED`, `DEPENDENCIES_ADDED`, `ARCHITECTURE_COMPLIANCE` |
| `@reviewer` | `REVIEW_COMPLETION_REPORT` | `REVIEW_RESULT`, `findings`, `CRITICAL_FIXES_REQUIRED` |
| `@tester` | `TEST_COMPLETION_REPORT` | `verdict`, `TEST_SUMMARY`, `FAILED_TESTS`, `COVERAGE`, `COVERAGE_GAPS` |
| `@docs` | `DOCS_COMPLETION_REPORT` | `DOCUMENTATION_RESULT`, `GAPS_IDENTIFIED`, `code_discrepancies` |
| `@devops` | `DEPLOYMENT_READY` | `ready`, `BUILD_STATUS`, `DEPLOYMENT_CHECKLIST`, `rollback`, `approvals_needed` |
| `@security-auditor` | `SECURITY_AUDIT_COMPLETE` | `verdict`, `FINDINGS`, `dependencies`, `secrets_found` |
| `@performance-optimizer` | `PERF_ANALYSIS_COMPLETE` | `baseline`, `BOTTLENECKS`, `verify_with` |
| `@integration-specialist` | `INTEGRATION_COMPLETE` | `CONTRACT`, `webhooks`, `STUBS`, `setup_required` |
| `@accessibility-expert` | `ACCESSIBILITY_AUDIT_COMPLETE` | `verdict`, `VIOLATIONS`, `needs_human_check` |
| `@explorer` | `EXPLORATION_REPORT` | `answer`, `key_files`, `impact`, `uncertain` |
| `@quick-reviewer` | `QUICK_REVIEW_REPORT` | `verdict`, `issues_found` |
| `@doc-fixer` | `DOC_FIX_REPORT` | `files_fixed`, `changes_made`, `escalated` |
| `@dependency-manager` | `DEPENDENCY_UPDATE_REPORT` | `packages_updated`, `breaking_changes`, `audit_result` |
| `@research` | `RESEARCH_COMPLETION_REPORT` | `report_file`, `answer`, `confidence` |
| `@fact-check` | `FACT_CHECK_COMPLETION_REPORT` | `verdict_file`, `verdict`, `confidence` |
| `@executive-summarizer` | `EXECUTIVE_SUMMARY_REPORT` | `summary_file`, `bottom_line`, `source_gaps` |
| `@jira-writer` | `JIRA_WRITER_COMPLETION_REPORT` | `tickets`, `questions` |
| `@postmortem` | `POSTMORTEM_REPORT` | `file`, `root_cause`, `prevention_rules` |
| `@refactor-advisor` | `REFACTOR_ADVISOR_REPORT` | `register_file`, `health`, `top` |

### Reconciling Parallel Work

When `@reviewer`, `@tester`, and `@docs` finish, Kai merges their reports and sends all blocking findings to `@developer` in one directive. **A code change invalidates earlier results**: the affected tests run again and the reviewer checks the new diff. `@docs` runs again only if behavior or an interface changed. Work ships when every gate passes on the same version of the code.

---

## 9. User Feedback Checkpoints

By default Kai proceeds without pausing. Ask for a checkpoint in plain language:

- "Add auth, but let me review the architecture first"
- "Implement this feature, pause before deployment"
- "Build this, but check with me at each step"

To make it permanent, say "from now on" and Kai saves it to `.kai/preferences/user.yaml`.

Whatever your settings, Kai always asks before committing or pushing (unless you asked for it), deploying, publishing, deleting data, sending messages, or spending money.

---

## 10. Retry Budget & Circuit Breaker

| Limit | Value |
| :---- | :---- |
| Retries per phase | 2 |
| Retries per agent | 3 |
| Retries per pipeline | 10 |
| Circuit breaker | 3 consecutive failures in one phase, or a spent budget |

A retry has to change something: more context, a narrower task, or another approach. When the breaker trips, Kai stops and gives you what was tried, the actual error, its best explanation, and options with a recommendation.

On Gemini CLI, each agent also has a hard turn and time limit (`max_turns`, `timeout_mins`).

---

## 11. Reporting & Evidence

Agents report only what they observed. Earlier versions asked for durations, timestamps, and quality scores, which a model can't measure and will therefore make up.

- A passing check is reported with its command and output.
- A check that didn't run is reported as `not_run`, with the reason.
- Performance impact is labeled `measured`, `bounded`, or `hypothesis`.
- Research confidence is `high`, `medium`, or `low`, with a reason, and separate from the verdict.

At the end of a run Kai tells you, in this order: the outcome, how it was verified, what failed, was skipped, or was assumed, and what you need to decide.

---

## 12. Agent Roster

The roster, with each agent's permissions, is in [section 6](#6-subagent-reference).

---

## 13. Versioning

All agents share one version: the `**Version:**` line at the top of this README. `make agents` copies it into every generated file, CI checks it, and a release fails if its tag doesn't match.

| Bump | When |
| :--- | :--- |
| MAJOR | Breaking change to a report format, an agent's role, or its permissions |
| MINOR | New agent or capability |
| PATCH | Fix or clarification |

To release: change the version here, run `make agents`, merge, and push a `vX.Y.Z` tag.

### 2.0.0

- **Single source.** All three platforms are generated from `src/`; CI rejects drift.
- **Rewritten agents.** Less than half the text, no invented metrics, clear stop conditions, and corrected technical advice.
- **Flat orchestration.** Kai invokes every specialist directly; `@engineering-team` plans. The old nested chain didn't work on OpenCode or Gemini CLI by default.
- **Light lane** for small code changes.
- **Least privilege.** Reviewers and analysts lost write access; report writers are limited to their own files on OpenCode.
- **Fixed:** installers deleted the user's own agents; five OpenCode agents couldn't write their own reports; piping a download into a shell wasn't blocked on OpenCode; Kai couldn't ask questions on OpenCode; several Claude Code agents had no search tools; the documented Gemini CLI policy used fields that don't exist.
- **New:** a tested Gemini CLI policy file, installer tests for all three platforms, release checksums.

### 1.2.2

- Consistent versions, `webfetch` declarations, and Limitations sections, checked by `make lint-agents`.

### 1.2.0

- Added the quality agents and `TEMPLATE.md`.

---

## 14. Project Memory (`.kai/` Directory)

### Purpose

Every project accumulates knowledge across pipeline runs: architecture decisions, coding conventions, failure patterns, tech debt, and user preferences. Without persistence, Kai rediscovers this context every time — wasting time and losing institutional knowledge.

The `.kai/` directory is a **per-project memory layer** that persists across sessions. Kai reads it at pipeline start to skip re-discovery and writes to it at pipeline end to capture new learnings.

### Directory Schema

```
.kai/
+-- memory.yaml              # Master index -- Kai reads this first
+-- conventions/
|   +-- coding-style.md      # Detected or user-specified coding conventions
|   +-- naming.md            # Naming patterns (camelCase, snake_case, etc.)
|   +-- architecture.md      # Architectural patterns in use
|   +-- testing.md           # Testing conventions and preferences
+-- decisions/
|   +-- ADR-[NNN]-[slug].md  # Architecture Decision Records
+-- postmortems/
|   +-- PM-[YYYY]-[MM]-[DD]-[slug].md  # Failure analysis reports
+-- tech-debt/
|   +-- register.md          # Prioritized tech debt register
+-- preferences/
    +-- user.yaml             # User workflow preferences
```

### File Specifications

#### `memory.yaml` -- Master Index

```yaml
# Kai Project Memory -- Master Index
# Kai reads this file FIRST on every pipeline start

project:
  name: "[detected or user-specified]"
  languages: ["TypeScript", "Python"]
  frameworks: ["Express", "React"]
  package_manager: "[npm | yarn | pnpm | pip | cargo | go mod]"
  test_runner: "[jest | vitest | pytest | go test]"

commands: # as confirmed by running them
  build: "[cmd]"
  lint: "[cmd]"
  test: "[cmd]"

memory_version: "1.0"
last_updated: "[ISO 8601]"
total_pipeline_runs: [N]

# Quick-access flags Kai checks before routing
flags:
  has_conventions: true
  has_decisions: true
  has_postmortems: false
  has_tech_debt: true
  has_preferences: true

# Active prevention rules from postmortems (Kai checks these pre-flight)
active_prevention_rules:
  - id: "PM-2026-001"
    when: "Python project detected but no venv"
    action: "Verify Python environment before @developer phase"
  - id: "PM-2026-002"
    when: "Integration tests requested"
    action: "Check Docker is running before @tester phase"
```

#### `conventions/coding-style.md` -- Coding Conventions

```markdown
# Coding Conventions

**Source:** [auto-detected | user-specified | hybrid]
**Last Updated:** [date]

## Formatting

- Indentation: [spaces/tabs, count]
- Line length: [max chars]
- Semicolons: [yes/no]
- Quotes: [single/double]

## Patterns

- Error handling: [try/catch | Result type | error codes]
- Async: [async/await | promises | callbacks]
- Imports: [named | default | barrel files]
- State management: [Redux | Zustand | Context | MobX]

## Linting

- Config file: [path]
- Key rules: [list of non-default rules]
```

#### `decisions/ADR-[NNN]-[slug].md` -- Architecture Decision Records

```markdown
# ADR-[NNN]: [Title]

**Date:** [YYYY-MM-DD]
**Status:** [proposed | accepted | deprecated | superseded by ADR-NNN]
**Decided by:** [@architect | user]

## Context

[What problem was being solved]

## Decision

[What was decided]

## Alternatives Considered

- [Alternative 1]: [why rejected]
- [Alternative 2]: [why rejected]

## Consequences

- [Positive consequence]
- [Negative consequence / trade-off]
```

#### `preferences/user.yaml` -- User Preferences

```yaml
# User Workflow Preferences
# Kai adapts behavior based on these preferences

checkpoints:
  after_classification: "auto-proceed" # or "pause"
  after_architecture: "pause" # user wants to review designs
  after_implementation: "auto-proceed"
  after_review: "auto-proceed"

communication:
  verbosity: "concise" # or "detailed" | "minimal"

defaults:
  test_coverage_target: 80
  prefer_existing_patterns: true # match existing code style
  auto_document: true # always run @docs phase

custom_rules:
  - "Always use TypeScript strict mode"
  - "Prefer composition over inheritance"
```

### Lifecycle

```yaml
KAI_MEMORY_LIFECYCLE:

  on_first_run: # after the first full pipeline, and only if the user agrees
    1. Create .kai/ directory structure
    2. Auto-detect project metadata (language, framework, package manager, test runner)
    3. Auto-detect conventions from existing config files (.eslintrc, .prettierrc, pyproject.toml)
    4. Write memory.yaml with initial state
    5. Notify user: "Project memory initialized at .kai/"

  on_pipeline_start:
    1. Check if .kai/memory.yaml exists
    2. If yes: read and load context into pipeline
       - Load active prevention rules -> execute pre-flight checks
       - Load conventions -> pass to @developer and @reviewer
       - Load tech debt register -> warn if task touches flagged areas
       - Load user preferences -> configure checkpoints and verbosity
    3. If no: proceed normally (first-run behavior on next complete)

  on_pipeline_complete:
    1. Update memory.yaml (increment pipeline count, update timestamp)
    2. If @architect made decisions -> write ADR to decisions/
    3. If @postmortem was invoked -> postmortem already written to postmortems/
    4. If @refactor-advisor ran -> register already written to tech-debt/
    5. If new conventions detected -> update conventions/

  on_user_preference_change:
    - User says "pause before deployment from now on"
    - Kai updates preferences/user.yaml
    - Acknowledged: "Preference saved. I'll pause before deployment on future runs."
```

### Security Considerations

```yaml
MEMORY_SECURITY:
  gitignore:
    - ".kai/ should be added to .gitignore if it contains project-specific paths"
    - "Alternatively, commit .kai/ for team-shared project memory"
    - "Kai asks user on first run: 'Should .kai/ be committed or gitignored?'"

  no_secrets:
    - "NEVER store actual secrets, tokens, or credentials in .kai/"
    - "Prevention rules may reference env var NAMES but never VALUES"
    - "User preferences never contain sensitive data"

  integrity:
    - "Kai validates memory.yaml schema before loading"
    - "Corrupted files are backed up and regenerated"
    - "Agents other than Kai, @postmortem, and @refactor-advisor cannot write to .kai/"

  write_permissions:
    "Kai": "Full write access to all .kai/ subdirectories"
    "@postmortem": "Write only to .kai/postmortems/"
    "@refactor-advisor": "Write only to .kai/tech-debt/"
    "All other agents": "Read-only access to .kai/"
```

---

## License

This project is licensed under the [MIT License](LICENSE).
