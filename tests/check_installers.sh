#!/usr/bin/env bash
# Installs this checkout with each installer into throwaway config directories.
# Needs no Docker and never touches your real configuration.
#
# Checks, per platform:
#   1. --dry-run changes nothing.
#   2. A real install copies every agent.
#   3. Agents and settings that belong to the user survive.
#   4. Reinstalling with --backup creates a valid backup.
set -euo pipefail
IFS=$'\n\t'

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
for tool in curl zip unzip python3; do
  command -v "$tool" >/dev/null 2>&1 || { echo "[FAIL] $tool is required"; exit 1; }
done

WORK="$(mktemp -d "${TMPDIR:-/tmp}/kai-installers.XXXXXX")"
SERVER_PID=""
cleanup() {
  [ -z "$SERVER_PID" ] || kill "$SERVER_PID" 2>/dev/null || true
  rm -rf "${WORK:?}"
}
trap cleanup EXIT

errors=0
check() { # check <description> <command...>
  local what="$1"; shift
  if "$@" >/dev/null 2>&1; then echo "[PASS] $what"; else echo "[FAIL] $what"; errors=$((errors + 1)); fi
}
absent() { [ ! -e "$1" ]; }
same_agents() { local f; for f in "$1"/*.md; do cmp -s "$f" "$2/$(basename "$f")" || return 1; done; }
valid_backup() { local f; f="$(find "$1" -maxdepth 1 -name '*agents-backup-*.tar.gz' -print -quit)"; [ -n "$f" ] && tar -tzf "$f"; }

# Package the same way as .github/workflows/release.yml
mkdir -p "$WORK/www" "$WORK/home" "$WORK/tmp"
(
  cd "$ROOT_DIR"
  zip -qr "$WORK/www/kai.zip" agents
  zip -qr "$WORK/www/kai-gemini.zip" gemini
  zip -qr "$WORK/www/kai-claude.zip" claude
)

PORT="$(python3 -c 'import socket; s = socket.socket(); s.bind(("127.0.0.1", 0)); print(s.getsockname()[1])')"
python3 -m http.server "$PORT" --bind 127.0.0.1 --directory "$WORK/www" >/dev/null 2>&1 &
SERVER_PID=$!
curl -s --noproxy '*' --retry 20 --retry-delay 1 --retry-connrefused -o /dev/null "http://127.0.0.1:$PORT/"

run() { # run <installer> <zip> <config dir> [flags...]
  local script="$1" zip="$2" config="$3"; shift 3
  HOME="$WORK/home" NO_PROXY=127.0.0.1 no_proxy=127.0.0.1 \
    bash "$ROOT_DIR/docs/scripts/$script" "http://127.0.0.1:$PORT/$zip" \
    --config-dir "$config" --output-dir "$WORK/tmp" --yes "$@" >"$WORK/log" 2>&1 </dev/null \
    || { echo "[FAIL] $script $* exited with an error:"; tail -20 "$WORK/log"; exit 1; }
}

test_platform() { # test_platform <label> <installer> <zip> <agents source>
  local label="$1" script="$2" zip="$3" src="$4" config="$WORK/$1"
  echo "=== $label ==="
  run "$script" "$zip" "$config" --dry-run
  check "$label: dry run creates nothing" absent "$config"

  mkdir -p "$config/agents"
  echo "mine" >"$config/agents/my-own-agent.md"
  echo "stale" >"$config/agents/kai.md"
  if [ "$label" = gemini ]; then echo "my own context" >"$config/GEMINI.md"; fi
  if [ "$label" = opencode ]; then echo '{"theme": "mine"}' >"$config/opencode.json"; fi

  run "$script" "$zip" "$config"
  check "$label: every agent is installed and up to date" same_agents "$src" "$config/agents"
  check "$label: the user's own agent is kept" grep -qx mine "$config/agents/my-own-agent.md"

  run "$script" "$zip" "$config" --backup
  check "$label: --backup creates a valid archive" valid_backup "$config"
}

test_platform opencode installer.sh kai.zip "$ROOT_DIR/agents"
check "opencode: default agent is kai, other settings are kept" python3 -c "
import json; c = json.load(open('$WORK/opencode/opencode.json')); assert c['default_agent'] == 'kai' and c['theme'] == 'mine'"

# OpenCode allows comments in opencode.json; the installer must not destroy it.
mkdir -p "$WORK/commented" "$WORK/bin"
printf '{\n  // my model\n  "model": "mine"\n}\n' >"$WORK/commented/opencode.json"
cp "$WORK/commented/opencode.json" "$WORK/commented.orig"
run installer.sh kai.zip "$WORK/commented"
check "opencode: a config with comments is left unchanged" cmp -s "$WORK/commented.orig" "$WORK/commented/opencode.json"
check "opencode: the user is told how to set the default agent" grep -q '"default_agent": "kai"' "$WORK/log"
# The same without jq
for tool in bash basename cat chmod cp curl date dirname find grep head mkdir mktemp mv python3 rm sed tar tr unzip; do
  ln -s "$(command -v "$tool")" "$WORK/bin/$tool"
done
PATH="$WORK/bin" run installer.sh kai.zip "$WORK/commented"
check "opencode: the same without jq" cmp -s "$WORK/commented.orig" "$WORK/commented/opencode.json"
echo '{"theme": "mine"}' >"$WORK/plain.json"
mkdir -p "$WORK/plain" && cp "$WORK/plain.json" "$WORK/plain/opencode.json"
PATH="$WORK/bin" run installer.sh kai.zip "$WORK/plain"
check "opencode: plain JSON is updated without jq" python3 -c "
import json; c = json.load(open('$WORK/plain/opencode.json')); assert c == {'theme': 'mine', 'default_agent': 'kai'}"

test_platform claude installer-claude.sh kai-claude.zip "$ROOT_DIR/claude/agents"

test_platform gemini installer-gemini.sh kai-gemini.zip "$ROOT_DIR/gemini/agents"
check "gemini: KAI.md is installed" cmp -s "$ROOT_DIR/gemini/KAI.md" "$WORK/gemini/KAI.md"
check "gemini: existing GEMINI.md content is kept" grep -qx "my own context" "$WORK/gemini/GEMINI.md"
check "gemini: KAI.md is imported exactly once" test "$(grep -cx '@KAI.md' "$WORK/gemini/GEMINI.md")" = 1

echo
if [ "$errors" -gt 0 ]; then echo "[FAIL] Installer checks failed: $errors issue(s)."; exit 1; fi
echo "[PASS] All installers work."
