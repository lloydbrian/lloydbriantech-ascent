# ADR-034: App-security standards, trimmed to cheap deterministic checks

**Status:** Accepted
**Date:** 2026-12-02 (America/New_York)
**Decider:** lloydbriantech

## Context

On 2026-12-02 the operator had ASCENT's plugins audited against a list of 20 common app-security standards, from hiding API keys to scanning dependencies. Several were already covered:
- `.env` discipline and committed credentials (security-audit, env-audit, `SEC-E`);
- security headers (`SEC-L1`);
- dependency scanning (`SEC-D`).

Others were partial or missing. The operator then asked which ones are not worth a check, because their cons outweigh their pros, and approved a trimmed scope the same day.

The constraints that shaped the trim:
- **ADR-026:** live tests never use credentials and never touch anything but the operator's own local or beta target.
- **ADR-014 / ADR-016:** checks are read-only and offline, and add no new tool without the operator's approval (global rule 11).
- **The plugin bar:** every rule has a behaviour test and a negative control, so a rule must be decidable from files or from one recorded response.

## Decision

1. **Seven standards get a check:**
   - #5 encryption at rest: `OPS-S11`, High. Databases, volumes and file systems in Terraform or CloudFormation (`aws_db_instance`, `aws_rds_cluster`, `aws_ebs_volume`, `aws_efs_file_system`, and their CloudFormation types) without encryption at rest. S3 and DynamoDB are excluded, because AWS encrypts both by default. A reference (`var.x`, `!Ref`) counts as set; only a top-level key of the resource counts. An Aurora member or a read replica inherits its encryption and is not rated.
   - #6 server-side auth: `SEC-L11`, High. An unauthenticated GET on each `required` endpoint that serves GET must not answer 2xx; a 3xx, 401, 403 or 404 passes.
   - #10 password hashing: security-audit Step 6, High. A fast hash (`md5`, `sha1`, `sha256`, `sha512`) of a password-named value (not a reset token, expiry or policy named after one), or a password set straight from the request, in a file with no `bcrypt`, `argon2`, `scrypt` or `pbkdf2`.
   - #11 login rate limit: `SEC-L8` widened to endpoints flagged `login`, at its existing Medium, opt-in behind `--allow-login`. The burst is 20 POSTs with an empty body; a 429 or a 503 (nginx `limit_req`'s default) counts as limited, a 401 or 403 does not.
   - #15 raw HTML sinks: security-audit Step 6, Medium.
   - #16 upload risks: threat-model prompts on T, I and D, pinned by a test.
   - #19 HTTPS redirect: `SEC-L12`, Medium, on `https://` targets only. The probe records `https=1` or `0`, never the location.
2. **Four are cut down:**
   - #2 a history scan with the existing credential patterns over the lines `git log -p --all` added. It skips what the current scan already sees (a line still in the file) and what a trial on three repositories showed to be noise: an identifier in code, a placeholder or AWS's example key, and a name that refers to a secret (`secretName`, `SecretId`). The advice is to rotate first; purging is optional and the operator's call. No Gitleaks.
   - #3 only a secret-named variable behind a public prefix (a name that refers to one, such as `_TOKEN_URL` or `_PASSWORD_MIN_LENGTH`, passes), or `service_role` in front-end code (a `.jsx`, `.tsx`, `.vue` or `.svelte` file, or a file under `frontend/`, `client/`, `components/`, `pages/` or `public/`).
   - #9 `SEC-L13` records cookie flags only for the cookies `GET /` sets, and rates only session-like ones (CSRF cookies must stay readable by scripts). Medium without HttpOnly, or without Secure on an https target; Low without SameSite.
   - #13 narrow string-built SQL patterns, Medium, worded "verify". No Semgrep.
3. **Five are not checks:**
   - #4 row-level security goes to `ascent-node-stack`, if that stack uses Supabase.
   - #7 a two-user probe would need credentials, which ADR-026 rules out.
   - #8 mass assignment, #14 input validation and #17 trimmed responses become questions in the Security and privacy review lens, and `ascent-node-stack` later.
   - #12 bot protection becomes a threat-model question on S and D and a cost line in `deployment-options`, priced from the pricing file (WAF) or live, never from memory.
4. **security-audit keeps six surfaces.** Step 2 (credentials) and Step 6, renamed "Dynamic code and injection sinks", take the new patterns, so the posture surface table does not change.
5. **Nothing recorded can hold a secret.** The history scan, the cookie record and the redirect record keep names, flags and counts, never values.

## Alternatives considered

- **All 20 as checks.** Rejected:
  - row-level security, mass assignment and input validation are framework-specific and would flag most code;
  - a two-user probe needs credentials;
  - bot protection is a product decision, not a defect.
- **Gitleaks for history, Semgrep for SQL and sinks.** Rejected for now:
  - each is a new dependency with its own update cadence and false-positive tuning;
  - the existing patterns catch the common cases offline;
  - a later ADR can add either one.
- **Prompts only, no new checks.** Rejected: encryption at rest, auth on required endpoints and the HTTPS redirect are cheap, deterministic and high-value.

## Consequences

- **The scope grows.** `ascent-security` 0.6.0 and `ascent-ops` 0.4.0 add four rule ids (`OPS-S11`, `SEC-L11`–`L13`); the shared security-audit severity table gains four rows, and its credential row now covers git history.
- **More controls.** 60 P controls (P2210–P2269) and 39 M controls (M62–M100).
- **One more burst.** The live run may send 20 failed sign-in attempts to a login endpoint, but only when the operator flags it and passes `--allow-login`.
- **Older results files.** A results file from script 0.3.0 has no `auth-read` or `https-redirect` rows: SEC-L11, and SEC-L12 on an https target, read as unmeasured (SEC-L10 Low) until the checks run again.
- **No new dependencies.**

## Cost implications

- **Static patterns are not taint analysis.** A raw sink or SQL string fed only from constants is still reported at Medium, as "verify"; a query or HTML string built on another line is not seen.
- **The cookie check sees only `GET /`.** Cookies set elsewhere, after sign-in for example, stay unmeasured, and an oddly named session cookie is not rated.
- **Front-end code is found by extension and folder.** `service_role` in a plain `.js` file under a front-end package's `src/` is missed.
- **History is filtered, so it can miss.** A real secret in a removed line that also says `example`, or one assigned to a key ending in `name` or `id`, is skipped. The filters cut a trial's 41 hits to 2 in one repository and 335 to 94 in a large sample-code one.
- **A 503 reads as a limit in a login burst.** An app that answers 503 because it is down reads as limited, unless another status in the burst shows the failure.
