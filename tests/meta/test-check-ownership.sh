#!/usr/bin/env bash
# Behavior test for make/check-ownership.sh (the T13 ownership gate, ADR-015).
#
# Builds a small synthetic repository (three released plugins, one planned, a
# template skill, a marketplace, README, PILLARS and a registry) that passes
# every rule, then breaks one thing per case and checks that exactly the named
# rule fails and every other rule still passes. Also covers table edge cases:
# CRLF line endings, rows without a trailing pipe, bold and padded cells, tabs
# and non-ASCII text in cells, a missing or repeated marker, a header-only table
# (allowed only for Reserved) and a row with the wrong number of cells.
#
# Runs with the default awk and every other awk found (mawk, gawk, BWK awk).
# The cases run in parallel: each awk's cases are split into shards, as many in
# all as there are cores (ASCENT_TEST_JOBS=<n> sets the number; make test-mutants
# sets 1), each on its own copy of the fixture, and the results are added up.
# Usage: test-check-ownership.sh [CHECKER]   (defaults to make/check-ownership.sh)
# Prints "test-check-ownership: N/N PASS" last (make/test-plugins.sh T13.0).
# Portable: bash 3.2+, GNU/Linux and BSD/macOS.

set -u
WORK="$(mktemp -d)"; trap 'rm -rf "$WORK"' EXIT INT TERM
HERE="$(cd "$(dirname "$0")" && pwd)"
CHK="${1:-$HERE/../../make/check-ownership.sh}"
[ -f "$CHK" ] || { echo "test-check-ownership: missing $CHK"; echo "test-check-ownership: 0/1 PASS"; exit 1; }

PASS=0; FAIL=0
# A shard runs every case's setup but checks only its own cases: SKIP=1 makes
# run, expect, edit, ok and bad do nothing, so each check counts in exactly one shard.
SKIP=0; NCASE=0; OWNED=0; SHARD=0; NSHARD=1; RC=0
ok()  { [ "$SKIP" = 1 ] || PASS=$((PASS + 1)); }
bad() { [ "$SKIP" = 1 ] || { FAIL=$((FAIL + 1)); printf "FAIL  [%s] %s\n" "$AWKNAME" "$1"; }; }

# ---------------------------------------------------------------------------
# The fixture: everything agrees. Built once, into $PRISTINE; each case copies it.
F="$WORK/fixture"
build_fixture() {
  rm -rf "$F"; mkdir -p "$F"
  mk() { mkdir -p "$(dirname "$F/$1")"; cat > "$F/$1"; }
  pj() { mk "plugins/$1/.claude-plugin/plugin.json" <<J
{
  "name": "$1",
  "version": "$2",
  "description": "fixture"
}
J
  }
  pj ascent-alpha 0.2.0
  pj ascent-beta 0.1.0
  pj ascent-delivery 0.1.2
  mk plugins/ascent-alpha/skills/alpha-review/SKILL.md <<'M'
---
name: alpha-review
---
# Alpha review

Severity follows the rules in [rules](../../references/rules.md). Hand secrets → ascent-beta.
M
  mk plugins/ascent-alpha/skills/alpha-check/SKILL.md <<'M'
---
name: alpha-check
---
# Alpha check
M
  mk plugins/ascent-alpha/agents/alpha-reviewer.md <<'M'
---
name: alpha-reviewer
description: >-
  Use when a read-only alpha review is needed, or as a delivery-loop review lens
  for alpha changes.
tools: Read, Grep, Glob
---
Return findings in the delivery-loop format.
M
  mk plugins/ascent-alpha/references/rules.md <<'M'
# Rules

| Id | Severity | Rule |
|---|---|---|
| AL-R1 | High | The first rule |
| AL-R2 | Low | The second rule, café-safe |
M
  mk plugins/ascent-alpha/references/contract-template.yml <<'M'
# .ascent/contract.yml: the alpha: section
version: 1

alpha:
  maturity_target: enterprise
M
  mk plugins/ascent-alpha/scripts/check-alpha.sh <<'M'
#!/usr/bin/env bash
# Rules:
#   AL-R1  High    the first rule
#   AL-R2  Low     the second rule
# Catalogue entries AL-K1 onward are listed in rules.md.
echo ok
M
  mk plugins/ascent-beta/skills/beta-audit/SKILL.md <<'M'
---
name: beta-audit
---
# Beta audit
M
  mk plugins/ascent-delivery/skills/delivery-loop/SKILL.md <<'M'
---
name: delivery-loop
---
# Delivery loop

### Step 4 — Review

| Lens | Providers, first installed wins | Otherwise |
|---|---|---|
| Correctness | `engineering:code-review` | fallback prompt |
| Alpha | `ascent-alpha:alpha-reviewer`, `other:alpha-skill` | fallback prompt |

Then verify.

| Lens | Unrelated later table |
|---|---|
| Not checked | — |
M
  mk plugins/ascent-delivery/skills/delivery-loop/references/review-lenses.md <<'M'
# Review lenses

| Lens | Providers, first installed wins | Fallback |
|---|---|---|
| Correctness | `engineering:code-review` | [Correctness](#correctness) |
| Alpha | `ascent-alpha:alpha-reviewer`, `other:alpha-skill` | [Alpha](#alpha) |
M
  mk plugins/ascent-delivery/README.md <<'M'
# ascent-delivery

| Lens | Providers, first installed wins |
|---|---|
| Correctness | `engineering:code-review` |
| Alpha | `ascent-alpha:alpha-reviewer`, `other:alpha-skill` |
M
  mk plugins/ascent-delivery/hooks/operator-boundary.sh <<'M'
#!/usr/bin/env bash
exit 0
M
  mk .claude-plugin/marketplace.json <<'J'
{
  "name": "fixture",
  "owner": { "name": "fixture" },
  "plugins": [
    { "name": "ascent-alpha", "source": "./plugins/ascent-alpha", "version": "0.2.0" },
    {
      "name": "ascent-beta",
      "source": "./plugins/ascent-beta",
      "version": "0.1.0"
    },
    {
      "name": "ascent-delivery",
      "source": "./plugins/ascent-delivery",
      "version": "0.1.2"
    }
  ]
}
J
  mk skills/lloydbriantech-ascent/SKILL.md <<'M'
---
name: lloydbriantech-ascent
version: 9.9.0
---
M
  mk skills/lloydbriantech-ascent/assets/template/.claude/skills/ascent-tpl/SKILL.md <<'M'
# template skill
M
  mk Makefile <<'M'
FRAMEWORK_VERSION := 9.9.0
M
  mk make/test-mutants.sh <<'M'
plugin_case P1-a T13.2 README.md 's/a/b/'
plugin_case P2-b T13.2 README.md 's/b/c/'
plugin_case_rm P3-c T13.1 docs/framework/OWNERSHIP.md
T13_SELFTEST=1 plugin_case P5-e T13.0 make/check-ownership.sh 's/a/b/'
plugin_case() { :; }
M
  mk make/mutants.tsv <<'M'
# id	file	expr	test	description
M1	a.sh	s/a/b/	test-a.sh	one
M
  mk docs/framework/DECISIONS/ADR-001-first.md <<'M'
# ADR-001
M
  mk docs/framework/DECISIONS/ADR-002-second.md <<'M'
# ADR-002
M
  mk docs/framework/DECISIONS/INDEX.md <<'M'
# Index
M
  mk tests/plugins/ascent-alpha/test-check-alpha.sh <<'M'
# alpha test
M
  mk skills/lloydbriantech-ascent/assets/template/tests/skills/test-ascent-tpl.sh <<'M'
# template test
M
  mk docs/framework/CAPABILITY-MAP.md <<'M'
# Capability map

> Counts from the repository at v9.9.0.

| **3**<br>plugins released | **5**<br>plugin skills, agents and hooks | **1**<br>skills in every scaffolded project | **2**<br>behavior-test suites | **5**<br>negative controls | **2**<br>decision records |
|:---:|:---:|:---:|:---:|:---:|:---:|

### `ascent-alpha` 0.2.0 · ✅ Released v9.1.0
### `ascent-beta` 0.1.0 · ✅ Released v9.2.0
### `ascent-delivery` 0.1.2 · ✅ Released v9.3.0

| Component | Kind | Version | Status | Since |
|---|---|---|---|---|
| `ascent-alpha` | Plugin · 2 skills, 1 agent | 0.2.0 | ✅ Released | v9.1.0 |
| `ascent-beta` | Plugin · 1 skill | 0.1.0 | ✅ Released | v9.2.0 |
| `ascent-delivery` | Plugin · 1 skill | 0.1.2 | ✅ Released | v9.3.0 |
| `lloydbriantech-ascent` | Parent skill · 9 roles, 1 embedded skills | 9.9.0 | ✅ Released | v9.0.0 |
M
  for theme in light dark; do mk docs/assets/ascent-banner-$theme.svg <<'M'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1280 356" role="img">
  <desc>Fixture banner. 3 plugins, 5 components, 1 project skills, 2 test suites, 5 negative controls, 2 ADRs.</desc>
  <text x="80" y="150" font-size="88">FIXTURE</text>
  <text x="84" y="280" font-size="20" fill="#0B6E4F">alpha · beta · delivery</text>
  <text x="84" y="314" font-size="20" fill="#0B6E4F">3 plugins · 5 components · 1 project skills · 2 test suites · 5 negative controls · 2 ADRs</text>
</svg>
M
  done
  mk README.md <<'M'
# Fixture

<img alt="Fixture banner. 3 plugins, 5 components, 1 project skills, 2 test suites, 5 negative controls, 2 ADRs." src="docs/assets/ascent-banner-light.svg">
<img alt="Plugins: 3" src="https://img.shields.io/badge/plugins-3-0b6e4f">

> [!TIP]
> **New in v9.9.0:** alpha checks run on every change.

## Plugins for any repository

| Plugin | Version | Pillars | Ask | What it does |
|---|---|---|---|---|
| [`ascent-alpha`](plugins/ascent-alpha/README.md) | 0.2.0 | Resilience | "alpha?" | Alpha |
| [`ascent-beta`](plugins/ascent-beta/README.md) | 0.1.0 | Trust | "beta?" | Beta |
| [`ascent-delivery`](plugins/ascent-delivery/README.md) | 0.1.2 | Value | "ship" | Delivery |

## Status and roadmap

| | What | Status |
|---|---|---|
| **Now** | v9.9.0: alpha checks run on every change | Released |
| **Next** | Beta checks for the running service | Planned |

| Release | Date | What changed for you |
|---|---|---|
| v9.9.0 | Dec 6, 2026 | Alpha checks run on every change |
| v0.1–v9.8 | 2026 | The foundation |

## Documentation

| Ask | Read |
|---|---|
| `SKILL.md` and AL-R1 | [the skill](skills/lloydbriantech-ascent/SKILL.md) |
M
  mk CHANGELOG.md <<'M'
# Changelog

## [Unreleased]

## [9.9.0] — 2026-12-06

**In short:** alpha checks run on every change.

## [0.4.31] — 2026-12-04

**Older releases need no In short line.**
M
  mk docs/framework/PILLARS.md <<'M'
# Pillars

| Attribute | Checked by |
|---|---|
| Alpha-ness | `ascent-alpha` (`alpha-review`, `alpha-check`), AL-R1 |
| Templates | `ascent-tpl`, `ascent-delivery` (definition of done) |
| Planned | `ascent-gamma` |
| Bare names | `beta-audit`, `alpha-reviewer` |

Text outside the table naming `ascent-unknown` is not checked.
M
  mk docs/framework/OWNERSHIP.md <<'M'
# Ownership registry

<!-- ownership:signals:start -->
| Signal | Plugin | Why |
|---|---|---|
| alpha files | `ascent-alpha` | alpha |
| secrets | `ascent-beta` | beta |
| git | `ascent-delivery` | delivery |
<!-- ownership:signals:end -->

<!-- ownership:plugins:start -->
| Plugin | Code | Status | Build | Contract section | Severity marker |
|---|---|---|---|---|---|
| `ascent-alpha` | `AL` | released | hand-written | `alpha` | — |
| `ascent-beta` | `BE` | released | generated | — | — |
| `ascent-delivery` | `DEL` | released | hand-written | — | — |
| `ascent-gamma` | `GA` | planned | hand-written | `gamma` | — |
<!-- ownership:plugins:end -->

<!-- ownership:components:start -->
| Plugin | Kind | Name |
|---|---|---|
| `ascent-alpha` | skill | `alpha-review` |
| `ascent-alpha` | skill | `alpha-check` |
| `ascent-alpha` | agent | `alpha-reviewer` |
| `ascent-beta` | skill | `beta-audit` |
| `ascent-delivery` | skill | `delivery-loop` |
| `ascent-delivery` | hook | `operator-boundary` |
<!-- ownership:components:end -->

<!-- ownership:families:start -->
| Prefix | Plugin | Kind | Defined in |
|---|---|---|---|
| `AL-R` | `ascent-alpha` | rule | `plugins/ascent-alpha/scripts/check-alpha.sh` |
| `AL-K` | `ascent-alpha` | catalogue | `plugins/ascent-alpha/scripts/check-alpha.sh` |
| `T` | — | internal | `README.md` |
<!-- ownership:families:end -->

<!-- ownership:reserved:start -->
| Reserved | For | Release |
|---|---|---|
| `GA-X` | `ascent-gamma` | v9.9.9 |
<!-- ownership:reserved:end -->

<!-- ownership:domains:start -->
| Domain | Target owner | Test-present owner | Status |
|---|---|---|---|
| alpha things | `ascent-alpha` | `ascent-alpha` | released |
| gamma things | — | `ascent-gamma` | planned |
| templated things | operator | `ascent-tpl` | released |
<!-- ownership:domains:end -->

<!-- ownership:lenses:start -->
| Lens | Providers, first installed wins | Fallback |
|---|---|---|
| Correctness | `engineering:code-review` | fallback prompt |
| Alpha | `ascent-alpha:alpha-reviewer`, `other:alpha-skill` | fallback prompt |
<!-- ownership:lenses:end -->
M
}

# ---------------------------------------------------------------------------
# Helpers. edit FILE SED — the case is void (and fails) when sed changes nothing.
edit() {
  [ "$SKIP" = 1 ] && return 0
  sed -e "$2" "$F/$1" > "$WORK/edit" || { bad "$CASE: sed failed on $1"; return 1; }
  if cmp -s "$WORK/edit" "$F/$1"; then bad "$CASE: anchor miss in $1 ($2)"; return 1; fi
  cat "$WORK/edit" > "$F/$1"
}
run() { [ "$SKIP" = 1 ] && return 0; PATH="$SHIM:$PATH" bash "$CHK" "$F" > "$WORK/out" 2>&1; RC=$?; }
# expect RULE — only RULE fails (all twelve rules still print), exit 1; "none" — all pass, exit 0
expect() {
  [ "$SKIP" = 1 ] && return 0
  run
  local fails n
  fails=$(sed -n 's/^FAIL  \(T13\.[0-9]*\) .*/\1/p' "$WORK/out" | tr '\n' ' ' | sed 's/ $//')
  n=$(grep -cE '^(PASS|FAIL)  T13\.[0-9]+ ' "$WORK/out")
  if [ "$1" = none ]; then
    if [ -z "$fails" ] && [ "$RC" -eq 0 ] && [ "$n" -eq 12 ]; then ok
    else bad "$CASE: expected all 12 to pass, got rc=$RC n=$n fails='$fails': $(grep '^FAIL' "$WORK/out" | head -2 | tr '\n' ';')"; fi
  elif [ "$fails" = "$1" ] && [ "$RC" -eq 1 ] && [ "$n" -eq 12 ]; then
    if [ -n "${2:-}" ] && ! grep "^FAIL  ${1%% *} " "$WORK/out" | grep -qF -- "$2"; then bad "$CASE: $1 failed without '$2': $(grep "^FAIL  ${1%% *} " "$WORK/out")"; else ok; fi
  else bad "$CASE: expected only $1 to fail, got rc=$RC n=$n fails='$fails': $(grep '^FAIL' "$WORK/out" | head -3 | tr '\n' ';')"; fi
}
build() { rm -rf "$F"; cp -R "$PRISTINE" "$F"; }
c() {  # NAME — start a case; it is this shard's when its number falls to the shard
  CASE="$1"; NCASE=$((NCASE + 1))
  if [ $(((NCASE - 1) % NSHARD)) -eq "$SHARD" ]; then
    SKIP=0; OWNED=$((OWNED + 1)); F="$WORK/fixture"; exec 2>&3; build
  else
    # another shard's case: its setup lines run, quietly, on a scratch copy never checked
    SKIP=1; F="$WORK/skip"; exec 2>/dev/null
  fi
}

matrix() {
  CASE=help; PATH="$SHIM:$PATH" bash "$CHK" --help > "$WORK/out" 2>&1
  if [ $? -eq 0 ] && grep -q 'Usage: check-ownership.sh' "$WORK/out"; then ok; else bad "help: no usage"; fi

  c clean; expect none
  c crlf; sed 's/$/\r/' "$F/docs/framework/OWNERSHIP.md" > "$WORK/crlf" && cat "$WORK/crlf" > "$F/docs/framework/OWNERSHIP.md"; expect none
  c no-trailing-pipe; edit docs/framework/OWNERSHIP.md 's/^\(| `ascent-[a-z]*` | skill | `[a-z-]*`\) |$/\1/' && expect none
  c bold-padded; edit docs/framework/OWNERSHIP.md 's/^| `ascent-beta` | `BE` |/|   **`ascent-beta`**   |  `BE`  |/' && expect none
  c tab-in-cell; edit docs/framework/OWNERSHIP.md "s/^| alpha files |/|	alpha	files	|/" && expect none
  c unicode-cell; edit docs/framework/OWNERSHIP.md 's/^| alpha things |/| alpha things — café |/' && expect none

  # T13.1 registry
  c no-registry; rm "$F/docs/framework/OWNERSHIP.md"; run
  if [ "$RC" -eq 1 ] && grep -q '^FAIL  T13.1 registry: docs/framework/OWNERSHIP.md not found' "$WORK/out"; then ok; else bad "$CASE: $(head -1 "$WORK/out")"; fi
  c no-end-marker; edit docs/framework/OWNERSHIP.md '/<!-- ownership:reserved:end -->/d' && expect T13.1 "reserved: needs one start and one end marker"
  c two-tables; printf '\n<!-- ownership:reserved:start -->\n| A | B | C |\n|---|---|---|\n<!-- ownership:reserved:end -->\n' >> "$F/docs/framework/OWNERSHIP.md"; expect T13.1 "found 2 and 2"
  c header-only; edit docs/framework/OWNERSHIP.md '/^| [a-z]* things |/d' && expect T13.1 "domains: table has no rows"
  c reserved-empty; edit docs/framework/OWNERSHIP.md '/^| `GA-X` /d' && expect none
  c cell-count; edit docs/framework/OWNERSHIP.md 's/^| `GA-X` | `ascent-gamma` | v9.9.9 |/| `GA-X` | `ascent-gamma` |/' && expect T13.1 "row has 2 cells, header has 3"

  c row-without-pipe; edit docs/framework/OWNERSHIP.md 's/^| `GA-X` | `ascent-gamma` | v9.9.9 |$/`GA-X` | `ascent-gamma` | v9.9.9 |/' && expect T13.1 "reserved: line is not a table row"

  # T13.2 plugins
  c dir-without-row; mkdir -p "$F/plugins/ascent-rogue"; expect T13.2 "plugins/ascent-rogue has no released row"
  c row-without-dir; rm -rf "$F/plugins/ascent-beta"; edit .claude-plugin/marketplace.json 's/"ascent-beta"/"ascent-zzz"/'; edit README.md '/ascent-beta/d'; edit docs/framework/PILLARS.md 's/`beta-audit`, //'
  edit docs/framework/OWNERSHIP.md '/| `ascent-beta` | skill |/d' && expect "T13.2 T13.11" "released ascent-beta has no plugins/ascent-beta directory"
  c market-extra; edit .claude-plugin/marketplace.json 's/"ascent-beta",/"ascent-beta2",/' && expect T13.2 "released ascent-beta has no marketplace entry"
  c planned-with-dir; mkdir -p "$F/plugins/ascent-gamma"; expect T13.2 "planned ascent-gamma already has a plugins/ascent-gamma directory"
  c bad-status; edit docs/framework/OWNERSHIP.md 's/| `GA` | planned |/| `GA` | maybe |/' && expect T13.2 'unknown status "maybe"'
  c bad-build; edit docs/framework/OWNERSHIP.md 's/| released | generated |/| released | magic |/' && expect T13.2 'unknown build "magic"'
  c market-only-entry; edit .claude-plugin/marketplace.json 's#^    { "name": "ascent-alpha", "source": "./plugins/ascent-alpha", "version": "0.2.0" },$#&\
    { "name": "ascent-zeta", "source": "./plugins/ascent-zeta" },#' && expect T13.2 "marketplace entry ascent-zeta has no released row"
  c market-nested-name; edit .claude-plugin/marketplace.json 's#^      "name": "ascent-beta",$#&\
      "author": { "name": "someone", "url": "https://example.invalid/{x}" },#' && expect none
  c market-missing; rm "$F/.claude-plugin/marketplace.json"; expect T13.2 "marketplace.json not found"
  c plugin-row-twice; edit docs/framework/OWNERSHIP.md 's/^| `ascent-gamma` | `GA` | planned | hand-written | `gamma` | — |$/&\
| `ascent-gamma` | `GB` | planned | hand-written | — | — |/' && expect T13.2 "two plugin rows for ascent-gamma"
  c signal-not-released; edit docs/framework/OWNERSHIP.md 's/^| git | `ascent-delivery` | delivery |$/&\
| gamma files | `ascent-gamma` | gamma |/' && expect T13.2 "signal row names ascent-gamma, which is not a released plugin"
  c no-signal; edit docs/framework/OWNERSHIP.md '/^| secrets | /d' && expect T13.2 "released ascent-beta has no signal"

  # T13.3 components
  c skill-unregistered; mkdir -p "$F/plugins/ascent-beta/skills/beta-extra"; expect T13.3 "skill ascent-beta:beta-extra is not registered"
  c agent-missing; rm "$F/plugins/ascent-alpha/agents/alpha-reviewer.md"; expect "T13.3 T13.11" "registered agent ascent-alpha:alpha-reviewer does not exist"
  c hook-unregistered; printf '#!/bin/sh\n' > "$F/plugins/ascent-delivery/hooks/second.sh"; expect T13.3 "hook ascent-delivery:second is not registered"
  c component-twice; edit docs/framework/OWNERSHIP.md 's/^\(| `ascent-beta` | skill | `beta-audit` |\)$/\1\
\1/' && expect T13.3 "two rows for ascent-beta:beta-audit"

  # T13.4 codes, families and reserved names
  c code-twice; edit docs/framework/OWNERSHIP.md 's/| `GA` | planned/| `AL` | planned/' && expect T13.4 "two plugins share the code AL"
  c family-wrong-code; edit docs/framework/OWNERSHIP.md 's/^| `AL-K` | `ascent-alpha`/| `AL-K` | `ascent-beta`/' && expect T13.4 "does not start with ascent-beta's code BE-"
  c family-undefined; edit plugins/ascent-alpha/scripts/check-alpha.sh 's/AL-K1 onward/later entries/' && expect T13.4 "never mentions AL-K1"
  c family-file-missing; edit docs/framework/OWNERSHIP.md 's#`plugins/ascent-alpha/scripts/check-alpha.sh` |$#`plugins/ascent-alpha/scripts/gone.sh` |#' && expect T13.4 "defining file plugins/ascent-alpha/scripts/gone.sh not found"
  c family-twice; edit docs/framework/OWNERSHIP.md 's/^\(| `AL-R` | .*\)$/\1\
\1/' && expect T13.4 "two families share the prefix AL-R"
  c reserved-taken; edit docs/framework/OWNERSHIP.md 's/^\(| `AL-K` | `ascent-alpha` | catalogue |\)\(.*\)$/\1\2\
| `GA-X` | `ascent-alpha` | catalogue |\2/' && expect T13.4 "family GA-X is reserved for ascent-gamma, used by ascent-alpha"
  c no-code; edit docs/framework/OWNERSHIP.md 's/^| `ascent-gamma` | `GA` |/| `ascent-gamma` | — |/' && expect T13.4 "ascent-gamma has no code"
  c reserved-twice; edit docs/framework/OWNERSHIP.md 's/^| `GA-X` | `ascent-gamma` | v9.9.9 |$/&\
&/' && expect T13.4 "reserved twice: GA-X"
  c internal-two-letters; edit docs/framework/OWNERSHIP.md 's/^| `T` | — | internal/| `TT` | — | internal/' && expect T13.4 "internal family TT is not one capital letter"
  c family-format; edit docs/framework/OWNERSHIP.md 's#^| `AL-K` | .*$#&\
| `AL-` | `ascent-alpha` | rule | `plugins/ascent-alpha/scripts/check-alpha.sh` |#' && expect T13.4 "family AL- is not <CODE>-<letters>"
  c family-unknown-kind; edit docs/framework/OWNERSHIP.md 's#^| `AL-K` | .*$#&\
| `AL-Q` | `ascent-alpha` | rules | `plugins/ascent-alpha/scripts/check-alpha.sh` |#' && expect T13.4 'family AL-Q has unknown kind "rules"'
  c reserved-unregistered; edit docs/framework/OWNERSHIP.md 's/^| `GA-X` | `ascent-gamma` | v9.9.9 |$/&\
| `OM-X` | `ascent-omega` | v9.9.9 |/' && expect T13.4 "reserved OM-X is for unregistered plugin ascent-omega"
  c internal-with-plugin; edit docs/framework/OWNERSHIP.md 's/^| `T` | — | internal/| `T` | `ascent-alpha` | internal/' && expect T13.4 "internal family T names a plugin"
  c reserved-wrong-code; edit docs/framework/OWNERSHIP.md 's/^| `GA-X` |/| `AL-X` |/' && expect T13.4 "reserved AL-X does not start with ascent-gamma's code GA-"

  # T13.5 contract sections
  c extra-section; printf '\nbeta:\n  x: 1\n' >> "$F/plugins/ascent-alpha/references/contract-template.yml"; expect T13.5 "declares 'alpha beta', registry says 'alpha'"
  c section-twice; edit docs/framework/OWNERSHIP.md 's/| generated | — |/| generated | `alpha` |/'
  printf 'version: 1\nalpha:\n' > "$F/plugins/ascent-beta/contract.tmp"; mkdir -p "$F/plugins/ascent-beta/references"; mv "$F/plugins/ascent-beta/contract.tmp" "$F/plugins/ascent-beta/references/contract-template.yml"
  expect T13.5 "two plugins claim the contract section alpha"

  # T13.6 markers
  c marker-planned; edit plugins/ascent-alpha/skills/alpha-review/SKILL.md 's/→ ascent-beta/→ ascent-gamma/' && expect T13.6 "marker → ascent-gamma names no released plugin"

  # T13.7 domains
  c domain-twice; edit docs/framework/OWNERSHIP.md 's/^| gamma things |/| alpha things |/' && expect T13.7 "two rows for the domain alpha things"
  c domain-owner-unknown; edit docs/framework/OWNERSHIP.md 's/^| alpha things | `ascent-alpha`/| alpha things | `ascent-omega`/' && expect T13.7 "owner ascent-omega is not a registered plugin"
  c domain-bad-status; edit docs/framework/OWNERSHIP.md 's/^| alpha things | `ascent-alpha` | `ascent-alpha` | released |/| alpha things | `ascent-alpha` | `ascent-alpha` | maybe |/' && expect T13.7 'alpha things: unknown status "maybe"'
  c domain-released-planned-owner; edit docs/framework/OWNERSHIP.md 's/^| gamma things | — | `ascent-gamma` | planned |/| gamma things | — | `ascent-gamma` | released |/' && expect T13.7 "owner ascent-gamma is planned"

  # T13.8 lenses
  c lens-drift; edit plugins/ascent-delivery/skills/delivery-loop/references/review-lenses.md '/^| Alpha |/d' && expect T13.8 "review-lenses.md lacks: Alpha"
  c lens-order; edit plugins/ascent-delivery/README.md 's/`ascent-alpha:alpha-reviewer`, `other:alpha-skill`/`other:alpha-skill`, `ascent-alpha:alpha-reviewer`/' && expect T13.8 "README.md has, registry lacks: Alpha other:alpha-skill,ascent-alpha:alpha-reviewer"
  c lens-later-table-ignored; edit plugins/ascent-delivery/skills/delivery-loop/SKILL.md 's/^| Not checked | — |/| Not checked | `x:y` |/' && expect none
  c lens-header-padded; edit plugins/ascent-delivery/README.md 's/^| Lens | Providers/|  **Lens**  | Providers/' && expect none
  c lens-no-table; edit plugins/ascent-delivery/skills/delivery-loop/SKILL.md 's/^| Lens |/| Lenses |/' && expect T13.8 "SKILL.md has no lens table"
  c lens-agent-unprovided; edit docs/framework/OWNERSHIP.md 's/^| Alpha | `ascent-alpha:alpha-reviewer`, `other:alpha-skill` |/| Alpha | `other:alpha-skill` |/'
  for f in plugins/ascent-delivery/skills/delivery-loop/SKILL.md plugins/ascent-delivery/skills/delivery-loop/references/review-lenses.md plugins/ascent-delivery/README.md; do
    edit "$f" 's/`ascent-alpha:alpha-reviewer`, //'
  done
  expect T13.8 "agent ascent-alpha:alpha-reviewer calls itself a delivery-loop review lens but provides none"
  c lens-provider-unregistered; edit docs/framework/OWNERSHIP.md 's/^| Correctness | `engineering:code-review` |/| Correctness | `ascent-beta:beta-reviewer` |/'
  for f in plugins/ascent-delivery/skills/delivery-loop/SKILL.md plugins/ascent-delivery/skills/delivery-loop/references/review-lenses.md plugins/ascent-delivery/README.md; do
    edit "$f" 's/^| Correctness | `engineering:code-review` |/| Correctness | `ascent-beta:beta-reviewer` |/'
  done
  expect T13.8 "provider ascent-beta:beta-reviewer is not a registered skill or agent"

  # T13.9 docs
  c readme-version; edit README.md 's/^\(| \[`ascent-beta`\]([^)]*)\) | 0.1.0 |/\1 | 0.0.9 |/' && expect T13.9 "README says ascent-beta 0.0.9, plugin.json says 0.1.0"
  c readme-missing; edit README.md '/^| \[`ascent-delivery`\]/d' && expect T13.9 "README plugin table has no row for ascent-delivery"
  c pillars-unknown; edit docs/framework/PILLARS.md 's/^| Planned | `ascent-gamma` |/| Planned | `ascent-omega` |/' && expect T13.9 "PILLARS names ascent-omega"
  c pillars-bare-name; edit docs/framework/PILLARS.md 's/`beta-audit`, `alpha-reviewer`/`beta-audits`, `alpha-reviewer`/' && expect T13.9 "PILLARS names beta-audits, which is not a registered skill or agent"
  c pillars-component; edit docs/framework/PILLARS.md 's/`alpha-check`)/`alpha-gone`)/' && expect T13.9 "PILLARS names ascent-alpha (alpha-gone)"

  # T13.10 id format
  c unqualified-cell; edit plugins/ascent-alpha/references/rules.md 's/^| AL-R2 |/| R2 |/' && expect T13.10 "unqualified id cell | R2 |"
  c unqualified-bold-cell; edit plugins/ascent-alpha/references/rules.md 's/^| AL-R2 |/| **R2** |/' && expect T13.10 "unqualified id cell"
  c unqualified-backtick-cell; edit plugins/ascent-alpha/references/rules.md 's/^| AL-R2 |/| `R2` |/' && expect T13.10 "unqualified id cell"
  c pillars-prefix; edit docs/framework/PILLARS.md 's/), AL-R1 |$/), AL-Q1 |/' && expect T13.10 "id prefix AL-Q is not a registered or reserved family"
  c unqualified-header; edit plugins/ascent-alpha/scripts/check-alpha.sh 's/^#   AL-R2  Low /#   R2  Low /' && expect T13.10 "unqualified header id R2"
  c unknown-prefix; edit plugins/ascent-alpha/references/rules.md 's/^| AL-R2 |/| AL-Q2 |/' && expect T13.10 "id prefix AL-Q is not a registered or reserved family"
  c reserved-prefix-ok; edit plugins/ascent-alpha/skills/alpha-check/SKILL.md 's/^# Alpha check$/# Alpha check (GA-X1 later)/' && expect none

  # T13.11 capability map, the banner and its figures
  c map-missing; rm "$F/docs/framework/CAPABILITY-MAP.md"; expect T13.11 "docs/framework/CAPABILITY-MAP.md not found"
  if grep '^FAIL  T13.11' "$WORK/out" | grep -q 'README.md says'; then bad "map-missing: the README's figures were judged without the plugins: $(grep '^FAIL  T13.11' "$WORK/out")"; else ok; fi
  c map-row-version; edit docs/framework/CAPABILITY-MAP.md 's/^| `ascent-beta` | Plugin · 1 skill | 0.1.0 |/| `ascent-beta` | Plugin · 1 skill | 0.1.1 |/' && expect T13.11 "the map says ascent-beta 0.1.1, plugin.json says 0.1.0"
  c map-row-missing; edit docs/framework/CAPABILITY-MAP.md '/^| `ascent-beta` | Plugin/d' && expect T13.11 "the map's table has no row for ascent-beta"
  c map-skill-count; edit docs/framework/CAPABILITY-MAP.md 's/Plugin · 2 skills, 1 agent/Plugin · 3 skills, 1 agent/' && expect T13.11 "the map says ascent-alpha has 3 skill(s), the plugin has 2"
  c map-agent-dropped; edit docs/framework/CAPABILITY-MAP.md 's/Plugin · 2 skills, 1 agent/Plugin · 2 skills/' && expect T13.11 "the map says ascent-alpha has 0 agent(s), the plugin has 1"
  c map-two-digit-count; mkdir -p "$F/plugins/ascent-beta/skills"; for i in 2 3 4 5 6 7 8 9 10 11 12; do mkdir -p "$F/plugins/ascent-beta/skills/beta-$i"; echo x > "$F/plugins/ascent-beta/skills/beta-$i/SKILL.md"
    printf '| `ascent-beta` | skill | `beta-%s` |\n' "$i" > "$WORK/row"; sed "/^| \`ascent-beta\` | skill | \`beta-audit\` |\$/r $WORK/row" "$F/docs/framework/OWNERSHIP.md" > "$WORK/own" && cat "$WORK/own" > "$F/docs/framework/OWNERSHIP.md"; done
  edit docs/framework/CAPABILITY-MAP.md 's/^| `ascent-beta` | Plugin · 1 skill |/| `ascent-beta` | Plugin · 2 skills |/' && expect T13.11 "the map says ascent-beta has 2 skill(s), the plugin has 12"
  c map-heading-version; edit docs/framework/CAPABILITY-MAP.md 's/^### `ascent-delivery` 0.1.2 ·/### `ascent-delivery` 0.1.1 ·/' && expect T13.11 "the map's ascent-delivery heading says 0.1.1, plugin.json says 0.1.2"
  c map-parent-version; edit docs/framework/CAPABILITY-MAP.md 's/ 1 embedded skills | 9.9.0 |/ 1 embedded skills | 9.8.0 |/' && expect T13.11 "the map says lloydbriantech-ascent 9.8.0, the Makefile says 9.9.0"
  c map-counts-from; edit docs/framework/CAPABILITY-MAP.md 's/at v9.9.0\./at v9.8.0./' && expect T13.11 "the map counts from v9.8.0, the Makefile says 9.9.0"
  c template-skill-added; mkdir -p "$F/skills/lloydbriantech-ascent/assets/template/.claude/skills/ascent-tpl2"; expect T13.11 "the template has 2"
  c alt-controls; edit README.md 's/5 negative controls, 2 ADRs\./6 negative controls, 2 ADRs./' && expect T13.11 "README.md says 6 negative controls, the repository has 5"
  c control-added; printf '%s\n' "expect_case SURVIVED P4-d T13.2 README.md 's/x/y/'" >> "$F/make/test-mutants.sh"; expect T13.11 "the repository has 6"
  c map-adr-count; edit docs/framework/CAPABILITY-MAP.md 's/\*\*2\*\*<br>decision records/**3**<br>decision records/' && expect T13.11 "docs/framework/CAPABILITY-MAP.md says 3 decision records, the repository has 2"
  c alt-figure-dropped; edit README.md 's/, 2 test suites//' && expect T13.11 "README.md has no \"test suites\" figure"
  c banner-figure-comma; for i in 4 5 6 7 8 9; do echo "M$i	a.sh	s/a/b/	test-a.sh	more" >> "$F/make/mutants.tsv"; done; edit docs/assets/ascent-banner-light.svg 's/ 5 negative controls/ 1,1 negative controls/g' && expect T13.11 "docs/framework/CAPABILITY-MAP.md says 5 negative controls, the repository has 11"
  if grep '^FAIL  T13.11' "$WORK/out" | grep -q 'ascent-banner-light.svg says'; then bad "banner-figure-comma: 1,1 was not read as 11: $(grep '^FAIL  T13.11' "$WORK/out")"; else ok; fi
  c banner-light-figure; edit docs/assets/ascent-banner-light.svg 's/>3 plugins · />4 plugins · /' && expect T13.11 "docs/assets/ascent-banner-light.svg says 4 plugins, the repository has 3"
  c banner-two-digit-figure; edit docs/assets/ascent-banner-light.svg 's/>3 plugins · />13 plugins · /' && expect T13.11 "docs/assets/ascent-banner-light.svg says 13 plugins, the repository has 3"
  c banner-dark-description; edit docs/assets/ascent-banner-dark.svg 's/2 ADRs\.</3 ADRs.</' && expect T13.11 "docs/assets/ascent-banner-dark.svg says 3 ADRs, the repository has 2"
  c banner-leading-zero; edit docs/assets/ascent-banner-dark.svg 's/ · 2 test suites · / · 002 test suites · /' && expect none
  c banner-no-figures-line; edit docs/assets/ascent-banner-light.svg '/>3 plugins · /d' && expect T13.11 "docs/assets/ascent-banner-light.svg has no figures line"
  c banner-missing; rm "$F/docs/assets/ascent-banner-dark.svg"; expect T13.11 "docs/assets/ascent-banner-dark.svg not found"
  c banner-plugin-missing; edit docs/assets/ascent-banner-light.svg 's/>alpha · beta · delivery</>alpha · beta</' && expect T13.11 "docs/assets/ascent-banner-light.svg's plugin line is missing delivery"
  c banner-plugin-extra; edit docs/assets/ascent-banner-dark.svg 's/>alpha · beta · delivery</>alpha · beta · delivery · gamma</' && expect T13.11 "docs/assets/ascent-banner-dark.svg's plugin line names gamma, which is not a released plugin"
  c banner-no-plugin-line; edit docs/assets/ascent-banner-light.svg '/>alpha · beta · delivery</d' && expect T13.11 "docs/assets/ascent-banner-light.svg has no plugin line"
  c banner-plugin-order; edit docs/assets/ascent-banner-light.svg 's/>alpha · beta · delivery</>delivery · alpha · beta</' && expect none
  c readme-stray-figure; printf '%s\n' "We ship 4 plugins." >> "$F/README.md"; expect T13.11 "README.md says 4 plugins, the repository has 3"
  c skill-version; edit skills/lloydbriantech-ascent/SKILL.md 's/^version: 9.9.0$/version: 9.8.0/' && expect T13.11 "SKILL.md says version 9.8.0, the Makefile says 9.9.0"
  c badge; edit README.md 's/badge\/plugins-3-/badge\/plugins-2-/' && expect T13.11 "the README plugin badge says 2, 3 plugins are released"
  # T13.12 the README stays readable, and the CHANGELOG says each release in short
  c t12-now-stale; edit README.md 's/^| \*\*Now\*\* | v9.9.0:/| **Now** | v9.8.0:/' && expect T13.12 "README Now row: does not open with v9.9.0:"
  c t12-now-missing; edit README.md '/^| \*\*Now\*\* |/d' && expect T13.12 "README: no Now row in the Status and roadmap table"
  c t12-next-long; edit README.md 's/^| \*\*Next\*\* | Beta checks for the running service |/| **Next** | Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta Beta B |/' && expect T13.12 "README **Next** row: 256 characters, over 250"
  c t12-release-250; edit README.md 's/^| v9.9.0 | Dec 6, 2026 | Alpha checks run on every change |/| v9.9.0 | Dec 6, 2026 | AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA |/' && expect none
  c t12-release-backtick; edit README.md 's/^| v9.9.0 | Dec 6, 2026 | Alpha checks/| v9.9.0 | Dec 6, 2026 | `alpha-check` checks/' && expect T13.12 "README v9.9.0 row: a backticked name"
  c t12-release-rule-id; edit README.md 's/^| v9.9.0 | Dec 6, 2026 | Alpha checks run/| v9.9.0 | Dec 6, 2026 | Alpha checks (AL-R1) run/' && expect T13.12 "README v9.9.0 row: a rule id"
  c t12-release-adr; edit README.md 's/^| v9.9.0 | Dec 6, 2026 | Alpha checks run on every change |/| v9.9.0 | Dec 6, 2026 | Alpha checks run on every change (ADR-012) |/' && expect T13.12 "README v9.9.0 row: an ADR number"
  c t12-collapsed-row; edit README.md 's/^| v0.1–v9.8 | 2026 | The foundation |/| v0.1–v9.8 | 2026 | The `alpha` foundation |/' && expect T13.12 "README v0.1–v9.8 row: a backticked name"
  c t12-plugin-cell; edit README.md 's/| "alpha?" | Alpha |$/| "alpha?" | Alpha, `AL-R1` |/' && expect T13.12 "README ascent-alpha row: a backticked name"
  c t12-plugin-ask-free; edit README.md 's/| "alpha?" | Alpha |$/| `alpha` | Alpha |/' && expect none
  c t12-other-tables-free; edit README.md 's/^| `SKILL.md` and AL-R1 |/| `SKILL.md`, ADR-012 and AL-R1, '"$(printf '%0300d' 0)"' |/' && expect none
  c t12-whats-new-stale; edit README.md 's/^> \*\*New in v9.9.0:\*\*/> **New in v9.8.0:**/' && expect T13.12 "README What's new: names v9.8.0, the Makefile says 9.9.0"
  c t12-whats-new-missing; edit README.md '/^> \*\*New in v9.9.0:\*\*/d' && expect T13.12 "README: no \"**New in v9.9.0:**\" line"
  c t12-in-short-missing; edit CHANGELOG.md '/^\*\*In short:\*\* alpha/d' && expect T13.12 "CHANGELOG 9.9.0: no \"**In short:**\" line"
  c t12-in-short-later-section; edit CHANGELOG.md '/^\*\*In short:\*\* alpha/d' && printf '%s\n' '**In short:** says the old one.' >> "$F/CHANGELOG.md" && expect T13.12 "CHANGELOG 9.9.0: no"
  c t12-older-exempt; edit CHANGELOG.md 's/^## \[0.4.31\]/## [0.4.30]/' && expect none
  c t12-changelog-missing; rm "$F/CHANGELOG.md"; expect T13.12 "CHANGELOG.md not found"
  # the final review: a renamed heading turns no rule off, characters are counted (not
  # bytes), In short opens its section and is held to the same plain rules, README.md
  # is already required by T13.4, and a pre-release heading is a release too
  c t12-plugin-heading-renamed; edit README.md 's/^## Plugins for any repository$/## Plugins/' && expect T13.12 "README: no plugin rows under"
  c t12-status-heading-renamed; edit README.md 's/^## Status and roadmap$/## Status/' && expect T13.12 "README: no release rows under"
  c t12-multibyte-240; edit README.md 's/^| v9.9.0 | Dec 6, 2026 | Alpha checks run on every change |/| v9.9.0 | Dec 6, 2026 | AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA———————————————————————————————————————— |/' && expect none
  c t12-multibyte-251; edit README.md 's/^| v9.9.0 | Dec 6, 2026 | Alpha checks run on every change |/| v9.9.0 | Dec 6, 2026 | AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA———————————————————————————————————————— |/' && expect T13.12 "README v9.9.0 row: 251 characters, over 250"
  c t12-in-short-not-first; edit CHANGELOG.md 's/^## \[9.9.0\] — 2026-12-06$/&\
\
Opening text./' && expect T13.12 "CHANGELOG 9.9.0: no \"**In short:**\" line"
  c t12-in-short-backtick; edit CHANGELOG.md 's/^\*\*In short:\*\* alpha checks/**In short:** `alpha` checks/' && expect T13.12 "CHANGELOG 9.9.0 In short: a backticked name"
  c t12-in-short-long; edit CHANGELOG.md 's/^\*\*In short:\*\* alpha checks run on every change[.]/**In short:** AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA./' && expect T13.12 "CHANGELOG 9.9.0 In short: 251 characters, over 250"
  c t12-prerelease-due; edit CHANGELOG.md 's/^## \[9.9.0\]/## [9.9.0-rc.1]/' && edit CHANGELOG.md '/^\*\*In short:\*\* alpha/d' && expect T13.12 "CHANGELOG 9.9.0-rc.1: no"
}

realpath_of() { (cd "$(dirname "$1")" && printf '%s/%s\n' "$(pwd -P)" "$(basename "$1")"); }
AWKS="default"; SEEN=" $(realpath_of "$(command -v awk)") "
[ "${ASCENT_HOOK_TEST_ONE_AWK:-0}" = 1 ] || for a in mawk gawk original-awk nawk; do
  p=$(command -v "$a" 2>/dev/null) || continue
  r=$(realpath_of "$p")
  case "$SEEN" in *" $r "*) continue ;; esac
  SEEN="$SEEN$r "; AWKS="$AWKS $a"
done
PRISTINE="$WORK/pristine"; F=$PRISTINE; build_fixture
JOBS="${ASCENT_TEST_JOBS:-$(getconf _NPROCESSORS_ONLN 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 2)}"
case "$JOBS" in ''|*[!0-9]*|0) JOBS=1 ;; esac
NAWK=$(echo $AWKS | wc -w); NSHARD=$(((JOBS + NAWK - 1) / NAWK))   # shards per awk: one per core in all
# shard AWK N — run the cases of shard N with AWK in its own directory; prints its
# FAIL lines, then "shard PASS FAIL OWNED CASES" last
shard() {
  AWKNAME=$1; SHARD=$2; SHIM="$WORK/shim-$1"
  WORK="$WORK/s-$1-$2"; mkdir -p "$WORK"; F="$WORK/fixture"
  cp -R "$PRISTINE" "$WORK/skip"; exec 3>&2
  SKIP=$([ "$SHARD" -eq 0 ] && echo 0 || echo 1)   # lines before the first case belong to shard 0
  matrix
  exec 2>&3
  echo "shard $PASS $FAIL $OWNED $NCASE"
}
for AWKNAME in $AWKS; do
  SHIM="$WORK/shim-$AWKNAME"; mkdir -p "$SHIM"
  if [ "$AWKNAME" != default ]; then ln -s "$(command -v "$AWKNAME")" "$SHIM/awk"; fi
done
n=0
for AWKNAME in $AWKS; do
  s=0
  while [ "$s" -lt "$NSHARD" ]; do
    while [ "$(jobs -pr | wc -l)" -ge "$JOBS" ]; do sleep 0.1; done
    n=$((n + 1)); ( trap - EXIT INT TERM; shard "$AWKNAME" "$s" ) > "$WORK/res-$n" 2>&1 &
    s=$((s + 1))
  done
done
wait
# Every case must run in exactly one shard of each awk: the shards' cases add up to the cases seen.
: > "$WORK/owned"
for f in "$WORK"/res-*; do
  last=$(tail -1 "$f")
  case "$last" in
    "shard "*) set -- $last; PASS=$((PASS + $2)); FAIL=$((FAIL + $3)); echo "$4 $5" >> "$WORK/owned"; sed '$d' "$f" ;;
    *) FAIL=$((FAIL + 1)); echo "FAIL  a shard ended without its count: $(tail -3 "$f" | tr '\n' ';')" ;;
  esac
done
nawk=$(echo $AWKS | wc -w)
if ! awk -v a="$nawk" '{ o += $1; if (n == "") n = $2; else if ($2 != n) bad = 1 } END { exit !(!bad && n > 0 && o == a * n) }' "$WORK/owned"; then
  FAIL=$((FAIL + 1)); echo "FAIL  the shards did not run each case once per awk: $(tr '\n' ';' < "$WORK/owned")"
fi

printf "test-check-ownership: %s/%s PASS (awk: %s)\n" "$PASS" "$((PASS + FAIL))" "$AWKS"
[ "$FAIL" -eq 0 ]
