# Changelog

All notable changes to the `lloydbriantech-ascent` framework will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

Dates are in **America/New_York** timezone.

---

## [Unreleased]

### Planned

- Next, Phase 4 and Phase 5; then `ascent-node-stack` (order set 2026-11-22)
- Token trims that keep every description whole: browser-pass evidence gathering in `ascent-ux`, each checked before and after so no finding is lost, when the operator schedules them (ADR-027)
- `ascent-security`: authenticated live checks, and a trial of the three scanner images against a real target, when a project needs them (ADR-026)
- Tests: the `edit()` helpers of `test-check-drills.sh`, `test-check-ops-manuals.sh` and `test-check-iac-config.sh` do not fail a case when their awk edit fails, as `test-check-threat-model.sh` now does
- `ascent-quality`: more languages (Java, Ruby, Rust, .NET) when a trial needs them (ADR-019); Gatling and JMeter when a trial needs them (ADR-021)
- `ascent-security`: the dynamic-code rule scans code files only; code embedded in shell scripts (e.g. `python -c "eval(…)"`) is listed under Other observations, not rated
- `ascent-architecture` 0.3.0 candidates: more blueprints (containers on Fargate, Terraform), `cfn-guard` rules, Azure and Google Cloud pricing; from the trial: cite a principle by its id and its exact name, rate a missing ADR for a one-way door as Low every time, and drop API rows from the illustrative estimate when no API is deployed
- Phase 4: scaffolding scripts (`scaffold.py`, `bootstrap.py`)
- Phase 5: test harness with three eval scenarios
- Phase 6: starter repo generation tooling
- Phase 7: first production project scaffolded from ASCENT

See [`docs/framework/ROADMAP.md`](docs/framework/ROADMAP.md) for the full roadmap.

---

## [0.4.32] — 2026-12-07

**In short:** Claude now asks before running a project script that could publish or deploy. Security checks raise fewer false alarms, a database left unencrypted by a template setting is now caught, and the README says plainly what each release changed for you.

**The deferred minors, and the lessons of the last release turned into checks.** `ascent-adr` 0.1.4, `ascent-ai` 0.1.2, `ascent-delivery` 0.3.4, `ascent-docs` 0.1.3, `ascent-governance` 0.3.4, `ascent-ops` 0.4.1, `ascent-security` 0.6.2 and `ascent-session` 0.1.1 ([ADR-036](docs/framework/DECISIONS/ADR-036-ask-for-release-scripts-and-check-anchors-first.md)). The first CI run of v0.4.31 found four negative controls whose edits applied under macOS's sed and not under Linux's, or had gone stale with a version bump; it took 90 minutes to find them. `make test-mutants ANCHORS=1` finds such a control in seconds, on both platforms, before any control runs. No new dependency.

### Added

- `make test-mutants ANCHORS=1` (`make/test-mutants.sh --anchors`): applies every control's edit to a copy of its file, with the sed of the platform it runs on, and fails on each edit that changes nothing; no gate runs, so every control together takes about 35 seconds. A control that expects `ANCHOR MISS` passes only when it misses, and a sed the platform cannot read is a miss. It runs among the cheap checks of every pull request on both platforms, before each negative-control job, and in `make gate-changed`. Its first run found four anchors this release's own edits had made stale
- The operator-boundary hook (`ascent-delivery` 0.3.4) **asks** before a release-like project script runs: `npm run deploy`, `yarn deploy`, `pnpm run publish:docs`, `bun run upload-assets`, `hatch run publish`, `pdm run release`, `poetry run ship`, `uv run deploy.py`. The script's commands live in `package.json` or `pyproject.toml`, which the hook does not read, so the operator gets a permission prompt with the reason (a PreToolUse `ask` decision) instead of a silent run. A name is release-like when it is `publish`, `release`, `deploy`, `upload` or `ship`, alone or followed by `-`, `_`, `:` or `.`; `deployment-docs` and `predeploy` are not. A block anywhere in the same command line still wins, and a contract's `deploy_prod` entry is still blocked
- The README is written for every reader, technical or not: a "What's new" box, a "Start here" table by role, the plugins grouped by stage of the work (plan, build, check, launch, run), a plain summary per plugin, a status section that says briefly what each release changed for you, and one status legend (✅ 🔄 🗓️) in the README and the ROADMAP's new "At a glance". Releases before v0.4.23 are one summary row; their detail stays here
- The ownership gate's T13.12 keeps it that way: each summary in the README's status, release and plugin tables is a short plain summary of at most 250 characters with no backticked names, rule ids or ADR numbers, and a renamed heading fails rather than switching the check off; the Now row and the "New in" line name the current version; and every release from this one on, pre-releases included, opens with an "**In short:**" line held to the same rules, which GitHub's release notes show first
- `make test-plugins` T11 reads every plugin's scripts and hooks for a process substitution (`< <(…)`) or `| head`, which can end a script under `set -e` and `pipefail` on a loaded machine; the check moved from `ascent-adr`'s own test into the gate

### Fixed

- `ascent-security` security-audit (template skill and test): a string literal followed by a `//` comment, or by a `/* */` comment with nothing after it, is a literal, so `el.innerHTML = "<p>ok</p>"; // reset` is no longer a raw HTML sink, while code after a closed comment (`"" /* clear */ + userHtml`) is still read; JavaScript's `|| safe` is not the `|safe` filter; a `%` inside the SQL string, such as `LIKE '%admin%'`, is not the `%` operator
- `ascent-security` live checks: a `303` from the plain-HTTP origin to `https://` counts as the HTTPS redirect (SEC-L12). `security-test` says that the contract's `endpoints` are server routes: a page a single-page app routes on the client answers 200 with or without sign-in, so declaring it `required` gave a false SEC-L11 High
- `ascent-ops` OPS-S11: `StorageEncrypted: !Ref P` (or `Ref: P`, `{ Ref: P }`) fails when parameter `P` of the same template has `Default: false`; any other reference still counts as set
- `ascent-adr` `check-decision-drift.sh`: the ADR-status lookup no longer dies of SIGPIPE (exit 141) on a long ADR list; it reads a here-string. Two unused variables (`OUT` here, `rung` in `check-audit.sh`) are gone
- The 20 process substitutions and `| head` pipes in `ascent-governance` (13), `ascent-docs` (2), `ascent-ops` (2), `ascent-ai`, `ascent-security` and `ascent-session` scripts are here-strings, temporary files, `awk 'NR <= n'` or `find -print -quit`
- The operator-boundary hook reads past the options that pick a package or a directory (`pnpm -F web`, `yarn --cwd web`) and yarn's `workspace <name>` and `workspaces foreach` prefixes, so `pnpm -F web publish`, `yarn --cwd web publish` and `yarn workspace web publish` are blocked like `npm publish`, and `uv run npm run deploy` asks
- `make/test-mutants.sh`: an `ADAPTS=` on a line of its own is refused (as a shell assignment it narrowed every control after it); a missing adapter table is named as missing; `--help` gives the 9th `--list` field and `ADAPTS=`. `tests/meta/test-gate-scope.sh` accepts a plugin name with digits and more than one hyphen in that field
- `release.yml`: the release title skips the "**In short:**" line, so a release is named after its lead sentence ("v0.4.32 — The deferred minors, …"), not "In short:"
- The `ownership-checker` control group is split into five, `ownership-checker-1` to `-5`, of six or seven controls each. T13.12's fixture cases made every one of its 33 controls slower, and on the pull request the macOS job reached its 25-minute limit after 11 of them, all killed (ADR-022 decision 10). macOS runs three controls at a time, the baseline among them, at about six minutes a batch, so a group of at most eight fits in about 18 minutes. `make/gate-scope.sh` runs all five for a change to the checker or its tests

### Changed

- `ascent-delivery` delivery loop, Step 3 and the Tests lens: a negative control must fail on every platform CI runs, checked on each before the hand-off. `CONTRIBUTING.md` says how: `ANCHORS=1`, `[$]` before `)`, no `x` filler in fixtures
- Eight controls that named a version (P229, P292, P791, P793, P995, P1056, P1100, P1180) match any version, so a version bump no longer makes them stale
- Controls P2299–P2354 and M104
- `make/mutant-order.tsv`: rows for the v0.4.32 controls, from this release's final fast run

---

## [0.4.31] — 2026-12-04

**The adapters control group, split and scoped to what a change can break.** `ascent-governance` 0.3.3 ([ADR-035](docs/framework/DECISIONS/ADR-035-adapter-controls-scoped-to-the-checker-they-break.md)). The macOS full-mode job for `ascent-governance-adapters` hit its 150-minute limit on 2026-11-27. The group is now three, a control that breaks one checker's adapter runs only that checker's tests in fast mode, and a pull request runs the adapter controls of the plugins it changes. The release workflow takes `softprops/action-gh-release` 3.0.4 (Dependabot PR #83). No new rule or contract key.

### Changed

- Negative controls: `ascent-governance-adapters` becomes `-adapters-1`, `-2` and `-3`, 20 controls each. In fast mode each took 333–364 seconds on a Mac, against 794 for the old group
- 25 controls carry `ADAPTS=<plugin>/<checker>`: 17 in the adapters groups and 8 in `ascent-governance-ai-2` and `-ai-3`. In fast mode such a control runs only that checker's part of `test-adapters.sh` (`ASCENT_ADAPTER_ONLY`); full-mode reruns stay whole (ADR-029 decision 4). The fast baseline also runs `test-adapters.sh` narrowed to each tied checker on the unmodified copy, so a check that fails only when narrowed fails the baseline instead of counting as a kill. The harness refuses, with exit 2, an `ADAPTS` that names no checker in `adapters.tsv` and an `ADAPTS` set in the environment; `make/test-plugins.sh` refuses `ASCENT_ADAPTER_ONLY` outside fast mode, so a caller's value never narrows a gate
- `make/test-mutants.sh --list` prints a 9th field, the `ADAPTS` plugin or `-`. `make/gate-scope.sh` selects those controls when their plugin changes: a change to `plugins/ascent-ux/` now runs P1324, and one to `plugins/ascent-docs/` P1325, P1326, P1333 and P1706. A change to `plugins/ascent-governance/` still runs the three adapters groups whole
- `ascent-governance` 0.3.3: `test-adapters.sh` reads `ASCENT_ADAPTER_ONLY` and refuses a checker that is not in the table; the README lists the adapters and AI control groups
- `.github/workflows/release.yml`: `softprops/action-gh-release` 3.0.3 → 3.0.4, pinned by SHA (`8a0cd65`). 3.0.4 updates dependencies only, and its `action.yml` is unchanged
- Negative controls that the first CI run of this release found wrong on Linux: M98 (v0.4.29) broke the still-in-tree check only for macOS's grep, so it is now `M98-history-long-line-truncated`, killed on both platforms, and Test 9c's long line is filled with `a`, because `xxxx` reads as a placeholder and hid the check; P2245 and P2246 match `$` as `[$]`, which GNU sed reads the same as BSD sed; P229 and P791 name `ascent-ops` 0.4.0
- `make/mutant-order.tsv`: rows for the v0.4.29–v0.4.31 controls, from this release's final fast run
- Controls P2291–P2298

---

## [0.4.30] — 2026-12-03

**CI reliability and the four v0.4.28 minors.** `ascent-adr` 0.1.3, `ascent-delivery` 0.3.3, `ascent-governance` 0.3.2 and `ascent-security` 0.6.1. No new rule, contract key or dependency.

### Fixed

- `ascent-adr` `check-decision-drift.sh`: past 64 KiB of `DEC-C1` matches, the 20-match cap (`| head -20`) left `printf` writing to a closed pipe, and under `set -e` and `pipefail` the checker died with exit 141 before its summary; it now caps with `awk 'NR <= 20'`. The ADR list is read through a here-string instead of a process substitution, so the checker no longer depends on `/dev/fd` or a named pipe; it still forks for a command substitution, so a fork failure under load would still end it. `check-adrs.sh` drops its `| head -1` the same way. A run of the test 300 times in a pinned `ubuntu:26.04` container with every CPU busy did not reproduce the CI failure, before or after; its CI cause stays unconfirmed
- The decision-drift test prints the checker's first three stderr lines when a case fails, and checks that no `ascent-adr` script uses a process substitution or `| head`; `make test-plugins` keeps 400 characters of each failing line (was 100)
- The control that passes the clock's date to the adapters (P1352) survived on 2026-12-02, the fixture's own date: `test-adapters.sh` now runs once with `TODAY=1999-01-01` and checks the checkers receive it
- `ascent-delivery` `check-acceptance.sh` reads `ASCENT_TODAY` when it is set; its test pins it, so "after today" no longer breaks on 2028-02-29, and an `ASCENT_TODAY` that is not a real date (`2026-12-3`, `today`) is bad input, exit 2, where a string comparison would have passed a future sign-off. Release use is unchanged
- The operator-boundary hook (`ascent-delivery`) blocks `hatch publish` and `pdm publish`, and `publish` after a runner's own options (`uv --directory x`, `uv --allow-insecure-host h`, `poetry -C x`, `hatch -e dev`, `pdm -c x`): one list per runner serves both `run` and `publish`, so `pdm -p x run git push` is now seen through too; `hatch run`'s matrix selectors (`+py=3.12`, `-py=3.12`) are skipped, so `hatch run +py=3.12 git push` is blocked

### Changed

- `ascent-governance` `check-audit.sh`: GOV-S1's path test is one function, `outside_repo()`, used where a rejected tier-record folder is kept from the checkers and from the record reader; the contract check's awk names it. The test runs six path forms through all three places
- `ascent-security` `redteam.awk`: `tier_of`'s parameter is `path`, no longer shadowing the global `file` that SEC-R1 reports
- Controls P2270–P2290; P1042, P1056, P2181, P2183, P2190, P2283, P292 and P995 re-anchored

---

## [0.4.29] — 2026-12-03

**App-security standards, trimmed to cheap deterministic checks.** On 2026-12-02 the operator had ASCENT audited against 20 common app-security standards and approved a trimmed scope ([ADR-034](docs/framework/DECISIONS/ADR-034-app-security-standards-trimmed-to-cheap-deterministic-checks.md)). Seven get a check, four are cut down, five become prompts or later work, and none adds a dependency: databases, volumes and file systems encrypted at rest (`OPS-S11`); reads that need sign-in, the https redirect and session-cookie flags in the live checks (`SEC-L11`–`L13`), with login bursts under `SEC-L8`; and, in security-audit, credentials in git history or behind a public build prefix, weak password storage, raw HTML sinks and SQL built from strings.

### Added

- ADR-034, app-security standards trimmed to cheap deterministic checks
- `ascent-ops` `OPS-S11` (High): an `aws_db_instance`, `aws_rds_cluster`, `aws_ebs_volume` or `aws_efs_file_system` (and the CloudFormation `AWS::RDS::DBInstance`, `AWS::RDS::DBCluster`, `AWS::EC2::Volume`, `AWS::EFS::FileSystem`) with no top-level encryption key set to true, or set to false (in any case). A reference counts as set; an Aurora member or a read replica, which inherits its encryption, is not rated; S3 and DynamoDB, encrypted by AWS by default, are left out; an EBS finding says account-level default encryption is not visible in the IaC
- `ascent-security` live checks (`run-live-checks.sh` 0.4.0):
  - `auth-read` and `SEC-L11` (High): an unauthenticated GET on each `required` endpoint that serves GET must not answer 2xx;
  - `https-redirect` and `SEC-L12` (Medium): for an `https://` target, `http://` (port 80, or `--http-port`) must redirect to `https://`; only `https=1` or `0` is recorded, never the location; N/A for an `http://` target;
  - `SEC-L13`: the `headers` probe counts the cookies `GET /` sets and the session-like ones without `HttpOnly`, `Secure` or `SameSite`, never a name or value; Medium without HttpOnly, or Secure on https, Low without SameSite;
  - the `login` endpoint flag and `--allow-login`: 20 empty POSTs to the first login endpoint (`login-burst`), rated under `SEC-L8`; a 429 or 503 is a limit, a 401 or 403 is not;
  - `SEC-L10` also reports a skipped login burst, and results with no `auth-read` or `https-redirect` row where one was needed (files from script 0.3.0)
- security-audit (template `ascent-security-audit`, generated into `ascent-security`), with tests and the twin's helpers `history_findings`, `public_secret_findings`, `password_hash_findings`, `html_sink_findings` and `sql_string_findings`:
  - Step 2: credentials in git history (the lines every commit added, read-only with `Bash(git log:*)`), named by commit and file, never by value, with "rotate first". It skips what the current scan sees (a line still in the file) and what a trial on three repositories showed to be noise (an identifier in code, a placeholder or AWS's example key, a name such as `secretName` or `SecretId`), and reads history byte for byte; secrets behind `NEXT_PUBLIC_`, `VITE_`, `REACT_APP_`, `EXPO_PUBLIC_`, `PUBLIC_`, `NUXT_PUBLIC_` or `GATSBY_`, and `service_role` in front-end code (High). `ANON_KEY` and `PUBLISHABLE_KEY` pass, as do names that refer to a secret (`_TOKEN_URL`, `_PASSWORD_MIN_LENGTH`);
  - Step 6, renamed "Dynamic code and injection sinks": a password hashed with a fast hash or stored from the request (High; a hashed reset token is not a password); raw HTML sinks fed a non-literal value (Medium); SQL built from strings in a query call (Medium, "verify")
- Prompts, each pinned by a rule test: upload and bot questions in `threat-model`'s STRIDE table; mass assignment, server-side validation and trimmed responses in the Security and privacy review lens; a bot-protection cost line in `deployment-options`, priced from the pricing file or live, never from memory
- Tests: `test-check-iac-config.sh` (285 cases on three awks), `test-check-live-results.sh` (408), `test-run-live-checks.sh` (95, with a `redirect` and a `redirect-http` fixture mode, a login endpoint, cookies and a required GET path), `test-live-rules.sh` R6, `test-delivery-rules.sh` D12, `test-skill-rules.sh` R14, and Tests 9–13 of the template's `test-ascent-security-audit.sh`
- Controls P2210–P2269 and M62–M100, which break: each new rule's match, exclusions, severity, N/A text and record (no value, cookie name or location written); the loop bounds; the login tally; `--http-port`; the history scan, its redaction, its vendored-path skip and each of its filters; each public prefix, sink and SQL join; and each pinned prompt

### Changed

- Framework 0.4.28 → 0.4.29; `ascent-security` 0.5.1 → 0.6.0, `ascent-ops` 0.3.2 → 0.4.0, `ascent-delivery` 0.3.1 → 0.3.2, `ascent-architecture` 0.2.3 → 0.2.4; the other plugins stay as they are
- The shared security-audit severity table: the credential row covers git history; four rows for public-prefix secrets, password storage, raw HTML sinks and string-built SQL. sec-posture classifies the new findings
- The `security-auditor` agent applies the new security-audit checks by reading, and reports the history scan as "not checked here"; its live-severity table and `security-test`'s gain `SEC-L11`–`L13` and the login burst
- `live-rules.md`, the contract template (the `login` flag), `secure-config-rules.md`, the ops severity tables and the rule ranges (`OPS-S1`–`S11`, `SEC-L1`–`L13`) across the READMEs, PILLARS and the architecture principles
- P292 and P995 move to the 0.6.0 skill version, and M61 to the longer class list, with the same ids and intent
- Release docs updated for 0.4.29

---

## [0.4.28] — 2026-11-27

**The seven minors deferred from v0.4.27, and a refreshed control order.** The v0.4.27 final review deferred seven minor findings; this release fixes all seven, each with a test seen failing first and negative controls. Two follow the operator's calls of 2026-11-27, recorded in [ADR-033](docs/framework/DECISIONS/ADR-033-github-mcp-read-tools-and-unsigned-tier-records.md): a tier record that is unsigned or incomplete counts as tier 3, the base, and GitHub MCP read tools are allowed by the shape of their name. The order file `make/mutant-order.tsv` gains a row for the v0.4.27 controls, so fast mode runs their catching test first.

### Added

- ADR-033, which amends ADR-031 decision 9 (GitHub MCP read tools) and refines decision 5 (an unsigned tier record)
- Tests:
  - `test-check-ai-design.sh`: a model name in a trailing `#` or `//` comment, a private field (`this.#model`, `static #MODEL`), `//` as floor division in Python, a `//` in a TS regex literal, a `#` and a `//` inside a string, and a commented-out tool; an unsigned, guessed, undated and incomplete tier record, a repeated `tier` row, a record that cannot be read, and a signed one (549 cases)
  - `test-check-ai-evidence.sh` and `test-check-ai-runtime.sh`: an unsigned tier-2 record and a tier-1 record dated 2026-02-30, each read as tier 3, with the reason on the summary line
  - `test-check-redteam.sh`: an unsigned tier record, a repeated `tier` row, and a waiver whose id is `*` run from a folder of files; the tier helper writes a whole signed record
  - `test-operator-boundary.sh`: commands behind `uv run`, `uv tool run` (a versioned tool too), `poetry run`, `pdm run`, `pipenv run`, `hatch run` and `hatch env run`, with the runner's own options before `run` and `run`'s options after it, blocked as the bare command is, and their ordinary uses allowed; six GitHub MCP read tools allowed and six writes still blocked (1020 cases)
  - `test-ai-tier.sh`: an orphan under `my app/`, named whole; a rejected `ai_tier_dir` that reaches no checker
  - `test-ai-rules.sh` R12 and `test-live-rules.sh` R10: the `ai-reviewer` and `security-auditor` agents, the `ai-review` and `security-test` skills and the AI rules reference read an incomplete or unsigned tier record as tier 3
- Controls P2162–P2209, which break:
  - the comment cut in `AI-M1`: no cut, `//` anywhere a comment in TS, a `#` inside a string a comment, `//` the marker in Python or `#` in TS;
  - the tier record: an unsigned, guessed, placeholder, undated or incomplete record trusted, an unreadable record unreported, any day of any month a real date, the first of two rows counted, and the reason left off the summary line of each checker;
  - the runners: `uv run`, `uv tool run`, `poetry`/`pdm`/`pipenv run`, `hatch run` and `hatch env run` not stripped, the runner's own options and their values not skipped, `run`'s options and option values not skipped (`-C`, `-P`, `-i`, `--exclude-newer`), `--module=` not read, a versioned tool kept whole, `hatch`'s `env:` prefix kept;
  - the MCP rule: a verb-last read blocked, a write verb with a read ending allowed, the last word read as the whole name;
  - `GOV-A1`'s message joined with spaces or split at a space in a path; the rejected tier folder passed, the skipped option ignored or not passed;
  - the red-team waiver globbed;
  - the sentence on unsigned records in the two agents, two skills and the AI rules reference.

### Changed

- Framework 0.4.27 → 0.4.28; `ascent-ai` 0.1.0 → 0.1.1, `ascent-delivery` 0.3.0 → 0.3.1, `ascent-governance` 0.3.0 → 0.3.1, `ascent-security` 0.5.0 → 0.5.1; the other plugins stay as they are
- `ascent-ai`:
  - `AI-M1` reads model names in code only: the file's own comment marker (`#` in Python, `//` in TS and JS), at the line start or after a space or tab and outside every string, ends the line. `this.#model = "gpt-4o"`, `budget // 2` in Python, `"https://…"` and `"see #a"` still count.
  - A tier record is used only when it has every field of the template, a `decided_by` that is not empty, `_` or `# guess`, and a `decided_on` that is a real date; otherwise the checker uses tier 3 and its summary line names the reason, for example `tier 3 (docs/governance/ai-tier/bot.md is not signed: decided_by is empty)`. When a field has two rows, the last counts, as `ascent-governance` reads it. `ascent-governance` still fails an unsigned record (`GOV-A3`).
  - The `ai-reviewer` agent and the `ai-review` skill rate the same way, and their `AI-A5` row asks for a signed record.
- `ascent-security`: `check-redteam.sh` reads the tier record as `ascent-ai` does, and reads each waiver as words, never as file names; the `security-auditor` agent and the `security-test` skill say so
- `ascent-delivery`: the hook strips the project runners `uv run`, `uv tool run` (as `uvx`, a version included), `poetry run`, `pdm run`, `pipenv run`, `hatch run` and `hatch env run`, with the runner's own options before `run`, as it strips `npx` and `uvx`, so every rule sees the command behind them; a GitHub MCP tool whose last word is `read`, `get`, `list` or `search` is a read unless its first word is a write verb (`pull_request_read` passes, `mark_all_notifications_read` does not)
- `ascent-governance`: `GOV-A1` names each orphaned path whole; a `governance.ai_tier_dir` that `GOV-S1` rejects is never passed to a checker, which then runs at tier 3
- P1776, P1777 and P2035 move to the new `tier_of`, and P292 and P995 to the 0.5.1 skill version, with the same ids and intent
- `make/mutant-order.tsv`: rows for the v0.4.27 and v0.4.28 controls, from this release's final fast runs
- Release docs updated for 0.4.28: the README, with v0.4.19 moved under Earlier releases; CLAUDE.md; the ROADMAP's current state and v0.4.28 section; ARCHITECTURE, the capability map and the banners. The control figure is 2252 (2204 plus P2162–P2209), and the decision figure is 33.

### Removed

- From Planned: auditability and the `ascent-governance` conductor, which shipped in v0.4.24

---

## [0.4.27] — 2026-11-25

**The AI lifecycle, and an ASCENT code reviewer.** The five actions of the 2026-11-22 review of ASCENT against a 12-stage AI lifecycle, in one release so CI runs once ([ADR-031](docs/framework/DECISIONS/ADR-031-ascent-ai-and-the-ai-lifecycle.md), [ADR-032](docs/framework/DECISIONS/ADR-032-code-reviewer-and-the-code-review-lens.md)). A new plugin, `ascent-ai` 0.1.0, checks AI applications by evidence, from the least autonomy that does the job to evals, tracing and spend. `ascent-governance` 0.3.0 adds an AI risk tier that a person signs and that scales every AI rule. `ascent-security` 0.5.0 adds red-team results and the AI threats. The operator-boundary hook now blocks paid compute and GitHub writes through MCP tools. `ascent-delivery` 0.3.0's `code-reviewer` gives the last lens without an ASCENT reviewer one, renamed Code review.

### Added

- ADR-031 and ADR-032
- `ascent-ai` 0.1.0, hand-written, code `AI`:
  - `ai-design`: recommends a single prompt, a fixed workflow or an agent, least autonomy first, with tools, limits, model and fallback, eval plan and off switch; drafts the design record, the `ai:` contract section and an ADR, written only after the operator approves
  - `ai-review`: rates an application strong, moderate or weak by lifecycle stage
  - `check-ai-design.sh` (`AI-V1`–`V2`, `AI-M1`–`M3`, `AI-A1`–`A5`, `AI-P1`, `AI-K1`, `AI-F1`): the declarations against the code
  - `check-ai-evidence.sh` (`AI-G1`, `AI-E1`–`E5`, `AI-R1`–`R2`, `AI-L1`–`L2`): the golden set, Promptfoo or `ascent-evidence-v1` results, the attack slice and retrieval sources against their targets; results are stale when a prompt or golden-set change was committed after them and written after the run, so a prompt committed with its results, or a rebase, is not
  - `check-ai-runtime.sh` (`AI-O1`–`O2`, `AI-C1`–`C3`): tracing, a capture policy, a gateway with a budget and rate limits, a cost-per-task alert
  - `detect-ai.sh`: what counts as an AI application, from the contract, a model SDK, a `prompts/` folder that holds more than code, or `tests/evals/`; several per repository; test data is skipped; a manifest, test code, prompts or evals outside every root belong to the one application below them, so a src layout has no orphans; with none declared, the application is named after the origin remote
  - a read-only `ai-reviewer` agent, first provider of a new delivery-loop lens, AI behavior
  - every severity scaled by the application's tier: tier 3 is the base, tier 2 one level lower, tier 1 two
- `ascent-governance` 0.3.0: the AI risk-tier record, `docs/governance/ai-tier/<application>.md` (`GOV-A1`–`A5`), on every environment above the lowest; adapter kinds that run a checker once per application (`item`, `itemfmt`, `others`, `words`, `env`, `toprung`, `when`); with an AI application the default floors gain the AI checks, the threat model with SEC-T5, `check-redteam` and the `ai-review` review
- `ascent-security` 0.5.0: `check-redteam.sh` (`SEC-R1`–`R3`): fresh garak or Promptfoo red-team results, attack success rates against `security.redteam.max_attack_success`, every hit fixed or waived, and an errored attack (a rate limit, a timeout) counted apart, never as a success; `check-threat-model.sh --ai` adds `SEC-T5`, the four AI threats
- `ascent-delivery` 0.3.0: `code-reviewer`, a read-only agent that reads a change in seven passes (intent, changed lines, callers and contracts, project rules, environments, hot-path performance, maintainability), keeps only findings with a failure scenario, and never posts
- The operator-boundary hook blocks paid compute (SageMaker, Bedrock, Vertex AI, Azure ML, OpenAI and Together fine-tuning, `hf jobs`, `modal`, `sky`, `runpodctl`, `promptfoo eval` and `redteam run`, `garak`, `lighteval`) and, through a second matcher `mcp__.*`, every GitHub MCP tool but get, list, search and view, on any server whose name joins `github` to other words by `_` or `-`
- Tests: `test-detect-ai.sh` (306), `test-check-ai-design.sh` (480), `test-check-ai-evidence.sh` (378), `test-check-ai-runtime.sh` (297), `test-ai-rules.sh` (175), `test-check-redteam.sh` (316), `test-ai-tier.sh` (210); `test-adapters.sh` 1500, `test-check-audit.sh` 735, `test-operator-boundary.sh` 852, `test-delivery-rules.sh` D10 and D11; suites 74 → 81
- Controls P1712–P2161 in the groups `ascent-governance-ai-1` to `-3`, `ascent-ai-detect`, `ascent-ai-design`, `ascent-ai-evidence`, `ascent-ai-runtime`, `ascent-ai-rules`, `ascent-security-redteam` and `ascent-delivery-review`, and in existing groups; the figure goes 1776 → 2204

### Changed

- Framework 0.4.26 → 0.4.27; `ascent-security` 0.4.0 → 0.5.0; `ascent-delivery` 0.2.2 → 0.3.0; `ascent-governance` 0.2.1 → 0.3.0; `ascent-ai` 0.1.0 (new); `ascent-architecture` 0.2.3, `ascent-ux` 0.3.3, `ascent-ops` 0.3.2, `ascent-quality` 0.2.2, `ascent-adr` 0.1.2 and `ascent-docs` 0.1.2 for their regenerated `plugin-signals.md`; `ascent-session` stays 0.1.0
- The Correctness lens is now Code review, in all four lens tables; its fallback prompt names the seven passes and the filter; `review-lenses.md` forbids passing a provider an option that posts, comments or edits
- The adapters pass `--threshold Low` to the four tier-scaled checkers, so a tier-2 Medium finding reaches the verdict as a condition
- `ascent-quality`'s scope says AI evals are `ascent-ai`'s
- Release docs: README, CLAUDE.md, ROADMAP, ARCHITECTURE, the capability map and both banners (11 plugins, 55 components, 81 suites, 2204 controls, 32 decisions)

### Fixed

- F8: `test-gate-fast.sh` G18 and G19 clear `MUTANT_FAULT`, so a developer with it exported sees a pass, not the refusal
- F9: a control for the R2 check of the GOV-L1 sentence in `governance-rules.md` (P2057)
- `adapt.awk`: the per-item format kind reused the `item` variable, so a later row lost its application

### Notes

- Trials, all read-only:
  - `detect-ai.sh` on four repositories, the three checkers on two AI repositories, `ai-design` on one. Every false positive found was fixed test-first with a control: a Bedrock client counted only with an AWS SDK import, a token limit in a variable named near the call, test data skipped, and `ai-design` told to read hand-built loops and notebooks, ask for the baseline on existing code, and rate a read-only tool reversible.
  - `code-reviewer`, against `engineering:code-review` and the v0.4.26 fallback prompt, on five seeded bugs from ASCENT's own history and a JavaScript repository, two seeded maintainability defects and a correct past change: correctness 5/5 for all three; maintainability 2/2, 1/2 and 0/2; on the correct change one Low finding, confirmed by `finding-verifier` (F8, fixed here). The gate passed with no calibration round.
- Known limits: `check-ai-design.sh` does not see an agent loop built by hand as a step graph, or code in notebooks; a GitHub MCP server whose name has no `github` word is not recognized
- CI: the GOV-A and per-application controls run in three groups, `ascent-governance-ai-1` to `-3`, because as one group of 68 they passed the 25-minute fast-mode limit on macOS (the pull request's first run cancelled it at 50 of 70 controls, none surviving); each takes about 17 minutes there. `make/mutant-order.tsv` is not refreshed this release: the local full-mode run was stopped at 1543 of 2182 controls, with no survivor and two stale anchors (P1266, P1617, since retargeted), to fix the final review's findings; the full-mode run dispatched after the tag measures every job

---

## [0.4.26] — 2026-11-23

**A checker that crashes is a NO-GO, and the harness refuses both of its test-only variables.** Three gaps found during v0.4.25 ([ADR-030](docs/framework/DECISIONS/ADR-030-exit-2-usage-errors-and-test-only-variables.md)). First, `check-audit.sh` read every exit 2 from a floor checker as a usage error, so a checker that crashed in awk or bash gave conditions instead of a NO-GO. Second, the harness refused `MUTANT_FULL` from the environment but not `MUTANT_FAULT`. Third, the weekly full-mode run's red macOS jobs, which GitHub never started, went unexplained, and full mode, once measured, no longer fits its 40-minute limit.

### Added

- ADR-030
- `own_usage` in `check-audit.sh`: an exit 2 is the checker's own usage error only when its first line is `<name>: …` or `Usage: <name>.sh …`
- Tests:
  - `test-check-audit.sh`: eight cases. They cover an awk error at exit 2, bash's error in its path and bare forms, exit 2 with no output, another checker's name or usage line, the checker's own message, and the known limit after a summary line.
  - `test-adapters.sh`: `usage-first-line` runs every checker `lib/adapters.tsv` names with an unknown option, and with a bad value for each option the table gives it, and requires its own message first whenever it exits 2 (42 bad values do today). Two more cases test a per-record crash at exit 2, alone and beside a real usage error.
  - `test-governance-rules.sh`: two R2 checks of the reference's wording.
  - `test-gate-fast.sh` G19 (6 → 12 cases; the suite 64 → 70): `MUTANT_FAULT` from the environment, on a line of its own, exported and as a prefix, and the harness group's own P362 and P611 still listed.
- Controls P1698–P1711, which break:
  - the first-line rule: always true, never true, any name, the name as a bare prefix, any usage line, or no usage arm;
  - the per-record exit 2: always read as a usage error, or the checker's name read with `.sh`;
  - a real checker's unknown-option message, and its message for a bad `--rto`, without its name;
  - the agent's GOV-S2 row and the reference's sentence;
  - the `MUTANT_FAULT` refusal, from the environment and on a line.
- `validate-skills.yml`: a comment beside the weekly schedule on the jobs GitHub never starts ("The job was not acquired by Runner of type hosted even after multiple attempts"), with `gh run rerun <run id> --failed`

### Changed

- Framework 0.4.25 → 0.4.26; `ascent-governance` 0.2.0 → 0.2.1; the other plugins stay as they are
- `GOV-S2` is now an exit 2 with the checker's own message only, and stays Medium.
  - Any other exit 2 is `GOV-L1` High: "its checker exited 2 without finishing (<first line>)".
  - For a checker run once per record, such an exit ranks High, like any crash. A real usage error on another record is still listed apart.
  - The script's header, the reference, and the severity tables in `launch-readiness` and `governance-conductor` say so.
- The test stub prints its `.out` lines on stderr when it exits 2
- `make/test-mutants.sh` refuses `MUTANT_FAULT` from the environment and on any line outside the harness group, as it refuses `MUTANT_FULL`. It exits 2 with a message that names the variable.
- The negative-control jobs' full-mode limit goes from 40 to 150 minutes, and to 240 for the harness group, whose controls each rerun the whole gate; fast mode keeps 25
- P1623, P1366, P1612, P1688 and P1693 move to the new code and text, with the same ids and intent
- Release docs updated for 0.4.26:
  - the README, with v0.4.17 moved under Earlier releases;
  - CLAUDE.md;
  - the ROADMAP: the current state, the order set on 2026-11-22, a planned `ascent-ai` row and the v0.4.26 section;
  - ARCHITECTURE, the capability map and the banners.

  The control figure is 1776 (1762 plus P1698–P1711), and the decision figure is 30.

### Notes

- The 49 exit-2 sites of the nine adapted checkers, two of them in a library `check-test-evidence` calls, all print their own message first, so no checker changes
- Full mode, measured on 2026-11-22 with one control from each group, and on 2026-11-23 with the whole harness group:
  - the harness group is predicted at about 147 minutes on macOS, the slowest group, and `ascent-governance-adapters` at about 102 at this release's counts;
  - eleven groups are predicted over 40 minutes;
  - the whole run is about 1,460 macOS job-minutes.

  The release runbook dispatches a full-mode run on `main` after the tag.
- The weekly runs of 2 and 16 November came before v0.4.24's governance controls, and their red jobs never started

---

## [0.4.25] — 2026-11-20

**Faster negative controls, and conditions for Medium and Low check failures.** v0.4.24's governance controls were more than half of CI's macOS control time, mostly because the test that caught a control often ran last, and two baselines ran the same suite ([ADR-029](docs/framework/DECISIONS/ADR-029-learned-order-one-baseline-and-gov-l1-severity.md)). Fast mode now runs first the test that caught each control last time. The order cannot change a verdict, only how soon it is known. `ascent-governance` 0.2.0 rates a failing check by its checker's most severe finding, so a check that fails with only Medium or Low findings gives GO WITH CONDITIONS, and a High finding, or a checker that stops without finishing, still gives NO-GO.

### Added

- `make/mutant-order.tsv`, generated: for each T11 control, the behavior test that caught it in fast mode; `make mutant-order FROM=<times file>` (`make/mutant-order.sh`) merges a times file into it, keeps every other row and drops the rows of controls that no longer exist, and refuses a times file without the `caught by` column, leaving the file as it was; the file is readable by everyone, and a missing or damaged order file only costs time
- `make/test-plugins.sh` reads `ASCENT_T11_LEAD=<test>`: in fast mode that test runs first, ahead of the path and file-name tiers; normal mode ignores it. The harness sets it for each control from the order file, and the summary adds an `order` line: how many T11 controls were led by their catching test, and how many stale rows were ignored
- `make test-mutants TIMES=<file>` gains a seventh column, `caught by`
- `make/test-mutants.sh --baselines` prints the baselines a run would launch, and stops
- `MUTANT_FULL=<sections>` scopes the full-mode rerun of a control in the harness group: P359, P360, P362 and P373, the survivors and disagreements the self-test needs, no longer rerun the whole gate. The harness refuses it with exit 2 when it comes from the environment or when any line outside the harness group sets it, so a real control's full-mode rerun is always the whole gate
- Tests: `test-gate-fast.sh` G15–G20 (32 → 64: the lead, a lead that passes, the catching test, merge, count and write, the baselines, the refusal in each form); `test-mutants-harness.sh`: the times file's seventh column, which baselines a T11-only and a mixed run launch, P835 through the fast-mode baseline, and seven order cases, among them a lead that names a passing test, which gives the same verdict, and an order file that cannot be read, which the harness reports as a copy failure instead of stopping; `test-check-audit.sh` (167 → 192), `test-adapters.sh` (253 → 261) and `test-governance-rules.sh` (164 → 167) for GOV-L1's severity
- Controls P1668–P1697: the lead ignored, put last, honoured in normal mode or ending T11 when it passes; the catching test read wrongly; merge, count and write; the baselines; the refusal and its forms; GOV-L1 always High, from the first finding, an unknown severity or no FAIL line read as Low, only the first acceptance record, an unknown severity cited last, stderr ignored; the severity tables and the README
- ADR-029

### Changed

- Framework 0.4.24 → 0.4.25; `ascent-governance` 0.1.0 → 0.2.0; the other plugins stay as they are
- `GOV-L1` takes the most severe finding the checker printed, on stdout or stderr: High when any is High, when it printed none, or when a severity is not High, Medium or Low; otherwise Medium or Low. It cites the most severe first, a finding of no known severity with the High ones. A checker run once per record (`check-acceptance`) takes the most severe finding across every failing record. A Medium or Low GOV-L1 gives GO WITH CONDITIONS at every environment, and a project's CI job stays green and lists it; the severity table in `launch-readiness` and `governance-conductor` has three GOV-L1 rows
- In fast mode one baseline per group runs the behavior tests: `P00-fast-baseline`; `P00-baseline` runs the run's other checks, and is not launched when T11 is the only one. Full mode keeps its single whole-gate baseline. P835 fails through the fast-mode baseline
- P1265–P1267, P1365, P1368 and P1634 move to GOV-L1's new code, with the same ids and intent; P1576's anchor no longer names a release, so it never needs moving again
- This repository's own T17 stays strict: any GOV failure fails it, except a waiver due soon
- The README, CLAUDE.md, ROADMAP, ARCHITECTURE, the capability map and the banners for 0.4.25; the control figure is 1762 (1732 plus P1668–P1697) and the decision figure 29

### Notes

- Measured locally on `ascent-governance-views-1`, three controls at a time, with both baselines still in: control time 1,197 s → 351 s and wall time 8:29 → 3:51 once the order was learned, every control killed both times
- The governance groups and the weekly full-mode run stay as they are: merged groups would run far past the weekly job's limit

---

## [0.4.24] — 2026-11-20

**Launch readiness and auditability.** A new plugin, `ascent-governance`, answers one question for one environment at a time, "are we ready to go live here?", with GO, NO-GO or GO WITH CONDITIONS, and cites every reason ([ADR-028](docs/framework/DECISIONS/ADR-028-auditability-and-the-governance-conductor.md)). The other plugins' checks run fresh at no token cost, each review that needs judgement leaves a dated record, every waiver is listed with its ADR and its review date, and the answer is a launch record that Claude drafts and only a person signs. The same check runs in a project's own CI, and on every gate run of this repository.

### Added

- `ascent-governance` 0.1.0: skills `launch-readiness` (entry point, `gov-severity` table), `governance-review` and `review-record`, agent `governance-conductor`
- `scripts/check-audit.sh`: an environment's floor from the contract's new `governance` section, each floor inheriting the ones below it; `GOV-S1`–`S2` (the section can be read and run), `GOV-L1`–`L5` (every check on the floor passes and is measured; the launch record is signed by a person, by a listed approver, for the code as it is), `GOV-W1`–`W4` (every waiver has an accepted ADR and a review date that has not passed) and `GOV-R1`–`R4` (each review has a record within its maximum age, with no open High finding, in a log that is only added to)
- `scripts/lib/adapters.tsv`: how each of nine checkers in seven plugins is run from the contract; a behavior test holds every option against the checker's own usage line
- Three views of one result: `--record` writes the launch record (never over an existing one, and only when the working copy is the commit it names), `$GITHUB_STEP_SUMMARY` gets the same result in CI, and `--html` writes one page with no script and nothing fetched (`--html --from <record>` for a signed record)
- Default floors when the contract has no `governance` section: by maturity target, and only for the plugins whose signal the repository shows; a plugin that is not available is unmeasured, never a NO-GO
- `ascent-security` 0.4.0: `scripts/check-env.sh`, `SEC-E1`–`E3`: no `.env` file tracked by git, every `.env` file ignored, every `.dockerignore` excludes it; it reads file names only, never a value
- `ascent-delivery` 0.2.2: with a `governance` section in the contract, the prod runbook's second step runs `check-audit.sh --env prod` and stops on NO-GO
- "Recommended next" in every hand-written skill that has the line also names the plugins whose signal the repository shows and whose skills the session lacks, from `references/plugin-signals.md`, which `make plugins` generates from the registry; `ascent-governance` also carries the whole registry as `references/registry.md`
- This repository's contract gains a `governance` section (ladder `local`, `release`); gate check T17 runs `check-audit.sh --env release` on the framework itself
- Tests: `test-check-audit.sh` (167), `test-contract-reader.sh` (66), `test-adapters.sh` (253), `test-waivers.sh` (91), `test-review-log.sh` (137), `test-launch-records.sh` (156), `test-views.sh` (212), `test-governance-rules.sh` (164), `test-check-env.sh` (75); the script tests run on the default awk, mawk and gawk, against throwaway git repositories with set dates
- Controls P1242–P1667, most of them in the new groups `ascent-security-env`, `ascent-governance`, `ascent-governance-ladder`, `ascent-governance-adapters`, `ascent-governance-waivers`, `ascent-governance-reviews-1` to `-3`, `ascent-governance-launch-1` to `-4`, `ascent-governance-views-1` and `-2` and `ascent-governance-rules` (the slow areas split so that each CI job on macOS keeps inside 25 minutes), each checked to change its file under BSD and GNU sed
- ADR-028

### Changed

- Framework 0.4.23 → 0.4.24; `ascent-security` 0.3.0 → 0.4.0, `ascent-delivery` 0.2.1 → 0.2.2, `ascent-architecture` 0.2.1 → 0.2.2, `ascent-ux` 0.3.1 → 0.3.2, `ascent-ops` 0.3.0 → 0.3.1, `ascent-quality` 0.2.0 → 0.2.1, `ascent-adr` 0.1.0 → 0.1.1, `ascent-docs` 0.1.0 → 0.1.1; `ascent-session` stays 0.1.0
- Gate check T1 compares every file `make plugins` writes with a fresh build, so a stale copy of the registry fails; a change to `docs/framework/OWNERSHIP.md` now comes with `make plugins` and a version bump of the plugins whose copies changed
- The gate checks the `gov-severity` table (T5) and has seventeen sections
- The registry: one plugin, three skills, one agent, families `GOV-S`, `GOV-L`, `GOV-W`, `GOV-R` and `SEC-E`, the `governance` section, and the launch-readiness domain released
- The roadmap: auditability, the governance conductor and "Recommended next" are done; `ascent-node-stack` moves to last
- PILLARS: launch readiness, waivers and review records are new rows; the change audit trail is checked for acceptance and launch records; decision traceability stays partial
- CI: the harness self-test job may run 75 minutes, up from 45: on macOS its parallel-run test reruns the whole gate, which the governance tests lengthen, and went past 45 minutes on this release's pull request
- The README, CLAUDE.md, ROADMAP, ARCHITECTURE, the capability map and the banners for 0.4.24; the plugin figure is 10, the component figure 48, the suite figure 74, the control figure 1732 (1306 plus P1242–P1667) and the decision figure 28

### Fixed

- Calibrated on a read-only trial of three repositories, before release: with no `ux.pages` in the contract, `ascent-ux/check-flow-integrity` is unmeasured and says which key to set, where it had read every HTML file in the repository, generated coverage reports included; `SEC-E3` cites the line of a `.dockerignore` that holds several patterns, which Docker reads as one pattern that excludes nothing
- The scope self-test expects `ascent-governance`'s behavior tests to run when any plugin's files change, because they run every plugin's checkers
- From the independent review, before release, each finding checked by the finding verifier before it was fixed, each fix with a test that failed first and a negative control:
  - `GOV-S1` fails a `governance` section with a key this version does not read or a value of the wrong kind. `sign_off: yes`, a misspelled `sign_off`, `reviews` written as a list, or `checks` and `approvers` written as one word had been read as "no sign-off, no reviews, no checks", and the answer could be GO. The contract reader continues an inline map over several lines, reads a map inside a map, and drops a byte-order mark
  - A checker that stops without finishing (any exit but 0, 1 or 2) is a failed check (`GOV-L1`), not a broken adapter; an acceptance record that cannot be read no longer hides another record that fails; a checker whose every line is `N/A` is unmeasured, and one that left rules out says which
  - The review log: a row that cannot be read and is newer than a review's newest readable row makes that review due; a row below a blank line or a note is read, where it had been dropped; a High count above the number of rule ids named is a High finding; a tab inside a cell no longer cuts the cell
  - Waivers: one whose `review_by` is not a date covers nothing; one that does not say what it skips is a Medium finding (`GOV-W4`)
  - Launch records: a signature needs a letter, so a line of underscores is not one; a record file dated after today, or on no real day, is not read; a file moved into the launch folder is a change to the file it was (`GOV-L5`, `--record`); `--record` accepts a doubled slash, and the `GOV-L3` message names the file to write
  - The page: never written through a link, into a new folder under a link to the launch folder, into the launch folder under another spelling, or over a file that only quotes the script's mark; a backslash, a link or bold in a contract value is shown as text in the record, the job summary and the page
  - `--env` is one whole name of the ladder, and an environment's name is letters, digits, `-` and `_`; a ladder of one rung carries every tier; `governance.launch_dir` and `review_log` are paths inside the repository; the contract's gate is not run inside itself; in the plugin cache the highest version is found by number; `--record`, `--html` and `--from` are read from where the command is run
  - `SEC-E1` reads paths that git prints in quotes (a space, a letter outside ASCII) as they are; `SEC-E3` reads `Dockerfile.dockerignore` as an ignore file
  - `delivery-loop` stops the prod runbook on `NO-GO` or on any exit other than 0; `launch-readiness` writes no record of a NO-GO unless the operator asks for one; `review-record` names one rule id for each open High finding

---

## [0.4.23] — 2026-11-18

**Decision records, session continuity and documentation.** Three hand-written plugins that work in any repository ship in one release ([ADR-027](docs/framework/DECISIONS/ADR-027-decision-session-and-documentation-plugins.md)): `ascent-adr` keeps the decision record whole and the code true to it, `ascent-session` carries the work from one session, and one person, to the next, and `ascent-docs` keeps documentation findable and true to the repository. The delivery loop gains a lens for each review, and the framework now checks its own ADRs on every gate run.

### Added

- `ascent-adr` 0.1.0: skills `adr-check` (entry point, `dec-severity` table), `adr-write` and `decision-drift`, agent `decision-reviewer`
- `scripts/check-adrs.sh`: `DEC-S1`–`S8` in the ASCENT, Nygard and adr-tools, and MADR formats: required sections, numbering, the index, status, supersession both ways, dates, and accepted ADRs compared with the version git first accepted (with `--acknowledge ADR-N=COMMIT` for a change a person has reviewed)
- `scripts/check-decision-drift.sh`: `DEC-C1`–`C3`, the `forbid` and `require` constraints accepted ADRs declare in `decisions.constraints`
- `ascent-session` 0.1.0: skills `session-resume` (entry point, `ses-severity` table), `session-capture` and `handoff`; `scripts/check-session.sh`, `SES-S1`–`S6`: the memory and its decisions dated and only ever appended (from git history), session state kept out of git, complete and fresh, and the handoff current
- `ascent-docs` 0.1.0: skills `docs-review` (entry point, `doc-severity` table), `doc-drift`, `doc-stub` and `onboard`, agent `docs-reviewer`
- `scripts/check-docs.sh`: `DOC-L1`–`L5` and `DOC-P1`–`P4`: links and GitHub anchors resolve, stale markers dated by `git blame`, documents older than what they link to, a README, persona entry points, every document reachable within the click limit
- `scripts/check-doc-drift.sh`: `DOC-R1`–`R6`: the paths, make targets, package scripts, environment variables, version and runtimes documents name, against the repository
- `scripts/doc-stub.sh`: a tutorial, how-to, reference, explanation or persona entry point from a stub with guidance in every section; never overwrites
- `make doc-stub TYPE=... TITLE="..."` runs it (no longer a stub target)
- `ascent-delivery` 0.2.1: the Decisions (`ascent-adr:decision-reviewer`) and Documentation (`ascent-docs:docs-reviewer`) lenses, with fallback prompts
- This repository's `.ascent/contract.yml`, with a `decisions` section; gate check T16 runs `check-adrs.sh` on the framework's ADRs, and CI's gate job checks out the full history for DEC-S8
- README: "What a run costs", token ranges for every kind of run, with their assumptions
- Tests: `test-check-adrs.sh` (258), `test-check-decision-drift.sh` (99), `test-adr-rules.sh` (70), `test-check-session.sh` (180), `test-session-rules.sh` (56), `test-check-docs.sh` (201), `test-check-doc-drift.sh` (216), `test-doc-stub.sh` (83), `test-docs-rules.sh` (142); the script tests run on the default awk, mawk and gawk, against throwaway git repositories with set dates
- Controls P1001–P1241 in groups `ascent-adr`, `ascent-session`, `ascent-docs` and `ascent-delivery-lenses`, each checked to change its file under BSD and GNU sed
- ADR-027

### Changed

- Framework 0.4.22 → 0.4.23; `ascent-delivery` 0.2.0 → 0.2.1
- The registry: three plugins, ten skills, two agents, families `DEC-S`, `DEC-C`, `SES-S`, `DOC-L`, `DOC-P` and `DOC-R`, sections `decisions`, `session` and `docs`, two domains and two lenses; only `ascent-node-stack` remains planned
- The gate checks the `dec-severity`, `ses-severity` and `doc-severity` tables (T5)
- PILLARS: decision traceability is checked in any repository, with negative controls; session continuity and documentation findability and accuracy are new rows
- The README, CLAUDE.md, ROADMAP, ARCHITECTURE, the capability map and the banners for 0.4.23; the plugin figure is 9, the component figure 44, the suite figure 65, the control figure 1306 (1065 plus P1001–P1241) and the decision figure 27

### Fixed

- `docs/framework/DECISIONS/INDEX.md` lists ADR-026, which v0.4.22 left out; found by the new checker's first run on this repository
- ADR-009's paragraph added in v0.4.3, after its release, is acknowledged in `.ascent/contract.yml` with the reason, so later changes to it fail
- Calibrated on a read-only trial of three repositories, before release: `check-adrs.sh` reads a status and a date that share a line, a date in the status line, and finds ADR-NNN files kept in a shared folder such as `docs/` (without reporting the folder's other documents); a repository whose ADRs have Alternatives but no Cost implications is read as Nygard, not ASCENT. `check-doc-drift.sh` reads every `package.json` (workspaces) and no longer stops at a `}` inside a script, ends a make command at an aligned description, skips placeholder and example paths, and checks "Version:" lines in READMEs only; `ADR-NNN` files are left to `ascent-adr`, and a Commands or Development heading counts as getting started. Controls P1202–P1217
- From the independent review, each finding checked by the finding verifier before it was fixed (14 confirmed, 1 settled by the repository's no-intervals rule): `doc-stub` refuses a path that leads out of the repository through a symlinked folder and a persona with no ASCII name; `make doc-stub` passes the title in single quotes; `SES-S3` compares each version of the working memory with the versions it was made from, so entries appended on parallel branches are not lost; "supersedes" claims an ADR only when a reference follows it; `check-decision-drift.sh` finds the ADR folder as `check-adrs.sh` does (`lib/adr-dir.sh`, shared), including folder names with spaces and ADRs at the root; the docs checks read non-ASCII file names, take git dates in a subfolder of a repository, skip indented code blocks, and use no regex intervals; `make -C`, `-f` and options with an argument, pre-release versions, "Node.js 20+" and `include $(wildcard ...)` are read correctly, and a GNUmakefile comes first. Controls P1218–P1241

---

## [0.4.22] — 2026-11-17

**Live security testing and the threat model.** `ascent-security` 0.3.0 checks what no file can show: how a running application answers a hostile request, and which threats each way in faces ([ADR-026](docs/framework/DECISIONS/ADR-026-live-security-testing-and-threat-model.md)). The operator runs every request from a runbook Claude writes, against a local or beta target; Claude rates the committed results. Claude drafts the threat model, and only a person reviews it.

### Added

- `ascent-security` skill `security-test`: Step 0 proposes `security.endpoints` and `security.live` from the routes; it checks the threat model first, shows a dry run, writes the runbook (pre-flight, the live checks, ZAP baseline, nuclei and dalfox in pinned containers, post-flight), then rates the results; `live-severity` table, copied into the agent
- `ascent-security` skill `threat-model`: drafts or updates `docs/security/THREAT-MODEL.md` with STRIDE per entry point (ids `EP-<n>` and `TH-<n>`), writes only that file, never fills `reviewed_on` or `reviewed_by`
- `scripts/run-live-checks.sh` (the operator's): headers, TRACE and CONNECT, six traversal payloads, nine disclosure paths, and with `--allow-writes` unauthenticated writes, an oversized and a malformed body, with `--allow-ai` a prompt-injection canary whose answer an echo cannot produce, and a burst of ten; no credentials, no response bodies kept; refuses hosts off the allow-list, production without `--allow-prod`, and anything but loopback inside Claude Code; `--dry-run`
- `scripts/check-live-results.sh`: `SEC-L1`–`L10`, the results file and ZAP JSON, nuclei JSONL and dalfox v3 JSONL reports, with waivers, a threshold and prototype notes
- `scripts/check-threat-model.sh`: `SEC-T1`–`T4`
- `references/live-rules.md`; the contract's `security.endpoints`, `security.live` and `security.threat_model`
- `security-auditor` checks 9 (threat model) and 10 (committed live results), by reading
- Tests: `test-run-live-checks.sh` against a Python test server on 127.0.0.1 (hardened, vulnerable and rate-limited modes, stopped after 300 seconds at most), `test-check-live-results.sh`, `test-check-threat-model.sh`, `test-live-rules.sh`
- Controls P917–P1000 in groups `ascent-security-live` and `ascent-security-threat`
- ADR-026

### Changed

- Framework 0.4.21 → 0.4.22; `ascent-security` 0.2.0 → 0.3.0
- The registry: skills `security-test` and `threat-model`, families `SEC-L` and `SEC-T`, the `live-severity` marker; the "threat model" and "security testing (live, operator-run)" domains are released
- The gate checks the `live-severity` table (T5)
- PILLARS: security testing (live) and the threat model move from Gap to Partial
- The README, CLAUDE.md, ROADMAP, ARCHITECTURE, the capability map and the banners for 0.4.22; the component figure is 32, the suite figure 56, the control figure 1065 (981 plus P917–P1000) and the decision figure 26

### Fixed

- Control P890 (v0.4.20) changed nothing under GNU sed, so on Linux it never removed the guard it tests: its `$` is now `[$]`. Every control's edit was checked under both BSD and GNU sed
- The live-checks test fixture no longer looks up its host's name when it starts, which outlasted the test's wait on GitHub's macOS runners; the test waits up to 30 seconds and prints an early stop as a `FAIL` line the gate reports

### Notes

- The scanner images are `zaproxy/zap-stable:2.17.0`, `projectdiscovery/nuclei:v3.11.1` and `hahwul/dalfox:v3.3.0`, tags checked on Docker Hub on 2026-11-17. The rater is tested on recorded reports, not on the scanners' own runs
- The read-only trial (2026-11-17): no model in `regimedesk`, `sports-tennis-ptc-scoring` or `lloydbriantech-test-platform` (SEC-T1 Medium each); a drafted STRIDE model for a copy of `regimedesk` (one open threat, unreviewed); the live checks against that copy on 127.0.0.1, stopped in the same step (33 results, two Low SEC-L1 headers). One calibration: an oversized-body probe skipped for write endpoints without sign-in is now SEC-L10 and SEC-L5 unmeasured, not N/A
- Not exercised before release: an https target (HSTS), the scanners against a real target, and the skills' full flow on a repository whose contract lists endpoints

---

## [0.4.21] — 2026-11-16

**Faster local verification, with the same checks.** Verifying v0.4.20 took two full runs of the negative controls, about 55 minutes each, the second after a fix that could not change a verdict ([ADR-025](docs/framework/DECISIONS/ADR-025-faster-local-verification.md)). Every run now shows where its time went, T11 runs the right test first, the slowest rules test is about eight times faster, and local reruns can reuse the kills whose inputs have not changed. CI and the final run before a release run everything, as before.

### Added

- `make test-mutants TIMES=<file>` (`ASCENT_MUTANT_TIMES`): every timed control, slowest first (seconds, status, id, group, check, cached); the summary adds the three checks and the three groups that took the most time
- `make test-mutants CACHE=<dir>` (`ASCENT_MUTANT_CACHE`): reuses the kill of a single-plugin T11 control when nothing it can read has changed (the control, its plugin and tests, `skills/`, `.claude-plugin/`, `make/test-plugins.sh`, the harness without the other controls' declarations, bash and awk); only kills are kept, the baselines always run, full mode ignores it, and CI never sets it
- `test-mutants-harness.sh`: the times file and seven cache cases (reuse, another plugin's edit kept, the plugin's, its tests' or the gate's edit rerun, full mode)
- `test-gate-fast.sh` G4: the edited path first, then its file name
- Controls P913–P916: T11's path tier and file-name fallback (`T14.G4`), and R13 for a named id and a range
- ADR-025

### Changed

- Framework 0.4.20 → 0.4.21
- `make/test-mutants.sh` passes T11 the edited path relative to its plugin; `make/test-plugins.sh` runs first the tests that name it, then those that name its file name. P368 moves to the new code
- `tests/plugins/ascent-ops/test-ops-rules.sh` R13: one awk pass per script instead of a `grep` per id and row, 2 seconds instead of 17 for the whole test; checked to print the same results as before on the real table and five broken copies, under bash 5 and 3.2 and three awks
- The README, CLAUDE.md, ROADMAP, ARCHITECTURE and the capability map for 0.4.21; the control figure is 981 and the decision figure 25

### Notes

- Measured on v0.4.20: T11 controls used 93% of the control time, and `ascent-ops` and `ascent-quality` controls took 40–53 seconds each. The behavior tests that spend their time running the script they test were left as they are
- The full run's floor is its baseline, about eight minutes for the whole gate; a later change can scope it to the controls that run
- Local verification runs on a frozen copy of the work tree, so the tree can be edited while it runs

---

## [0.4.20] — 2026-11-16

**A person accepts each change before prod.** `ascent-delivery` 0.2.0 adds an acceptance record to the delivery loop ([ADR-024](docs/framework/DECISIONS/ADR-024-acceptance-sign-off-and-delivery-contract-section.md)): Claude drafts the criteria and their evidence, only a person fills in who accepted each one and when, and `check-acceptance.sh` stops prod until the record passes. The same release closes the `ascent-ux` trial candidates in 0.3.1, with the first Firefox and WebKit walk on real repositories, points operations-only architecture items to `ascent-ops` in `ascent-architecture` 0.2.1, and makes a fresh scaffold pass its own operations checks.

### Added

- `ascent-delivery` 0.2.0 (ADR-024):
  - `scripts/check-acceptance.sh`, read-only: every criterion has evidence that exists in the repository (`DEL-A1`), a person accepted it by name on a real date (`DEL-A2`), and that person is a listed acceptor (`DEL-A3`); `--draft` checks the evidence only. Any failure stops prod
  - `skills/delivery-loop/references/acceptance-template.md`, the record: criterion, evidence, accepted by, accepted on
  - `references/contract-template.yml`, the `delivery:` section of `.ascent/contract.yml`, with `acceptance_dir` and `acceptors`
  - the definition of done drafts the record and runs `check-acceptance.sh --draft`; the beta step has a person accept and the operator commit the record; the prod runbook starts with the full check, and its Stop-if is any `FAIL`
  - runbook steps labelled [C] (read-only, Claude may run it) or [O] (writes, deploys or credentials: the operator only)
  - behavior test `tests/plugins/ascent-delivery/test-check-acceptance.sh` (60 cases on every awk found); `test-delivery-rules.sh` D4 to D8; union-contract cases in `test-operator-boundary.sh`
- `ascent-ux` 0.3.1:
  - UX-U12 matches delegated listeners in any scanned file, and compound selectors (`div.tile[data-act="go"]`); a key listener in the listener's file covers the key handler
  - UX-U11 computes a box-shadow focus ring's contrast against the page background, in every theme: under 3:1 is a finding, and a colour it cannot read (`currentColor`, an unknown token, an inset ring) is a NOTE
  - UX-F3 finds dead-end pages when more than one page is scanned: a full page with no link, form, button, script, back control or refresh (Low; Medium in a core file)
  - UX-R1 and UX-R2 read the relative imports of a file one level deep, so a guard or a visible error in a shared hook or service counts, and the finding names the modules read
- `ascent-architecture` 0.2.1: operations-only items go under Other observations marked `→ ascent-ops`, and Recommended next names `ascent-ops` when any item is
- Template: a fresh scaffold passes `OPS-Z3` and `OPS-Z8`, checked by `test-check-ops-scripts.sh` on a rendered scaffold
- Controls P840 to P912: `ascent-ux` (P840–P871, P908–P912), `ascent-architecture` (P872–P875), the template (P876–P880) and `ascent-delivery` (P881–P907)
- ADR-024

### Changed

- Framework 0.4.19 → 0.4.20; `ascent-delivery` 0.1.3 → 0.2.0, `ascent-ux` 0.3.0 → 0.3.1, `ascent-architecture` 0.2.0 → 0.2.1
- `ascent-delivery` reads the `delivery:` section of `.ascent/contract.yml` (or `.claude/contract.yml`); `.delivery-loop.yml` keeps working. The operator-boundary hook blocks the deploy commands of every contract it finds, and its message names the file and key
- Template: nginx pinned to `1.30-alpine` (the stable line) in `docker-compose.yml`, `docker-compose.dist.yml` and `frontend/Dockerfile`; the prod and dist images tagged `-${PROJECT_VERSION}`; `make/help.sh --help` prints its usage
- `ascent-ux`: the `plugin.json` description matches the marketplace's, and the README's Evidence line names the flow-integrity and reliability checks. The Firefox and WebKit install command uses the `playwright` version `@playwright/mcp` itself depends on, and `flow-check` Step 5 lists the engine differences that are not findings
- `ascent-architecture`: the README no longer calls `ascent-ux` planned
- OWNERSHIP: the `delivery` contract section, the `DEL-A` rule family, and user acceptance sign-off released; ROADMAP, the capability map, PILLARS, ARCHITECTURE, the README and CLAUDE.md for the new versions and the order of 2026-11-16

### Notes

- Order of 2026-11-16: `ascent-security` 0.3.0 next, then `ascent-session`, `ascent-adr`, `ascent-docs` and `ascent-node-stack`, then auditability for projects and the `ascent-governance` conductor
- The control figure is 977 (904 plus P840–P912), the suite figure 52 and the decision figure 24
- Firefox and WebKit trial, read-only, on three of the 0.3.0 trial repositories (a static site of 10 pages, a PWA served without its API, a single-page app), all verified unchanged afterwards. Firefox 159 and WebKit 27.2 walked every page and agreed with Chromium: the failed request shown as an empty list (UX-R2) and the page with no way out (UX-F3, also found by the new static rule) reproduced in both, and a reflow overflow at 320 px showed in both. No engine-only defect was found. Four engine differences, none of them findings, are now in `flow-check` Step 5:
  - WebKit on macOS moves Tab through form controls only; Option+Tab reaches links
  - Firefox gives focus to scrollable regions
  - WebKit and Chromium log a failed request to the console and Firefox does not, so UX-F5 is read from the network requests
  - WebKit once asked for a localhost page's images over https and failed with a TLS error; it did not come back on reload
- `npx playwright install` installs the browsers of the latest stable `playwright` (1.65.1), while `@playwright/mcp@latest` uses 1.66.0-alpha and needs Firefox 1573 and WebKit 2391; the README's command now installs those
- The `.delivery-loop.yml` contract is not removed; a project moves when the skill next runs and the operator agrees

---

## [0.4.19] — 2026-11-16

**The CI scope runs on macOS's bash 3.2.** v0.4.18's `make/gate-scope.sh` built the `--explain` group list with a `case` statement inside `$( )`. bash 3.2, macOS's `/bin/bash`, cannot parse that: it reported a syntax error, skipped the block and still exited 0. The five outputs CI reads were right, so the Scope job and Linux were unaffected, but T15 failed on macOS. The macOS gate and the macOS `scope` controls failed on main and on every pull request.

### Fixed

- `make/gate-scope.sh` builds the group list with a plain loop, not a `case` inside `$( )`
- T15 (`tests/meta/test-gate-scope.sh`) fails a case on any shell error (`<script>: line N: …`), so an error bash 3.2 skips past cannot pass. With the old line back, T15 fails 47 of its 52 cases under bash 3.2

### Changed

- Framework 0.4.18 → 0.4.19

### Notes

- v0.4.18's own pull request found the bug on macOS, but merged at its first commit, before the fix: the required checks are Repository structure and Internal links, and the macOS gate is not one of them
- Verified under bash 3.2 and bash 5
- No plugin changed, so no plugin version or `make/plugins.lock` row changed; no control was added, so the figures are unchanged

## [0.4.18] — 2026-11-15

**CI runs what a change can affect.** A pull request always runs the cheap checks, `make qa`, `make test-skills` and the plugin gate, on both platforms. The slow checks run only where its changed paths reach: behavior tests, T13.0, harness self-tests and negative controls. Every control that edits a changed file runs too, and every behavior test that reads one. Baselines run only what their controls are judged by, T13.0 runs in parallel, and a newer push cancels the older run. Pushes to main and the weekly run still run everything (ADR-023).

### Added

- `make/gate-scope.sh`: from the paths a change touches, which plugins' behavior tests T11 runs, whether T13.0 runs, which harness self-tests run, and which negative controls run, as whole groups or by id. Paths without a rule run everything. `--explain` gives each path's rule; CI writes it to the job summary
- `make gate-scope` and `make gate-changed`: the same scope for a local branch, against `origin/main` (or `BASE=<ref>`), with uncommitted and untracked files; `gate-changed` also runs it
- `make/test-mutants.sh`:
  - `--list` prints every control with its group, check, kind, file, T11 scope and T13.0 and T14 switches
  - `ASCENT_MUTANT_IDS` (`make test-mutants IDS="<id> ..."`) runs named controls only; an unknown id stops the run
- T15 (`make test-plugins`): the scope self-test, `tests/meta/test-gate-scope.sh`. 52 checks: fixture changes with all five outputs checked, the outside reads found in the repository's own behavior tests, and the repository's own control list
- `validate-skills.yml`:
  - a Scope job;
  - `concurrency`, which cancels a superseded pull-request run, never one on main;
  - gate, harness and negative-control jobs that follow the scope
- Controls:
  - the `scope` group, P813–P831 and P836–P839, each narrowing a scope rule;
  - P832, cases dropped from the fixture shards;
  - P833 and P834, the list forms of `ASCENT_ONLY` and `ASCENT_T11_ONLY`;
  - P835, a broken behavior test the baseline must catch
- T14 cases G13 and G14 (`tests/meta/test-gate-fast.sh`) and harness self-test cases for `--list`, named controls and an unknown id
- ADR-023

### Changed

- Framework 0.4.17 → 0.4.18
- A fast-mode baseline runs only the checks its controls name and the behavior tests of the plugins its T11 controls edit, plus T13.0 or T14 when a control needs them, instead of the whole gate; the fast-mode T11 baseline runs only when a control is judged by T11. Full mode keeps the whole gate. P00-ownership-baseline and P00-harness-baseline are folded into P00-baseline
- `ASCENT_ONLY` and `ASCENT_T11_ONLY` (`make/test-plugins.sh`) take lists; `ASCENT_T11_ONLY=none` runs no behavior tests
- `tests/meta/test-check-ownership.sh` runs its cases in parallel: each awk's cases are split into shards, as many in all as there are cores (`ASCENT_TEST_JOBS`), each on its own fixture copy. The shards must cover every case once per awk. About 2.8 times faster locally (104 s for three awks, from about 290); the harness keeps one shard, since its controls already run in parallel
- The ownership group's 13 checker-code controls, judged by T13.0, move to a new `ownership-checker` group, so a plugin or registry change runs `ownership` without them
- P794, P796 and P798 match any version or figure, so a version bump no longer edits them
- The harness self-test jobs run when the harness or the gate changes, and on main and weekly
- ARCHITECTURE, ROADMAP, CLAUDE.md, CONTRIBUTING, the capability map, the README and the PR template describe the scoped CI

### Notes

- The control figure is 904 (877 plus P813–P839) and the decision figure 23
- Review before release (correctness, checked against the code and by running it). Two under-selections, fixed:
  - `ascent-ops`'s behavior tests read the observability contract and the template;
  - `ascent-architecture`'s R12 reads every plugin's directory.

  Both are now found from the tests themselves (a `$ROOT/<path>`, a glob over every plugin), when the scope runs. Also fixed:
  - the Scope job's own output file sat in the checkout, untracked, and would have made every pull request run everything; it now goes to `$RUNNER_TEMP`;
  - the harness diff is read with git's colour, external diff and prefixes reset, and fails closed when no changed line is found;
  - a harness-group control line also runs `test-mutants-harness`;
  - a pipe that SIGPIPE could have misread is gone;
  - if the Scope job fails, the gate runs whole
- No plugin changed, so no plugin version or `make/plugins.lock` row changed

---

## [0.4.17] — 2026-11-15

**The headline figures in the banner, checked against the repository.** The README banner now carries the six figures on one line under the plugin line, which names all six released plugins, `quality` included. The ownership gate reads both banner files and the image's alt text, so the banner cannot drift from the repository.

### Added

- `docs/assets/ascent-banner-light.svg` and `-dark.svg`: a figures line in the plugin line's font, size and colour (`6 plugins · 30 components · 28 project skills · 51 test suites · 877 negative controls · 22 ADRs`); the banner grows from 320 to 356 px, and its description and the README's alt text repeat the plugins and figures for screen readers
- T13.11 (`make/check-ownership.sh`): in both banners, the plugin line must name exactly the released plugins, in any order, and a figures line must exist; every "N label" figure in the banners, their descriptions included, and in the README must match the repository, so a stray "4 plugins" anywhere in the README fails too
- `tests/meta/test-check-ownership.sh`: two fixture banners and cases for the banner, 100 checks per awk, up from 87 (a stale figure in each banner and the alt text, a two-digit figure, a thousands comma, leading zeros, a missing figures line, a missing banner, a missing, an extra and a reordered plugin, no plugin line, a stray README figure)
- Controls P804–P809 in the `ownership` group break a banner (a stale figure in each file, a stale description, `quality` dropped, the figures line removed, a banner removed); P810–P812 break the checker and must be caught by its fixture tests

### Changed

- Framework 0.4.16 → 0.4.17
- README: the "At a glance" section is removed, and its nav link opens the capability map instead; the Now, Next and Later table opens "Status and roadmap", and the capability-map link ends it; v0.4.12 moves into "Earlier releases"
- The banner's chart starts 30 px later along the same slope, at (790, 248), so its first point clears the longer plugin line
- The capability map's figures stay in its own table; control P795 now breaks the README's alt text, and P794 and P798 follow the version bump
- ARCHITECTURE, ROADMAP, CLAUDE.md, the capability map and the PR template describe the banner check

### Notes

- The negative-control figure counts declared controls: 877, 868 before this release plus P804–P812. A CI run of every group reports more, because each group also runs one or two baseline checks of an unmodified copy, which break nothing and are not controls (52 at v0.4.16: 920 in CI, 868 controls)
- No plugin changed, so no plugin version or `make/plugins.lock` row changed

---

## [0.4.16] — 2026-11-15

**A capability map, checked against the repository.** `docs/framework/CAPABILITY-MAP.md` shows what ASCENT can do today: every plugin with its skills, rules and next step, the parent skill and the roadmap, and the README opens with the same headline figures. The ownership gate counts every version and figure on both pages from the repository, so they cannot drift. A documentation audit brought the framework docs, GitHub templates and security policy up to date.

### Added

- `docs/framework/CAPABILITY-MAP.md`: at-a-glance figures (plugins released, plugin skills, agents and hooks, embedded skills, behavior-test suites, negative controls, decision records), one section per plugin, the parent skill, the roadmap and a table of every component. The claude.ai page stays as its visual copy
- README: an "At a glance" section with the same figures and a Now, Next, Later status; the four pillars as a table under "Why ASCENT"; "Built to be trusted" joins the plugin promises and the release bar; releases are listed newest first, with releases before v0.4.12 folded away
- Ownership check T13.11 (`make/check-ownership.sh`, `make ownership`): the map's row and heading for each released plugin give its `plugin.json` version and its skill, agent and hook counts; the parent skill row, "Counts from the repository at vX" and the parent `SKILL.md` version give the `Makefile`'s `FRAMEWORK_VERSION`; the six figures in the map and the README, and the README's plugin badge, are counted from the repository. A figure may carry a thousands comma
- `tests/meta/test-check-ownership.sh`: the fixture gains a map, a Makefile, controls, ADRs and test suites, and 17 cases for T13.11, among them a two-digit skill count, a control written with an environment prefix and a missing map (87 checks per awk)
- Controls P791–P799 in the `ownership` group break the map, the README or `SKILL.md` and must be caught by T13.11; P800–P803 break the checker and must be caught by its fixture tests (T13.0)
- "Checking this role in any repository" sections for the architect, cybersecurity and delivery-lead role references, pointing to their plugins, as the tester and devops references already do

### Changed

- Framework 0.4.15 → 0.4.16; the parent skill's `SKILL.md` version, which had stayed at 0.4.9, is 0.4.16 again and is now checked
- `.claude-plugin/marketplace.json`: the `ascent-ux` entry describes 0.3.0 (four principles, flow integrity and reliability checks, a browser walk of each core flow)
- `.github/SECURITY.md`: supported versions are the latest 0.4.x release and the latest version of each plugin; what counts as a security issue now covers plugin scripts, hooks and agents, a way around the operator-boundary hook, and a report that prints a secret
- ARCHITECTURE: the ownership gate's T13.1–T13.11, a continuous-integration section, the starter-repository build described as Phase 6 work, ADR-022 in the `ascent-ux` row, and "Reading further" through ADR-022, PILLARS, OWNERSHIP and the map
- CLAUDE.md: version, phase line, the layout's PILLARS and CAPABILITY-MAP, the `framework` and `release` commit scopes, the TEST and RELEASE make sections, eval scenarios as Phase 5 work, and `make release-tag`
- CONTRIBUTING: the version lockstep is enforced by T13.11; the Code of Conduct is linked; the Phase 3 export-and-push steps are marked as history
- PILLARS and SCOPE: the quality and security plugins also rate against the contract; the security gap is the threat model and live testing, not a vulnerability scan
- PRINCIPLES §16 names the plugin behavior tests and the negative controls; PHILOSOPHY links PILLARS, OWNERSHIP and the map
- ROADMAP: the current state, a v0.4.16 section, the 0.2.0 releases in the plugin rows, and ADR-013 shown as accepted
- DECISIONS/INDEX: ADR-022 under its exact title
- The PR template asks for OWNERSHIP rows and `make test-harness` when the harness changes; the enhancement template lists plugins
- `make status`, `make help` for `test-plugins`, the `validate-skills` and `release` workflow comments, and the make files' stale "lands in Phase N" headers describe what exists today

### Notes

- No plugin changed, so no plugin version or `make/plugins.lock` row changed. Two audit findings need a plugin bump and are listed under Unreleased: the `ascent-ux` `plugin.json` description and README Evidence line (0.3.1), and two `ascent-architecture` README lines
- ADR bodies, the Phase 3 plans and earlier CHANGELOG sections are records and were not edited

---

## [0.4.15] — 2026-11-13

**`ascent-ux` 0.3.0: functional, reliable, accessible, pleasant.** A review now asks whether users can finish the core flows and whether those flows survive a failed request, a double click, a reload or a lost connection, not only whether the pages are accessible. Four principles order the report as a ladder (functional, reliable, accessible, pleasant) and its headline names the lowest one at risk, with the unmeasured ones listed apart; severities still come only from the severity table ([ADR-022](docs/framework/DECISIONS/ADR-022-ux-principles-flow-integrity-and-reliability.md)).

### Added

- `references/flow-and-reliability.md`: three plugin-qualified rule families, `UX-F1`–`F7` (flow integrity), `UX-R1`–`R7` (reliability as experienced) and `UX-P1`–`P4` (pleasantness, observed and never met), defined once for both scripts, the skills and the agent
- `scripts/check-flow-integrity.sh` (UX-F1–F4, F7): links, form actions and router targets resolve across plain HTML, React Router, Vue Router, SvelteKit and file routes; in-page and ARIA id targets exist; each core-flow step has a way forward and a way out; a not-found route exists; build targets match the contract's browsers
- `scripts/check-ux-resilience.sh` (UX-R1–R7, UX-P1–P4): double-submit guards, a visible failure path for every request (fetch, axios, ky, XMLHttpRequest, API clients, data hooks), retry, drafts on long forms, view state in the URL, an offline notice, optimistic rollback, progress feedback, motion through tokens, no pre-checked consent, a way out after sign-up
- The `flow-check` skill: contract-driven runs of both scripts, a browser walk of each core flow (navigation only, unless `test_data` names a fixture and the target is localhost) and an engine loop the operator drives with one Playwright engine per launch
- Contract keys in the `ux:` section: `core_flows[].steps`, `core_flows[].test_data`, `engines`, `reliability` (`draft_fields`, `url_state`, `offline`) and `pleasant` (`motion_tokens`); every 0.2.0 contract stays valid, and a missing key makes its rule unmeasured
- Behavior tests `test-check-flow-integrity.sh` (337 checks) and `test-check-ux-resilience.sh` (277 checks), each run on BWK awk, mawk and gawk, with fixtures `flows-good` and `resilience-good`; `test-ux-rules.sh` gains R25–R38 (168 checks)
- Negative controls in two new groups, `ascent-ux-flows` (P612–P655, P719–P726, P743–P754, P767–P771, P789) and `ascent-ux-resilience` (P656–P703, P727–P742, P755–P766, P772–P773, P790), and P704–P718 and P774–P788 in `ascent-ux` for the skills and docs: 72 of 72, 81 of 81 and 89 of 89 killed

### Changed

- `ux-review` is rebuilt on the four principles over seven lenses: Flow integrity (new) under functional, Reliability (new) under reliable, and the five existing lenses under the principle they serve; it runs four scripts and recommends `flow-check` when the functional or reliable group is at risk
- `ux-reviewer` applies the UX-F, UX-R and UX-P static checks by reading; its severity table and the skill's stay identical, with rows for a core flow that cannot be completed (High), reliability gaps on core flows, pre-checked consent and a broken page off the core flows (Medium)
- `docs/framework/OWNERSHIP.md`: the `flow-check` skill, the three rule families, the two new lenses and the domain "UI reliability (as experienced)"; navigational integrity and cross-browser compatibility move from planned to released
- `ascent-ux` 0.2.0 → 0.3.0 in `plugin.json`, the marketplace entry and `make/plugins.lock`

### Fixed

- CI: fast-mode negative-control jobs get 25 minutes instead of 15 in `validate-skills.yml` (full mode stays at 40). Slow macOS runners took one group from 4 to over 15 minutes on the same code; a group that needs more than 25 is split, not given more time (ADR-022 decision 10)

### Notes

- Read-only trial on five real repositories: two tennis apps (TypeScript PWA, plain HTML), a lawn-care app (plain JS), a React registration form and a 130-page documentation site, all verified unchanged afterwards. About 15 false positives were fixed at the source, each with a behavior test and a control (P719–P742): `/*` in page text read as a comment, links built by concatenation, server templates resolved from their own folder, ids another file defines (now a NOTE), escaped quotes in script strings, UX-F4 on single-page apps, `pages/` outside Next, Nuxt, Astro and Gatsby, catch blocks around storage or parsing, failures handed to the caller, `finally` and re-render, `!ok` inside an expression, result objects, `${` in a template string, debounce guards, and sign-up words in headings and prose
- The Chromium walk confirmed the static findings that remained (missing ARIA targets, placeholder links, no not-found page) found three defects only a browser sees (inline scripts that never run because of a syntax error, pages with no link back to the site, tab state lost on refresh) and confirmed a static one (a failed request shown as an empty list). Its lessons are in `flow-check` Step 4. Firefox and WebKit were not run in the trial and are recorded as unmeasured
- Review before release (correctness of the two scripts, and consistency across the skills, agent, reference, contract template and ADR, checked by `finding-verifier`): 22 findings confirmed and fixed, among them an absolute or `../` PATH and route-file order breaking UX-F1, nested, JSX and server routes, a `{` in a route path that stopped BWK awk and gawk, bundles over 512 KB (now skipped with a NOTE: 25 s to 0.6 s on BWK awk), the walk allowed to submit outside `localhost` in `ux-review`, and ADR-022 decision 5 aligned with the severity table (UX-R3 and UX-R7 Low); controls P743–P766
- The contract-driven options (`--core`, `--flow`, `--url-state`, `--offline`, `--draft-fields`) were run on two of the trial repositories with a contract proposed as Step 0 would: every result held up against the code, and a wrongly guessed flow showed why guessed flows are labelled. The walk that types `test_data` and submits has been tested on fixtures only, and Firefox and WebKit have not run
- Product, test, operations and security review before release, checked by `finding-verifier`: 31 of 43 findings confirmed and fixed. Among them: the flow check took 163 s on a dense 465 KB page under BWK awk (now 3.8 s); the headline counted unmeasured principles as not met; a run with no contract listed every unmeasured target as its own Low finding (now one); the severity table had no rows for broken pages, unreachable pages and lost view state off the core flows; a link's query string, which can carry a token, was printed; and the reviewed repository is now treated as untrusted (contract values quoted, the `test_data` fixture kept inside the repository, no `git status` there, a warning before its dev server runs). The README shows how to add a Playwright server per engine; controls P767–P788
- CI on the release PR caught a check that failed at random: both scripts piped a file list into `grep -q` under `pipefail`, so when grep stopped at the first match the writer's broken pipe failed the check and a `--core` or flow-step file "is not among the scanned files" (exit 2; 15 in 720 parallel runs of the flow check, 2 in 720 of the resilience check). The lists are now read from a here-string, 0 in 1,680 runs on each script across BWK awk, mawk and gawk; a static check in both behavior tests keeps the pipe out, controls P789–P790
- The 0.2.0 trial calibrations (delegated listeners across files, box-shadow ring contrast) are left to 0.3.1 (ADR-022 decision 9)

---

## [0.4.14] — 2026-11-12

**Copy failures in the negative controls.** A repository copy that fails is reported as `COPY FAIL`, never as a verdict. On a macOS CI runner with a full disk, `tar: Write error` became the first line of a control's result and was counted as a surviving control named `r: Write err`, although the control had been killed.

### Fixed

- `make/test-mutants.sh`: `plugin_copy` checks both sides of the tar pipe and keeps tar's messages apart; a control, a baseline or a harness case whose copy fails prints `COPY FAIL <id> copying the repository failed: <tar's first message>` instead of running on a partial copy
- A control's stderr is written below its result line, indented, so the first line is always its status
- `COPY FAIL` is counted apart from killed and survived: the summary shows `copy fail N`, the totals line keeps its format and is followed by a line naming the controls that could not be copied, and any copy failure fails the run
- The baseline copies no longer end the whole run without a result when they fail

### Added

- Control P611 in the `harness` group: with `MUTANT_FAULT=copy-fail` every copy fails, and the harness must report `COPY FAIL`
- `tests/meta/test-mutants-harness.sh` counts `COPY FAIL`, and a new case puts a fake `tar` that fails every extraction on `PATH` and requires every other control to be reported as `COPY FAIL`, P611 confirmed, none survived, tar's message kept out of the status lines, and a failing exit

### Notes

- ADR-018 describes six `expect_case` controls in the `harness` group; with P611 there are seven. ADR-018 is unchanged
- No plugin changed, so no plugin version, marketplace entry or `make/plugins.lock` row changed

---

## [0.4.13] — 2026-11-01

**Load tests and mutation evidence.** `ascent-quality` 0.2.0 checks that a load test would fail when the service misses its latency or throughput target, and that there is evidence the tests fail when the code is broken ([ADR-014](docs/framework/DECISIONS/ADR-014-testing-ownership-and-dependency-scan.md), [ADR-021](docs/framework/DECISIONS/ADR-021-load-test-alignment-and-mutation-evidence.md)). The targets stay `ascent-architecture`'s: `p95_latency_ms` and `peak_rps` are read from `architecture.quality_targets`, never copied. Claude never runs a load test or a mutation tool.

### Added

- `ascent-quality` 0.2.0:
  - `test-evidence`: lists every load-test script with the p95 threshold it asserts, the rate it reaches and what runs it, and every mutation tool with its break threshold, its CI step and its reports; reads what the script cannot (rates set at runtime, virtual-user loads, Gatling and JMeter)
  - `check-test-evidence.sh`: `QA-L1`–`L5`, a k6, Artillery or Locust load test exists when a target is set, its p95 threshold is no looser than `p95_latency_ms`, its rate reaches `peak_rps` (k6 arrival-rate scenarios read one by one with their own `timeUnit`, Artillery `arrivalRate` and `rampTo`, Locust `constant_throughput` or `constant_pacing` times its users), it has an error-rate threshold and a CI step, make target, package script or runbook runs it; a load in virtual users is a NOTE, never a pass. `QA-M1`–`M4`, a mutation tool is configured (Stryker, PIT through Maven or Gradle, gremlins, mutmut, go-mutesting), its break threshold is at least `quality.mutation.min_score`, a CI step runs it, and the newest usable report in the repository (Stryker `mutation.json`, PIT `mutations.xml` or a score summary) is no older than `max_age_days` and scores at least `min_score`. Standard maturity requires `QA-L1`, `QA-L2` and `QA-M1`, enterprise all nine
  - The contract's `quality.mutation` block (`min_score` 60, `max_age_days` 90, `reports`)
  - `references/test-strategy.md`: a "Load tests and mutation evidence" section
  - Behavior tests: `test-check-test-evidence.sh` (184 cases on each awk), `test-quality-rules.sh` 192 cases (was 132), with the new skill in R5, R8, R9 and R11, the `mutation` keys in R7, the new script in R12, and R6 and R13 reading the rule families from the script headers
- Groups `ascent-quality-load` and `ascent-quality-mutation`, controls P519–P610: every rule, the k6 scenario, threshold and comment parsing, the report scoring and dating, the git safety options, the `--report` guards, the maturity levels, the skill's rules and the severity copy (T5)
- ADR-021

### Changed

- `quality-review` 0.2.0 has five lenses and runs three scripts; the `quality-reviewer` agent applies `QA-L` and `QA-M` by reading; both severity tables have rows for both families
- The package.json and make parsers and the make and npm-script expansion moved from `check-test-inventory.awk` to the shared `qa-common.awk`, unchanged except a cap of 500 expansions per command, so a crafted fan-out cannot exhaust memory; install commands (`pip install`, `go install`, …) are dropped by one shared function, which now also knows `go` and `cargo`. P380, P381, P457, P458 and P460 follow the code (P460 now uses `return`, which is legal in a function on every awk)
- `docs/framework/OWNERSHIP.md`: `test-evidence` registered, `QA-L` and `QA-M` families added, the load and mutation-evidence domains released
- PILLARS: performance efficiency and scalability read load-test thresholds and rates, functional suitability the mutation score
- The tester role module names `test-evidence`; README, ARCHITECTURE, ROADMAP and CLAUDE.md list the release

### Notes

- An independent review before release (correctness, security and privacy, tests, documentation), checked by `finding-verifier`, confirmed 35 of 41 findings, all fixed, each with a behavior test and a control where it is code; 5 were rejected and 1 left to the operator:
  - Report dating ran `git log` from the report's own folder, where a committed folder laid out like a bare repository could have supplied a config that runs a program. git now runs once from the current directory with bare-repository discovery, signature checks and fsmonitor switched off, dates by the author date (a rebase keeps it), and dates nothing in a shallow clone. `--report` must be a file inside the repository, never a symbolic link
  - k6 rates were the largest number anywhere in the file over its first `timeUnit`, so a `ramping-vus` stage target counted as a rate; each scenario is now read on its own. Block and line comments, several thresholds on one line and several p95 entries in one array are read correctly
  - A `docker run -u UID` counted as Locust users; installing locust or go-mutesting counted as running it; prose naming locust counted as a runbook; commented-out break thresholds counted; a "minimum mutation score" line was read as the score; any `errors.` in an Artillery file counted as an error threshold
  - A stray local report beside a usable one failed `QA-M4`; it is now a NOTE. A Java or Kotlin project had `QA-M1` N/A instead of FAIL
  - The new report name patterns took `src/mutation-score.js` for a report, which also hid it from `check-test-inventory.sh` and `check-tests.sh`; code files are never reports now
  - The docs claimed a "committed" report where the check reads any report in the repository, gave wrong ADR-021 consequences, and did not say PIT's `target/` folder must be listed under `reports`
- Left to the operator: whether `quality.mutation.min_score` makes `ascent-quality` the target owner of the mutation-evidence domain in OWNERSHIP.md (it stays `—`, like the test-types row)
- Read-only trial, on copies with `.env` files excluded, of four application and infrastructure repositories and this one: none has a load test, a mutation tool or a contract, so with no targets the only finding is `QA-M1` on the four with source files, and with example targets also `QA-L1`. The trial does not exercise the k6, Artillery, Locust or mutation-tool parsing on real files; the behavior tests do. `check-test-inventory.sh` and `check-tests.sh` give identical output before and after the code move on all five
- Checked on Linux in podman (Ubuntu 24.04, bash 5.2) with gawk and mawk, and on macOS with BWK awk and bash 3.2

---

## [0.4.12] — 2026-11-01

**Recovery drills and readiness exercises.** `ascent-ops` 0.3.0 checks that a backup has been restored, a failover has been run, a paging alert has reached someone and readiness has been seen failing, from records the operator commits after each drill ([ADR-014](docs/framework/DECISIONS/ADR-014-testing-ownership-and-dependency-scan.md), [ADR-020](docs/framework/DECISIONS/ADR-020-recovery-drills-and-readiness-exercises.md)). Claude never runs a drill and never writes a record; a record shows a drill was recorded consistently, not that it was honest.

### Added

- `ascent-ops` 0.3.0:
  - `recovery-drill`: finds the recovery paths and paging alerts, checks the drill records, proposes a `drills:` contract block from the IaC when it is missing, and writes a missing drill runbook as a new file; it never edits a runbook, a manual, the contract or a record
  - `check-drills.sh`: `OPS-R1`–`R8`, a runbook per recovery path with pre-flight, post-flight, rollback, Expect and Stop if; a passing record of each path within `ops.drills.max_age_days`; the newest passing drill's `measured_rto` and `measured_rpo` against `architecture.quality_targets`; evidence present, inside the repository and free of credentials, email addresses and phone numbers (values never printed); a failed drill followed up; the manual's restore date not behind the newest restore drill; failover declared in the IaC (Multi-AZ, Route 53 failover, global tables and clusters, read replicas) with a failover path. `OPS-X1`–`X3`, every paging alert exercised and reaching a role, readiness answering non-2xx with a dependency down, every alert runbook dry-run. Standard maturity requires `OPS-R1`–`R5`, enterprise all; a credential in a record is High at every level
  - `references/drill-records.md`: the record format and fields, durations, what a record must never hold, and a runbook outline per kind of drill
  - The contract's `ops.drills` block (`dir`, `max_age_days`, `paths`) and `page: true` on alerts
  - The blueprint's `runbooks/restore-db.md`, `runbooks/ready-failing.md` and a real restore drill, run in podman against PostgreSQL 16.4 (200 customers and 1,000 orders restored and counted, 2 seconds), with its record and evidence; the blueprint's `db` has a healthcheck
  - Behavior tests: `test-check-drills.sh` (164 cases), `test-check-iac-config.sh` 78 cases (was 70), and `test-ops-rules.sh` (150 cases) with R13, R14 and R16 extended to `check-drills.sh` plus R19 for the new skill's rules
- Group `ascent-ops-drills`, controls P461–P500, P503, P504 and P507 onward: every rule of `check-drills.sh`, the duration and date arithmetic, the maturity levels, the input guards, the skill's rules, the severity copy (T5) and the agent's keys
- Controls P501, P502, P505 and P506 for the `OPS-S8` fix, in `ascent-ops-calibration`
- ADR-020

### Changed

- `ops-review` runs four scripts and its Change and recovery lens reads the drill records; the `ops-reviewer` agent applies `OPS-R` and `OPS-X` by reading; the shared severity table has rows for both families; `sre-baseline.md` and `runbook-standard.md` describe drills
- `docs/framework/OWNERSHIP.md`: `recovery-drill` registered, `OPS-R` and `OPS-X` moved from Reserved to Rule-id families, the restore and failover and operational readiness domains released; the Reserved table may now be empty (T13.1); P207, P218 and P229 re-anchored, and P466, P467, P475 and P481 follow the review fixes
- PILLARS: recoverability and restore and failover proof Strong, operational readiness added
- The devops role module names `recovery-drill`; README, ARCHITECTURE, ROADMAP and CLAUDE.md list the release

### Fixed

- `OPS-S8` classified a Compose file as production or development by its absolute path, so a checkout under a folder named `dev`, `test` or `Developer` hid every production env file, and the environment-folder check of `check-iac-config.sh` matched the same way. Both now read the path relative to the scanned root (P501, P502). Control P178 anchors on the new code
- The blueprint's Troubleshooting Manual probed `/-/ready` with `curl` on the host, where the api publishes no port; it now runs the probe inside the api container

### Notes

- An independent review before release (correctness, security and privacy, operations, tests and documentation), checked by `finding-verifier`, confirmed 31 of 33 findings, all fixed, each with a behavior test and a control where it is code:
  - `OPS-R5` read a value after `=` as prose (`PGPASSWORD=… pg_restore`) and missed compact JSON, a password in a URL, bearer and basic tokens and a credential in a table row; messages printed raw record values. Every shape is now a High finding, and a value that is not plain and short is printed as `<value withheld>`
  - `OPS-R3` accepted a fresh failed drill as current and `OPS-R4` measured a stale pass; only a passing record within `max_age_days` makes a path current now, and R4 measures that record. Dates are checked against the calendar (no 31 February), a planned date in the manual no longer counts as a restore (`OPS-R7`), and a stale readiness record no longer passes `OPS-X2`
  - The `OPS-S8` fix itself classified files relative to the scanned path, so `check-iac-config.sh deploy/prod` hid that folder's name; the scanned folder's own name now counts
  - `check-drills.sh` validates `--today`, `--rto` and `--rpo`, follows a symlinked drills or IaC folder, and never hands `find` a path that starts with `-`; an empty record file is still read as a record
  - The blueprint restore runbook measured the RTO to the database, not to the api's readiness, kept the scratch volume and the dump (production data) after the drill, and put the scratch password in podman's arguments; the readiness runbook probed a port the api does not publish and could recreate the database. Both are rewritten, with every removal flagged and confirmed
  - The redaction in `drill-records.md` used GNU-only `sed`; it is now a `perl` line, tested on all five credential shapes
- A negative control showed that no test read an `--iac` folder named `-iac`; the test now puts a Multi-AZ resource there and expects `OPS-R8` to cite it
- Read-only trial, on copies with `.env` files excluded, of four application and infrastructure repositories and this one: none has an `ops:` contract, so every drill check is N/A on the four; on this repository, scanning `.` reaches the architecture blueprint's versioned S3 bucket and reports the Low `OPS-R1` "unmeasured", as designed. `homelab-docs` has a quarterly drill page whose only entry is a blank template row. The old and new `check-iac-config.sh` give identical output on all five
- The blueprint's restore drill ran in podman (`v0412-drill-src`, `v0412-drill-db`); the record notes two deviations from the runbook, which was revised after the drill
- Checked on Linux in podman (Ubuntu 24.04, bash 5) with gawk and mawk, and on macOS with BWK awk and bash 3.2

---

## [0.4.11] — 2026-10-31

**Test strategy.** `ascent-quality` 0.1.0 checks that a repository's tests can be trusted to catch a broken change: the test types the contract requires exist and CI runs them, every database, queue and HTTP client is reached by a test, every acceptance criterion and core rule is named by a test, and no test is focused, skipped without a reason, assertion-less or retried ([ADR-014](docs/framework/DECISIONS/ADR-014-testing-ownership-and-dependency-scan.md), [ADR-019](docs/framework/DECISIONS/ADR-019-quality-plugin-rules.md)). It reads the repository and never runs a test.

### Added

- `ascent-quality` 0.1.0, hand-written, no plugin dependencies:
  - `quality-review`, the entry point: the `quality:` contract section (proposed when missing), a test map, the inventory, traceability and hygiene lenses, maturity gaps and waivers, and a strong, moderate or weak rating from its `qa-severity` table
  - `test-inventory` and `check-test-inventory.sh`: `QA-I1`–`I5`, test types by path, name and import; CI steps followed through make recipes, `$(MAKE)` and npm, yarn, pnpm and bun scripts, three levels deep; integration boundaries and test doubles matched per language
  - `test-check` and `check-tests.sh`: `QA-T1`–`T4`, criterion ids (`AC-<n>[.<n>]` by default, ids in code fences ignored, a parent id counted through its children) and core rules traced to tests; `QA-H1`–`H4`, focused, skipped, assertion-less and retried tests, with test blocks read per language (JS and TS by parentheses, Go by braces, Python by indentation, bats by a closing brace in column 1) and project assertion helpers through `--helper`
  - `quality-reviewer`, a read-only agent with an identical copy of the severity table
  - Behavior tests: `test-check-tests.sh` (72 cases), `test-check-test-inventory.sh` (49), `test-quality-rules.sh` (132), each run under `/bin/bash` 3.2 and once per awk installed
- Groups `ascent-quality-inventory`, `ascent-quality-trace`, `ascent-quality-hygiene` and `ascent-quality-rules`, controls P377–P460: every script rule, the block-end and masking logic, the input guards, every skill rule but R12 (which only macOS's bash 3.2 can fail), the severity copy (T5), the agent's tools (T4) and steps (T9), the version (T3) and the tests themselves (T11)
- T5 checks the `qa-severity` table (`marked_table qa-severity quality`)
- ADR-019, the plugin's rules

### Changed

- `ascent-delivery` 0.1.3: the Tests lens uses `ascent-quality:quality-reviewer` first, then `engineering:testing-strategy`
- `docs/framework/OWNERSHIP.md`: `ascent-quality` released, with its components, the `QA-I`, `QA-T` and `QA-H` families (no longer reserved), a signals row and the unit, integration and contract, regression and end-to-end, and traceability domains; P207, P209, P221 and P222 anchor on rows that stay planned
- PILLARS: functional suitability Partial → Strong for traceability, test types and hygiene
- The tester role module names the plugin; README, ARCHITECTURE, ROADMAP and CLAUDE.md list it
- CI: the negative-control jobs time out after 15 minutes in fast mode again, as ADR-017 decision 5 and ADR-018 decision 8 set; the weekly and on-request full runs keep 40. Four fast runs on PR #62 and `main` showed every macOS group under 10 minutes (8.5 the longest), and the full run after the v0.4.10 release took 10.3 at most (PR #63)

### Notes

- Read-only trial, on copies with `.env` files excluded, of four application and infrastructure repositories and this one: two have no tests (QA-I1), one has no CI (QA-I2), two have no integration tests (QA-I1), and none uses criterion ids (QA-T3). Two tests in one repository only check that a call does not raise (QA-H3), confirmed by reading. One calibration came from the trial: a repository with a make `test` target and no npm test script passes QA-I5. No false positives remained
- An independent review before release (correctness, security and privacy, tests and documentation), checked by `finding-verifier`, confirmed 17 findings, all fixed with a test and a control each:
  - Python: a signature over several lines (Black's style) no longer ends the test before its body, and a triple-quoted string carries across lines, so its lines neither end a test nor count as assertions
  - CI: installing a runner (`pip install pytest`, `npm i -D jest`) no longer counts as running the tests; a make prerequisite cycle no longer crashes the inventory check; a `package.json` on one line is read
  - Files: a repository under a directory named `test/` is typed by the path below the search root; `impact.test.js` is not a contract test; a dotted core file (`user.service.ts`) is named through its import path; retries passed to the code under test are not runner retries; a path that starts with `-` never reaches `find` as an expression; the empty-pattern guard reads the pattern as the check does
  - Skills: every contract value goes to a script in single quotes, a value holding a quote, a newline, `$(` or a backtick is refused, and `git log` is never run with `--output`, `--ext-diff` or `--textconv`
  - `Makefile` `FRAMEWORK_VERSION` is 0.4.11 (it still said 0.4.9, so `make release-tag` would have refused); the delivery README and PILLARS list `ascent-quality`
- A negative control that removed the empty-pattern guard made `check-tests.sh` loop forever on `--id-pattern 'x*'`. `ids()` now stops on an empty match as well, so the control fails a test instead of hanging the run
- Control P457 (the prerequisite-cycle depth limit removed) recursed without end under gawk, which grew to the runner's memory and took the Ubuntu CI job down; BWK awk and mawk stop at their own stack limits. The cycle test now runs the check with CPU and memory capped (`ulimit -t 10`, and `-v` 1 GiB where the system allows it), so gawk stops in under a second and the control fails the test

---

## [0.4.10] — 2026-10-29

**Faster negative controls.** `make test-mutants` runs in fast mode by default ([ADR-017](docs/framework/DECISIONS/ADR-017-faster-negative-controls.md), [ADR-018](docs/framework/DECISIONS/ADR-018-fast-negative-control-harness.md)): a control runs only the gate check it names, behavior tests stop at their first failure, and controls run in parallel. Verdicts do not change: before release, every one of the 439 controls got the same verdict from the old harness and the new one. Framework tooling only; no plugin versions change.

### Added

- Fast mode in `make/test-mutants.sh` (`MODE=full`, `ASCENT_MUTANT_MODE=full`, runs the whole gate for every control, as before):
  - **One check.** `make/test-plugins.sh` takes `ASCENT_ONLY=<label>` and runs the shared setup and that section only (`T13.4` runs T13). An unknown label exits 2
  - **First failure.** With `ASCENT_T11_FAST=1`, T11 runs each behavior test in its own process group and `TMPDIR`, watches its output file and stops the group at the first FAIL line, then stops T11 at that test and plugin. Tests that name the edited file run first (`ASCENT_T11_FIRST`). The output is watched, never piped, so SIGPIPE cannot end the gate
  - **Parallel.** Controls and group baselines run in the background, `JOBS` at a time (`ASCENT_MUTANT_JOBS`, default the number of cores), each on its own copy, deleted after its verdict; results print in control order, and the totals line now also names the mode. Works in bash 3.2. The `core` group stays serial. `MODE` and `JOBS` count only when given on the make command line, and an interrupt stops every running control
  - **Survivors rerun in full.** The report shows the FAIL lines of both runs. A control full mode kills and fast mode does not is reported as `MODES DIFFER` and fails the run, never counted as a kill
  - **Progress and summary.** While controls run, a progress bar on stderr shows how many are done and running, how many were not killed, the elapsed time and an estimate of the time left, when stderr is a terminal (`ASCENT_MUTANT_PROGRESS=0` turns it off, `=1` forces it). Every run ends with a summary block above the totals line: counts by kind, the controls not killed, the time and the three slowest controls. The bar's total is counted from the control declarations before the run, and the run fails if it launched a different number
- Guards that keep the two modes in agreement:
  - T11 fails a behavior test that prints a FAIL line and exits 0, in both modes
  - Gate check T14 runs `tests/meta/test-gate-fast.sh` (26 cases, fixture plugins): the first-failure stop and the stopped test's children, the stop at the first failing test and plugin, the ordering, a `TMPDIR` per test, the FAIL-line rule, the label handling, T7's reasons under its FAIL line (or the checker's last lines when it gave none), and T7 on a valid skill whose frontmatter is larger than a pipe buffer. Each failing case is its own result, `T14.G<n>`. `make test-mutants` skips it except for the harness group
  - Every group gets a second baseline in fast mode, `P00-fast-baseline`: all behavior tests, unmutated, run the way fast mode runs them. The harness group's baseline runs T14
  - `tests/meta/test-gate-sections.sh`: each gate section run alone prints exactly its lines from the full gate
  - `tests/meta/test-mutants-harness.sh`: the `harness` group gives the same results in the same order with 1 job and with 4, and a raw run (`ASCENT_MUTANT_RAW=1`) holding every kind of result is counted right and fails; the summary block counts what the totals line counts and lists every control not killed, the progress bar ends at N/N on stderr, and a control declared where the count before the run cannot see it fails the run
  - `make test-harness` runs the last two; CI runs it on both platforms in a new job
- Group `harness`, controls P359–P376: six `expect_case` controls that must be reported as SURVIVED (a harmless edit, a kill on the wrong check, and a T13.4 control that only breaks T13.2), ANCHOR MISS, MODES DIFFER (`MUTANT_FAULT=fast-pass` makes fast mode pass everything) and CONTROL FAIL; nine that break fast mode and must be killed by the T14 case they break; P374, which drops T7's reasons and must be killed by T14.G10; and P375 and P376, which put back the frontmatter checker's pipes and must be killed by T14.G12
- `--help` for `make/test-plugins.sh` and `make/test-mutants.sh`
- CI: a weekly full-mode run of every group (Mondays, 06:17 UTC) and a `mode` input on `workflow_dispatch`
- ADR-018, the harness design

### Changed

- `make test-plugins` reports T1–T14. CLAUDE.md, CONTRIBUTING and ARCHITECTURE describe fast mode, `MODE`, `JOBS` and `make test-harness`; CONTRIBUTING states the FAIL-line rule for behavior tests
- ROADMAP: the missing v0.4.8 and v0.4.9 sections, and v0.4.10
- The negative-control CI jobs keep their 40-minute limit for the weekly full run; fast runs return to 15 minutes once two CI runs show every group under 10 (ADR-017 decision 5)

### Fixed

- `make test-plugins` T11 no longer ends the gate early when a behavior test fails with long output. It quoted the first FAIL lines through `grep | head -3`; under `set -euo pipefail`, `grep` sometimes died of SIGPIPE and the assignment ended the script before T11 printed. Negative controls whose tests failed at length were then reported as SURVIVED, intermittently and mostly on Linux (P246, P255 and P265 in `ascent-security-deps` on the v0.4.9 CI runs). Reproduced on Ubuntu 24.04: 11 of 300 runs at 13.5 KB of FAIL lines, every run at 113 KB; `awk`, which reads to the end, none. New control P358 makes a behavior test fail with 3,000 FAIL lines; it survives the old line and is caught by T11 with the fix
- `make test-plugins` T7 says why it failed: it lists each failing `SKILL.md` and the checker's reason, indented under its FAIL line, and the negative-control reports carry those lines. Before, it discarded the checker's output: on this release's first CI run, the `ascent-ops-scripts` baseline failed T7 once on Ubuntu with no reason given, then passed on rerun and in six local runs
- `make/qa-skill-frontmatter.sh` (T7, and `make qa`) no longer reports a field as missing when the machine is busy. It fed the frontmatter to `grep -q` and to an `awk` that stops early through `printf |` pipes; under `pipefail`, a reader that stopped before `printf` finished killed it with SIGPIPE, and the checker reported `missing required field 'name'` for a file that has one. T7's new reasons named it on this release's second CI run: the Ubuntu baselines of `ascent-ops-scripts` and `ownership`, each on a different `SKILL.md`. On a 10-core Mac, 16 checkers at once: 107 of 400 runs failed with the old checker, none with here-strings. T14.G12 makes it deterministic with a frontmatter larger than a pipe buffer: the old checker fails it every time

### Notes

- Equivalence, measured locally before release: the old harness (full mode, serial) and the new one (fast mode, parallel) gave the same verdict for all 439 controls in 16 groups, before and after the review fixes. On a 10-core Mac, every group in fast mode, one after another, took 21 minutes (25 to 96 seconds a group); the old harness took 31 minutes with eight groups running at once. CI timings for macOS and Ubuntu come from the pull request's runs
- Gate totals, under bash 5.3 and the macOS awk (the gate also under `/bin/bash` 3.2): `make qa` OK (483 internal links), `make test-skills` 28/28, `make test-plugins` 69/69 (T14 26/26), `make test-harness` 15/15 and 16/16, `make test-mutants` 475 results in 17 groups (the 439 controls, P359–P376 and the group baselines), all killed, 0 survived, 0 anchor misses; in full mode, the harness group 20/20 and the ownership group 38/38
- Review before release (correctness, tests, operations and security lenses, checked by `finding-verifier`): 16 findings confirmed and fixed, among them no baseline for T14 or for the behavior tests in fast mode, T14 controls that any failing self-test case would have counted as killed, no control for the fast-mode label check, totals counting that nothing tested, `kill -0` on a pid that may be reused, and an interrupt that left controls running. One more, the 60-day pause of scheduled workflows on a public repository, is recorded in ADR-018. A second review, of the progress bar, the summary and the T7 change: no Critical, High or Medium findings; two Low ones (stale totals here, and no test for the count check) are fixed. A third review, of the frontmatter fix: no Critical, High or Medium findings; two Low ones (a `sed | head` left in the checker, and a `printf | grep -q` in T14.G10) are fixed
- CI on the pull request's first run: every macOS negative-control group under 5 minutes (the harness group the longest, 4.2), every Ubuntu group under 2, the whole run 16 minutes (34 on `main` before). Second run: every macOS group under 10 minutes again (`ascent-ops-review` the longest, 8.5), every Ubuntu group under 3, the whole run 33 minutes; its two failures were the frontmatter race above

---

## [0.4.9] — 2026-10-27

**Dependency checks in `ascent-security` 0.2.0.** A hand-written `dependency-check` skill joins the three generated security skills, so the plugin is now hybrid ([ADR-016](docs/framework/DECISIONS/ADR-016-dependency-checks-in-ascent-security.md), extending ADR-014 decision 2). It checks that a repository installs exactly what it declares, from where it declares, and scans what it installs for known vulnerabilities, offline by default. Other plugins are unchanged.

### Added

- `ascent-security` 0.2.0, skill `dependency-check` with ten rules, `SEC-D1`–`SEC-D10`, rated from its own `dep-severity` table:
  - `scripts/check-dependencies.sh` (SEC-D1–D6, SEC-D10), files only: a lockfile present, covering the manifest and tracked by git; pinning against `ops.version_pinning`; the lockfile in step with the manifest; an engine constraint; dependencies, registries and indexes from unexpected sources (plain `http://` is High, credentials in URLs masked); licences on `security.dependencies.licences_denied`; scanner ignore entries (`.trivyignore`, `.trivyignore.yaml`, `osv-scanner.toml`, `.nsprc`, `audit-ci.json`) without a waiver ADR or past their expiry. npm (package-lock v1–v3, yarn, pnpm) and Python (pyproject, Poetry, uv, PDM, Pipfile, pip-compile requirements) get every rule; Go and Cargo get SEC-D1 and SEC-D5
  - `scripts/run-vuln-scan.sh` (SEC-D7–D9): trivy with flags proven to send nothing (`--skip-db-update --skip-java-db-update --offline-scan --skip-version-check`), on lockfiles, image archives and local daemon images, from a scratch directory with an empty `--config` and `--ignorefile` so a committed `trivy.yaml` or `.trivyignore` cannot change what it reports; osv-scanner, `npm audit` and pip-audit only with `--allow-network`, after a `--dry-run` plan the operator agrees to; `--from` rates output recorded elsewhere. Duplicate advisories across scanners merge; the threshold and the database age (SEC-D8) come from the contract. A scanner that fails, or writes an error or a cut-short report, leaves that part of the scan unmeasured (SEC-D8), never clean
  - `scripts/lib/json.awk`, a streaming JSON reader shared by both scripts
  - `references/dependency-rules.md` and `references/contract-template.yml`, the `security:` section of `.ascent/contract.yml`
- `security-auditor` gains check 8, dependencies by reading (SEC-D1–D6, SEC-D10), with an identical copy of the `dep-severity` table; the scan and lockfile tracking are reported as not checked
- Gate: `marked_table dep-severity dependency` (T5). Behavior tests `test-check-dependencies.sh` (162 cases per awk, with a stand-in git so results never depend on the host repository), `test-run-vuln-scan.sh` (137, against recorded trivy output and stand-in scanners on a PATH without real ones) and `test-dependency-rules.sh` (119). Negative controls P241–P357 in five new groups, `ascent-security-deps`, `ascent-security-scan` and `ascent-security-regressions-1` to `-3`; the last three hold one control for each defect the review found
- ADR-016. Roadmap and registry: live, operator-run security testing is `ascent-security` 0.3.0
- Review before release (security, correctness, operations and tests lenses, checked by `finding-verifier`): 39 findings confirmed and fixed, among them trivy reading the repository's own config, an npm error or cut-short scan rated clean, `GPL-3.0-only AND (MIT OR BSD-3-Clause)` passing a GPL deny list, a declared registry matched without a host boundary, tokens printed in SEC-D3 messages, `setup.cfg` and multi-line arrays with extras not read, and a PATH named `build` or `test` checking nothing. The real-repository trial added one more: SEC-D7 now reports N/A, not PASS, when no scan had a lockfile to read

### Changed

- GitHub-facing docs (README, CONTRIBUTING, CLAUDE.md, the `docs/framework` living docs and `.github`): a new tagline, "Disciplined delivery for Claude Code, from first commit to long after launch", in the README banner and its alt text; "Day 0 to Day 1000" rephrased in plain words; sentence dashes replaced with ordinary punctuation. (PR #58)
- `docs/framework/OWNERSHIP.md`: `ascent-security` is `hybrid` with the `security` contract section and the `dep-severity` marker; `dependency-check` and the `SEC-D` family registered (no longer reserved); dependency vulnerabilities and supply chain released; security testing (live, operator-run) planned. P207 now anchors on the `QA-I` reserved row
- PILLARS: dependency vulnerabilities and supply chain Strong with trivy and a current database, Partial without; version pinning tested for package manifests; live security testing listed as a committed gap
- CLAUDE.md, README, ARCHITECTURE: `ascent-security` described as hybrid; framework version 0.4.9
- CI: the negative-control jobs get 40 minutes, up from 15. A control takes about 50 seconds on a macOS runner (about 9 on Ubuntu), and the new security groups hold up to 31

### Notes

- Read-only trial on copies of `ground-turf-truth`, `aws-platform-lloydbriantech`, `homelab-docs` and `homelab-toolkit` (ADR-016 decision 9). Not exercised: real Python, Go and Cargo lockfiles, image scanning, the network scanners, and the skill's full flow beyond its scripts

---

## [0.4.8] — 2026-10-27

**Ownership registry and plugin-qualified rule ids.** Every plugin, component, rule-id family, contract section, domain and review lens now has one registered owner, and the plugin gate fails when the repository drifts from the registry ([ADR-015](docs/framework/DECISIONS/ADR-015-ownership-registry-and-gate.md)). Rule ids name the plugin that raised them. Plugins: `ascent-architecture`, `ascent-ops` and `ascent-ux` 0.2.0 (report output changes), `ascent-delivery` 0.1.2; `ascent-security` is unchanged at 0.1.1.

### Added

- `docs/framework/OWNERSHIP.md`, the ownership registry: seven marked tables (repository signals, plugins with their codes, components, rule-id families, reserved names, domains and testing types, review lenses). Its "Which plugins do I need?" section maps what a repository contains to the plugin that checks it; the README links to it
- Gate check T13 in `make test-plugins`, from `make/check-ownership.sh` (`make ownership` runs it alone): T13.1 registry well-formed, T13.2 plugins, T13.3 components, T13.4 codes and families, T13.5 contract sections, T13.6 cross-plugin markers, T13.7 domains, T13.8 delivery lenses, T13.9 README versions and PILLARS names, T13.10 qualified ids. T13.0 runs the checker's fixture tests, `tests/meta/test-check-ownership.sh` (69 cases on every awk installed), and the gate fails if the checker prints fewer than ten results
- `ascent-delivery` 0.1.2: an "Architecture and cost" review lens served by `ascent-architecture:architecture-reviewer`, with its own fallback prompt
- ADR-014 (testing ownership across plugins; the dependency scan in `ascent-security`, test strategy in `ascent-quality`, restore proof in `ascent-ops`), accepted and built from v0.4.9; its rule-id families are reserved in the registry. ADR-015 (the registry and gate)
- `make test-mutants` gains the `ownership` group, controls P205–P240: one or more for every T13 rule, five that break the checker itself and must be caught by T13.0, and a group baseline that runs T13.0 unmutated. P04 and P161 no longer depend on a version number

### Changed

- **Rule ids are plugin-qualified, `<CODE>-<family><n>`.** Codes: `SEC`, `DEL`, `ARC`, `UX`, `OPS`; `QA` and `GOV` reserved. Every definition, report line, reference, test and negative control is renamed; no aliases are kept. Anyone parsing report output must update:

  | Plugin | Before | After |
  |---|---|---|
  | `ascent-architecture` | template checks C1–C12, principles P1–P12, deployment options O1–O5, component mapping B1 | `ARC-C1`–`ARC-C12`, `ARC-P1`–`ARC-P12`, `ARC-O1`–`ARC-O5`, `ARC-B1` |
  | `ascent-ops` | secure configuration S1–S10, scripts Z1–Z9, manuals M1–M8 | `OPS-S1`–`OPS-S10`, `OPS-Z1`–`OPS-Z9`, `OPS-M1`–`OPS-M8` |
  | `ascent-ux` | static checks U1–U12, heuristics H1–H10, design directions D0–D7 | `UX-U1`–`UX-U12`, `UX-H1`–`UX-H10`, `UX-D0`–`UX-D7` |

  Report lines read `FAIL  OPS-S3  High  …`; the id column is seven characters wide. The `ux.direction` contract value is now `UX-D1` (it was `D1`). Gate check ids (T), negative controls (P) and validator cases (V) are internal and keep their form. Past CHANGELOG entries, accepted ADRs and closed plans keep the old ids as history
- `ascent-delivery` 0.1.2: the lens tables in the skill, `review-lenses.md` and the plugin README list providers in preference order, ASCENT reviewers first: `ux-reviewer` for accessibility and for UX and navigation (launched once when it serves both), `ops-reviewer` for operational and deploy impact, `architecture-reviewer` for the new architecture and cost lens. At v0.4.7 the tables named none of them
- `make release-tag` and the release docs say `git push origin v<version>`, not `git push --tags`, which would also publish any stale local tag (`make/release.mk`, CLAUDE.md, ROADMAP, the skill's `PHASE-PROTOCOL.md` and `role-devops.md`)
- CONTRIBUTING and CLAUDE.md: a new plugin, skill, agent, hook, rule family, contract section or lens starts with a registry row
- PILLARS: T13.9 keeps the "Checked by" names true. ROADMAP: the release order v0.4.9 to v0.4.11, and committed follow-ups for project auditability, the `ascent-governance` conductor, "Recommended next" naming missing plugins, navigational integrity and UAT sign-off

### Notes

- T13 was proven against `main` at v0.4.7 with only the registry added: it failed T13.4 (no family defined by a qualified id), T13.8 (the lens drift in all three delivery tables) and T13.10 (unqualified ids), and passed every other rule
- The migration was checked by reversing it: stripping the codes from v0.4.8 reproduces v0.4.7 exactly in 382 files, and the remaining differences are the intended non-id changes listed above
- Gate totals, under `/bin/bash` 3.2 and the macOS awk: `make qa` OK (452 internal links), `make test-skills` 28/28, `make test-plugins` 65/65 (T13.0 69/69), `make test-mutants` 307 controls, 307 killed, 0 survived, 0 anchor misses
- An independent review (correctness and tests lenses, checked by `finding-verifier`) found 15 issues, all fixed before release: bare skill names in PILLARS were not checked, nested marketplace names, backticked unqualified ids, rows without a leading pipe, a missing marketplace aborting the checker, padded lens headers, nine untested checker branches, and four imprecise controls

---

## [0.4.7] — 2026-10-26

**Housekeeping.** Three plugin patch releases and repository fixes, shipped as one pull request with the version bump: `ascent-architecture` 0.1.2, `ascent-delivery` 0.1.1 and `ascent-ux` 0.1.1.

### Changed

- `ascent-architecture` 0.1.2: `quality-attributes` no longer calls `ascent-ux` planned, and a rule (R12) fails whenever a skill or the agent calls a plugin that ships in `plugins/` planned. `check-cfn-static-site.sh` answers `--help`
- `ascent-delivery` 0.1.1: the runbook template has a "Stacked pull requests" rule, learned on #54. Retarget a stacked PR to `main` before its base merges; retargeting does not start CI, so close and reopen it; after a squash merge of the base, replay the stacked commits with `git rebase --onto` and flag the force push. The operator-boundary hook states why it is exempt from the `ascent-ops` Z2 and Z3 checks. A new `test-delivery-rules.sh` pins both (D1–D3)
- `ascent-ux` 0.1.1: `tokens-to-css.sh` answers `--help`
- Every script in `make/` answers `--help` with its header, so `check-ops-scripts.sh` finds no Z3 gap in this repository's scripts or plugin scripts, apart from the exempt operator-boundary hook
- `make doc-stub` is marked as landing with the `ascent-docs` plugin instead of the out-of-date Phase 2
- `make test-mutants` gains controls P200–P204, one for each new rule

### Notes

- The `ascent-ops` trial run T6 (the `ops-reviewer` agent) has no saved report and is recorded as skipped. T1–T5 exercised the same rules, and the agent's severity table is checked against the skill's by the plugin gate (T5)

## [0.4.6] — 2026-10-26

**Operations plugin.** `ascent-ops` 0.1.0 rates how a system is run, changed and recovered against the `ops:` section of the project contract: secure-by-design IaC configuration, zero-touch scripts and runbooks with pre-flight and post-flight checks, and operations manuals proven current. It was trialled read-only on three repositories and calibrated twice. Health endpoints move to `/-/health`, `/-/ready` and `/-/started`. The front-facing docs are rewritten for the plugin direction, with a new page mapping every quality attribute to four pillars. ADR-013 is accepted.

### Added

- `ascent-ops` 0.1.0 (plugin roadmap rank 3, ADR-013): `ops-review` rates operations against the `ops:` section of the project contract over six lenses; `iac-config-check` checks secure configuration in CloudFormation, Terraform, Docker, Compose and ECS task definitions (S1–S10: no literal secrets, NoEcho and sensitive, secrets from a store, safe Terraform state, no wildcard actions, rotation, per-environment configuration, no `.env` in images, drift checks, documented parameters); `runbook-check` checks operator scripts and runbooks (Z1–Z9: strict mode, `--help`, dry run, `read -rs`, guarded destructive commands, pinned versions, pre-flight and post-flight); `ops-manuals` creates and updates the Maintenance and Operations Manual and the Troubleshooting Manual with C4 context, container and deployment diagrams, a dependency map and a symptom table, and proves them current (M1–M8). A read-only `ops-reviewer` agent and an `operable-service` blueprint that passes all three checks. The scripts run under the stock macOS `/bin/bash` 3.2 (their awk programs are in `scripts/lib/`). Calibrated on a read-only trial of three repositories: shared help functions, preview-by-default `--apply` scripts and position-based pre-flight and post-flight checks are recognized; quoted messages are not commands; an unbounded Terraform `required_version` is a floating version; a missing rollback is High only when a production deploy exists; a non-default endpoint is fixed by renaming it; `trivy` runs unasked only offline. Negative controls P118–P199 run as five CI groups (`ascent-ops-config`, `ascent-ops-scripts`, `ascent-ops-manuals`, `ascent-ops-review`, `ascent-ops-calibration`), so each job stays inside its timeout

### Changed

- Front-facing documentation brought up to date with the plugin direction: a new README (banner in light and dark, live CI and release badges, the five plugins and the bar each clears, honest scaffolding status, the full release history); the plugin channel, gate and shared contract in `ARCHITECTURE.md`; a plugin roadmap in `ROADMAP.md`; a "Contributing a plugin" bar in `CONTRIBUTING.md`; current version, layout and plugin rules in `CLAUDE.md`; a plugin paragraph in `SCOPE.md` and `PHILOSOPHY.md`; a plugin proposal issue template and plugin checks in the PR template. A new `docs/framework/PILLARS.md` maps every quality attribute to one of four pillars (driving business value, compliance, trust and security, resilience), the plugin that checks it and the gaps, and the README plugin table gains a Pillars column. `ROADMAP.md` records restore and failover proof as a committed follow-up. The README no longer points at the starter template repository, which arrives in Phase 6
- Health endpoints are `/-/health` and `/-/ready` (and an optional `/-/started`) instead of `/healthz` and `/readyz`, overridable through `ops.health_path`, `ops.ready_path` and `ops.started_path` (ADR-013): the scaffold template's route, Dockerfile, Compose files, nginx configs, make targets and docs, the embedded `ascent-observability-check`, `ascent-reflect` and `ascent-self-audit` skills, and the references. A project scaffolded earlier keeps its paths until it migrates or sets the overrides
- `ascent-architecture` 0.1.1: the Operations row of the principles asks for runbooks with pre-flight and post-flight checks, both operations manuals and secure configuration, and points to `ascent-ops`
- `make test-plugins` T5 checks the operations severity table copies too, through one function for all three marked tables
- CI runs the negative controls in parallel, one job per group and platform: `make test-mutants GROUP=<group>` runs `core` (embedded-skill rows and validator controls) or one plugin's section, `make test-mutants-groups` lists the groups for the CI matrix, and an unknown or empty group fails. The gate job keeps qa, the skill tests and the plugin gate, with a 15-minute timeout. Locally the longest group (`ascent-ux`, 57 controls) takes about 6.5 minutes; before, one macOS job ran all 183 in 18m39s of its 25 minutes

## [0.4.5] — 2026-10-25

**UX plugin.** `ascent-ux` 0.1.0 rates any web UI against the project contract with WCAG 2.2 AA evidence: static checks on markup, CSS and single-page-app views, exact contrast for every token pair in every theme, and a Playwright browser pass that is authoritative. It checks the design system, and it offers five predefined design directions as mocks of the project's own pages, each verified for contrast and accessibility before it is shown. Installing it also installs `design`, `frontend-design` and `playwright`. A read-only trial on two real repositories (five runs) and a re-trial drove two calibration rounds before release. See [ADR-012](docs/framework/DECISIONS/ADR-012-ux-plugin-design-directions-and-plugin-dependencies.md), now Accepted.

### Added

- `plugins/ascent-ux/` 0.1.0 (ADR-012): UX review for any web UI. Four hand-written skills: `ux-review` (entry point: contract, UI map, five lenses, static checks, a Playwright browser pass, maturity gaps; severity table and strong/moderate/weak rating), `accessibility-audit` (all 55 WCAG 2.2 A and AA criteria for the core flows, ARIA widgets against the APG, axe-core when the project has it), `design-system-check` (token source, hard-coded values, contrast in every theme, theming, motion, component states) and `design-directions` (five predefined design directions shown as checked mocks of the project's pages, more on request, ADR and token hand-off); a read-only `ux-reviewer` agent
- `ascent-ux` dependencies: installing it installs and enables `design` (Anthropic directory), `frontend-design` and `playwright` (claude-plugins-official). The marketplace allowlists both marketplaces in `allowCrossMarketplaceDependenciesOn`
- `scripts/check-web-accessibility.sh`: 12 static checks (U1–U12) on HTML, JSX/TSX, Vue, Svelte, Astro and server templates, each mapped to a WCAG 2.2 criterion; `--core` raises U3 and U12 to High on core flows; comments, script bodies and capitalized components are skipped; every finding is "static" until the browser pass confirms it
- `scripts/check-token-contrast.sh`: exact WCAG contrast (sRGB relative luminance, truncated, never rounded up) for token pairs per theme, from Design Tokens 2025.10 JSON or CSS custom properties, with pair files or inferred pairs; `scripts/tokens-to-css.sh`: Design Tokens JSON to CSS custom properties with light and dark blocks; shared parser `scripts/lib/tokens.awk`
- `directions/`: D1 Clean neutral, D2 Bold brand, D3 Editorial, D4 Soft friendly and D5 Dense professional, each a light and dark Design Tokens 2025.10 set on one schema, all passing `pairs.tsv` (16 pairs, both themes)
- Blueprint `accessible-page`: a token-only accessible page starter (skip link, landmarks, labelled form with hint, error and status patterns, visible focus, 44px targets, reduced motion, 320px reflow); the mock template
- `ascent-ux` references: WCAG 2.2 checklist, ARIA patterns, Nielsen's heuristics with ISO 9241-110, design tokens, performance UX, an accessibility law and standards map (as_of 2026-10-24, not legal advice), a manual keyboard and screen-reader checklist, and the `ux:` section of `.ascent/contract.yml`
- `tests/plugins/ascent-ux/`: `test-check-web-accessibility.sh` (good fixtures in four syntaxes pass all 12 checks; one broken copy per check fails that check and no other), `test-check-token-contrast.sh` (hand-checked ratios; every direction in both themes), `test-tokens-to-css.sh` (value shapes; no blueprint drift) and `test-ux-rules.sh` (R1–R12), on every awk installed
- `make test-mutants`: plugin controls P62–P93 for the checks, the contrast math, the token parser, the directions, the blueprint, the severity table, the dependency allowlist, the manifest keys and the skill rules
- `ascent-ux` trial calibration (read-only trial on two repositories, 2026-10-24): `check-web-accessibility.sh` reads HTML inside JS/TS template literals (single-page-app views, marked "[js template]") and judges an outline removal per selector against the `:focus-visible` rules; `check-token-contrast.sh` labels a plain `:root` palette "base", infers `text-*`/`bg-*` names without a `color-` prefix and accepts `--` in pair files; `--core` accepts paths with or without `./`; the blueprint's tables scroll inside a labelled, focusable region at 320 px; the browser pass is mandatory when Playwright is present, asks for a localhost server when `file://` is blocked, and reports any `.playwright-mcp/` folder; guessed core flows are labelled; contrast findings group by token; maturity gaps are always rated; the agent carries the `ux:` keys and never rates estimated contrast; `design-directions` offers a brand-adapted option and legible gallery screenshots. Controls P94 onward
- `ascent-ux` re-trial calibration (ground-turf-truth, 2026-10-25): the three scripts run awk with `LC_ALL=C`, so line numbers stay right after non-ASCII text and UTF-8 input can no longer stop a scan (in a UTF-8 locale U11 lines were up to 157 too low and a file could stop awk); U7 accepts an `<h1>` rendered by a scanned JS template as a NOTE; U12 follows delegated click listeners (`e.target.closest()` and `.matches()` on attribute, class and id selectors, "[delegated]"); U11 accepts a box-shadow ring in the same `:focus` rule as a NOTE, with its contrast not computed. NOTE lines are unrated and never a pass. Controls P108–P117

### Changed

- `make test-plugins` T5 also keeps every copy of the UX severity table (`ux-severity` markers) identical; new T12 fails on an unknown `plugin.json` key and on a dependency from another marketplace that is not allowlisted
- `docs/framework/DECISIONS/INDEX.md`: ADR-011 shown as Accepted (it was accepted in v0.4.4)
- `role-ui-ux-designer.md` points to `ascent-ux` as the single source of the role's checks
- ADR-012 Proposed → Accepted after the trial and re-trial (U-H)

---

## [0.4.4] — 2026-10-24

**Architecture plugin.** `ascent-architecture` 0.1.0 reviews any repository's architecture against a project contract (`.ascent/contract.yml`): a system map, quality attributes, design principles, deployment and dated cost estimates, with rated findings and a strong/moderate/weak rating. It ships a static-site blueprint on AWS with a template checker and a cost estimator. A read-only trial on a real repository (five runs) drove two calibration rounds before release. See [ADR-011](docs/framework/DECISIONS/ADR-011-architecture-plugin-and-project-contract.md), now Accepted.

### Added

- `plugins/ascent-architecture/` 0.1.0 (ADR-011): architecture review for any repository. Four hand-written skills — `architecture-review` (entry point: maps the system, surface checks for quality attributes, design principles, deployment and cost, maturity gaps; severity table and strong/moderate/weak rating), `quality-attributes` (measurable targets, met / at risk / unmeasured with evidence), `design-principles-check` (style detection; separation of concerns, coupling, SOLID, twelve-factor, API design) and `deployment-options` (five options compared by setup effort, dated monthly cost, operations burden and maturity fit; ADR draft; blueprint hand-off) — and a read-only `architecture-reviewer` agent
- `ascent-architecture` references: architecture principles P1–P12 with evidence, the six Well-Architected pillars, the Solutions Architect Professional lens, prototype/standard/enterprise maturity targets; AWS ↔ Azure ↔ Google Cloud component mapping; the `architecture:` section of the project contract `.ascent/contract.yml` (`.claude/contract.yml` where ASCENT-named files are not allowed)
- Blueprint `static-site-serverless-aws`: CloudFormation for a private S3 origin behind CloudFront (Origin Access Control, security headers, HTTPS only), an HTTP API on Lambda arm64 with DynamoDB on demand, retained data, point-in-time recovery, log retention, throttling, an error alarm and a monthly budget; passes `cfn-lint`; README with architecture, cost, effort, operator deploy runbook (change-set dry run, personal values as shell variables) and rollback
- `scripts/estimate-cost.sh` and pricing files (AWS us-east-1 list prices and CloudFront flat-rate plans with their feature tiers, as_of 2026-10-18, source URL per row): itemized monthly estimate, shared free-allowance pools, flat-rate comparison that honors `plan_needs_<feature>` rows, 90-day staleness warning, exit 2 on any unpriced or malformed usage line
- `scripts/check-cfn-static-site.sh`: 12 read-only per-resource checks (C1–C12) on CloudFormation YAML for the static-site pattern, N/A when a check's resources are absent, exit 2 on syntax it cannot read; CRLF and tabs accepted
- `tests/plugins/ascent-architecture/`: `test-estimate-cost.sh` (hand-checkable fixtures, pools, plan features, shipped files and documented totals, bad input) and `test-check-cfn.sh` (blueprint passes 12/12 in six layouts; one broken copy per defect fails that check and no other; severities agree across script, skill and output; `cfn-lint` when installed), on every awk installed
- `make test-mutants`: plugin controls P30–P61 for the agent, the estimator, the checker, the blueprint, its documented cost, the pricing version gate, the tests, the skill links, the severity tables and the trial-calibration rules (127 in total)
- `ascent-architecture` trial calibration (read-only trial on a real repository, 2026-10-24): off-table concerns go under "Other observations (unrated)" and never get an invented severity; new severity row for multi-step writes with no transaction or idempotency (Medium); repository-relative `file:line` evidence and fresh evidence per run; `architecture-review` names the pricing files and offers an illustrative estimate from the blueprint's sample profile; contract proposals use only the template's keys and `maturity_target` values; a missing target is unmeasured (or at risk when the evidence shows a gap), never met; client code and templates are searched for secrets, High even before publishing, and `ascent-security` is recommended whenever an item is referred to it; C1–C12 may be applied by reading setup scripts; `deployment-options` keeps the usage profile, script lines and ADR text in the report, defines `O<n>′` variants and detects targets like `architecture-review` Step 0. Pinned by `test-skill-rules.sh` (R1–R11)

### Changed

- `make test-plugins` T11 runs behavior tests for every plugin that ships `scripts/` as well as `hooks/`; a plugin with either and no tests fails, and so does a script that no test names
- `make test-plugins` T5 also requires every copy of the architecture severity table (`arch-severity` markers) to be identical
- `.claude-plugin/marketplace.json`: `ascent-architecture` entry (`/plugin install ascent-architecture@lloydbriantech-ascent`)

---

## [0.4.3] — 2026-10-18

**Security rules, version gate and the delivery-loop plugin.** `ascent-security` 0.1.1 rates short hardcoded secrets and dynamic code execution, both found by the first trial run. A new gate makes every plugin change carry a version bump so installed copies update. `ascent-delivery` 0.1.0 ships the delivery loop with a hook that blocks Claude from git writes and deploys. See [ADR-010](docs/framework/DECISIONS/ADR-010-delivery-loop-plugin-and-operator-boundary-hook.md).

### Added

- `make test-plugins` T10: fails when any file under a plugin changes while its `plugin.json` version stays the same, or when the version is not recorded. `make/plugins.lock` holds each plugin's version and content hash (`make/plugin-hash.sh`); `make plugins` writes a row when the version changes and warns, without changing the lock, when content changed under the same version
- `ascent-security-audit` Step 2: short hardcoded secrets (Medium) — a quoted literal of 4–7 characters with no spaces, assigned or compared to a key with a whole credential word (`pin`, `passcode`, `password`, `passwd`, `secret`, `token`, split at `_`, `-` and camelCase). Quoted digits count; findings cite `file:line` only
- `ascent-security-audit` Step 6: dynamic code execution (Medium) — `eval(` and `new Function(` in code files under the source locations, `scripts/` and root-level scripts, skipping commented lines, member calls such as `model.eval()`, look-alikes such as `evaluate(`, vendored directories and `*.min.js`
- Two Medium rows in the shared severity table (short hardcoded credential; dynamic code execution)
- `make test-mutants`: 15 mutants (M47–M61) for the two rules and their severities, and plugin control P14 (content changed without a version bump)
- `plugins/ascent-delivery/`: the delivery loop as a plugin for any repository — a hand-written `delivery-loop` skill (Steps 0–7: contract, decide, build with a file-modification audit, test with negative controls, gate and review, fix and definition of done, operator runbook, beta/prod verification and release record), a read-only `finding-verifier` agent, references (`.delivery-loop.yml` schema, runbook template with a `redact` helper, review lenses with provider-or-fallback prompts), `plugin.json` and README
- `ascent-delivery` operator-boundary hook (`PreToolUse` on Bash): blocks git writes, gh writes, deploys listed in `.delivery-loop.yml` and well-known deploy/publish verbs, through compound commands, subshells, substitutions (heredoc-aware), unquoted heredoc bodies, shells fed by stdin, `bash -c`, `eval`, `find -exec` and wrapper prefixes; contract entries match by command and positional words, ignoring flags; commands over 512 KB are blocked; portable bash and POSIX awk, no jq. Hardened after an independent adversarial review (174 cases)
- `.claude-plugin/marketplace.json`: `ascent-delivery` entry (`/plugin install ascent-delivery@lloydbriantech-ascent`)
- `tests/plugins/ascent-delivery/test-operator-boundary.sh`: 199 allow/block cases fed as real PreToolUse JSON, run on every awk found (mawk, gawk, BWK awk)
- `make test-plugins` T11: every plugin with `hooks/` has passing hook behavior tests with an `N/N PASS` summary, and `hooks.json` runs only scripts that exist
- `make test-mutants`: 15 plugin controls (P15–P29) for the hook (including heredocs in substitutions, the size guard, stdin shells, unquoted heredocs and contract chains), its tests, `hooks.json`, the verifier agent and the skill's links
- ADR-010: Delivery-loop plugin and operator-boundary hook (Proposed)
- `make test-mutants`: 95 in total (26 loop-1 mutants, 4 validator controls, M27–M61, P00 baseline, P01–P29)

### Changed

- `ascent-security` 0.1.1: generated skills carry the two new rules; the `security-auditor` agent rates short secrets under check 3 and adds check 7 (dynamic code execution, security-audit Step 6), so neither lands under "Other observations" any more
- `ascent-security-audit` reports 6 checks; "Aggregate and report" is now Step 7. `ascent-sec-posture` applies security-audit Steps 1–6 and counts dynamic-code findings under the credential-hygiene surface

---

## [0.4.2] — 2026-10-18

**Skill hardening, loop 1 (foundations).** Makes the embedded-skill test suite give the same answer on macOS, Linux and in containers, shows each rewritten check both passing and failing, proves it with named negative controls, runs all of it in CI on both platforms, and makes each skill's description do its routing. See [ADR-008](docs/framework/DECISIONS/ADR-008-portable-skill-tests-and-negative-controls.md).

**Skill hardening, loop 2 (`ascent-security` plugin).** The first ASCENT plugin, installable in any repository from Claude Code, VS Code or Cowork. Its skills are generated from the template so there is one source of truth. See [ADR-009](docs/framework/DECISIONS/ADR-009-plugins-generated-from-template-skills.md).

### Added (loop 2)

- `plugins/ascent-security/`: `env-audit`, `security-audit` and `sec-posture` skills (generated), a read-only `security-auditor` agent (Read, Grep, Glob), `plugin.json` and README
- `.claude-plugin/marketplace.json`: installs with `/plugin marketplace add lloydbrian/lloydbriantech-ascent`, then `/plugin install ascent-security@lloydbriantech-ascent`
- `make plugins` (`make/build-plugins.sh`): builds plugin skills from the template sources; fails if a placeholder survives
- `make test-plugins` (`make/test-plugins.sh`): drift and orphans, placeholders, name/version/source agreement with the marketplace, read-only agents (tools and frontmatter keys), read-only skill tool pre-approvals, the shared severity table in the skills that need it, links, frontmatter, agent step references, and `claude plugin validate` when the CLI is installed; added to the CI gate
- `make test-mutants`: 20 security-rule mutants (M27–M46), a baseline control and 13 plugin controls (P01–P13), each of which must fail on the check it names — 64 in total with loop 1's 26 mutants and 4 validator controls
- README section on installing ASCENT skills as plugins
- ADR-009: Plugins generated from the template skills

### Changed (loop 2)

- `ascent-security-audit` and `ascent-sec-posture` share one severity table (credentials are High in both); credential scanning covers object-style secret literals and `AKIA…` keys and never prints a matched value; nginx checks require CSP and HSTS, flag `location` blocks whose own `add_header` drops the security headers, and treat `X-XSS-Protection` as deprecated (Info)
- Credential findings and the security-audit report cite `file:line` and the rule name only, never the matched value or line; `.gitignore` forms (`/.env`, `*.env`, `.env*`) are recognized, and a missing `.gitignore` is High; container checks add `network_mode: host` and a mounted Docker socket; production-URL checks skip localhost, single-label service names and XML namespaces
- The three skills pre-approve only read tools (Read, Grep, Glob; `env-audit` adds `git ls-files` and `git log`)
- `ascent-sec-posture` rating rules are exhaustive: any High → weak; no Medium and critical surfaces assessed or not present → strong; otherwise moderate. A project with no compose files or Dockerfiles has no container surface ("not present") and can still rate strong; source code that cannot be located remains a gap
- `security-auditor` reports anything outside its six checks under an unrated "Other observations" section, so the rating stays comparable between runs (both found in the first trial run on a real repository)
- `ascent-env-audit`, `ascent-security-audit` and `ascent-sec-posture` detect source, compose, Dockerfile and nginx locations instead of assuming the ASCENT layout; `ascent-env-audit` drops its fictional component mode and exit code for a verdict line

### Added (loop 1)

- `tests/skills/lib/portable.sh` (template): GNU/BSD-safe helpers for file ages, backdating, DST-safe calendar dates, in-place sed, zero-safe match counts and git fixtures (`main` default branch, hooks disabled, isolated from the outer repository's git environment)
- `make test-skills` (meta-repo): renders the template with `make/render-template.sh` (fails if any placeholder survives) and runs all 28 embedded-skill tests
- `make test-mutants` + `make/mutants.tsv`: 26 named mutants guarding 12 tests, plus 4 validator controls; fails on any survivor, anchor miss or skipped row
- CI `gate` job: `make qa`, `make test-skills` and `make test-mutants` on `ubuntu-latest` and `macos-latest`
- `test-ascent-standup.sh` Test 6: exercises the shipped `make session-resume` classifier (FRESH, STALE, EMPTY)
- `.github/dependabot.yml` for the SHA-pinned actions
- ADR-008: Portable skill tests and named negative controls

### Changed (loop 1)

- All 28 tests source the portable library. The 8 that failed on Linux (delivery-status, doc-sweep, env-audit, health, reflect, self-audit, standup, vitality) now pass; BSD-only `sed -i ''` calls in adr-conformance, adr-write, feature-intake and qa were latent failures and are fixed too
- Rewritten tests assert on a passing and a failing fixture at threshold ±1 day: delivery-status, doc-sweep, env-audit, health, layering-check (now also routes→services and controller→storage), self-audit (now also an empty `phase`), skills-doctor, standup and vitality. The SKILL.md prose greps in self-audit and standup are replaced with behavior checks; "platform limitation" pass branches are removed
- All 28 skill descriptions and the parent skill's description lead with "Use when …" trigger phrases, point to the sibling skill where triggers overlap, and contain no template placeholders
- `qa-skill-frontmatter` enforces the trigger-first description, no placeholders in descriptions, and `name` matching the directory; accepts an optional root for self-testing
- `ascent-skills-doctor`, INTENT-MAP.md and the parent skill now state that Claude routes on the description; the parent defers to the project's `ascent-*` skills in enhance mode
- `ascent-env-audit` reports `.env.example` violations with values redacted
- `validate-skills.yml`: `permissions: contents: read`, `actions/checkout` pinned to the v4.2.2 commit; `release.yml`: `actions/checkout` and `softprops/action-gh-release` pinned to commit SHAs
- PR template and CONTRIBUTING: `make test-skills` / `make test-mutants`, portable helpers and a mutant per new rule are part of the checklist

### Fixed (loop 1)

- Template `make session-resume` misreported file ages on Linux (BSD-first `stat`) and its zero-line counts produced `0\n0`; the same zero-count bug in `make dev-status`
- `test-ascent-vitality.sh` no longer depends on a fixed 2026-05-18 fixture date, on git's default branch name, or on colored `git branch` output

---

## [0.4.1] — 2026-05-21

**Phase 3 retrospective.** Captures the 5 durable lessons from Phase 3 as framework artifacts: cluster-based PR discipline, four architectural patterns, process-leak class detection, behavior verification as Principle §16, and phase-plan discipline. Matches the v0.3.1 precedent — focused patch adding framework discipline between phase releases.

### Added

- Principle §16: Behavior verification, not documentation grep (`PRINCIPLES.md` + `ASCENT-INVARIANTS.md`)
- Patterns reference module (`skills/lloydbriantech-ascent/references/patterns.md`) formalizing 4 architectural patterns with concrete Phase 3 examples
- `RETROSPECTIVES/` directory established; first entry `PHASE-3.md` (~167 lines) narrates the 5 lessons in present-narrative voice
- 3 `CONTRIBUTING.md` sections under "Lessons codified from Phase 3" heading: cluster-based discipline, cross-cutting artifact verification, phase-plan discipline
- `make/qa-claimed-vs-actual.sh` validator (structural file-existence check against plan's artifact catalog)
- `make qa-claimed-vs-actual` target wired into `make/qa.mk`

### Changed

- Framework version: 0.4.0 → 0.4.1
- `PRINCIPLES.md`: 15 → 16 principles; relate-to-framework table row added for §16; 2-sentence pointer to `patterns.md` added to introductory framing
- `ASCENT-INVARIANTS.md`: "fifteen" → "sixteen"; §16 section added
- README badge: principles-15 → principles-16

### Decided

- **Phase retrospectives as a first-class surface.** `RETROSPECTIVES/` directory established as durable record of phase lessons. `PHASE-3.md` is the template for future phase retros: present-narrative voice, per-lesson "what this establishes" sections, named-skill sparsity, almost-went-wrong stories anchored to specific PRs.
- **Patterns library separate from principles library.** Patterns are descriptive shapes that emerged from practice (sibling, hybrid, detect-don't-ask, enumerate/summarize); principles are invariants. `patterns.md` serves a different role than `PRINCIPLES.md` — referenced for design choices, not audited for compliance.
- **Behavior verification as Principle §16.** The documentation-grep-is-not-a-test boundary established in Phase 3 Cluster 2 codifies as a framework invariant. Principle does not prescribe a specific test framework — behavior verification through mechanical stand-ins is the discipline; bash, Vitest, or other runners can implement it.
- **Structural-only verification for cross-cutting artifacts.** `qa-claimed-vs-actual` catches "file claimed in plan but absent in repo" — the exact failure mode from Phase 3's INTENT-MAP gap. It does NOT catch "file exists but content edit is missing" — that semantic check is deferred to v0.4.x or later. The validator's first useful run (Chunk 2) demonstrated both: it caught one genuine leak (quality.mk vs qa.mk path discrepancy in the plan) AND correctly reported PASS for 4 files that existed but had not yet received their Chunk 3 edits. Both results are the validator working as designed.
- **Phase-plan discipline generalizes from phase-scale to retro-scale.** `PHASE-3-RETRO-PLAN.md` (~196 lines, 3 implementation chunks) applied the same discipline as `PHASE-3-PLAN.md` (~500 lines, 8 implementation chunks). The self-test appendix documents what the smaller-scope application revealed.
- **Pattern emergence is retrospective, not designed.** None of the four patterns were named in `PHASE-3-PLAN.md`. Patterns emerged from specific design decisions and were recognized as recurring shapes only after multiple clusters applied them. Future phases should expect new patterns to emerge in the same order — design first, name second.

### Deferred to v0.4.x and beyond

- Semantic verification for cross-cutting artifacts (does file content match plan's intent?)
- Per-skill design retrospectives (phase-level retro only in v0.4.1)
- Pattern formalization for Phase 4 design (patterns.md is descriptive, not prescriptive)
- Phase 4 work itself (clean separation; Phase 4 opens against v0.4.1 baseline)
- Hardening of 14 specialized/conditional skills to baseline-deep depth (remains from v0.4.0 Deferred; not addressed in v0.4.1)
- License revisit — dual MIT/Apache-2.0 vs alternatives (remains from v0.4.0 Deferred; not addressed in v0.4.1)

### Statistics

- 4 PRs across v0.4.1 (Chunk 0 planning + Chunks 1-3 implementation)
- 5 lessons codified as 16 artifacts
- 1 new principle (§16) bringing total to 16
- 1 new reference module (patterns.md)
- 1 new RETROSPECTIVES/ surface
- 3 new CONTRIBUTING.md sections
- 1 new validator (qa-claimed-vs-actual)
- 383 internal markdown links validated by `make qa-links`
- 212 placeholder names validated by `make qa-template-placeholders`
- qa-claimed-vs-actual self-test: 14 PASS / 1 FAIL (plan-path discrepancy documented in appendix) / 1 SKIP

---

## [0.4.0] — 2026-05-20

**Phase 3 — Project-embedded skills.** Implements all 28 project-embedded skills that keep a scaffolded project disciplined as it grows. Each skill has gated-step operational logic, a corresponding bash test script with mechanical stand-in verification, and documented cross-skill relationships. The skills are organized across 8 implementation clusters, each shipped as a reviewed PR with behavior-verifying tests, full validator passes, and a review packet before merge.

### Added

#### Cluster 1 — Foundation (4 skills)

- `ascent-self-audit` — umbrella audit composing 3 sub-checks + 12 direct invariant checks (281 lines)
- `ascent-layering-check` — validates backend import graph: routes → controllers → services → storage
- `ascent-env-audit` — validates .env discipline: gitignored, empty defaults, code-reads match schema
- `ascent-observability-check` — validates logger, trace context, healthchecks, lifecycle events
- 4 test scripts with trap-based cleanup and per-test fixture subdirectories

#### Cluster 2 — Delivery (3 skills)

- `ascent-delivery-status` — surfaces current phase, exit-criteria progress, recommended next actions; §15 four-state integration
- `ascent-feature-intake` — decomposes requests into testable acceptance criteria; appends to working-memory.md per §15
- `ascent-standup` — summarizes recent activity into standup format; 24-hour default window
- 3 test scripts with §15 four-state classification stand-ins

#### Cluster 3 — Authoring (3 skills)

- `ascent-adr-write` — guides ADR creation with interview, numbering, INDEX.md update; atomic write (both or neither)
- `ascent-doc-stub` — generates persona-targeted documentation skeletons with provenance comments
- `ascent-make-target` — proposes correctly-named make targets with section-aware Edit placement
- 3 test scripts; write-tool boundary discipline established (valid paths only, never overwrite without confirmation, write as final step)

#### Cluster 4 — Health checks (5 skills)

- `ascent-data-health` — validates SQLite-WAL config: WAL mode, foreign keys, migration tracking, migration ordering
- `ascent-doc-sweep` — validates doc freshness: persona provenance, orphaned refs, 30-day stale TODO markers
- `ascent-dependency-health` — static package.json analysis: pinned versions, engines, traceability, unused deps
- `ascent-adr-conformance` — deeper ADR analysis: section completeness, INDEX sync, supersession bidirectionality, status consistency
- `ascent-skills-doctor` — validates skill collection: frontmatter, INTENT-MAP sync, cross-references, allowed-tools honesty
- 5 test scripts; sibling-not-component pattern introduced (skills read shared sources, no runtime invocation)

#### Cluster 5 — Lifecycle (3 skills)

- `ascent-reflect` — end-of-session interview capture; writes session-state.md (overwrite) + working-memory.md (append) per §15
- `ascent-handoff` — progressive-depth HANDOFF.md: "Where to start" / "Project state" / "Project conventions"
- `ascent-onboard` — read-only "first hour" walkthrough; detects project maturity from state
- 3 test scripts; detect-don't-ask pattern introduced (onboard detects project maturity from state); shared-artifact data flow through §15 layer

#### Cluster 6 — Quality gates (2 skills)

- `ascent-qa` — surface-level quality gate across 5 areas with conditional sub-skill recommendations (hybrid pattern introduced)
- `ascent-release-readiness` — pre-release validation: CHANGELOG, version consistency, clean tree, branch, tag uniqueness
- 2 test scripts; detect-don't-ask pattern reinforced from Cluster 5

#### Cluster 7 — Security/cost conditional (4 skills)

- `ascent-security-audit` — point-in-time: 5 static checks (env scope, credentials, privilege, headers, URLs)
- `ascent-sec-posture` — current-stance summary: severity classification, coverage gaps (drift detection deferred)
- `ascent-cost-posture` — cloud-generic cost discipline: resource declarations, retention docs, IaC presence
- `ascent-vitality` — activity/momentum signals: commits 14d, work items 30d, CHANGELOG 60d
- 4 test scripts; enumerate/summarize sibling pattern reinforced from Cluster 4 at 1:1 fan-in

#### Cluster 8 — Advanced conditional (4 skills)

- `ascent-health` — composite stance summarizer at 1:4 fan-in over Cluster 4 enumerators (baseline-deep, 196 lines)
- `ascent-ai-evals` — validates eval scenario structure and prompt-test coverage; no-ops when absent
- `ascent-design-system-audit` — validates token consistency and hardcoded values; no-ops on plain CSS
- `ascent-persona-coverage` — validates persona entry points and 3-click depth limit per §14
- 4 test scripts; enumerate/summarize generalized to 1:4 fan-in; detect-don't-ask for conditional skills

#### Test framework

- `assets/template/tests/skills/` directory with 28 bash test scripts
- `make test-skills` aggregator with per-skill `SKILL=<name>` filter
- Per-test fixture subdirectories at `.fixtures/<skill>/<scenario>/`
- Trap-based cleanup discipline across all 28 tests
- Behavior verification via mechanical stand-ins (not documentation-grep)

### Changed

- Framework version: 0.3.1 → 0.4.0
- INTENT-MAP.md: expanded from 9-skill routing table to full 28-skill table with intent mappings and cadences
- README.md: skill count "10 implemented, 18 in progress" → "all 28 implemented"; version badge 0.3.1 → 0.4.0
- ASCENT-INVARIANTS.md: updated "fourteen" → "fifteen"; added §15 Session resumption section

### Decided

- **Four architectural patterns** established and propagated across Phase 3:
  - Sibling pattern: introduced in Cluster 4 (adr-conformance, skills-doctor as siblings to self-audit); reinforced in Cluster 5 (reflect, handoff, onboard share §15 artifacts) and Cluster 7 (security-audit and sec-posture as siblings)
  - Hybrid pattern: introduced in Cluster 6 (ascent-qa self-executes surface checks, conditionally recommends sub-skills)
  - Detect-don't-ask: introduced in Cluster 5 (onboard detects project maturity from state); reinforced in Cluster 6 (release-readiness detects meta-repo vs scaffolded context)
  - Enumerate/summarize sub-pattern: introduced as a sub-pattern of sibling in Cluster 4 (adr-conformance enumerates, self-audit §7 summarizes); reinforced at 1:1 fan-in in Cluster 7 (security-audit enumerates, sec-posture summarizes); generalized to 1:4 fan-in in Cluster 8 (ascent-health summarizes across 4 Cluster 4 enumerators)
- **Cluster-based PR discipline** (established Cluster 1, refined through Cluster 8): each cluster ships as a single reviewed PR with behavior-verifying tests, full validator passes, review packet, pre-push spot-check
- **Behavior verification via mechanical stand-ins**, not documentation-grep — established discipline through all 28 tests
- **Lean-tier target at middle of range (~125 lines)**, not floor — calibrated from Cluster 5 observation
- **Conditional skill framing**: 7 of 28 skills ship as conditional. Single-sentence boilerplate announces Phase 4 scaffolder will gate inclusion; until then, skills exit gracefully when subsystem is absent
- **Composite stance definitions** (ascent-health): mutually exclusive classification ladder — Strong / Partial / Moderate / Weak — with not-assessed as honest partial coverage

### Deferred to v0.4.x and beyond

- Hardening of 14 specialized/conditional skills to baseline-deep depth
- Routing verification (real-use testing)
- Performance profiling
- True two-file atomicity for ascent-reflect (temp-file + rename)
- Drift detection for ascent-sec-posture (requires storage mechanism)
- npm audit / SBOM / CVE database for ascent-dependency-health and ascent-security-audit
- Conditional skill inclusion mechanism (Phase 4 scaffolder)
- Smoke-test extension to invoke `make test-skills` (requires scaffolded project context)
- License revisit (dual MIT/Apache-2.0 vs alternatives)

### Statistics

- 9 PRs across Phase 3 (Cluster 0 planning + Clusters 1-8 implementation)
- 28 SKILL.md files (14 baseline-deep, 14 specialized-lean)
- 28 bash test scripts with mechanical stand-in verification
- 368 internal markdown links validated by `make qa-links`
- 212 placeholder names validated by `make qa-template-placeholders`
- 4 architectural patterns established and propagated
- 8 implementation clusters, each shipping as a reviewed PR

---

## [0.3.1] — 2026-05-17

**Session resumption protocol.** ASCENT now treats session resumption as a first-class concern. Long projects span dozens of sessions; this patch makes "where we left off" an explicit, machine-readable artifact rather than something Claude is asked to remember.

### Added

#### Framework commitments (Chunk 1)

- Principle §15: Session resumption — project state is durable, machine-readable, and inspected on every session start
- `session-protocol.md` reference module — the authoritative specification: four file states (MISSING/EMPTY/STALE/FRESH), 6-step resumption protocol, capture discipline, verification mechanism
- ROADMAP v0.3.1 entry between Phase 2 (complete) and Phase 3 (awaiting signal)

#### Template artifacts (Chunk 2)

- `docs/delivery/` directory with README, `working-memory.md` (git-tracked, accumulating), `session-state.md` (gitignored, transient), `snapshots/` archive
- `make session-snapshot` — captures current state to `session-state.md` + archives to `snapshots/YYYY-MM-DD-HHMM.md`. Reads git state and `.ascent-meta.json` automatically; prompts for human-judgment fields.
- `make session-resume` — displays both files with MISSING/EMPTY/STALE/FRESH classification. The verification mechanism: shows exactly what Claude reads on session start.
- `CLAUDE.md.tmpl` protocol section — what Claude reads on session start: file-state handling, source-citation commitment, confabulation refusal, verification via `make session-resume`
- `.gitignore.tmpl` updated: `docs/delivery/session-state.md` gitignored (transient); `working-memory.md` stays tracked
- `make/session.mk` with `SHELL := /bin/bash` pinned for `local` variable support

#### Skill scaffold extensions (Chunk 3)

- `ascent-delivery-status` operational-logic paragraph extended: reads `session-state.md` for current focus + `working-memory.md` for accumulated decisions into status synthesis
- `ascent-feature-intake` operational-logic paragraph extended: writes locked acceptance criteria as dated entries to `working-memory.md`

### Changed

- Framework version: 0.3.0 → 0.3.1
- Principles count: 14 → 15
- ROADMAP.md: v0.3.1 ✅ complete; Phase 3 status note about §15 skill extensions
- CLAUDE.md (framework): v0.3.1 complete
- `session-protocol.md` cross-references: stale "template lands in v0.3.1 Chunk 2" suffixes replaced with substantive descriptions (templates now exist)

### Decided

- **Four-state file classification** (MISSING/EMPTY/STALE/FRESH) — eliminates ambiguity; truly-empty scaffold ships as EMPTY by design
- **Dual-write architecture** — `session-state.md` (current state, overwritten) + `snapshots/YYYY-MM-DD-HHMM.md` (history, git-tracked)
- **`session-state.md` gitignored, `working-memory.md` tracked** — transient vs accumulating concerns separated cleanly
- **No make target aliases** — `make session-snapshot` is canonical; `make session-checkpoint` was considered and dropped (Principle 2: one name per operation)
- **Citation-by-filename + `make session-resume`** — the honest verification chain; Claude refuses to confabulate prior context not grounded in the files
- **`session-state.md.tmpl` ships truly empty** (title only) — classifies as EMPTY on session start until first `make session-snapshot` populates it; avoids ambiguity between EMPTY and FRESH states

### Deferred

- Full `ascent-delivery-status` skill implementation reading session state into synthesis — Phase 3
- Full `ascent-feature-intake` skill implementation writing locked criteria to working memory — Phase 3
- Automatic-on-commit capture (git hook integration) — Phase 3 design discussion
- Claude-judgment-based capture during sessions (recognizing decision-moments) — Phase 3 design discussion
- `.ascent-meta.json` extension for configurable staleness threshold — currently hardcoded at 7 days

### Statistics

- 3 PRs (#18, #19, #20) across 3 chunks of v0.3.1 work
- 1 new principle (§15) + 1 new reference module + 5 new template files + 4 surgical template edits + 2 skill scaffold extensions + 4 stale-suffix cleanups
- 80 files / 167 placeholder names validated by `make qa-template-placeholders`
- 298 internal markdown links validated by `make qa-links` across 58 files

---

## [0.3.0] — 2026-05-16

**Phase 2 — Template assets.** The substantive baseline content for every file the architect role emits at scaffold time. After this phase, a project scaffolded from these templates produces a working stack: `make dev-up` boots backend + frontend + nginx; the layered API serves CRUD operations; observability emits per contract; tests pass.

### Added

#### Root template files (Chunk 1)

- `assets/template/` directory established with README.md.tmpl, CLAUDE.md.tmpl, CHANGELOG.md.tmpl, .ascent-meta.json.tmpl, LICENSE files, .gitignore.tmpl, .dockerignore.tmpl, .env.example, .claudeignore.tmpl, .editorconfig
- `make qa-template-placeholders` validator: validates every `<<PLACEHOLDER>>` token against the canonical 20-name set
- `FRAMEWORK_VERSION` bumped to 0.3.0 (lockstep); `<<PROJECT_VERSION>>` added as 20th canonical placeholder

#### Make framework (Chunk 2)

- Project-level Makefile + 9 child `.mk` files using SDLC section order META · DEV · TEST · QA · SEC · VALIDATE · DOCS · INFRA
- Real targets: `make help`, `make version`, `make status`, `make dev-up`/`dev-down`/`dev-logs`/`dev-shell`/`dev-restart`/`dev-clean`, `make dev-status`/`dev-status-quick`, `make engine-clean-project`/`engine-clean-images`/`engine-clean-volumes`
- 17 stub targets across 6 `.mk` files using project-level `[STUB] implement when <context>` convention

#### Container topology (Chunk 3)

- docker-compose family: dev (base), prod (overrides), prod.local (local testing), dist (standalone), suite (test runner)
- nginx/ skeleton: dev (Vite proxy + HMR), prod (static + security headers + caching), dist (standalone)
- Backend healthcheck enables `depends_on: condition: service_healthy` for nginx
- All resources labeled `project=<<PROJECT_LABEL>>` per Principle 9

#### Backend skeleton (Chunk 4)

- Working `server.js` with Express + structured logging + graceful shutdown (SIGTERM + 15s drain)
- Full `routes → controllers → services → storage` layering with `/api/items` GET + POST
- `/healthz` (liveness, no DB) + `/readyz` (readiness, DB + schema check) — deliberately differentiated
- SQLite-WAL via `better-sqlite3` with migration runner (~30 lines, no library dependency)
- Middleware: request-id (W3C TraceContext extraction), pino-http logger, error handler (sanitized in prod)
- Observability: structured logger, trace utilities, metrics counter scaffold
- Multi-stage Dockerfile (builder + production + development) with `build-base python3` for native compilation
- Vitest test file (3 tests) proving the runner works
- Pinned dependencies (no `^` or `~`): express 4.21.2, better-sqlite3 11.7.0, pino 9.6.0

#### Frontend skeleton (Chunk 5)

- Vite + React 19 shell with working `/api/items` integration (GET list + POST form)
- Three-stage Dockerfile (builder + production + development) with development as last stage (compose default)
- `server.host: '0.0.0.0'` in vite.config.js + package.json dev script (Vite-in-Docker gotcha prevented)
- Plain CSS styling (system-ui font, minimal, not opinionated about framework)

#### Project ADRs (Chunk 6)

- 7 always-emitted project-level ADRs using canonical template (Context, Decision, Alternatives, Consequences, Cost implications)
- ADR-001 Container-first, ADR-002 Backend layering, ADR-003 Make vocabulary, ADR-004 SQLite-WAL, ADR-005 JSON logging, ADR-006 Dual licensing, ADR-007 Phase-gated delivery
- INDEX.md with supersession documentation ("ADR-008 supersedes ADR-004 for projects choosing Postgres")
- Cross-reference graph: ADR-002→001, ADR-004→002, ADR-005→001, ADR-007→003

#### Embedded skills (Chunk 7)

- 9 baseline `ascent-*` project-embedded skill scaffolds at substantive-scaffold standard
- Structural enforcement (5 read-only): ascent-self-audit (umbrella), ascent-layering-check, ascent-env-audit, ascent-observability-check, ascent-delivery-status
- Authoring assistance (4 write-capable): ascent-adr-write, ascent-doc-stub, ascent-make-target, ascent-feature-intake
- INTENT-MAP.md: intent→skill table with cadence column (per-commit, daily, per-feature, per-decision, per-deploy)

#### Smoke test (Chunk 8)

- `tools/scratch/scaffold-hello-world.sh` — one-shot scaffold script (cp + sed substitution)
- `tools/scratch/SMOKE-TEST-LOG.md` — durable verification evidence (14/14 steps PASS)
- 5 template bugs found and fixed during smoke test (documented in log)

### Changed

- Framework version: 0.2.0 → 0.3.0
- `ROADMAP.md`: Phase 2 marked ✅ complete; Phase 3 marked ⏸️ awaiting signal
- `CLAUDE.md` phase status: Phase 1 complete → Phase 2 complete
- `.gitignore`: `tools/scratch/` pattern adjusted to allow tracking scaffold scripts while ignoring outputs
- Backend Dockerfile: added development stage (last) + `npm ci` → `npm install` (lockfile not required at scaffold time)
- Frontend Dockerfile: `npm ci` → `npm install` (same lockfile fix)
- `docker-compose.yml`: backend data volume changed from named to bind mount for dev (host-visible for dev-status)

### Decided

- **Substantive-scaffold standard** for embedded skills: Frontmatter + Header + Inputs/Outputs + Operational-logic paragraph + Examples pointer + Anti-patterns paragraph. Phase 3 fills in full decision trees.
- **5+4 split** for project-embedded skills: 5 read-only audit/check + 4 write-capable authoring assistance
- **SQLite-WAL as default database** (ADR-004) with documented supersession path to Postgres when projects outgrow it
- **Three-stage Dockerfile pattern** (builder + production + development) with development as last stage = compose default
- **Backend healthcheck + nginx `service_healthy` dependency** closes the `make dev-up` → immediately ready gap
- **Container-first dependency management** — host `npm install` removed from scaffold; container handles deps per Principle 1
- **`npm install` over `npm ci` in Dockerfiles** — templates ship without lockfiles; `npm install` generates them at build time

### Deferred

- 22 additional project-embedded skill scaffolds (5 baseline remaining + 7 specialized + 8 conditional) — Phase 3
- Production scaffolding script (`scaffold.py`, `bootstrap.py`, `enhance.py`, `migrate.py`) — Phase 4
- Phase 4 carry-forward: how `scaffold.py` handles host Node version compatibility (container-only vs hybrid vs host-aware)
- Eval test scenarios — Phase 5
- Starter repo generation tooling — Phase 6
- First production project scaffolded from ASCENT — Phase 7

### Statistics

- 8 PRs (#9–#16) across 8 chunks of Phase 2 work
- 75+ template files scanned by `make qa-template-placeholders`; 165 unique placeholder names validated against canonical 20-name set
- 10 SKILL.md files validated by `make qa-skill-frontmatter` (1 parent + 9 embedded)
- 293 internal markdown links validated by `make qa-links` across 57 files
- 1 functional exit criterion met: 14/14 smoke test steps PASS (first in framework history)
- 5 template bugs found and fixed during smoke test (durable evidence in `tools/scratch/SMOKE-TEST-LOG.md`)

---

## [0.2.0] — 2026-05-15

**Phase 1 — Parent skill skeleton.** The framework's first executable layer. SKILL.md with routing logic, 21 reference modules, the `make` operator vocabulary, and the QA validators that keep them honest.

### Added

#### Operator vocabulary (Chunk 1)

- Root `Makefile` and `make/*.mk` SDLC-sectioned tree (META · DEV · TEST · QA · DOCS · DIST · RELEASE)
- Working targets: `make help` (default), `make version`, `make status`, `make install` / `make uninstall`, `make qa-skill-frontmatter`, `make qa-links`, `make qa`, `make release-tag`
- Stub targets per Principle 4 (stub-first naming): `make test`, `make doc-stub`, `make package`, `make release`
- Bash 3.2–compatible validator scripts: `make/qa-skill-frontmatter.sh`, `make/qa-links.sh`, `make/help.sh`

#### Parent skill (Chunks 2 + 6)

- `skills/lloydbriantech-ascent/SKILL.md` — frontmatter (name, description, version 0.2.0, allowed-tools), trigger conditions, operating modes table, nine-role mental model, references index, routing logic (3 stages per ADR-001), 13 representative examples, "does not engage when" boundary

#### Reference modules — protocols and conventions (Chunk 3)

- `references/ASCENT-INVARIANTS.md` — 14 invariants in runtime form
- `references/MAKE-NAMING.md` — make-target naming convention
- `references/SLUG-CONVENTIONS.md` — slug taxonomy and derivation
- `references/PHASE-PROTOCOL.md` — phase-gated delivery contract
- `references/ENV-DISCIPLINE.md` — `.env` handling rules
- `references/ADR-TEMPLATE.md` — canonical ADR format

#### Reference modules — practices and style (Chunk 4)

- `references/feature-lifecycle.md` — happy-path role flow
- `references/observability-contract.md` — JSON logs / Prometheus metrics / W3C traces baseline
- `references/writing-style.md` — voice, tense, anti-patterns (dogfooded with framework prose)
- `references/doc-architecture.md` — doc-graph rules, 3-click depth limit
- `references/audience-mapping.md` — canonical persona→entry-point mapping
- `references/external-services-integration.md` — vendor pattern (wrapper, retry, secrets, observability)

#### Reference modules — roles (Chunk 5)

- `references/role-delivery-lead.md` — phase plans, escalation, kill criteria
- `references/role-architect.md` — design discipline, ADR practice, specialist engagement
- `references/role-ui-ux-designer.md` — design system, accessibility-as-design
- `references/role-developer.md` — backend layering + frontend conventions (one role per ADR-001)
- `references/role-data-engineer.md` — schema, indexing, migration safety
- `references/role-ai-engineer.md` — prompts, evals, model abstraction, safety guardrails
- `references/role-tester.md` — test discipline hierarchy, NFR catalog, traceability
- `references/role-devops.md` — CI/CD, AWS, observability collection, releases
- `references/role-cybersecurity.md` — baseline, threat modeling, secret management

#### Repository hygiene (between v0.1.0-alpha and v0.2.0)

- `.github/SECURITY.md` — vulnerability disclosure policy
- `.github/CODE_OF_CONDUCT.md` — concise community expectations
- `.github/CODEOWNERS` — automatic PR review assignment

### Changed

- Repository visibility flipped from private to public for the duration of development (originally planned for v1.0)
- `CLAUDE.md` phase status: Phase 0 — Foundation → Phase 1 — Parent skill skeleton (complete)
- `docs/framework/ROADMAP.md`: Phase 1 marked ✅ complete; Phase 2 marked ⏸️ awaiting signal
- `README.md` adds "Documentation by persona" section referencing `audience-mapping.md` as canonical (per architectural review during Chunk 4)
- `CONTRIBUTING.md` adds "Cross-linking in reference modules" rule statement codifying the document-map discipline applied across all 21 reference modules
- `SKILL.md` Operating modes section: ADR-003 second mention demoted to plain text (Rule 1 violation cleanup)

### Decided

- **Cross-linking discipline for reference modules.** Each module's header carries 1–2 authoritative links; body content links to siblings, ADRs, and `docs/framework/` documents on first mention only; subsequent mentions stay as code spans or plain text. Code paths, make targets, and skill names stay as code spans regardless. Forward references to unlanded modules stay as code spans until promotion. The full 7-rule statement lives in `CONTRIBUTING.md`.
- **Routing logic operationalizes ADR-001's three-stage shape:** mode detection (`.ascent-meta.json` per ADR-003) → role inference (explicit, implicit, or multi-role expansion) → reference-module loading (always / per-mode / per-role, lazily).
- **Minimum-sufficient principle.** Engage the smallest set of roles that fully covers the task. When intent is ambiguous, ask a clarifying question; multi-role expansion is the wrong default response to ambiguity.
- **Skill talks but does not yet write.** Phase 1 constraint upheld; scaffolding scripts arrive in Phase 4.

### Deferred

- Template assets (substantive baseline content for every file the architect role emits) — Phase 2
- Project-embedded skill SKILL.md files (14 baseline + 8 conditional) — Phase 3
- Scaffolding scripts (`scaffold.py`, `bootstrap.py`, `enhance.py`, `migrate.py`) — Phase 4
- Eval test scenarios — Phase 5
- Starter repo generation tooling — Phase 6
- First production project scaffolded from ASCENT — Phase 7

### Statistics

- 7 PRs across the v0.1.0-alpha → v0.2.0 development window (PR #1 hygiene + PR #2–#7 substantive chunks)
- 21 reference modules under `skills/lloydbriantech-ascent/references/`
- `SKILL.md` grew from 0 lines to 296 lines across the phase
- `make qa-links` validates 263 internal markdown links across 39 files; `make qa-skill-frontmatter` validates 1 SKILL.md

---

## [0.1.0-alpha] — 2026-05-14

**Phase 0 — Foundation.** Meta-repository foundation. Framework identity, conventions, and architectural decisions established. No skill code yet — this release is the rationale, scope, and decisions that will guide every subsequent phase.

### Added

#### Framework identity

- `README.md` — framework overview, install paths, role inventory, mode taxonomy, project-embedded skill catalog, documentation map
- `CLAUDE.md` — working conventions for the meta-repository itself
- `LICENSE`, `LICENSE-MIT`, `LICENSE-APACHE` — dual MIT/Apache-2.0 licensing
- `CONTRIBUTING.md` — contribution model, versioning approach, review bar, role-addition criteria

#### Framework documentation

- `docs/framework/PRINCIPLES.md` — the fourteen ASCENT invariants in narrative form
- `docs/framework/PHILOSOPHY.md` — why ASCENT exists, what problems it solves, what it deliberately is not
- `docs/framework/SCOPE.md` — what ASCENT is for, what it isn't, the exit story
- `docs/framework/ROADMAP.md` — phase plan from v0.1 to v1.0 with exit criteria per phase
- `docs/framework/ARCHITECTURE.md` — the framework's own architecture: meta-repo + skill + starter + project-embedded layer

#### Framework decisions (ADRs)

- `ADR-001` — single parent skill (consolidated from six-role design) to avoid trigger collision
- `ADR-002` — modify-not-overwrite contract for all skill interactions with existing files
- `ADR-003` — `.ascent-meta.json` as project-root marker for mode detection (scaffold / enhance / migrate)
- `ADR-004` — slug conventions (kebab-case, 2–4 segments, mechanical derivations)
- `ADR-005` — skill naming convention (`lloydbriantech-ascent` parent, `ascent-*` project-embedded)
- `ADR-006` — dual MIT/Apache-2.0 licensing (Rust-ecosystem convention)
- `ADR-007` — template repo pairing (`lloydbriantech-ascent-starter` generated from skill via CI)

#### Tooling and editor conventions

- `.gitignore` — Python, Node, OS, and editor patterns
- `.editorconfig` — consistent indentation, line endings, final newlines across editors
- `.github/workflows/validate-skills.yml` — CI placeholder for Phase 1+ skill validation
- `.github/workflows/release.yml` — CI placeholder for Phase 6+ release pipeline
- `.github/ISSUE_TEMPLATE/{skill-bug, new-skill-proposal, enhancement}.md` — structured intake templates
- `.github/PULL_REQUEST_TEMPLATE.md` — PR checklist aligned with framework conventions
- `.vscode/{extensions, settings, tasks}.json` — recommended VS Code config for working on the framework

### Decided

- The framework is dual-licensed MIT OR Apache-2.0 at the user's option
- The framework dogfoods ASCENT conventions on itself wherever applicable
- The framework version applies to both the skill and the starter repo in lockstep
- Phase 0 ships no executable code — only identity, conventions, and decisions

### Deferred

- The Makefile and `make/` operator vocabulary — arrives in Phase 1
- The skill itself (`skills/lloydbriantech-ascent/SKILL.md`) — arrives in Phase 1
- Reference modules (~30 files) — arrives in Phase 1
- Template assets — arrives in Phase 2
- Project-embedded skill SKILL.md files — arrives in Phase 3
- Eval test scenarios — arrives in Phase 5

---

[Unreleased]: https://github.com/lloydbrian/lloydbriantech-ascent/compare/v0.4.11...HEAD
[0.3.1]: https://github.com/lloydbrian/lloydbriantech-ascent/releases/tag/v0.3.1
[0.3.0]: https://github.com/lloydbrian/lloydbriantech-ascent/releases/tag/v0.3.0
[0.2.0]: https://github.com/lloydbrian/lloydbriantech-ascent/releases/tag/v0.2.0
[0.1.0-alpha]: https://github.com/lloydbrian/lloydbriantech-ascent/releases/tag/v0.1.0-alpha
