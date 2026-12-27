#!/usr/bin/env python3
"""Generate the per-platform agent definitions from src/.

    python3 tools/build_agents.py            # write agents/, claude/agents/, gemini/
    python3 tools/build_agents.py --check    # exit 1 if generated files are stale

Source files (src/agents/<name>.md) have a flat `key: value` frontmatter that
describes *capabilities*; this script translates them into each platform's own
permission/tool vocabulary. Standard library only. See TEMPLATE.md for the
source format.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "src" / "agents"
PARTIALS = ROOT / "src" / "partials"
PLATFORMS = ("opencode", "claude", "gemini")
PLATFORM_LABEL = {"opencode": "OpenCode", "claude": "Claude Code", "gemini": "Gemini CLI"}

REQUIRED = ("name", "description", "access", "web", "temperature", "color", "max_turns", "timeout_mins")
OPTIONAL = {
    "writes": "",           # comma-separated globs; required when access = scoped
    "shell": "yes",         # yes | no
    "tier": "inherit",      # inherit | fast
    "max_fetches": "0",
    "fetch_scope": "",
    "claude_permission_mode": "default",
}
CHOICES = {
    "access": ("full", "ask", "scoped", "none"),
    "web": ("none", "fetch", "search"),
    "shell": ("yes", "no"),
    "tier": ("inherit", "fast"),
    "claude_permission_mode": ("default", "acceptEdits"),
}

# --- OpenCode shell policy -------------------------------------------------
# The LAST matching rule wins, so order is: ask-by-default, safe reads, then
# exceptions to the safe reads, then hard denies.
OPENCODE_SAFE_READS = (
    "cat *", "ls *", "wc *", "head *", "tail *", "tree *", "find *", "grep *", "rg *",
    # "git diff *" also matches a bare "git diff"; "git diff*" would let difftool in.
    "git status *", "git log *", "git diff *", "git show *", "git blame *", "git ls-files *",
    "git branch", "git branch -a", "git remote -v", "git rev-parse *",
)
OPENCODE_RECHECK = (
    ("*>*", "redirection turns a read into a write"),
    ("find *-exec*", "options that run or write something"), ("find *-ok*", ""),
    ("find *-delete*", ""), ("find *-fprint*", ""), ("find *-fls*", ""),
    ("tree -*o*", ""), ("tree * -*o*", ""),
    ("rg *--pre*", ""), ("rg *--hostname-bin*", ""),
    ("git *--output*", ""), ("git *--ext-diff*", ""),
    ("*.env*", "secrets, whichever command reads them"), ("*.pem*", ""),
    ("*.key", ""), ("*.key *", ""), ('*.key"*', ""), ("*.key'*", ""),
    ("*id_rsa*", ""), ("*id_ed25519*", ""), ("*id_ecdsa*", ""), ("*.ssh*", ""), ("*.aws*", ""),
    ("*credentials*", ""), ("*.npmrc*", ""), ("*.netrc*", ""),
)
OPENCODE_DENY = (
    "rm -rf /*", "rm -rf ~*", "sudo *", "eval *", "mkfs*", "dd if=*", "chmod -R 777 *",
    "curl * | sh", "curl * | bash", "wget * | sh", "wget * | bash",
)
# OpenCode evaluates each side of a pipe separately, so "curl * | sh" alone never
# matches. A shell fed by a pipe shows up as a bare `sh`/`bash`: deny that too.
OPENCODE_PIPE_SINKS = ("sh", "bash", "zsh", "sh -", "bash -", "sh -s*", "bash -s*")


def die(msg: str) -> None:
    sys.exit(f"[FAIL] {msg}")


def ecosystem_version() -> str:
    m = re.search(r"^\*\*Version:\*\* (\d+\.\d+\.\d+)", (ROOT / "README.md").read_text("utf-8"), re.M)
    if not m:
        die("could not read '**Version:** X.Y.Z' from README.md")
    return m.group(1)


def parse(path: Path) -> tuple[dict[str, str], str]:
    text = path.read_text("utf-8")
    m = re.match(r"---\n(.*?)\n---\n(.*)\Z", text, re.S)
    if not m:
        die(f"{path}: missing frontmatter")
    meta = dict(OPTIONAL)
    for line in m.group(1).splitlines():
        key, sep, value = line.partition(":")
        key = key.strip()
        if not sep or key not in REQUIRED + tuple(OPTIONAL):
            die(f"{path}: unknown or malformed frontmatter line: {line!r}")
        meta[key] = value.strip()
    missing = [k for k in REQUIRED if not meta.get(k)]
    if missing:
        die(f"{path}: missing frontmatter: {', '.join(missing)}")
    if meta["name"] != path.stem:
        die(f"{path}: name {meta['name']!r} does not match filename")
    for key, allowed in CHOICES.items():
        if meta[key] not in allowed:
            die(f"{path}: {key} must be one of {', '.join(allowed)}; got {meta[key]!r}")
    if (meta["access"] == "scoped") != bool(meta["writes"]):
        die(f"{path}: `writes` is required for access: scoped, and only then")
    if (meta["web"] != "none") != (int(meta["max_fetches"]) > 0):
        die(f"{path}: `max_fetches` must be > 0 exactly when web access is granted")
    if meta["name"] != "kai":
        for field in ("status", "assumptions", "next"):
            if not re.search(rf"^  {field}:", m.group(2), re.M):
                die(f"{path}: the report in '## Output' has no `{field}` field; Kai relies on it")
    return meta, m.group(2).strip() + "\n"


def globs(meta: dict[str, str]) -> list[str]:
    return [g.strip() for g in meta["writes"].split(",") if g.strip()]


# --- body ------------------------------------------------------------------
def render_body(body: str, meta: dict[str, str], platform: str, version: str, names: list[str]) -> str:
    def include(m: re.Match[str]) -> str:
        part = PARTIALS / f"{m.group(1)}.md"
        if not part.is_file():
            die(f"{meta['name']}: unknown partial {m.group(1)!r}")
        return part.read_text("utf-8").strip()

    body = re.sub(r"<!-- include: ([\w-]+) -->", include, body)

    def only(m: re.Match[str]) -> str:
        wanted = m.group(1).split()
        if bad := set(wanted) - set(PLATFORMS):
            die(f"{meta['name']}: unknown platform in 'only' block: {bad}")
        return m.group(2) if platform in wanted else ""

    body = re.sub(r"<!-- only: ([\w ]+) -->\n(.*?)<!-- end -->\n?", only, body, flags=re.S)
    values = {
        "version": version,
        "platform": PLATFORM_LABEL[platform],
        "max_fetches": meta["max_fetches"],
        "fetch_scope": meta["fetch_scope"],
        "writes": ", ".join(f"`{g}`" for g in globs(meta)),
    }
    body = re.sub(r"\{\{(\w+)\}\}", lambda m: values.get(m.group(1)) or die(
        f"{meta['name']}: unknown or empty variable {m.group(0)}"), body)
    if stray := re.search(r"<!-- (?:only:|end\b|include:).*?-->", body):
        die(f"{meta['name']}: unbalanced directive {stray.group(0)}")
    if platform == "claude" or (platform == "gemini" and meta["name"] == "kai"):
        # Claude Code's mention syntax is @agent-<name>, and Gemini CLI reads any
        # @word in KAI.md as a file to import. Both get bare names.
        alt = "|".join(sorted(names, key=len, reverse=True))
        body = re.sub(rf"(?<![\w/-])@({alt})\b", r"\1", body)
    return re.sub(r"\n{3,}", "\n\n", body).strip() + "\n"


# --- frontmatter -----------------------------------------------------------
def generated_note(meta: dict[str, str]) -> str:
    return f"# Generated from src/agents/{meta['name']}.md by tools/build_agents.py. Do not edit."


def rule(pattern: str, action: str, why: str = "") -> str:
    return f"    {json.dumps(pattern)}: {action}" + (f"  # {why}" if why else "")


def fm_opencode(meta: dict[str, str]) -> list[str]:
    primary = meta["name"] == "kai"
    out = [
        generated_note(meta),
        f"description: {json.dumps(meta['description'], ensure_ascii=False)}",
        f"mode: {'primary' if primary else 'subagent'}",
        f"temperature: {meta['temperature']}",
        "permission:",
    ]
    # `edit` governs the write, edit and patch tools alike.
    if meta["access"] == "none":
        out.append("  edit: deny")
    elif meta["access"] == "scoped":
        # Paths are matched relative to the git root, or to / outside a git
        # repository, so each glob also needs a form that matches below it.
        out += ["  edit:", rule("*", "deny")]
        out += [rule(p, "allow") for g in globs(meta) for p in (g, f"*/{g}")]
    else:
        out += ["  edit:", rule("*", "allow" if meta["access"] == "full" else "ask"),
                rule("*.env", "ask"), rule("*.env.*", "ask"), rule("*.env.example", "allow" if meta["access"] == "full" else "ask"),
                rule(".git/*", "deny", "includes hooks"), rule("*/.git/*", "deny")]
    if meta["shell"] == "no":
        out.append("  bash: deny")
    else:
        out += ["  bash:", rule("*", "ask")]
        out += [rule(p, "allow") for p in OPENCODE_SAFE_READS]
        out.append("    # Back to asking when a read command could write, execute, or expose secrets")
        out += [rule(p, "ask", why) for p, why in OPENCODE_RECHECK]
        out.append("    # Never")
        out += [rule(p, "deny") for p in OPENCODE_DENY]
        out.append("    # Shells fed by a pipe (each side of a pipe is matched separately)")
        out += [rule(p, "deny") for p in OPENCODE_PIPE_SINKS]
    out.append(f"  task: {'allow' if primary else 'deny'}")
    if primary:
        out.append("  question: allow")
    out.append(f"  webfetch: {'deny' if meta['web'] == 'none' else 'allow'}")
    out.append(f"  websearch: {'allow' if meta['web'] == 'search' else 'deny'}")
    return out


def fm_claude(meta: dict[str, str]) -> list[str]:
    tools = ["Read", "Glob", "Grep"]
    if meta["access"] != "none":
        tools += ["Write", "Edit"]
    if meta["shell"] == "yes":
        tools.append("Bash")
    if meta["web"] != "none":
        tools.append("WebFetch")
    if meta["web"] == "search":
        tools.append("WebSearch")
    if meta["name"] == "kai":
        tools += ["Agent", "Skill", "AskUserQuestion", "TaskCreate", "TaskGet", "TaskList", "TaskUpdate"]
    return [
        generated_note(meta),
        f"name: {meta['name']}",
        f"description: {json.dumps(meta['description'], ensure_ascii=False)}",
        f"tools: {', '.join(tools)}",
        f"model: {'haiku' if meta['tier'] == 'fast' else 'inherit'}",
        f"permissionMode: {meta['claude_permission_mode']}",
        f"color: {meta['color']}",
    ]


def fm_gemini(meta: dict[str, str]) -> list[str]:
    tools = ["read_file", "list_directory", "glob", "grep_search"]
    if meta["access"] != "none":
        tools += ["write_file", "replace"]
    if meta["shell"] == "yes":
        tools.append("run_shell_command")
    if meta["web"] != "none":
        tools.append("web_fetch")
    if meta["web"] == "search":
        tools.append("google_web_search")
    return [
        generated_note(meta),
        f"name: {meta['name']}",
        f"description: {json.dumps(meta['description'], ensure_ascii=False)}",
        "kind: local",
        "tools:",
        *[f"  - {t}" for t in tools],
        f"temperature: {meta['temperature']}",
        f"max_turns: {meta['max_turns']}",
        f"timeout_mins: {meta['timeout_mins']}",
    ]


FRONTMATTER = {"opencode": fm_opencode, "claude": fm_claude, "gemini": fm_gemini}


def target(platform: str, name: str) -> Path:
    if platform == "opencode":
        return ROOT / "agents" / f"{name}.md"
    if platform == "gemini" and name == "kai":
        return ROOT / "gemini" / "KAI.md"
    return ROOT / platform / "agents" / f"{name}.md"


def build() -> dict[Path, str]:
    sources = sorted(SRC.glob("*.md"))
    if not sources:
        die(f"no sources in {SRC}")
    version, names, out = ecosystem_version(), [p.stem for p in sources], {}
    for path in sources:
        meta, body = parse(path)
        for platform in PLATFORMS:
            text = render_body(body, meta, platform, version, names)
            if platform == "gemini" and meta["name"] == "kai":
                # Kai is Gemini CLI's main persona (imported by GEMINI.md), not a subagent.
                head = f"<!-- {generated_note(meta)[2:]} -->\n\n"
            else:
                head = "---\n" + "\n".join(FRONTMATTER[platform](meta)) + "\n---\n\n"
            out[target(platform, meta["name"])] = head + text
    return out


def main() -> None:
    args = sys.argv[1:]
    if args not in ([], ["--check"]):
        sys.exit(__doc__)
    files = build()
    dirs = (ROOT / "agents", ROOT / "claude" / "agents", ROOT / "gemini" / "agents")
    orphans = [p for d in dirs if d.is_dir() for p in sorted(d.glob("*.md")) if p not in files]
    stale = [p for p, text in files.items() if not p.is_file() or p.read_text("utf-8") != text]
    if args:
        for p in stale:
            print(f"[FAIL] out of date: {p.relative_to(ROOT)}")
        for p in orphans:
            print(f"[FAIL] no source in src/agents/: {p.relative_to(ROOT)}")
        if stale or orphans:
            sys.exit("[FAIL] run 'make agents' and commit the result (edit src/, not the generated files)")
        print(f"[PASS] {len(files)} generated files match src/")
        return
    for p in stale:
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(files[p], "utf-8")
    print(f"[INFO] {len(files)} files generated, {len(stale)} changed")
    for p in orphans:
        print(f"[WARN] no source in src/agents/, delete it if obsolete: {p.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
