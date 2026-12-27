# Shared by the tests/check_*agents.sh scripts. Source it; don't run it.
# Expects ROOT_DIR and AGENTS_DIR. Defines EXPECTED_VERSION, fail, finish, and
# the checks that apply to every platform.

# The canonical list lives in src/partials/security.md; this copy is what makes
# a silent removal there fail.
FORBIDDEN_COMMANDS=(
  'rm -rf /*' 'rm -rf ~*' 'sudo *' 'eval *' 'mkfs*' 'dd if=*' 'chmod -R 777 *'
  'curl * | sh' 'curl * | bash' 'wget * | sh' 'wget * | bash'
)

errors=0
fail() { echo "[FAIL] $1"; errors=$((errors + 1)); }

[ -d "$AGENTS_DIR" ] || { echo "[FAIL] agents directory not found: $AGENTS_DIR"; exit 1; }

# README.md is the single source of truth for the ecosystem version.
EXPECTED_VERSION="$(grep -m1 -E '^\*\*Version:\*\*' "$ROOT_DIR/README.md" | sed -E 's/[^0-9.]//g')"
[ -n "$EXPECTED_VERSION" ] || { echo "[FAIL] could not read the version from README.md"; exit 1; }

# check_common <file> <platform label>
check_common() {
  local f="$1" platform="$2" file cmd
  file="$(basename "$f")"
  grep -qxF "**Version:** $EXPECTED_VERSION | Platform: $platform" "$f" ||
    fail "$file: footer must be '**Version:** $EXPECTED_VERSION | Platform: $platform'"
  grep -qE '^## Limitations' "$f" || fail "$file: missing '## Limitations' section"
  grep -qE '^##+ .*Forbidden Commands' "$f" || fail "$file: missing 'Forbidden Commands' section"
  for cmd in "${FORBIDDEN_COMMANDS[@]}"; do
    grep -qF -- "\`$cmd\`" "$f" || fail "$file: missing forbidden command: $cmd"
  done
}

# frontmatter <file>: prints the YAML between the first two --- lines
frontmatter() { awk 'NR == 1 && /^---$/ { on = 1; next } on && /^---$/ { exit } on' "$1"; }

# finish <platform label>
finish() {
  if [ "$errors" -gt 0 ]; then
    echo "[FAIL] $1 agent checks failed: $errors issue(s)."
    exit 1
  fi
  echo "[PASS] $1 agents are consistent ($(find "$AGENTS_DIR" -name '*.md' | wc -l | tr -d ' ') files, v$EXPECTED_VERSION)."
}
