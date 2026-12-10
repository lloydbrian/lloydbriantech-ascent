# Architectural Decision Records

All architectural decisions for the ASCENT framework itself. Project-level ADRs live in scaffolded projects, not here.

The format follows Michael Nygard's ADR pattern, with one ASCENT extension: every ADR includes a **Cost implications** section in addition to the standard Context / Decision / Alternatives / Consequences.

Dates are in **America/New_York** timezone.

---

| # | Title | Status | Date | Summary |
|---|---|---|---|---|
| [001](ADR-001-single-parent-skill.md) | Single parent skill with internal role routing | Accepted | 2026-05-14 | Collapse six proposed parent skills into one to avoid trigger collision in Claude's skill system |
| [002](ADR-002-modify-not-overwrite.md) | Modify-not-overwrite contract for all skill writes | Accepted | 2026-05-14 | Skill operations on existing projects use surgical edits, never whole-file overwrites, to preserve user customization across multi-mode operation |
| [003](ADR-003-ascent-meta-marker.md) | `.ascent-meta.json` at project root as mode-detection marker | Accepted | 2026-05-14 | A flat metadata file at the project root marks ASCENT projects and drives mode selection (scaffold / enhance / migrate / bootstrap) |
| [004](ADR-004-slug-conventions.md) | Slug taxonomy — kebab-case, 2–4 segments, mechanical derivation | Accepted | 2026-05-14 | User supplies one project slug; all variants (uppercase env-var prefix, container labels, title case, package names) derive mechanically |
| [005](ADR-005-skill-naming.md) | Skill naming — `lloydbriantech-ascent` parent, `ascent-*` project-embedded | Accepted | 2026-05-14 | Distinct prefixes disambiguate scaffolding-time skills (live globally) from operational skills (live in scaffolded projects) |
| [006](ADR-006-dual-licensing.md) | Dual MIT OR Apache-2.0 license | Accepted | 2026-05-14 | Adopt the Rust-ecosystem convention to maximize adoption while providing explicit patent grant for corporate users |
| [007](ADR-007-template-repo-pairing.md) | Template repo paired with skill via CI generation | Accepted | 2026-05-14 | A separate `lloydbriantech-ascent-starter` GitHub template repo is generated from the skill on every release tag |
| [008](ADR-008-portable-skill-tests-and-negative-controls.md) | Portable skill tests and named negative controls | Accepted | 2026-10-17 | Skill tests behave the same on GNU/Linux and BSD/macOS, every check is shown to pass and fail, named mutants prove each test can fail, and CI runs the suite on both platforms |
| [009](ADR-009-plugins-generated-from-template-skills.md) | Plugins generated from the template skills | Accepted | 2026-10-17 | Plugin skills are built from the template by `make plugins`, never hand-edited; `make test-plugins` fails on drift; plugins live in this repo until the marketplace repo exists |
| [010](ADR-010-delivery-loop-plugin-and-operator-boundary-hook.md) | Delivery-loop plugin and operator-boundary hook | Proposed | 2026-10-18 | `ascent-delivery` ships the delivery loop as a hand-written plugin skill; a PreToolUse hook blocks git writes and deploys for Claude; review wraps installed providers; `.delivery-loop.yml` is the project contract |
| [011](ADR-011-architecture-plugin-and-project-contract.md) | Architecture plugin and the project contract file | Accepted | 2026-10-18 | `ascent-architecture` reviews architecture against targets in `.ascent/contract.yml`; enterprise maturity by default with waivers in ADRs; dated cost estimates; a tested CloudFormation static-site blueprint and template checks; T11 covers plugin scripts |
| [012](ADR-012-ux-plugin-design-directions-and-plugin-dependencies.md) | UX plugin, design directions and plugin dependencies | Accepted | 2026-10-24 | `ascent-ux` gathers WCAG 2.2 AA evidence (browser pass authoritative, static checks as fallback, exact token contrast), checks the design system, and offers five accessible design directions as mocks; companion plugins are dependencies; T12 checks manifest keys and the cross-marketplace allowlist |
| [013](ADR-013-ops-plugin-manuals-and-endpoint-names.md) | Operations plugin, operations manuals and health endpoint names | Accepted | 2026-10-25 | `ascent-ops` checks secure configuration (S1–S10), zero-touch scripts and runbooks (Z1–Z9) and two current operations manuals with C4 diagrams (M1–M8); health endpoints are `/-/health`, `/-/ready` and `/-/started`, overridable in the contract, renamed everywhere from `/healthz` |
| [014](ADR-014-testing-ownership-and-dependency-scan.md) | Testing ownership across plugins; dependency scan in ascent-security, test strategy in ascent-quality, restore proof in ascent-ops | Accepted | 2026-10-26 | The plugin that sets a target owns the check, `ascent-quality` owns whether a test exists and runs, and the operator runs anything live; the dependency scan is a hand-written `ascent-security` skill (`SEC-D`); recovery drills and readiness exercises join `ascent-ops` (`OPS-R`, `OPS-X`); built in v0.4.9 to v0.4.11 |
| [015](ADR-015-ownership-registry-and-gate.md) | An ownership registry and gate for framework integrity; auditability and the conductor deferred | Accepted | 2026-10-27 | `docs/framework/OWNERSHIP.md` registers every plugin, component, rule family, contract section, domain and review lens; gate check T13 fails on drift; rule ids become plugin-qualified (`OPS-S3`); the delivery loop's lenses use the ASCENT reviewers first; project-facing auditability and the `ascent-governance` conductor are follow-ups |
| [016](ADR-016-dependency-checks-in-ascent-security.md) | Dependency checks in ascent-security: SEC-D1–D10, an offline-first scan, and live security testing as the 0.3.0 follow-up | Accepted | 2026-10-27 | Extends ADR-014 decision 2: ten `SEC-D` rules; trivy runs unasked only with flags proven offline, network scanners only with the operator's agreement; a stale database is SEC-D8; scanner ignore entries need a waiver ADR; the `security:` contract section; live, operator-run security testing is `ascent-security` 0.3.0 |
| [017](ADR-017-faster-negative-controls.md) | Faster negative controls in v0.4.10; ascent-quality moves to v0.4.11 and ascent-ops 0.3.0 to v0.4.12 | Accepted | 2026-10-28 | Negative controls stop each behavior test at its first failure, run only the check they name, run in parallel and rerun survivors in full, with their own controls; the version numbers in ADR-014 decision 6 and ADR-015 decision 9 move up by one, their order unchanged |
| [018](ADR-018-fast-negative-control-harness.md) | The fast negative-control harness: one check, first failure, parallel, with guards | Accepted | 2026-10-29 | Fast mode runs only the named gate section, stops T11 at the first FAIL line in a process group with its own `TMPDIR`, and runs controls in parallel; survivors rerun in full and a disagreement fails the run; a FAIL line fails a test (T11), sections are proven independent, T14 tests fast mode, a `harness` group and a weekly full run |
| [019](ADR-019-quality-plugin-rules.md) | The quality plugin's rules: QA-I1–I5, QA-T1–T4 and QA-H1–H4, read statically, never run | Accepted | 2026-10-31 | Extends ADR-014 decision 3: thirteen rules rated from the `qa-severity` table; two static scripts that never run a test; test blocks and assertions per language; boundary doubles per language; CI followed through make and package scripts; QA-I5 accepts a make test target; the Tests lens uses `quality-reviewer` first |
| [020](ADR-020-recovery-drills-and-readiness-exercises.md) | Recovery drills and readiness exercises: OPS-R1–R8 and OPS-X1–X3, proven by records the operator writes | Accepted | 2026-11-01 | Extends ADR-014 decision 4: Markdown drill records with a key table, checked by `check-drills.sh` for runbooks, freshness, rto and rpo, evidence, follow-ups, the manual's restore date, failover and alarm, readiness and dry-run exercises; recovery paths from the contract, proposed from the IaC; standard requires R1–R5, enterprise all; Claude never runs a drill or writes a record; OPS-S8 classifies on the repository-relative path |
| [021](ADR-021-load-test-alignment-and-mutation-evidence.md) | Load-test alignment and mutation evidence: QA-L1–L5 and QA-M1–M4, read statically | Accepted | 2026-11-01 | Extends ADR-014 decision 3: k6, Artillery and Locust found by content, thresholds no looser than `p95_latency_ms` and a rate reaching `peak_rps`; mutation evidence is a configured tool, its break threshold, a CI run and a committed, dated report scoring at least `min_score`; standard requires L1, L2 and M1, enterprise all; nothing is run |
| [022](ADR-022-ux-principles-flow-integrity-and-reliability.md) | UX as four principles: flow integrity, reliability and verifiable pleasantness in `ascent-ux` 0.3.0 | Accepted | 2026-11-12 | Extends ADR-012 and ADR-014 decision 4: functional → reliable → accessible → pleasant as a ladder over seven lenses; pleasant is observed, never met; static checks with the browser pass authoritative, a core-flow walk that submits only on localhost with operator `test_data`, an engine loop; a core flow that cannot be completed is High for every user; negative-control jobs get 25 minutes in fast mode |
| [023](ADR-023-ci-runs-what-a-change-can-affect.md) | CI runs what a change can affect | Accepted | 2026-11-15 | Extends ADR-008 and ADR-018: the cheap checks run on every change; `make/gate-scope.sh` picks T11's plugins, T13.0, the harness self-tests and the negative controls from the paths a pull request changes, including every control that edits a changed file; fast-mode baselines run only their controls' checks; T13.0 runs in parallel; superseded pull-request runs are cancelled; main and the weekly run stay full; T15 tests the scope |
| [024](ADR-024-acceptance-sign-off-and-delivery-contract-section.md) | Acceptance sign-off and the `delivery:` contract section in `ascent-delivery` 0.2.0 | Accepted | 2026-11-16 | Extends ADR-010, ADR-011 and ADR-014: an acceptance record per change, whose criteria and evidence Claude drafts and only a person accepts; `check-acceptance.sh` (DEL-A1–A3) checks it at done with `--draft` and in full before prod, and any failure stops prod; the contract moves to the `delivery:` section of `.ascent/contract.yml`, `.delivery-loop.yml` keeps working, and the hook blocks the deploy commands of both; runbook steps are labelled [C] or [O]. |
| [025](ADR-025-faster-local-verification.md) | Faster local verification: timings, the right test first, cheaper rules tests and a kill cache | Accepted | 2026-11-16 | Extends ADR-018 and ADR-023: the summary shows the checks and groups that took the most time and `TIMES=<file>` writes every control's time; T11 runs first the tests that name the edited path, then its file name; R13 of `test-ops-rules.sh` is one awk pass; `CACHE=<dir>` reuses kills of single-plugin T11 controls whose inputs have not changed, on local reruns only, never in CI or the final run before a release. |
| [026](ADR-026-live-security-testing-and-threat-model.md) | Live security testing and the threat model in ascent-security 0.3.0 | Accepted | 2026-11-17 | Extends ADR-016 decision 8: SEC-L1–L10 live checks the operator runs against local or beta from a runbook, ZAP, nuclei and dalfox in pinned containers, and a STRIDE threat model checked by SEC-T1–T4 that only a person reviews |
| [027](ADR-027-decision-session-and-documentation-plugins.md) | Decision, session and documentation plugins: ascent-adr, ascent-session and ascent-docs | Accepted | 2026-11-18 | Three hand-written plugins for any repository with rule ids, tests and negative controls; accepted ADRs checked unchanged from git history; a Decisions and docs review lens |
| [028](ADR-028-auditability-and-the-governance-conductor.md) | Auditability and the governance conductor: launch readiness in ascent-governance | Accepted | 2026-11-19 | One answer per environment on a ladder from the contract: scripted checks run fresh, judgement reviews leave dated rows only ascent-governance writes, every waiver in one view, and a launch record the script writes, Claude summarises and only a person signs; a missing plugin is unmeasured and nothing blocks unless the project opts in |
| [029](ADR-029-learned-order-one-baseline-and-gov-l1-severity.md) | Learned test order, one baseline and scoped self-test reruns; GOV-L1 follows the checker's findings | Accepted | 2026-11-20 | Amends ADR-018, ADR-025 decisions 1 and 2, and ADR-028 decision 7: fast mode runs first the test that caught each control last time, from `make/mutant-order.tsv`, which orders tests and never changes a verdict; one baseline runs the behavior tests per group; the self-test's full-mode reruns are scoped, in its own group only; a floor check that fails with only Medium or Low findings gives GO WITH CONDITIONS in `ascent-governance` 0.2.0 |
| [030](ADR-030-exit-2-usage-errors-and-test-only-variables.md) | A checker's exit 2 is a usage error only when it says so, and the harness refuses both of its test-only variables | Accepted | 2026-11-23 | Amends ADR-018 decision 8 and ADR-029 decisions 4 and 5: an exit 2 from a floor checker is `GOV-S2` Medium only when its first line is the checker's own message, otherwise `GOV-L1` High, in `ascent-governance` 0.2.1; the harness refuses `MUTANT_FAULT` from the environment and outside its own group, as it refuses `MUTANT_FULL`; full mode gets 150 minutes a control job and the harness group 240, reported by a full-mode run on `main` after each tag |
| [031](ADR-031-ascent-ai-and-the-ai-lifecycle.md) | ascent-ai and the AI lifecycle: the tier record, AI evidence, red-team results, and paid compute and GitHub writes at the operator boundary | Accepted | 2026-11-25 | Extends ADR-010 (the hook also blocks paid compute and GitHub writes through MCP tools) and ADR-028 (GOV-A, the AI risk-tier record, and per-application adapters): a new plugin, ascent-ai 0.1.0, checks AI applications by evidence, scaled by a tier a person signs |
| [032](ADR-032-code-reviewer-and-the-code-review-lens.md) | An ASCENT code reviewer, and the Code review lens | Accepted | 2026-11-25 | Renames the Correctness lens to Code review: ascent-delivery:code-reviewer reads a change in seven passes, keeps only findings with a failure scenario, never posts, and overlaps no other lens |
| [033](ADR-033-github-mcp-read-tools-and-unsigned-tier-records.md) | GitHub MCP read tools by the shape of their name, and an unsigned tier record at tier 3 | Accepted | 2026-11-27 | Amends ADR-031 decision 9: a GitHub MCP tool whose action ends in read, get, list or search is a read unless its first word is a write verb. Refines ADR-031 decision 5: the AI checkers use a tier record only when it is whole and signed, otherwise tier 3, with the reason on the summary line |
| [034](ADR-034-app-security-standards-trimmed-to-cheap-deterministic-checks.md) | App-security standards, trimmed to cheap deterministic checks | Accepted | 2026-12-02 | Of 20 common app-security standards, seven get a check (OPS-S11 encryption at rest; SEC-L11 reads that need sign-in; SEC-L12 the https redirect; SEC-L8 widened to login bursts; security-audit password storage, raw HTML sinks), four are cut down (git history, public-prefix secrets, SEC-L13 cookie flags, string-built SQL as "verify") and five become prompts or later work; no new dependencies |
| [035](ADR-035-adapter-controls-scoped-to-the-checker-they-break.md) | Adapter controls scoped to the checker they break | Accepted | 2026-12-02 | Amends ADR-023's plugin-path rule; keeps ADR-029 decision 4: the adapters control group is split in three; 25 controls name their checker with `ADAPTS=`, run only its part of `test-adapters.sh` in fast mode and are selected when that plugin changes; `ascent-governance` 0.3.3 |
| [036](ADR-036-ask-for-release-scripts-and-check-anchors-first.md) | Ask for release-like project scripts, and check control anchors first | Accepted | 2026-12-06 | Amends ADR-010 and ADR-031: the hook asks (a PreToolUse prompt) before `npm run deploy`, `hatch run publish` and other release-like project scripts it cannot see into; `make test-mutants ANCHORS=1` checks every control's edit on both platforms in seconds, before any control runs; controls that name a version match any version; the pipe check covers every plugin; T13.12 keeps the README readable for every reader |

---

## How to add a new ADR

1. Pick the next available number (e.g., ADR-008)
2. Create `ADR-NNN-<kebab-slug>.md` using the canonical template
3. Add a row to this index table in numeric order
4. Submit as part of the PR that implements (or proposes) the decision

If the new ADR supersedes an existing one:

- The new ADR cites the old one in its Context section
- The old ADR's status changes to `Superseded by ADR-NNN`
- The old ADR keeps its number and is never renumbered

## The canonical template

```markdown
# ADR-NNN: <Title>

**Status:** Proposed | Accepted | Superseded by ADR-XXX
**Date:** YYYY-MM-DD (America/New_York)
**Decider:** lloydbriantech

## Context

What is the issue we're seeing that is motivating this decision?

## Decision

What is the change we're proposing or have agreed to implement?

## Alternatives considered

What other options were on the table? Why were they rejected?

## Consequences

What becomes easier or more difficult as a result? Trade-offs accepted?

## Cost implications

What does this decision cost — in time, money, complexity, or future flexibility?
```

Every section is required. An ADR missing a section is incomplete.
