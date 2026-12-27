#!/usr/bin/env bash
# Validates the Claude Code agent definitions in claude/agents/.
#
# Per file: the checks in tests/lib.sh, plus
#   1. name, description, and tools are present, and name matches the filename.
#   2. No `memory:` field. Project memory lives in .kai/ on every platform.
#   3. No bare @name mentions. Claude Code's syntax is @agent-<name>, so prose
#      uses plain names.
#   4. Only Kai has the Agent tool. TodoWrite is gone (use the Task* tools).
#   5. Every agent can search: Grep and Glob.
set -euo pipefail
IFS=$'\n\t'

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
AGENTS_DIR="$ROOT_DIR/claude/agents"
# shellcheck source=tests/lib.sh
. "$ROOT_DIR/tests/lib.sh"

# Limits check 3 to real agents, so npm scopes and decorators don't trip it.
AGENT_NAMES="$(for f in "$AGENTS_DIR"/*.md; do basename "$f" .md; done | paste -sd '|' -)"

for f in "$AGENTS_DIR"/*.md; do
  file="$(basename "$f")"
  fm="$(frontmatter "$f")"
  check_common "$f" "Claude Code"

  for field in name description tools; do
    grep -qE "^$field: ." <<<"$fm" || fail "$file: missing frontmatter field '$field'"
  done
  grep -qx "name: ${file%.md}" <<<"$fm" || fail "$file: name does not match the filename"
  ! grep -qE '^memory:' <<<"$fm" || fail "$file: 'memory:' is not used here; project memory lives in .kai/"

  bad="$(grep -noE "@($AGENT_NAMES)\b" "$f" | tr '\n' ' ' || true)"
  [ -z "$bad" ] || fail "$file: bare @-mention (use the plain name or @agent-<name>): $bad"

  tools=", $(sed -n 's/^tools: //p' <<<"$fm"),"
  for tool in Read Grep Glob; do
    [[ "$tools" == *", $tool,"* ]] || fail "$file: missing tool $tool"
  done
  [[ "$tools" != *TodoWrite* ]] || fail "$file: TodoWrite was replaced by TaskCreate, TaskGet, TaskList, TaskUpdate"
  if [ "$file" = "kai.md" ]; then
    [[ "$tools" == *", Agent,"* ]] || fail "$file: Kai needs the Agent tool to delegate"
  else
    [[ "$tools" != *", Agent"* ]] || fail "$file: only Kai may have the Agent tool"
  fi
done

finish "Claude Code"
