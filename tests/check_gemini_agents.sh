#!/usr/bin/env bash
# Validates the Gemini CLI definitions in gemini/.
#
# Per agent file: the checks in tests/lib.sh, plus
#   1. Exactly the frontmatter fields Gemini CLI accepts. Its schema is strict:
#      one unknown field and the agent does not load.
#   2. Every tool is a real Gemini CLI tool name.
#   3. The agent says that only Kai can invoke subagents.
# Also checks KAI.md and the GEMINI.md import. The policy file is tested by
# tests/check_guardrails.py.
set -euo pipefail
IFS=$'\n\t'

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
AGENTS_DIR="$ROOT_DIR/gemini/agents"
# shellcheck source=tests/lib.sh
. "$ROOT_DIR/tests/lib.sh"

FIELDS='name|description|kind|tools|temperature|max_turns|timeout_mins'
TOOLS='read_file|read_many_files|write_file|replace|run_shell_command|glob|grep_search|list_directory|web_fetch|google_web_search'

for f in "$AGENTS_DIR"/*.md; do
  file="$(basename "$f")"
  fm="$(frontmatter "$f")"
  check_common "$f" "Gemini CLI"

  IFS='|' read -r -a fields <<<"$FIELDS"
  for field in "${fields[@]}"; do
    grep -qE "^$field:" <<<"$fm" || fail "$file: missing frontmatter field '$field'"
  done
  unknown="$(grep -vE "^(#|  - |($FIELDS):)" <<<"$fm" || true)"
  [ -z "$unknown" ] || fail "$file: unknown frontmatter (Gemini CLI rejects it): $unknown"
  grep -qx "name: ${file%.md}" <<<"$fm" || fail "$file: name does not match the filename"

  bad_tools="$(sed -n 's/^  - //p' <<<"$fm" | grep -vxE "$TOOLS" | tr '\n' ' ' || true)"
  [ -z "$bad_tools" ] || fail "$file: not a Gemini CLI tool: $bad_tools"
  grep -qi 'only kai can invoke subagents' "$f" || fail "$file: must state that only Kai can invoke subagents"
done

check_common "$ROOT_DIR/gemini/KAI.md" "Gemini CLI"

# Gemini CLI replaces any @word in an imported file, outside code spans, with the
# contents of that path or an "Import failed" comment.
imports="$(sed '/^```/,/^```/d; s/`[^`]*`//g' "$ROOT_DIR/gemini/KAI.md" | grep -oE '(^|[[:space:](])@[A-Za-z./~][^[:space:]]*' | tr '\n' ' ' || true)"
[ -z "$imports" ] || fail "KAI.md: Gemini CLI would try to import: $imports"
grep -qxF "@KAI.md" "$ROOT_DIR/gemini/GEMINI.md" || fail "GEMINI.md: must import @KAI.md"

finish "Gemini CLI"
