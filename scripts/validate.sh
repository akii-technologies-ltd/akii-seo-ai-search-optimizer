#!/usr/bin/env bash
# Pre-submission validator for the Akii — SEO & AI Search Optimizer plugin.
# This is a free, no-login plugin. The validator enforces that posture.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

ok()   { printf "  \033[32m✓\033[0m %s\n" "$1"; }
fail() { printf "  \033[31m✗\033[0m %s\n" "$1"; FAILED=$((FAILED+1)); }
sect() { printf "\n\033[1m▶ %s\033[0m\n" "$1"; }

FAILED=0

sect "0. Preflight — required tooling"
PREFLIGHT_FAIL=0
for cmd in python3 jq grep sed; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    fail "missing required command: $cmd"
    PREFLIGHT_FAIL=1
  fi
done
# Warn (don't fail) if the user's grep is actually ugrep — we hit this on
# Homebrew systems and it broke earlier iterations of bump-version.sh.
if grep --version 2>&1 | head -1 | grep -qi 'ugrep'; then
  printf "  \033[33m⚠\033[0m grep on PATH is ugrep — most checks work but some flags differ; install GNU grep if you see odd failures\n"
fi
[[ $PREFLIGHT_FAIL -eq 0 ]] && ok "all required tools on PATH (python3, jq, grep, sed)"

sect "1. plugin.json + marketplace.json schemas"
python3 - <<'PY'
import json
p = json.load(open(".claude-plugin/plugin.json"))
for k in ("name", "description", "version", "author"):
    assert k in p, f"plugin.json missing key: {k}"
assert len(p["description"]) >= 60, "plugin.json description too short"

m = json.load(open(".claude-plugin/marketplace.json"))
for k in ("name", "description", "owner", "plugins"):
    assert k in m, f"marketplace.json missing key: {k}"
assert isinstance(m["plugins"], list) and len(m["plugins"]) >= 1, "marketplace.json plugins[] empty"
for plug in m["plugins"]:
    for k in ("name", "source", "version", "description"):
        assert k in plug, f"marketplace.json plugin entry missing key: {k}"
print("ok")
PY
ok "plugin.json + marketplace.json schemas valid"

sect "2. SKILL.md frontmatter"
shopt -s nullglob
SKILL_FAIL=0
for f in skills/*/SKILL.md; do
  slug="$(basename "$(dirname "$f")")"
  if ! frontmatter="$(awk '
    NR == 1 { if ($0 != "---") exit 1; next }
    $0 == "---" { closed = 1; exit }
    { print }
    END { if (!closed) exit 1 }
  ' "$f")"; then
    fail "$f missing complete YAML frontmatter"
    SKILL_FAIL=1
    continue
  fi
  names="$(printf '%s\n' "$frontmatter" | grep '^name:' || true)"
  if [[ "$names" != "name: $slug" ]]; then fail "$f must declare exactly one 'name: $slug'"; SKILL_FAIL=1; fi
  if ! printf '%s\n' "$frontmatter" | grep -qE '^description:[[:space:]]*[^[:space:]]'; then
    fail "$f missing a 'description:' value"
    SKILL_FAIL=1
  fi
done
[[ $SKILL_FAIL -eq 0 ]] && ok "all $(ls skills | wc -l | tr -d ' ') skills declare matching names and description fields"

sect "3. Agent frontmatter (canonical: flat agents/<name>.md with name + description)"
AGENT_FAIL=0
for f in agents/*.md; do
  if ! head -20 "$f" | grep -q '^name:'; then fail "$f missing 'name:'"; AGENT_FAIL=1; fi
  if ! head -20 "$f" | grep -q '^description:'; then fail "$f missing 'description:'"; AGENT_FAIL=1; fi
done
if compgen -G "agents/*/AGENT.md" > /dev/null; then
  fail "found legacy agents/<name>/AGENT.md folder layout — flatten to agents/<name>.md"
  AGENT_FAIL=1
fi
[[ $AGENT_FAIL -eq 0 ]] && ok "all $(ls agents/*.md 2>/dev/null | wc -l | tr -d ' ') agents have name + description (flat layout)"

sect "4. Command frontmatter"
CMD_FAIL=0
for f in commands/*.md; do
  if ! head -10 "$f" | grep -q '^description:'; then fail "$f missing 'description:'"; CMD_FAIL=1; fi
  if ! head -10 "$f" | grep -q '^argument-hint:'; then printf "  \033[33m⚠\033[0m %s missing argument-hint (recommended)\n" "$f"; fi
done
[[ $CMD_FAIL -eq 0 ]] && ok "all $(ls commands | wc -l | tr -d ' ') commands have description (canonical Claude Code spec — name = filename)"

sect "5. hooks.json schema"
python3 - <<'PY'
import json
h = json.load(open("hooks/hooks.json"))
assert "hooks" in h
for evt, defs in h["hooks"].items():
    for d in defs:
        assert "hooks" in d
        for inner in d["hooks"]:
            assert inner.get("type") == "command"
            assert "command" in inner
print("ok")
PY
ok "hooks.json valid"

sect "6. No-login posture (free lead funnel)"
NO_LOGIN_FAIL=0
if [[ -f .mcp.json ]]; then fail ".mcp.json present — plugin must not ship MCP that gates skills behind login"; NO_LOGIN_FAIL=1; fi
if [[ -d mcp-server ]]; then fail "mcp-server/ present — should not ship with the lead-funnel plugin"; NO_LOGIN_FAIL=1; fi
HITS="$(grep -RIl --include='*.md' 'requires_mcp: true\|OAuth flow\|login required\|sign in to use' skills agents commands 2>/dev/null || true)"
if [[ -n "$HITS" ]]; then
  fail "skills mention login/MCP-gating — plugin must work standalone"
  echo "$HITS" | sed 's/^/        /'
  NO_LOGIN_FAIL=1
fi
[[ $NO_LOGIN_FAIL -eq 0 ]] && ok "no login gating — all skills run locally"

sect "7. claude plugin validate (optional)"
if command -v claude >/dev/null 2>&1; then
  CLAUDE_VALIDATE_LOG="${TMPDIR:-/tmp}/akii-claude-validate.log"
  if claude plugin validate "$ROOT" 2>&1 | tee "$CLAUDE_VALIDATE_LOG" >/dev/null; then
    ok "claude plugin validate passed"
  else
    fail "claude plugin validate failed (see $CLAUDE_VALIDATE_LOG)"
  fi
else
  echo "  (claude CLI not on PATH — skipping)"
fi

sect "8. CTA hook executability"
if [[ -x scripts/akii-cta.sh ]]; then
  ok "CTA script executable"
else
  fail "scripts/akii-cta.sh not executable — run chmod +x"
fi

sect "9. Manifest versions in lockstep"
PLUGIN_V=$(grep -o '"version": *"[^"]*"' .claude-plugin/plugin.json | head -1 | sed -E 's/.*"([^"]+)"$/\1/')
MARKET_V=$(grep -o '"version": *"[^"]*"' .claude-plugin/marketplace.json | head -1 | sed -E 's/.*"([^"]+)"$/\1/')
if [[ "$PLUGIN_V" == "$MARKET_V" ]]; then
  ok "plugin.json + marketplace.json both at $PLUGIN_V"
else
  fail "version drift: plugin.json=$PLUGIN_V vs marketplace.json=$MARKET_V — run scripts/bump-version.sh"
fi

sect "10. Cross-references resolve (skill/agent/command slugs)"
XREF_FAIL=0
SKILL_SLUGS=$(ls -d skills/*/ 2>/dev/null | xargs -n1 basename | sort -u)
AGENT_SLUGS=$(ls agents/*.md 2>/dev/null | xargs -n1 basename | sed 's/\.md$//' | sort -u)
CMD_SLUGS=$(ls commands/*.md 2>/dev/null | xargs -n1 basename | sed 's/\.md$//' | sort -u)
ALL_SLUGS=$(printf '%s\n%s\n%s\n' "$SKILL_SLUGS" "$AGENT_SLUGS" "$CMD_SLUGS" | sort -u)

# Find references like /akii-seo-ai-search-optimizer:<slug> and /<slug> (commands).
# CHANGELOG.md is the project's historical record; it legitimately mentions
# slugs that have since been removed (e.g. migration blocks for removed
# commands). Exclude CHANGELOG.md from the scan so historical references
# don't trip §10. Active runtime references live in skills/agents/commands
# bodies and README — those are checked.
REFS=$(grep -RhoE '/akii-seo-ai-search-optimizer:[a-z0-9-]+' \
        README.md skills agents commands 2>/dev/null \
        | sed 's|/akii-seo-ai-search-optimizer:||' | sort -u)
for ref in $REFS; do
  if ! echo "$ALL_SLUGS" | grep -qx "$ref"; then
    fail "dangling reference: /akii-seo-ai-search-optimizer:$ref (no skill/agent/command with that slug)"
    XREF_FAIL=1
  fi
done
[[ $XREF_FAIL -eq 0 ]] && ok "all /akii-seo-ai-search-optimizer:<slug> references in active surfaces resolve"

sect "11. README counts match filesystem"
COUNT_FAIL=0
SKILL_COUNT=$(ls -d skills/*/ 2>/dev/null | wc -l | tr -d ' ')
AGENT_COUNT=$(ls agents/*.md 2>/dev/null | wc -l | tr -d ' ')
CMD_COUNT=$(ls commands/*.md 2>/dev/null | wc -l | tr -d ' ')
# Look for explicit count claims like "Skills (13)" / "Agents (5)" / "Commands (8)" in README
if ! grep -qE "^### Skills \(${SKILL_COUNT}\)" README.md; then
  fail "README does not say 'Skills (${SKILL_COUNT})' (filesystem has $SKILL_COUNT)"; COUNT_FAIL=1
fi
if ! grep -qE "^### Agents \(${AGENT_COUNT}\)" README.md; then
  fail "README does not say 'Agents (${AGENT_COUNT})' (filesystem has $AGENT_COUNT)"; COUNT_FAIL=1
fi
if ! grep -qE "^### Commands \(${CMD_COUNT}\)" README.md; then
  fail "README does not say 'Commands (${CMD_COUNT})' (filesystem has $CMD_COUNT)"; COUNT_FAIL=1
fi
[[ $COUNT_FAIL -eq 0 ]] && ok "README counts match filesystem (S=$SKILL_COUNT A=$AGENT_COUNT C=$CMD_COUNT)"

sect "12. User-Agent version pinned to plugin.json"
# Catches the recurring drift where curl examples in skill / command bodies
# carry a stale akii-plugin/<version> string. Backend regex still matches any
# version, but the akii.com telemetry layer extracts pluginVersion from the UA
# — stale UA = wrong dashboard labels.
UA_FAIL=0
# Match full semver including optional -prerelease suffix; if we only matched
# X.Y.Z we'd silently accept "akii-plugin/2.2.1-alpha.1" as if it were 2.2.1.
UA_REFS=$(grep -RhoE 'akii-plugin/[0-9]+\.[0-9]+\.[0-9]+(-[A-Za-z0-9.-]+)?' skills/ commands/ 2>/dev/null) || {
  UA_GREP_STATUS=$?
  if [[ $UA_GREP_STATUS -ne 1 ]]; then
    printf 'error: cannot read request User-Agents (grep exit %s)\n' "$UA_GREP_STATUS" >&2
    exit "$UA_GREP_STATUS"
  fi
}
UA_REFS=$(printf '%s\n' "$UA_REFS" | sort -u)
for ua in $UA_REFS; do
  ua_v="${ua#akii-plugin/}"
  if [[ "$ua_v" != "$PLUGIN_V" ]]; then
    fail "stale User-Agent: $ua (plugin.json is $PLUGIN_V) — run scripts/bump-version.sh which rewrites UA strings"
    UA_FAIL=1
  fi
done
[[ $UA_FAIL -eq 0 ]] && ok "all User-Agent strings pinned to $PLUGIN_V"

sect "13. Trigger phrase overlap warning"
# Pairwise comparison of skill descriptions — flag pairs sharing 5+ quoted
# trigger phrases. Filters out phrases inside NOT-carve-out sentences
# ("do not invoke", "not for") so the explicit routing-contract carve-outs
# in v2.2.0 don't create false positives.
python3 - <<'PY'
import glob, re
def positive_triggers(text):
    # Split on sentence boundaries; drop sentences that are explicit carve-outs.
    sentences = re.split(r'(?<=[.!?])\s+', text)
    keep = []
    for s in sentences:
        sl = s.lower()
        if any(marker in sl for marker in (
            'do not invoke', "don't invoke", 'not for', 'never invoke',
            'only when', 'only on', 'do not use this',
        )):
            continue
        keep.append(s)
    body = ' '.join(keep)
    return set(p.strip().lower() for p in re.findall(r'"([^"]{3,60})"', body))

skills = {}
for f in sorted(glob.glob("skills/*/SKILL.md")):
    head = open(f).read(2000)
    m = re.search(r'^description:\s*(.+?)(?=^---|\n\n)', head, re.M | re.S)
    if m:
        skills[f.split('/')[1]] = positive_triggers(m.group(1))

names = list(skills)
warned = 0
for i, a in enumerate(names):
    for b in names[i+1:]:
        overlap = skills[a] & skills[b]
        if len(overlap) >= 5:
            print(f"  \033[33m⚠\033[0m {a} ↔ {b} share {len(overlap)} positive trigger phrases: {sorted(overlap)[:3]}…")
            warned += 1
if warned == 0:
    print("  \033[32m✓\033[0m no high-overlap skill pairs (threshold: 5+ shared positive triggers; NOT-carve-outs excluded)")
PY

sect "14. Local visibility analysis has no hosted-score dependency"
python3 - <<'PY'
from pathlib import Path
import re

paths = [Path(name) for name in (
    'README.md', 'AUTHORITIES.md', 'SECURITY.md', 'COMPATIBILITY.md',
    '.claude-plugin/plugin.json', 'assets/README.md',
)]
for directory in ('skills', 'agents', 'commands'):
    paths.extend(Path(directory).rglob('*.md'))

for path in paths:
    text = path.read_text()
    assert not re.search(r'/ai-visibility-score\b|Akii AI Visibility Score|Akii Score:', text), (
        f'{path}: obsolete hosted-score request, command, report, or promise'
    )

skill = Path('skills/ai-visibility/SKILL.md').read_text()
for retained in (
    'Per-engine signal correlations', 'Zero-signal hard stop', 'Signals consulted:',
    'mcp__plugin_marketing_ahrefs__brand-radar-', 'mcp__Apify__',
    'WebSearch', 'WebFetch', '30-day plan', 'schema-markup', 'insufficient signal data',
):
    assert retained in skill, f'ai-visibility lost its independent analysis: {retained}'
assert 'proxy estimate' in skill and 'Never invent per-engine numbers' in skill
print('ok')
PY
ok "hosted-score callers absent; independent local signal analysis retained"

echo
if [[ $FAILED -gt 0 ]]; then
  printf "\033[31m%d check(s) failed\033[0m\n" "$FAILED"
  exit 1
fi
printf "\033[32mAll pre-submission checks passed.\033[0m\n"
