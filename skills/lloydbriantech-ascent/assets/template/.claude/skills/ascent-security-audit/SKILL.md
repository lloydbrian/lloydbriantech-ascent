---
name: ascent-security-audit
description: >-
  Use when asked "what security issues exist?", "enumerate security findings"
  or "check security baseline", or before a deploy. Lists point-in-time
  findings across six surfaces: env-file scope, hardcoded credentials,
  container privilege, nginx security headers, production URL schemes, and
  dynamic code and injection sinks (eval, new Function, weak password hashing,
  raw HTML sinks, SQL built from strings); credentials include git history and
  secrets behind a public build prefix. Not
  for an overall rating (use ascent-sec-posture) or full .env discipline (use
  ascent-env-audit).
version: <<PROJECT_VERSION>>
allowed-tools:
  - Read
  - Grep
  - Glob
  - Bash(git log:*)
---

# ascent-security-audit

Point-in-time security check that enumerates specific findings across 6 security surfaces. Each finding is independently actionable — a developer can fix one without understanding the others. This is static file-based analysis; runtime security assessment (CVE scanning, SBOM generation, OWASP ZAP) is deferred to v0.4.x.

This is a sibling skill to [ascent-sec-posture](../ascent-sec-posture/SKILL.md). security-audit enumerates point-in-time findings; sec-posture summarizes the project's overall security stance. Neither invokes the other — they share security-relevant project sources as data. For the §5 env-discipline check that [ascent-self-audit](../ascent-self-audit/SKILL.md) includes, see that skill's Step 2, which applies the same checks as [ascent-env-audit](../ascent-env-audit/SKILL.md). This skill checks broader security surfaces beyond env discipline.

## When this skill engages

- Before a deploy or release to verify security baseline
- When a developer asks "are there security issues?"
- After adding new infrastructure (Docker, nginx, env vars)
- As a periodic security sweep (recommended: per-phase or before production)

## Inputs

- **`.gitignore`** — must list `.env`
- **Source code** — scanned for credential patterns, dynamic code and injection sinks
- **Git history** — the lines every commit added, scanned for credential patterns
- **Compose files and Dockerfiles** — container privilege checks
- **nginx config** (optional) — security header validation

## Locating sources

Detect, don't ask. For each surface, use the first locations that exist and say in the report which ones were used:

- **Source code:** `backend/`, `frontend/`, `server/`, `src/`, `app/`, `api/`, skipping `node_modules/`, `dist/`, `build/`, `vendor/` and `.git/`
- **Scripts** (Step 6 only, not the password check): `scripts/` and root-level `*.js`, `*.mjs`, `*.cjs` and `*.ts` files, with the same skips
- **Compose files:** `*compose*.yml` or `*compose*.yaml` at the project root or one directory down
- **Dockerfiles:** any `Dockerfile*` outside the skipped directories
- **nginx config:** `*.conf` files under an `nginx/` directory, or `nginx*.conf` anywhere; when several exist, assess the one whose name contains `prod` first

A surface with no matching files is reported as **not assessed**, never as a failure. This is what lets the skill run in projects that were not scaffolded by ASCENT.

## Severity

Every finding carries a severity from this table. [ascent-sec-posture](../ascent-sec-posture/SKILL.md) uses the identical table, so both skills rate the same finding the same way.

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

## Outputs

- **Per-check report** — each of the 6 checks marked PASS, FAIL, or WARNING with findings
- **Summary line** — "security-audit: N/6 checks passing"

## Operational logic

The skill executes these steps in order. Step numbers are local to this skill.

### Step 1 — Env-file scope

**Condition:** `.gitignore` exists and has a line that ignores the file `.env` itself: `.env`, `/.env`, `*.env`, `**/.env` or `.env*`. Lines such as `.env.local` or `.envrc` do not count.

**Action on PASS:** Report "Env-file scope — PASS. .env is gitignored."

**Action on FAIL (High):** Report "Env-file scope — FAIL (High). .env is not ignored — secrets may be committed." A missing `.gitignore` is this same High finding, not a coverage gap.

### Step 2 — Hardcoded credentials

**Condition:** Scan the source code (see Locating sources) for credential patterns:

- **secret assignments:** a key whose name contains `api_key`/`apiKey`, `secret`, `password`/`passwd`, `token`, `private_key`, `access_key` or `client_secret` (so `SECRET_KEY`, `JWT_SECRET_KEY` and `db_PASSWORD` count), followed by `:` or `=` and either a quoted literal (`"…"`, `'…'` or `` `…` ``) of 8 or more characters with no spaces, or an unquoted value of 8 or more characters running to the end of the line (YAML, `.properties`, `.env`-style)
- **cloud keys:** strings shaped like `AKIA` followed by 16 capitals or digits
- **short secrets (Medium):** a quoted literal of 4 to 7 characters with no spaces, assigned (`:`, `=`, `:=`) or compared (`==`, `===`, `!=`, `!==`) to a key with a credential word. Split the key into words at `_`, `-` and lower-to-upper camelCase boundaries; one word must be exactly `pin`, `passcode`, `password`, `passwd`, `secret` or `token`. So `ORGANIZER_PIN`, `adminPin`, `pin_code` and `"pin":` count, and `spinner`, `pinned`, `tokenizer` and `PINCODE` do not. Quoted digits (`"4821"`) count: a PIN is usually digits. A client-side page that compares a typed PIN to a literal gives the PIN to anyone who opens the source

Not findings (skip them): values that read from the environment (`process.env…`, `os.environ…`, `getenv(…)`, `ENV[…]`, `$VAR`, `${VAR}`), empty values, `true`/`false`/`null` (quoted or not), unquoted numbers, and quoted strings containing spaces (labels, i18n text). Skip `node_modules/`, `dist/`, `build/`, `vendor/` and `.git/` by directory.

**In git history (High):** run the same secret-assignment and cloud-key patterns over the lines every commit added, read-only:

```bash
git log -p --all --no-color --no-ext-diff --format='@@ascent-commit %h'
```

Skip the vendored and built directories. History reports what the current scan cannot see, so skip:
- a line that is still in the file today: the current scan reports it;
- in code, a value that is not a quoted literal (an identifier such as `token = sessionToken` is not a secret); in a config file (`.env*`, `.ini`, `.cfg`, `.conf`, `.properties`, YAML, TOML) an unquoted value still counts;
- a placeholder (`example`, `placeholder`, `changeme`, `dummy`, `your-`, `xxxx`, `redacted`), which covers AWS's published example key ending in `EXAMPLE`;
- a name that refers to a secret rather than holding one (it ends in `name`, `id`, `arn`, `path`, `file`, `url`, `uri`, `region`, `type`, `count`, `length`, `header`, `field`, `prefix` or `label`, such as `secretName` or `SecretId`), unless the line holds a cloud key.

Read the history byte for byte (`LC_ALL=C`): a file that is not UTF-8 must neither stop the scan nor hide a hit. Report each hit once per commit and file as `<file> (commit <short>) — credential in git history`, never the value or the line. A credential that was ever committed must be treated as leaked even if a later commit removed it: **rotate it first**. Purging it from history (`git filter-repo`, BFG) rewrites every clone's history and is the operator's call, never part of this skill. Not a git repository: report history as not assessed.

**Behind a public prefix (High):** a build tool ships every variable with a public prefix to the browser. Report a variable whose prefix is `NEXT_PUBLIC_`, `VITE_`, `REACT_APP_`, `EXPO_PUBLIC_`, `PUBLIC_`, `NUXT_PUBLIC_` or `GATSBY_` and whose name holds `SECRET`, `PRIVATE`, `SERVICE_ROLE`, `PASSWORD` or `TOKEN`, in the source code or `.env.example` (never read `.env`), as `secret behind a public prefix`. Report `service_role` in front-end code (a `.jsx`, `.tsx`, `.vue` or `.svelte` file, or a file under `frontend/`, `client/`, `components/`, `pages/` or `public/`) as `service_role key in front-end code`. `ANON_KEY` and `PUBLISHABLE_KEY` are public by design and pass, as does `service_role` in server code. A name that refers to a secret rather than holding one passes: one ending in `_URL`, `_URI`, `_ENDPOINT`, `_NAME`, `_ID`, `_PATH`, `_FILE`, `_HEADER`, `_FIELD`, `_PREFIX`, `_LABEL`, `_TYPE`, `_COUNT`, `_LENGTH`, `_LEN`, `_TTL`, `_EXPIRY` or `_REGION`.

Known limits: secrets shorter than 4 characters, short secrets under key names without a credential word, values split across lines, and secrets in binary files are not detected. Locale files can still produce false positives; confirm before acting. A front-end file outside those extensions and folders is read as server code.

**Action on PASS:** Report "Hardcoded credentials — PASS. No credential patterns detected."

**Action on FAIL:** List each finding as `file:line — <rule>` (`hardcoded secret`, `cloud access key`, `secret behind a public prefix` and `service_role key in front-end code`, all High; `short hardcoded secret`, Medium; history hits as above), one line per `file:line` even if several rules match (the High rule wins). **Never print the matched value or the matched line** — a real key in the report is a second leak. Example: "Hardcoded credentials — FAIL (High). backend/routes/pay.js:4 — hardcoded secret. Verify and move it to the environment." False positives are possible (test fixtures, documentation examples); say so, but keep the High rating until a person has confirmed it.

### Step 3 — Container privilege

**Condition:** Scan compose files and Dockerfiles (see Locating sources), ignoring commented lines, for `privileged: true` (quoted or not), `cap_add:`, `--cap-add`, `SYS_ADMIN`, `SYS_PTRACE`, `network_mode: host` and a mounted `/var/run/docker.sock`.

**Action on PASS:** Report "Container privilege — PASS. No privileged containers or capability escalation."

**Action on FAIL:** Report each finding. "Container privilege — FAIL. [file] uses privileged mode — this breaks container isolation (§1)."

**Action on SKIP (no compose files or Dockerfiles):** Report "Container privilege — not present (no compose files or Dockerfiles)." This is not a gap: the project ships no containers.

### Step 4 — Nginx security headers

**Condition:** an nginx config was found (see Locating sources).

**Action (config found):** Every `server` block must end up with the 5 required headers: `Content-Security-Policy`, `Strict-Transport-Security`, `X-Content-Type-Options`, `X-Frame-Options` (a CSP containing `frame-ancestors` also satisfies this one) and `Referrer-Policy`. Work out what each block actually sends using nginx's inheritance rule: **a block (`http`, `server`, `location` or `if`) that declares any `add_header` of its own inherits none from its parent.** Count `add_header`, `more_set_headers` and headers in `include`d files; ignore commented-out lines; match header names exactly (`Content-Security-Policy-Report-Only` enforces nothing and does not count).

- Report each header a server lacks as Medium: "MISSING Content-Security-Policy (server line 12)".
- Report each `server`, `location` or `if` block whose own `add_header` drops required headers it would otherwise inherit as Medium: "DROPPED location line 30 — adds Cache-Control and drops the inherited security headers".
- If the server has no TLS here (no `listen … ssl` and no `ssl_certificate`), report a missing `Strict-Transport-Security` as Info: "verify at the TLS terminator".
- `X-XSS-Protection` is deprecated and not required. If it is the only protective header a server sends, report it as Info.
- Skip servers that only redirect (`return 301`/`302`/`307`/`308`) and files with no `server` block (snippets).

Known limit: a `{` or `}` inside a quoted value confuses block counting; say so if the config contains one.

**Action on SKIP (no nginx config):** Report "Nginx security headers — not assessed (no nginx config found)."

### Step 5 — Production URL schemes

**Condition:** Scan production-facing files (production compose files, the production nginx config, `.env.example`) for `http://` URLs.

Exclude: `localhost`, `127.0.0.1` and `[::1]`; single-label hostnames with no dot (internal service names such as `http://backend` or `http://app:3000`); and XML namespace URIs (`xmlns="http://…"`). A dotted name such as `http://backend.example.com` is external and is reported.

**Action on PASS:** Report "Production URLs — PASS. No unencrypted external URLs."

**Action on WARNING:** List each finding. "Production URLs — WARNING. [file:line] uses http:// — verify this is intentional."

### Step 6 — Dynamic code and injection sinks

**Dynamic code execution (Medium).** Scan code files (`.js`, `.mjs`, `.cjs`, `.jsx`, `.ts`, `.tsx`, `.mts`, `.cts`, `.vue`, `.svelte`, `.html`, `.htm`, `.py`, `.rb`, `.php`) in the source code and scripts locations (see Locating sources) for:

- `eval(` as a standalone call, or `window.eval(` / `globalThis.eval(`
- `new Function(`

Not findings (skip them): lines whose first non-blank characters are `//`, `#`, `*` or `/*`; member calls on other objects (`model.eval()`, `client.eval(…)`), which are unrelated methods; identifiers that only contain `eval` (`evaluate(`, `literal_eval(`); `*.min.js` bundles; and the skipped directories. `JSON.parse` is the safe alternative for data and is never a finding.

Known limits: a call inside a string or after a trailing comment on the same line is still reported, and indirect forms (`setTimeout("…")`, `Function(…)` without `new`, Python `exec`) are not detected.

**Password storage (High).** In the code files of the source code (not scripts), report `password hashed with a fast hash` for `md5`, `sha1`, `sha256` or `sha512` on the same line as a value named `password`, `passwd` or `pwd` (a name that goes on with `reset`, `token`, `expir`, `changed`, `updated`, `hint`, `policy`, `length`, `min`, `max`, `strength` or `rule`, such as `passwordResetToken`, is not a password), and `password stored in plain text` for a password field set straight from the request (`req.body`, `request.form`, `request.json`, `request.POST`, `request.data`, `params`, `ctx.request`). A file that names `bcrypt`, `argon2`, `scrypt` or `pbkdf2` is not flagged for either; one that names a hashing helper (`hashPassword`, `make_password`, `password_hash`, `has_secure_password`, `set_password`, `passlib`) is not flagged for the plain store.

**Raw HTML sinks (Medium).** In code and template files (also `.j2`, `.jinja`, `.jinja2`, `.njk`), report `raw HTML sink (<sink>)` for `innerHTML` or `outerHTML` assigned anything but a string literal (a template literal with `${` is not one), `insertAdjacentHTML` with a non-literal second argument, `dangerouslySetInnerHTML`, `v-html`, `{@html`, `document.write`, the `|safe` filter and `mark_safe(`. `el.innerHTML = ""` and other literal-only assignments are not findings, even with a `//` comment or a `/* */` comment after the literal; code after a closed comment (`"" /* clear */ + html`) is read, so that line is a finding; JavaScript's `|| safe` is not the filter; `textContent` is the safe alternative.

**SQL built from strings (Medium, "verify").** Report `SQL built from strings (verify)` for a call to `execute`, `executemany`, `query`, `raw`, `$queryRawUnsafe` or `$executeRawUnsafe` on a line with a `SELECT`, `INSERT`, `UPDATE` or `DELETE` string joined with `+`, the `%` operator, `.format(`, an f-string with `{` or a template literal with `${`. Placeholders (`$1`, `?`, `%s` with a separate argument) are not findings, and a `%` inside the string, such as a `LIKE '%admin%'` wildcard, is not the operator. Only a person can tell whether the joined value is a constant, so the finding says "verify".

Not findings for all three: commented lines and the skipped directories. Known limits: these are patterns, not taint analysis. A query or HTML string built on another line is not seen, and a sink fed only constants is still reported.

**Action on PASS:** Report "Dynamic code and injection sinks — PASS. No eval, new Function, weak password storage, raw HTML sink or string-built SQL in source."

**Action on FAIL:** List each finding as `file:line — <rule>`, rated by the table. Example: "Dynamic code and injection sinks — FAIL (High). src/user.js:12 — password hashed with a fast hash; src/view.js:4 — raw HTML sink (innerHTML)." For `eval` and `new Function`: if the input can come from a fetched page, a user or a file someone else controls, it runs as code; parse it as data (`JSON.parse`) or use an explicit allow-list instead. For passwords: use bcrypt, argon2id or scrypt. For HTML: set `textContent`, or sanitise with a maintained library. For SQL: pass values as parameters.

### Step 7 — Aggregate and report

**Action:** Collect results from Steps 1-6. Report summary with each finding.

## Examples

### Example 1 — Clean project

**Skill output:**
```
ascent-security-audit: 6/6 checks passing
  Env-file scope         PASS (.env gitignored)
  Hardcoded credentials  PASS (no patterns detected)
  Container privilege    PASS (no escalation)
  Nginx security headers PASS (5/5 headers in every server, no block drops them)
  Production URLs        PASS (no unencrypted external URLs)
  Dynamic code and sinks PASS (no eval, weak password storage, raw HTML or string-built SQL)
```

### Example 2 — .env not ignored

**Skill output:**
```
ascent-security-audit: 5/6 checks passing (1 failure)
  Env-file scope         FAIL (High) — .env not ignored by .gitignore
  ...
```

## Anti-patterns

### Anti-pattern 1 — Treating security-audit as exhaustive

This skill checks 6 static surfaces. It does not detect runtime vulnerabilities, dependency CVEs, or network-level exposure. **What to do instead:** complement with `npm audit` (dependency CVEs), runtime penetration testing, and infrastructure security reviews. security-audit catches configuration-level mistakes, not all security issues.
