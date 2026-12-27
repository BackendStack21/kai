# Agent Source Format

How to write or change a Kai agent.

Every agent has **one** source file, `src/agents/<name>.md`. `make agents` generates the OpenCode, Claude Code, and Gemini CLI versions from it. Never edit the files in `agents/`, `claude/agents/`, `gemini/agents/`, or `gemini/KAI.md` by hand; CI rejects them when they don't match the source.

```bash
$EDITOR src/agents/reviewer.md
make agents        # regenerate all three platforms
make lint-agents   # check them
```

## Frontmatter

Flat `key: value` lines that say what the agent may do. The generator translates them into each platform's own permissions and tools.

| Key | Values | Meaning |
| --- | ------ | ------- |
| `name` | filename without `.md` | Required |
| `description` | one paragraph | Required. What it does **and when to use it**, including which agent to use instead. This is what the orchestrator routes on. |
| `access` | `full`, `ask`, `scoped`, `none` | Required. File writes: allowed, allowed after a prompt, only to `writes`, or never. |
| `writes` | comma-separated globs | Required with `scoped` |
| `shell` | `yes` (default), `no` | Use `no` for agents that read untrusted web content |
| `web` | `none`, `fetch`, `search` | Required. `search` includes `fetch`. |
| `max_fetches`, `fetch_scope` | number, text | Required when `web` isn't `none` |
| `temperature` | 0.0 to 1.0 | Required. OpenCode and Gemini CLI only. |
| `color` | a Claude Code color | Required. Claude Code only. |
| `max_turns`, `timeout_mins` | numbers | Required. Gemini CLI only. |
| `tier` | `inherit` (default), `fast` | `fast` selects a small model on Claude Code |
| `claude_permission_mode` | `default`, `acceptEdits` | Claude Code only |

### What each platform can enforce

| | OpenCode | Claude Code | Gemini CLI |
| - | -------- | ----------- | ---------- |
| `access: none` | Enforced | No Write or Edit tool | No write tools |
| `access: scoped` | Enforced per path* | Prompt only | Prompt only |
| `access: ask` | Enforced | User's permission mode | User's approval mode |
| Forbidden commands | Enforced* | Prompt, or [settings](claude/README.md#security-hardening) | Prompt, or [policy file](gemini/README.md#security-hardening) |

\* Until the user answers a prompt with "Always": OpenCode applies saved approvals [after the agent's rules](README.md#dangerous-command-deny-list).

An agent that has a shell can still write through it if the user approves the command.

## Body

Write `@name` for other agents; the generator adapts it. These directives are available:

| Directive | Effect |
| --------- | ------ |
| `<!-- include: ground-rules -->` | Inserts `src/partials/ground-rules.md` |
| `<!-- only: claude gemini -->` ... `<!-- end -->` | Keeps the block on those platforms only |
| `{{version}}`, `{{platform}}`, `{{writes}}`, `{{max_fetches}}`, `{{fetch_scope}}` | Replaced with the value |

Use this order:

1. **Title and one-paragraph role**: what this agent is for, in terms of the result.
2. **Operating Principles**: up to five, each one a choice the agent would otherwise get wrong.
3. **Workflow**: numbered steps in the order they are done.
4. **Output**: a YAML report with `status`, `assumptions`, and `next`. Kai relies on them, and the generator checks for them.
5. **Limitations**: what it does not do, and who does.
6. **Includes**: `ground-rules`, `security`, `web` (if it has web access), `footer`.

## Writing Guidelines

- **Every line must change behavior.** Delete whatever a good model would do anyway.
- **Never ask for a number the agent can't measure.** Durations, timestamps, scores, and percentages without a source get invented. Ask for the command and its result instead, and always allow `not_run`.
- **Define "done" and "stop".** Say what blocks, what doesn't, and that an empty result is a valid one.
- **Say why.** A reason generalizes; a rule in capitals doesn't.
- **Prefer one good example or table** to a page of boilerplate. Models already know what a Dockerfile looks like.
- **Don't write defaults the project should decide**, such as a test runner or a cloud.
- **Put shared rules in a partial**, not in 22 files.

## Adding an Agent

1. Create `src/agents/<name>.md`.
2. Add it to the team table and the routing table in `src/agents/kai.md`.
3. Run `make agents lint-agents`.
4. Add it to the roster in `README.md`, `claude/README.md`, and `gemini/README.md`.
5. Bump the version in `README.md` (see [Versioning](README.md#13-versioning)) and run `make agents` again.
