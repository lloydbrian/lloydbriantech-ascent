---
name: ascent-sec-posture
description: >-
  Use when asked "what's our security stance?", "current security posture" or
  "security overview". Summarizes the project's security stance:
  severity-classified findings, coverage across security surfaces and gaps,
  computed fresh each run. Not for the list of individual findings (use
  ascent-security-audit).
version: <<PROJECT_VERSION>>
allowed-tools:
  - Read
  - Grep
  - Glob
---

# ascent-sec-posture

Summarizes the project's current security stance across all security-relevant surfaces. While [ascent-security-audit](../ascent-security-audit/SKILL.md) enumerates specific point-in-time findings, sec-posture produces an aggregate view: how many surfaces are covered, what severity distribution exists, and where coverage gaps remain.

This is a sibling skill to security-audit. Neither invokes the other — they share security-relevant project sources as data. security-audit enumerates; sec-posture summarizes. The posture is computed fresh on each invocation. Drift detection (comparing posture snapshots over time) is deferred to v0.4.x when a storage mechanism is in place.

**Data sources:** sec-posture reads the same security-relevant files that security-audit reads: `.gitignore` (env-file scope), source code (credential patterns), compose files and Dockerfiles (container privilege), and the nginx config (security headers), located the same way. Additionally, it reads `.env.example` (declared secrets inventory) and `docs/architecture/decisions/INDEX.md` when present (security-related ADRs).

## Locating sources

Detect, don't ask. For each surface, use the first locations that exist and say in the report which ones were used:

- **Source code:** `backend/`, `frontend/`, `server/`, `src/`, `app/`, `api/`, skipping `node_modules/`, `dist/`, `build/`, `vendor/` and `.git/`
- **Compose files:** `*compose*.yml` or `*compose*.yaml` at the project root or one directory down
- **Dockerfiles:** any `Dockerfile*` outside the skipped directories
- **nginx config:** `*.conf` files under an `nginx/` directory, or `nginx*.conf` anywhere; when several exist, assess the one whose name contains `prod` first

A surface with no matching files is reported as **not assessed**, never as a failure. This is what lets the skill run in projects that were not scaffolded by ASCENT.

## When this skill engages

- Before a stakeholder or compliance review
- When a developer asks "what's our security posture?" or "how secure is this project?"
- As a periodic summary (recommended: per-phase or quarterly)
- After security-audit flags findings — posture contextualizes individual findings

## Inputs

- **`.gitignore`** — env-file scope
- **Source code** — credential hygiene
- **Compose files and Dockerfiles** — container security
- **nginx config** (optional) — header coverage
- **`.env.example`** — declared secrets inventory
- **`docs/architecture/decisions/INDEX.md`** (optional) — security-related ADRs

All located as described in Locating sources.

## Outputs

- **Posture summary** — coverage percentage, severity distribution, gap list
- **Summary line** — "sec-posture: [strong | moderate | weak] — N/M surfaces assessed"

## Operational logic

The skill executes these steps in order. Step numbers are local to this skill.

### Step 1 — Scan security surfaces

**Action:** Check each security surface for presence and assessability:

| Surface | Source file(s) | Assessable when |
|---|---|---|
| Env-file scope | `.gitignore` | Always — a missing `.gitignore` is the High finding "`.env` not ignored" |
| Credential hygiene | Source code | A source directory from Locating sources exists |
| Container security | Compose files, Dockerfiles | At least one compose file or Dockerfile exists; with none, the surface is **not present** (the project ships no containers) |
| Network security | nginx config | An nginx config with a `server` block exists |
| Secret inventory | `.env.example` | Always — a missing `.env.example` is the Low finding "No `.env.example`" |

Critical surfaces are env-file scope, credential hygiene and container security. A surface that is **not present** is not applicable: a project with no compose files or Dockerfiles has no container surface to secure, so it is never a coverage gap. Credential hygiene with no source directory is **not assessed**, which is a gap, because the code may live somewhere this skill does not look. Network security being unassessed is informational.

Report: "[N]/[M] security surfaces assessable", where M is 5 minus the surfaces that are not present, and name each not-present surface.

### Step 2 — Classify findings by severity

**Action:** For each assessable surface, apply the same checks security-audit uses (its Steps 1-6, including the git-history and public-prefix credential checks; Step 6's dynamic-code and injection-sink findings belong to the credential-hygiene surface, since both scan source code) and classify every finding with this table, which is identical in [ascent-security-audit](../ascent-security-audit/SKILL.md):

<!-- severity-table:start — keep identical in ascent-security-audit and ascent-sec-posture (checked by make test-plugins) -->
| Finding | Severity |
|---|---|
| `.env` not ignored by `.gitignore` (including no `.gitignore` at all) | High |
| `.env` committed to git, now or in history | High |
| A Dockerfile copies `.env` into an image | High |
| Hardcoded credential pattern in source, or in git history | High |
| A secret-named variable behind a public prefix (`NEXT_PUBLIC_`, `VITE_`…), or `service_role` in front-end code | High |
| A password stored in plain text or hashed with a fast hash (md5, sha1, sha256, sha512) | High |
| Privileged container, added capabilities, host networking or a mounted Docker socket | High |
| `.env` not ignored by `.dockerignore` | Medium |
| `.env.example` ships a value or a `REPLACE_ME`-style placeholder | Medium |
| Missing required security header, including headers dropped by a block's own `add_header` | Medium |
| `http://` external URL in a production config | Medium |
| Short hardcoded credential (4–7 characters, e.g. a PIN) in source | Medium |
| Dynamic code execution (`eval`, `new Function`) in source | Medium |
| A raw HTML sink fed a non-literal value (`innerHTML`, `dangerouslySetInnerHTML`, `v-html`, `{@html`, `document.write`, `\|safe`, `mark_safe`) | Medium |
| SQL built from strings in a query call ("verify") | Medium |
| A variable read in code is not declared in `.env.example` | Low |
| No `.env.example` (no secrets inventory) | Low |
| Only a deprecated header present (e.g. `X-XSS-Protection`) | Info |
| HSTS not set where TLS is not terminated in this nginx ("verify at the TLS terminator") | Info |
<!-- severity-table:end -->

Never print a matched credential value or line; cite `file:line` and the rule name.

### Step 3 — Identify coverage gaps

**Action:** Report surfaces that cannot be assessed because the source file doesn't exist. Example: "nginx security headers: not assessed (no nginx/nginx.prod.conf)."

Coverage gaps are informational, not failures — a project without nginx legitimately has no nginx security surface.

### Step 4 — Produce posture summary

**Action:** Aggregate into a posture rating:

Apply the first rule that matches (the rules cover every case):

1. **Weak:** any High finding.
2. **Strong:** no Medium findings, and every critical surface (env-file scope, credential hygiene, container security) was assessed or is not present.
3. **Moderate:** everything else — at least one Medium finding, or a critical surface that exists but could not be assessed (in practice, source code outside the locations in Locating sources).

Low and Info findings never change the rating; list them.

Report:
```
sec-posture: [strong | moderate | weak] — N/M surfaces assessed
  High: [count]  Medium: [count]  Low: [count]
  Coverage gaps: [list or "none"]
```

## Examples

### Example 1 — Strong posture

```
sec-posture: strong — 5/5 surfaces assessed
  High: 0  Medium: 0  Low: 0
  Coverage gaps: none
```

### Example 2 — Strong posture, no containers

A static site with serverless functions and no compose files or Dockerfiles:

```
sec-posture: strong — 4/4 surfaces assessed (container security: not present)
  High: 0  Medium: 0  Low: 1 (no .env.example)
  Coverage gaps: none
```

### Example 3 — Moderate posture (one Medium finding)

```
sec-posture: moderate — 5/5 surfaces assessed
  High: 0  Medium: 1 (MISSING Content-Security-Policy, server line 12)  Low: 1 (no .env.example)
  Coverage gaps: none
```

## Anti-patterns

### Anti-pattern 1 — Confusing posture with compliance

sec-posture reports current security stance, not compliance with a specific framework (SOC 2, HIPAA, PCI-DSS). **What to do instead:** use posture as input to compliance assessments, not as a substitute. Compliance requires documented controls, audit trails, and third-party verification — none of which this skill provides.
