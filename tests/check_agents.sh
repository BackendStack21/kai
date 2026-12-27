#!/usr/bin/env bash
# Validates the OpenCode agent definitions in agents/.
#
# Per file: the checks in tests/lib.sh, plus
#   1. Every forbidden command is a hard deny in permission.bash (unless the
#      agent has no shell at all).
#   2. Shells fed by a pipe are denied. OpenCode matches each side of a pipe
#      separately, so "curl * | sh" on its own never matches.
#   3. edit, task, webfetch, and websearch are declared explicitly.
#   4. Only Kai is a primary agent and only Kai may call other agents.
#   5. The deprecated `tools:` key is not used.
set -euo pipefail
IFS=$'\n\t'

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
AGENTS_DIR="$ROOT_DIR/agents"
# shellcheck source=tests/lib.sh
. "$ROOT_DIR/tests/lib.sh"

for f in "$AGENTS_DIR"/*.md; do
  file="$(basename "$f")"
  fm="$(frontmatter "$f")"
  check_common "$f" "OpenCode"

  if ! grep -qxF "  bash: deny" <<<"$fm"; then
    for cmd in "${FORBIDDEN_COMMANDS[@]}" "sh" "bash" "sh -s*" "bash -s*"; do
      grep -qxF -- "    \"$cmd\": deny" <<<"$fm" || fail "$file: not denied in permission.bash: $cmd"
    done
  fi

  for key in edit task webfetch websearch; do
    grep -qE "^  $key:" <<<"$fm" || fail "$file: permission.$key is not declared"
  done

  if [ "$file" = "kai.md" ]; then
    grep -qx "mode: primary" <<<"$fm" || fail "$file: Kai must be 'mode: primary'"
    grep -qx "  task: allow" <<<"$fm" || fail "$file: Kai needs 'task: allow' to delegate"
    grep -qx "  question: allow" <<<"$fm" || fail "$file: Kai needs 'question: allow' (OpenCode denies it by default)"
  else
    grep -qx "mode: subagent" <<<"$fm" || fail "$file: must be 'mode: subagent'"
    grep -qx "  task: deny" <<<"$fm" || fail "$file: only Kai may call other agents (need 'task: deny')"
  fi

  ! grep -qE '^(tools|maxSteps):' <<<"$fm" || fail "$file: uses a deprecated OpenCode key (tools, maxSteps)"
done

finish "OpenCode"
