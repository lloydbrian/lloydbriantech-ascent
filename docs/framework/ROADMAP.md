# ASCENT Roadmap

The phase plan from v0.1-alpha to v1.0. Each phase has explicit exit criteria. No phase begins without the literal "Proceed with Phase N" signal; the framework dogfoods its own phase-delivery discipline.

**Current state:** v0.4.32 (the deferred minors, and the anchor check and the hook's ask answer, ADR-036), December 7, 2026; v0.4.31 split and scoped the adapters control group (ADR-035). Phase 4 received its go-signal on December 6, 2026; Phase 5 follows it. Then `ascent-node-stack`. What ASCENT can do today, plugin by plugin: [CAPABILITY-MAP.md](CAPABILITY-MAP.md).

## At a glance

| Stage | What it gives you | Status |
|---|---|---|
| Phases 0–3 (v0.1–v0.4.1) | The foundation: the rules, the parent skill, a complete project template, and 28 skills built into every project | ✅ Done |
| Plugins (v0.4.2–v0.4.32) | Eleven plugins that work in any repository: security, delivery, architecture, accessibility and UX, operations, testing quality, decision records, sessions, documentation, launch readiness and AI | ✅ Released |
| Phase 4 (v0.5.0) | Scripts that create, update and convert projects the same way every time, show every change first, and never overwrite your files | 🔄 In progress |
| Phase 5 (v0.6.0) | Automated tests that prove the scripts and the skill produce working projects, with an optional check you run with Claude | 🗓️ Next |
| `ascent-node-stack` | A plugin for Node.js projects | 🗓️ After Phase 5 |
| Phase 6 | A GitHub template repository, so a new project starts with one click | 🗓️ Planned |
| Phase 7 (v1.0) | The first production project built with ASCENT | 🗓️ Planned |

✅ done or released · 🔄 in progress · 🗓️ planned

Each phase below has its exit criteria, and starts only on its go-signal. Each release's record follows, newest first.

## Plugin roadmap

Since v0.4.2, ASCENT also ships its checks as Claude Code plugins that work in any repository. The order was decided on 2026-10-18 and confirmed on 2026-10-24. On 2026-11-16 the operator set what follows v0.4.20: `ascent-security` 0.3.0 first, then the four plugins ranked 5 to 8, then auditability for projects and the governance conductor. On 2026-11-19 the operator moved `ascent-node-stack` to last and started auditability and the conductor, which shipped together as `ascent-governance` in v0.4.24. On 2026-11-22 the operator set what follows v0.4.26: `ascent-ai` (a working name), evidence checks across the AI lifecycle, with four related changes in `ascent-delivery`, `ascent-security` and `ascent-governance`; then Phase 4 and Phase 5; then `ascent-node-stack`. The AI work shipped in v0.4.27, with `ascent-ai` as its name. Each plugin clears the same bar before release: hardened source, behavior tests, negative controls, the plugin gate with its version check, a read-only trial on real repositories, and a release record.

| Rank | Plugin | Scope | Status |
|---|---|---|---|
| — | `ascent-security` | `.env` discipline, credentials, container privilege, headers, dynamic code; 0.2.0 adds dependency checks and an offline vulnerability scan (`SEC-D1`–`D10`, ADR-014, ADR-016); 0.3.0 adds live security testing and the threat model (`SEC-L1`–`L10`, `SEC-T1`–`T4`, ADR-026); 0.4.0 adds `check-env.sh` (`SEC-E1`–`E3`, ADR-028); 0.6.0 adds reads that need sign-in, the https redirect and cookie flags (`SEC-L11`–`L13`), login bursts, and git history, public-prefix secrets, password storage, HTML sinks and string-built SQL in security-audit (ADR-034) | ✅ v0.4.2, 0.1.1 in v0.4.3, 0.2.0 in v0.4.9, 0.3.0 in v0.4.22, 0.4.0 in v0.4.24, 0.5.0 in v0.4.27, 0.5.1 in v0.4.28, 0.6.0 in v0.4.29, 0.6.1 in v0.4.30 |
| — | `ascent-delivery` | The delivery loop and the operator-boundary hook; 0.2.0 adds a person's acceptance sign-off, checked before prod (`DEL-A1`–`A3`, ADR-024); 0.2.1 adds the Decisions and Documentation lenses (ADR-027); 0.2.2 checks the launch evidence before prod (ADR-028) | ✅ v0.4.3, 0.1.3 in v0.4.11, 0.2.0 in v0.4.20, 0.2.1 in v0.4.23, 0.2.2 in v0.4.24, 0.3.0 in v0.4.27, 0.3.1 in v0.4.28, 0.3.2 in v0.4.29, 0.3.3 in v0.4.30 |
| 1 | `ascent-architecture` | Quality attributes, design principles, deployment options and cost | ✅ v0.4.4; 0.2.0 in v0.4.8; 0.2.1 in v0.4.20; 0.2.4 in v0.4.29 |
| 2 | `ascent-ux` | WCAG 2.2 evidence, design tokens, design directions; 0.3.0 adds flow integrity and reliability under four principles (`UX-F`, `UX-R`, `UX-P`, ADR-022) | ✅ v0.4.5; 0.2.0 in v0.4.8; 0.3.0 in v0.4.15; 0.3.1 in v0.4.20 |
| 3 | `ascent-ops` | Secure IaC configuration, zero-touch runbooks, operations manuals; 0.3.0 adds recovery drills and readiness exercises (`OPS-R`, `OPS-X`, ADR-014, ADR-020); 0.4.0 adds encryption at rest (`OPS-S11`, ADR-034) | ✅ v0.4.6; 0.2.0 in v0.4.8; 0.3.0 in v0.4.12; 0.4.0 in v0.4.29 |
| 4 | `ascent-quality` | Test strategy: test inventory, criterion-to-test traceability and test hygiene (`QA-I`, `QA-T`, `QA-H`, ADR-014, ADR-019); 0.2.0 adds load-test alignment and mutation evidence (`QA-L`, `QA-M`, ADR-021) | ✅ v0.4.11; 0.2.0 in v0.4.13 |
| 5 | `ascent-session` | Session resume, capture and handoff from the repository's records; decisions dated and append-only, personal state out of git (`SES-S1`–`S6`, ADR-027) | ✅ v0.4.23 |
| 6 | `ascent-adr` | ADRs in the repository's own format; the record checked against git history, and the constraints accepted ADRs declare (`DEC-S1`–`S8`, `DEC-C1`–`C3`, ADR-027) | ✅ v0.4.23; 0.1.3 in v0.4.30 |
| 7 | `ascent-docs` | Documentation findability, drift against the repository, stubs and onboarding (`DOC-L1`–`L5`, `DOC-P1`–`P4`, `DOC-R1`–`R6`, ADR-027) | ✅ v0.4.23 |
| — | `ascent-governance` | Launch readiness for one environment at a time: floors of fresh checks and dated reviews, every waiver in one view, a launch record only a person signs, and a checker for a project's own CI (`GOV-S1`–`S2`, `GOV-L1`–`L5`, `GOV-W1`–`W4`, `GOV-R1`–`R4`, ADR-028); 0.2.0 gives a check that fails with only Medium or Low findings a condition, not a NO-GO (ADR-029); 0.2.1 rates an exit 2 without the checker's own message as a checker that stopped without finishing (ADR-030) | ✅ v0.4.24; 0.2.0 in v0.4.25; 0.2.1 in v0.4.26; 0.3.0 in v0.4.27; 0.3.1 in v0.4.28; 0.3.2 in v0.4.30; 0.3.3 in v0.4.31 |
| 8 | `ascent-ai` | AI applications that earn their place: the least autonomy that does the job, declarations held to the code, evals and retrieval held to their targets, tracing, gateway and spend, every severity scaled by a risk tier a person signs (`AI-V` to `AI-C`, ADR-031) | ✅ v0.4.27, 0.1.1 in v0.4.28 |
| 9 | `ascent-node-stack` | To be scoped when it starts; last, after Phase 5, by the operator's orders of 2026-11-19 and 2026-11-22. If the stack uses Supabase, its scope includes row-level security on every table (ADR-034) | ⏳ Planned |

### Committed follow-ups

These close gaps listed in [PILLARS.md](PILLARS.md). Each is scoped, with an ADR, when it starts.

| Follow-up | Pillar | Why | Status |
|---|---|---|---|
| Restore and failover proof | Resilience | `ascent-ops` and `quality-attributes` read the date of the last restore test but do not prove a restore or a failover works. A drill runbook the operator runs, with the measured recovery time checked against the contract's `rto` and `rpo`, would make recovery evidence rather than documentation | ✅ `ascent-ops` 0.3.0, v0.4.12 ([ADR-020](DECISIONS/ADR-020-recovery-drills-and-readiness-exercises.md)) |
| Auditability for projects | Compliance | Project-facing governance: a waiver ledger with expiry dates, dated review records, a required-plugin floor in the contract (a floor, never a ceiling) and a bash checker a project can run in its own CI. Closes the Partial rows "Decision traceability" and "Change audit trail" (ADR-015) | ✅ `ascent-governance` 0.1.0, v0.4.24 ([ADR-028](DECISIONS/ADR-028-auditability-and-the-governance-conductor.md)); "Change audit trail" is closed for acceptance and launch records, and "Decision traceability" stays Partial by ADR-027's limit |
| The governance conductor | Business value | `ascent-governance` (agent `governance-conductor`, skills `governance-review` and `launch-readiness`) reads the ownership registry and the auditability evidence for a go or no-go. Ships when launch readiness is scoped (ADR-015) | ✅ `ascent-governance` 0.1.0, v0.4.24 ([ADR-028](DECISIONS/ADR-028-auditability-and-the-governance-conductor.md)), with a third skill, `review-record` |
| Recommended next names missing plugins | Business value | Each plugin's "Recommended next" line also names an uninstalled plugin whose signals the repository shows, from [OWNERSHIP.md](OWNERSHIP.md#which-plugins-do-i-need) | ✅ v0.4.24: every hand-written skill with a "Recommended next" line, from a generated copy of the signals table ([ADR-028](DECISIONS/ADR-028-auditability-and-the-governance-conductor.md)) |
| Navigational integrity and cross-browser | Business value | `ascent-ux` 0.3.0: broken links, dead ends and lost state across flows, and a cross-browser pass (ADR-014) | ✅ `ascent-ux` 0.3.0, v0.4.15 ([ADR-022](DECISIONS/ADR-022-ux-principles-flow-integrity-and-reliability.md)); Firefox and WebKit trialled in v0.4.20 |
| User acceptance sign-off | Business value | `ascent-delivery` 0.2.0 records who accepted each criterion and when (ADR-014) | ✅ `ascent-delivery` 0.2.0, v0.4.20 ([ADR-024](DECISIONS/ADR-024-acceptance-sign-off-and-delivery-contract-section.md)) |
| Live security testing | Trust and security | `ascent-security` 0.3.0: operator-run checks against a running application (headers, verb tampering, path traversal, unauthenticated writes, request size limits, information disclosure, a prompt-injection canary), ZAP, dalfox and nuclei, an endpoint list in the contract, and the threat model. Claude reads the redacted results (ADR-016) | ✅ `ascent-security` 0.3.0, v0.4.22 ([ADR-026](DECISIONS/ADR-026-live-security-testing-and-threat-model.md)) |

Framework tooling ships between plugins when it is needed: v0.4.10 makes the negative controls faster before `ascent-quality` adds its own ([ADR-017](DECISIONS/ADR-017-faster-negative-controls.md)), v0.4.14 reports a failed repository copy apart, v0.4.16 adds the checked capability map, v0.4.17 puts its figures in the README banner, v0.4.18 scopes CI to what a change can affect ([ADR-023](DECISIONS/ADR-023-ci-runs-what-a-change-can-affect.md)), fixed for macOS's bash 3.2 in v0.4.19, v0.4.25 runs first the test that caught each control last time ([ADR-029](DECISIONS/ADR-029-learned-order-one-baseline-and-gov-l1-severity.md)), and v0.4.26 gives full mode 150 minutes a CI job, the harness group 240, and refuses both of the harness's test-only variables ([ADR-030](DECISIONS/ADR-030-exit-2-usage-errors-and-test-only-variables.md)).

Plugin releases are patch versions of the framework (v0.4.x) and do not need a phase signal. The phases below still do.

---

## Phase 0: Foundation

**Goal:** Establish framework identity, conventions, and architectural decisions. Ship the meta-repository foundation so future phases have a structured place to land.

**Status:** ✅ Complete (May 14, 2026)

**Exit criteria:**

- [x] Repository identity files (README, CLAUDE.md, CHANGELOG, CONTRIBUTING, LICENSE files)
- [x] Framework documentation foundation (PHILOSOPHY, PRINCIPLES, SCOPE, ROADMAP, ARCHITECTURE)
- [x] Framework ADRs 001 through 007 capturing the foundational decisions
- [x] Tooling and CI scaffolding (.github workflows, issue/PR templates, .vscode config)
- [x] No skill code, no template assets, no scripts; those are subsequent phases

**Version on completion:** v0.1.0-alpha

---

## Phase 1: Parent skill skeleton

**Goal:** Ship the parent skill `lloydbriantech-ascent` with role-routing logic and the reference modules each role consumes. The skill won't yet scaffold anything; it can answer questions about ASCENT and route to roles.

**Status:** ✅ Complete (May 15, 2026)

**Exit criteria:**

- [x] `skills/lloydbriantech-ascent/SKILL.md` with frontmatter and role-routing logic
- [x] `skills/lloydbriantech-ascent/references/` populated with reference modules:
  - `role-delivery-lead.md`, `role-architect.md`, `role-ui-ux-designer.md`, `role-developer.md`, `role-data-engineer.md`, `role-ai-engineer.md`, `role-tester.md`, `role-devops.md`, `role-cybersecurity.md`
  - `ASCENT-INVARIANTS.md`, `MAKE-NAMING.md`, `SLUG-CONVENTIONS.md`, `PHASE-PROTOCOL.md`, `ENV-DISCIPLINE.md`, `ADR-TEMPLATE.md`
  - `feature-lifecycle.md`, `observability-contract.md`, `writing-style.md`, `doc-architecture.md`, `audience-mapping.md`, `external-services-integration.md`
- [x] Root `Makefile` and `make/` directory with the SDLC-sectioned help working
- [x] `make qa-skill-frontmatter` validates every SKILL.md
- [x] `make qa-links` validates internal links
- [x] Skill can answer "what role handles X?" correctly for representative prompts
- [x] No scaffolding yet: the skill can talk but not yet write files

**Version on completion:** v0.2.0

---

## Phase 2: Template assets (substantive baseline)

**Goal:** Author the substantive baseline content for every file the architect role emits. After this phase, the architect role's scaffold mode can produce a working project.

**Status:** ✅ Complete (May 16, 2026)

**Exit criteria:**

- [x] `skills/lloydbriantech-ascent/assets/template/` contains:
  - Root files: README.md.tmpl, CLAUDE.md.tmpl, CHANGELOG.md.tmpl, LICENSE files, .gitignore, .dockerignore, .env.example, .claudeignore
  - Makefile + 8 child .mk files (dev, dev-status, test, quality, security, validate, podman, infra, docs)
  - docker-compose family (yml, prod.yml, prod.local.yml, dist.yml, suite.yml)
  - nginx/ skeleton with three config variants
  - backend/ skeleton with working server.js, Dockerfile, package.json, middleware, db setup
  - frontend/ skeleton with working Vite shell
  - 7 always-emitted ADRs + INDEX.md template
  - 9 baseline project-embedded skill SKILL.md scaffolds + INTENT-MAP.md
- [x] Every template file uses slug placeholders consistently
- [x] A test scaffold of a hello-world project using these templates runs `make dev-up` successfully
- [x] No `// TODO` files; every file ships substantive content

**Version on completion:** v0.3.0

---

### v0.3.1: Session resumption protocol

**Status:** ✅ Complete (May 17, 2026)

Adds Principle §15 (session resumption) and the artifacts/protocol that operationalize it. The framework now treats session resumption as a first-class concern: `session-state.md` for transient working state, `working-memory.md` for accumulating decisions, `make session-snapshot` for user-prompted capture, and `session-protocol.md` as the authoritative reference module.

Skill scaffold extensions: `ascent-delivery-status` reads session state; `ascent-feature-intake` writes to working memory. Full skill implementations land in Phase 3.

---

## Phase 3: Project-embedded skills

**Goal:** Author the SKILL.md files for all 14 baseline project-embedded skills and the 14 specialized/conditional ones. Each skill is invocable inside a scaffolded project.

**Status:** ✅ Complete (May 20, 2026)

Note: §15 implementation extends `ascent-delivery-status` (read session state) and `ascent-feature-intake` (write to working memory), covered as part of Phase 3 skill implementation work. The `.claude/commands/` slash-command files are deferred to Phase 4: the scaffolder is responsible for generating them when producing a scaffolded project, since they're project-level artifacts rather than parent-skill artifacts. Phase 3 ships the 28 skills they invoke. See [`PHASE-3-PLAN.md`](PHASE-3-PLAN.md) for the full 28-skill implementation plan across 8 clusters.

**Exit criteria:**

- [x] 14 baseline ascent-* SKILL.md files authored with substantive content
- [x] 14 specialized/conditional ascent-* SKILL.md files authored
- [ ] `.claude/commands/` slash-command files (one per skill), deferred to Phase 4 (scaffolder generates these)
- [x] INTENT-MAP.md populated with all 28 skills, intent classification, cadence guidance
- [x] Each skill's `allowed-tools` is minimal and explicit
- [x] `ascent-skills-doctor` can self-check the skill collection inside a scaffolded project

**Version on completion:** v0.4.0

---

### v0.4.1: Phase 3 retrospective

**Status:** ✅ Complete (May 21, 2026)

Captures the 5 durable lessons from Phase 3 as framework artifacts: cluster-based PR discipline, four architectural patterns, process-leak class detection, behavior verification as Principle §16, and phase-plan discipline. Like v0.3.1, it is a focused patch adding framework discipline between phase releases. See [`CHANGELOG.md`](../../CHANGELOG.md) for delivery record and [`RETROSPECTIVES/PHASE-3.md`](RETROSPECTIVES/PHASE-3.md) for the narrative account.

### v0.4.2: Skill hardening and the first plugin

**Status:** ✅ Complete (October 18, 2026)

Two delivery loops. Loop 1 made the 28 embedded-skill tests portable across macOS and Linux, proved each one can fail with named negative controls, and runs the suite in CI on both platforms ([ADR-008](DECISIONS/ADR-008-portable-skill-tests-and-negative-controls.md)). Loop 2 hardened the three security skills and shipped them as the first plugin, `ascent-security`, generated from the template so there is one source of truth ([ADR-009](DECISIONS/ADR-009-plugins-generated-from-template-skills.md)). A trial run on a real repository found two calibration gaps, fixed before release. See [`CHANGELOG.md`](../../CHANGELOG.md).

### v0.4.3: Security rules, version gate and the delivery-loop plugin

**Status:** ✅ Complete (October 18, 2026)

`ascent-security` 0.1.1 adds two rules surfaced by the trial run: short hardcoded secrets and dynamic code execution. A plugin version gate (`make/plugins.lock`, T10) makes sure installed copies receive every change. `ascent-delivery` 0.1.0 packages the delivery loop with a hook that blocks Claude from git writes and deploys, hardened after an adversarial review and verified on macOS and Linux ([ADR-010](DECISIONS/ADR-010-delivery-loop-plugin-and-operator-boundary-hook.md), Proposed). The plugin roadmap that follows (architecture, ux, ops, quality, session, adr, docs, node-stack) was decided the same day. See [`CHANGELOG.md`](../../CHANGELOG.md).

### v0.4.4: Architecture plugin

**Status:** ✅ Complete (October 24, 2026)

`ascent-architecture` 0.1.0 reviews a repository's architecture against the project contract, `.ascent/contract.yml`, which every plugin will share. It maps the system, checks quality attributes, design principles, deployment and cost, and rates findings strong, moderate or weak. It compares deployment options with dated cost estimates and hands over a static-site blueprint on AWS ([ADR-011](DECISIONS/ADR-011-architecture-plugin-and-project-contract.md)). A read-only trial on a real repository ran five times and drove two calibration rounds before release. Among the fixes: severities only from the table, a pricing path the review skill could not find, and a missed High for secrets in client code. Thirty-two plugin controls pin the result. See [`CHANGELOG.md`](../../CHANGELOG.md).

### v0.4.5: UX plugin

**Status:** ✅ Complete (October 25, 2026)

`ascent-ux` 0.1.0 rates a web UI against the `ux:` section of the project contract, with WCAG 2.2 AA evidence from static checks, exact token contrast in every theme, and a Playwright browser pass that overrides both. It checks the design system and offers five predefined design directions as mocks of the project's own pages, each verified before it is shown ([ADR-012](DECISIONS/ADR-012-ux-plugin-design-directions-and-plugin-dependencies.md)). It is the first ASCENT plugin with dependencies: `design`, `frontend-design` and `playwright` install with it. A read-only trial on two real repositories and a re-trial drove two calibration rounds before release. Among the fixes: single-page-app views read from JS template literals, focus outlines judged per selector, line numbers that stay right after non-ASCII text, and delegated click handlers. Forty-six plugin controls (P62–P117) pin the result. See [`CHANGELOG.md`](../../CHANGELOG.md).

### v0.4.6: Operations plugin

**Status:** ✅ Complete (October 26, 2026)

`ascent-ops` 0.1.0 rates how a system is run, changed and recovered against the `ops:` section of the project contract: secure-by-design IaC configuration (S1–S10), zero-touch scripts and runbooks with pre-flight and post-flight checks (Z1–Z9), and a Maintenance and Operations Manual and a Troubleshooting Manual that a script can prove are current (M1–M8). Health endpoints become `/-/health` and `/-/ready` across the scaffold template ([ADR-013](DECISIONS/ADR-013-ops-plugin-manuals-and-endpoint-names.md)). A read-only trial on three real repositories drove a calibration round before release.


### v0.4.7: Housekeeping

**Status:** ✅ Complete (October 26, 2026)

Patch releases `ascent-architecture` 0.1.2, `ascent-delivery` 0.1.1 and `ascent-ux` 0.1.1, shipped in one pull request with the version bump: a stale "planned" mention, the stacked pull request rule in the delivery runbook template, and `--help` for every script in the repository.

### v0.4.8: Ownership registry and plugin-qualified rule ids

**Status:** ✅ Complete (October 27, 2026)

`docs/framework/OWNERSHIP.md` gives every plugin, component, rule-id family, contract section, domain and review lens one registered owner. Gate check T13 fails the plugin gate when the repository drifts from it ([ADR-015](DECISIONS/ADR-015-ownership-registry-and-gate.md)). Rule ids now name their plugin (`OPS-S3`, `UX-D2`, `ARC-C8`), with no aliases, so anyone who parses report output must update. `ascent-architecture`, `ascent-ops` and `ascent-ux` move to 0.2.0. `ascent-delivery` moves to 0.1.2: it gains an architecture and cost review lens and lists ASCENT reviewers first. [ADR-014](DECISIONS/ADR-014-testing-ownership-and-dependency-scan.md) sets testing ownership across plugins and the release order that follows. The new `ownership` group adds controls P205–P240. An independent review found 15 issues, all fixed before release. See [`CHANGELOG.md`](../../CHANGELOG.md).

### v0.4.9: Dependency checks

**Status:** ✅ Complete (October 27, 2026)

`ascent-security` 0.2.0 adds the hand-written `dependency-check` skill, which makes the plugin hybrid ([ADR-016](DECISIONS/ADR-016-dependency-checks-in-ascent-security.md)). It has ten rules, `SEC-D1` to `SEC-D10`: lockfiles present, tracked and in step with the manifest; pinned versions and engine constraints; no unexpected sources and no denied licences; scanner ignore entries backed by a waiver; and an offline trivy scan of lockfiles and local images. Network scanners run only after the operator agrees to a dry-run plan. The review before release confirmed and fixed 39 findings, and a read-only trial on four real repositories added one more. Controls P241–P357 run in five new groups, and the negative-control CI jobs get 40 minutes. After the merge, controls that survived only some of the time on `main` were traced to SIGPIPE in the gate's T11 and fixed in PR #60, released with v0.4.10. See [`CHANGELOG.md`](../../CHANGELOG.md).

### v0.4.10: Faster negative controls

**Status:** ✅ Complete (October 29, 2026)

`make test-mutants` runs in fast mode by default ([ADR-017](DECISIONS/ADR-017-faster-negative-controls.md), [ADR-018](DECISIONS/ADR-018-fast-negative-control-harness.md)): a control runs only the gate check it names, T11 stops at the first failing behavior test and that test at its first FAIL line, and controls run in parallel. A control that fast mode does not kill reruns on the whole gate, and if the two modes disagree the run fails. Three guards keep the modes in agreement: T11 fails a test that prints a FAIL line and exits 0, a self-test proves each gate section gives the same results alone, and gate check T14 tests fast mode itself. A `harness` group of controls checks the harness's own reports, and CI runs every control in full mode once a week. Before release, all 439 controls got the same verdict from the old harness and the new one. No plugin versions change. Also released: the T11 SIGPIPE fix from PR #60. After the release, four fast CI runs kept every macOS group under 10 minutes and the first full run took 10.3 at most, so PR #63 returned fast runs to the 15-minute timeout, as ADR-017 decision 5 and ADR-018 decision 8 set; full runs keep 40. See [`CHANGELOG.md`](../../CHANGELOG.md).

### v0.4.11: Test strategy

**Status:** ✅ Complete (October 31, 2026)

`ascent-quality` 0.1.0 checks that a repository's tests can catch a broken change ([ADR-014](DECISIONS/ADR-014-testing-ownership-and-dependency-scan.md), [ADR-019](DECISIONS/ADR-019-quality-plugin-rules.md)). It has thirteen rules: `QA-I1`–`I5` for the test types the contract requires, whether CI runs them and which integration boundaries no test reaches; `QA-T1`–`T4` for acceptance criteria and core rules traced to tests; and `QA-H1`–`H4` for focused, unexplained skipped, assertion-less and retried tests. Two static scripts read JS, TS, Python, Go, bats and shell tests and never run one. `ascent-delivery` 0.1.3 uses its reviewer for the Tests lens. Controls P377–P460 run in four new groups. An independent review before release confirmed and fixed 17 findings. A read-only trial on five repositories gave one calibration (a make `test` target stands in for an npm test script) and two confirmed assertion-less tests. Also released: the 15-minute timeout for fast negative-control jobs from PR #63. See [`CHANGELOG.md`](../../CHANGELOG.md).

### v0.4.12: Recovery drills and readiness exercises

**Status:** ✅ Complete (November 1, 2026)

`ascent-ops` 0.3.0 turns recovery from documentation into evidence ([ADR-014](DECISIONS/ADR-014-testing-ownership-and-dependency-scan.md), [ADR-020](DECISIONS/ADR-020-recovery-drills-and-readiness-exercises.md)). The operator runs each restore, failover, alarm, readiness and dry-run drill and commits a Markdown record; the new `recovery-drill` skill and `check-drills.sh` check the records against the contract: `OPS-R1`–`R8` for a runbook per recovery path, a current passing drill within the `rto` and `rpo` targets, clean committed evidence, follow-ups, the manual's restore date and declared failover; `OPS-X1`–`X3` for paging alerts exercised, readiness shown failing and alert runbooks dry-run. Claude never runs a drill and never writes a record. The blueprint carries a real restore drill. Also fixed: `OPS-S8` classified files on their absolute path, so a checkout under a folder named like `dev` hid production env files. See [`CHANGELOG.md`](../../CHANGELOG.md).

### v0.4.13: Load tests and mutation evidence

**Status:** ✅ Complete (November 1, 2026)

`ascent-quality` 0.2.0 checks that the tests would catch a slow release and a broken change ([ADR-014](DECISIONS/ADR-014-testing-ownership-and-dependency-scan.md), [ADR-021](DECISIONS/ADR-021-load-test-alignment-and-mutation-evidence.md)). The new `test-evidence` skill and `check-test-evidence.sh` read k6, Artillery and Locust scripts against the `p95_latency_ms` and `peak_rps` targets that `ascent-architecture` sets (`QA-L1`–`L5`: a load test exists, its p95 threshold is no looser than the target, its rate reaches the peak, it has an error-rate threshold and something runs it), and read Stryker, PIT, gremlins, mutmut and go-mutesting configurations and reports (`QA-M1`–`M4`: a tool, a break threshold at `quality.mutation.min_score`, a CI run, and a current report in the repository at that score). Claude never runs a load test or a mutation tool. Controls P519–P610 run in two new groups. An independent review before release confirmed and fixed 35 findings, among them per-scenario k6 rates and a `git log` that a crafted repository folder could have steered. The read-only trial on five repositories found no load tests or mutation tools, so its only findings are `QA-M1` and, with example targets, `QA-L1`. See [`CHANGELOG.md`](../../CHANGELOG.md).


### v0.4.14: Copy failures in the negative controls

**Status:** ✅ Complete (November 12, 2026)

A full disk on a macOS CI runner broke the repository copy a control runs on: `tar: Write error` landed on the first line of the control's result, where the harness reads its status, and was counted as a surviving control. `make test-mutants` now reports a failed copy as `COPY FAIL`, counted apart from killed and survived, and fails the run with a line to rerun the group; tar's messages and any other stderr go below the result line. Control P611 in the `harness` group proves it, with `MUTANT_FAULT=copy-fail`. See [`CHANGELOG.md`](../../CHANGELOG.md).

### v0.4.15: Functional, reliable, accessible, pleasant

**Status:** ✅ Complete (November 13, 2026)

`ascent-ux` 0.3.0 asks whether users can finish the core flows and whether those flows hold up, not only whether the pages are accessible ([ADR-022](DECISIONS/ADR-022-ux-principles-flow-integrity-and-reliability.md)). Four principles order the report as a ladder (functional, reliable, accessible, pleasant) over seven lenses, two of them new. `check-flow-integrity.sh` checks links, router targets, in-page and ARIA id targets, ways forward and out, the not-found route and build targets (`UX-F1`–`F4`, `F7`); `check-ux-resilience.sh` checks double submits, request failures the user can see, retry, drafts, view state in the URL, the offline notice, optimistic rollback and four observations of pleasantness (`UX-R1`–`R7`, `UX-P1`–`P4`). The new `flow-check` skill runs both with the contract's values, walks each core flow in the browser (`UX-F5`) and repeats it in every engine the operator runs (`UX-F6`). A read-only trial on five real repositories calibrated about 15 false positives at the source, found three defects only the browser sees and confirmed a static one; the contract-driven options were then run on two of them. Controls P612–P790 run in two new groups and in `ascent-ux`; the fast-mode CI job limit is 25 minutes.


### v0.4.16: Capability map

**Status:** ✅ Complete (November 15, 2026)

[CAPABILITY-MAP.md](CAPABILITY-MAP.md) shows what ASCENT can do today: every plugin with its skills, rules and next step, the parent skill and the roadmap, with the headline figures also at the top of the README. The ownership gate checks it (T13.11): every version, skill, agent and hook count, the parent skill's version, the plugin badge and the six headline figures are counted from the repository, so the pages cannot drift. A documentation audit brought the framework docs, GitHub templates and security policy up to date. See [CHANGELOG.md](../../CHANGELOG.md#0416--2026-11-15).


### v0.4.17: Figures in the banner

**Status:** ✅ Complete (November 15, 2026)

The README banner carries the headline figures on one line under the plugin line, which now names all six released plugins, `quality` included. The ownership gate (T13.11) reads both banner files and the image's alt text: the plugin line must name exactly the released plugins, and every figure must match the repository. The README's "At a glance" section is gone; its Now, Next and Later table opens "Status and roadmap". See [CHANGELOG.md](../../CHANGELOG.md#0417--2026-11-15).

### v0.4.18: CI that runs what a change can affect

**Status:** ✅ Complete (November 15, 2026)

A pull request runs the cheap checks (`make qa`, `make test-skills`, the plugin gate) on both platforms, and only the slow checks its changed paths can affect: the behavior tests of the plugins it touches, T13.0 when the ownership checker changes, the harness self-tests when the harness or the gate changes, and the negative controls of the groups it affects plus every control that edits a changed file. Fast-mode baselines run only their controls' checks, T13.0 runs in parallel, and a newer push cancels the older run. Pushes to main and the weekly run still run everything. `make gate-changed` runs the same scope locally ([ADR-023](DECISIONS/ADR-023-ci-runs-what-a-change-can-affect.md)).

### v0.4.19: The CI scope on macOS's bash 3.2

**Status:** ✅ Complete (November 16, 2026)

v0.4.18's scope script put a `case` statement inside `$( )`, which bash 3.2, macOS's `/bin/bash`, cannot parse, so the macOS gate failed on main and on every pull request. The script no longer does, and the scope self-test (T15) fails a case on any shell error.

### v0.4.20: Acceptance sign-off, UX calibrations and a cleaner scaffold

**Status:** ✅ Complete (November 16, 2026)

`ascent-delivery` 0.2.0 adds a person's acceptance to the delivery loop ([ADR-024](DECISIONS/ADR-024-acceptance-sign-off-and-delivery-contract-section.md)). Each change gets an acceptance record: Claude drafts the criteria and their evidence, and only a person fills in who accepted each one and when, after checking it on beta. `check-acceptance.sh` (`DEL-A1`–`A3`) checks the evidence at the definition of done and the whole record before prod, and any failure stops prod. The contract moves to the `delivery:` section of `.ascent/contract.yml`; `.delivery-loop.yml` keeps working, and the hook blocks the deploy commands of both. Runbook steps are labelled [C] (read-only) or [O] (operator). `ascent-ux` 0.3.1 closes the 0.2.0 and 0.3.0 trial candidates, `ascent-architecture` 0.2.1 points operations-only items to `ascent-ops`, and a fresh scaffold passes `OPS-Z3` and `OPS-Z8`.

### v0.4.21: Faster local verification

**Status:** ✅ Complete (November 16, 2026)

Verifying v0.4.20 took two full runs of the negative controls, about 55 minutes each, the second after a fix that could not change a verdict ([ADR-025](DECISIONS/ADR-025-faster-local-verification.md)). Every run now shows which checks and groups took the time, and `TIMES=<file>` writes every control's time. T11 runs first the tests that name the edited path, so a control on a skill stops at its rules test. R13 of `test-ops-rules.sh` is one awk pass, 2 seconds instead of 17, with the same verdicts. `CACHE=<dir>` reuses the kills of single-plugin T11 controls whose inputs have not changed, on local reruns only: CI and the final run before a release never use it.

### v0.4.22: Live security testing and the threat model

**Status:** ✅ Complete (November 17, 2026)

`ascent-security` 0.3.0 adds two hand-written skills ([ADR-026](DECISIONS/ADR-026-live-security-testing-and-threat-model.md)). `security-test` writes the runbook for live checks the operator runs against a local or beta target, and for ZAP, nuclei and dalfox in pinned containers, then rates the committed results with `SEC-L1`–`L10`. `run-live-checks.sh` sends no credential and keeps no response body, refuses production unless the contract allows it, and inside Claude Code refuses anything but loopback; writes and model calls are opt-in. `threat-model` drafts `docs/security/THREAT-MODEL.md` with STRIDE, and `SEC-T1`–`T4` check that every endpoint is an entry point with threats, every threat is mitigated in a named file or accepted under an ADR, and a person reviewed it recently. The agent reads both. Controls P917–P1000 run in two new groups. A read-only trial on three repositories, with a live pass against a local copy of one, led to one calibration.

### v0.4.23: Decision records, session continuity and documentation

**Status:** ✅ Complete (November 18, 2026)

Three hand-written plugins ship together ([ADR-027](DECISIONS/ADR-027-decision-session-and-documentation-plugins.md)). `ascent-adr` 0.1.0 writes ADRs in the format a repository already uses, checks the record (`DEC-S1`–`S8`), comparing accepted ADRs with the version git first accepted, and checks the code against the constraints accepted ADRs declare (`DEC-C1`–`C3`). `ascent-session` 0.1.0 resumes a session from the project's own records with every claim cited, captures state and decisions before closing, writes a handoff, and checks the records (`SES-S1`–`S6`). `ascent-docs` 0.1.0 checks that documents can be found and are kept (`DOC-L1`–`L5`, `DOC-P1`–`P4`), checks what documents name against the repository (`DOC-R1`–`R6`), writes stubs (`make doc-stub`) and walks a newcomer in. `ascent-delivery` 0.2.1 adds the Decisions and Documentation lenses. The framework checks its own ADRs on every gate run (T16), with this repository's first `.ascent/contract.yml`, and the README says what a run costs in tokens.

### v0.4.24: Launch readiness and auditability

**Status:** ✅ Complete (November 20, 2026)

`ascent-governance` 0.1.0 answers one question for one environment at a time, "are we ready to go live here?", with GO, NO-GO or GO WITH CONDITIONS ([ADR-028](DECISIONS/ADR-028-auditability-and-the-governance-conductor.md)). The environments are a ladder in the contract's new `governance` section, each with a floor: scripted checks, which `check-audit.sh` runs fresh through one adapter table, and reviews that need judgement, each with a maximum age and a dated row in a review log that only this plugin writes (`GOV-L1`–`L2`, `GOV-R1`–`R4`). Every waiver in the contract is read in one view, with its ADR and review date (`GOV-W1`–`W4`). The answer is a launch record the script writes, Claude summarises in plain words and only a person signs (`GOV-L3`–`L5`), with the same result as a CI job summary and a one-file HTML page. `ascent-security` 0.4.0 adds `check-env.sh` (`SEC-E1`–`E3`) for the local floor, `ascent-delivery` 0.2.2 checks the launch evidence before prod, and every hand-written skill's "Recommended next" line names the plugins a repository needs and the session lacks. The framework asks its own release question on every gate run (T17). `ascent-node-stack` moves to last.

### v0.4.25: Faster negative controls, and conditions for Medium and Low check failures

**Status:** ✅ Complete (November 20, 2026)

v0.4.24's governance controls were more than half of CI's macOS control time, and its pull request needed the governance groups split to keep each job inside its limit ([ADR-029](DECISIONS/ADR-029-learned-order-one-baseline-and-gov-l1-severity.md)). Fast mode now runs first the test that caught each control last time, from the generated `make/mutant-order.tsv`, which `make mutant-order FROM=<times file>` refreshes after each release's full run. The order cannot change a verdict, only how soon it is known: one governance group's control time fell from 1,197 to 351 seconds. One baseline per group runs the behavior tests, where two did, and the harness self-test scopes the full-mode reruns of its own four by-design survivors. The 14 governance groups and the weekly full-mode run stay as they are. `ascent-governance` 0.2.0 rates a failing check on the floor by its checker's most severe finding: only Medium or Low findings give GO WITH CONDITIONS at every environment, and a High finding, or a checker that stops without finishing, still gives NO-GO.

### v0.4.26: A checker that crashes is a NO-GO, and the harness refuses both of its test-only variables

**Status:** ✅ Complete (November 23, 2026)

Three gaps found during v0.4.25 ([ADR-030](DECISIONS/ADR-030-exit-2-usage-errors-and-test-only-variables.md)). `ascent-governance` 0.2.1 reads a floor checker's exit 2 as a usage error, `GOV-S2` Medium, only when its first line is the checker's own message. awk and bash also exit 2 when they fail, and that is now a checker that stopped without finishing: `GOV-L1` High, NO-GO. A behavior test runs every checker the adapter table names with an unknown option, and with a bad value for each of its options, so a checker added later is held to the rule. The harness refuses `MUTANT_FAULT` from the environment and outside its own group, as it refuses `MUTANT_FULL`. The weekly full-mode run's red macOS jobs on 2 and 16 November were never started by GitHub, and the workflow now says so, with the command that reruns only those jobs. Measured on 2026-11-22 and 23, full mode needs up to about 100 minutes for a group on macOS, and about 147 for the harness group, whose controls each rerun the whole gate, so control jobs get 150 minutes and the harness group 240; a full-mode run on `main` after each tag reports every job's time. The roadmap's current state is set at release, and the release runbook checks it.

### v0.4.32: The deferred minors, and the lessons of v0.4.31 as checks

**Status:** ✅ Complete (December 7, 2026)

The 14 minors deferred from v0.4.29–v0.4.31, each with a test seen failing first, and the lessons of PR #85's first CI run turned into checks ([ADR-036](DECISIONS/ADR-036-ask-for-release-scripts-and-check-anchors-first.md)). `make test-mutants ANCHORS=1` applies every negative control's edit with the platform's own sed and fails on one that changes nothing: about 35 seconds for all of them, on every pull request on Linux and macOS and before each control job. The operator-boundary hook asks, with the reason, before a release-like project script it cannot see into (`npm run deploy`, `hatch run publish`). OPS-S11 fails a reference to a parameter whose default is false. Three security-audit false positives and a missed 303 redirect are fixed. The plugin gate reads every plugin's scripts for process substitutions and `| head`, and the twenty that remained are rewritten.

---

### v0.4.31: The adapters control group, split and scoped

**Status:** ✅ Complete (December 4, 2026)

The macOS full-mode job for `ascent-governance-adapters` hit its 150-minute limit on 2026-11-27 ([ADR-035](DECISIONS/ADR-035-adapter-controls-scoped-to-the-checker-they-break.md)). The group is split into `-adapters-1`, `-2` and `-3`, 20 controls each. The 25 controls that break exactly one checker's adapter name it with `ADAPTS=`, and in fast mode run only that checker's part of `test-adapters.sh`; full-mode reruns stay whole. `make/gate-scope.sh` reads the checker's plugin from a 9th field of the control list, so a pull request that changes `ascent-ux` or `ascent-docs` now runs the adapter controls tied to it. `ascent-governance` 0.3.3; the release workflow takes `softprops/action-gh-release` 3.0.4 (Dependabot PR #83).

---

### v0.4.30: CI reliability and the four v0.4.28 minors

**Status:** ✅ Complete (December 3, 2026)

The decision-drift checker no longer ends early when its output fills a pipe: over 64 KiB of matches used to kill it with SIGPIPE before its summary, and `ascent-adr` 0.1.3 reads its ADR list through a here-string instead of a process substitution, so it no longer depends on `/dev/fd`; whose test now prints the checker's first three stderr lines when it fails, and the plugin gate keeps 400 characters of each failing line. A 300-run reproduction under full CPU load did not reproduce the CI failure before or after the fix, so its CI cause stays unconfirmed. Two tests no longer depend on the date: the adapters test runs once with `TODAY=1999-01-01`, so the control that swaps in the clock's date dies every day, and `check-acceptance.sh` reads `ASCENT_TODAY` (`ascent-delivery` 0.3.3). The four minors deferred from v0.4.28 are fixed: GOV-S1's path test is one function (`ascent-governance` 0.3.2), `redteam.awk`'s `tier_of` no longer shadows `file` (`ascent-security` 0.6.1), and the operator-boundary hook blocks `hatch` and `pdm publish`, `publish` after a runner's own options (`uv --directory x`, `poetry -C x`), and reads `hatch run`'s `+py=3.12` matrix selectors.

---

### v0.4.29: App-security standards, trimmed to cheap deterministic checks

**Status:** ✅ Complete (December 3, 2026)

On 2026-12-02 the operator had ASCENT audited against 20 common app-security standards and approved a trimmed scope ([ADR-034](DECISIONS/ADR-034-app-security-standards-trimmed-to-cheap-deterministic-checks.md)): seven get a check, four are cut down, five become prompts or later work, and none adds a dependency. `ascent-ops` 0.4.0 checks that databases, volumes and file systems are encrypted at rest (`OPS-S11`). `ascent-security` 0.6.0's live checks read every endpoint that requires sign-in without it (`SEC-L11`), check that an https target redirects `http://` (`SEC-L12`), record the flags of the session cookies `GET /` sets (`SEC-L13`), and, with `--allow-login`, send a login burst under `SEC-L8`; security-audit finds credentials in git history and behind a public build prefix, weak password storage, raw HTML sinks and SQL built from strings. The threat model asks about uploads and bots, the Security and privacy lens about mass assignment, validation and trimmed responses, and `deployment-options` prices bot protection. Row-level security waits for `ascent-node-stack`.

---

### v0.4.28: The seven minors deferred from v0.4.27

**Status:** ✅ Complete (November 27, 2026)

The v0.4.27 final review deferred seven minor findings; this release fixes all seven, each with a test seen failing first and negative controls ([ADR-033](DECISIONS/ADR-033-github-mcp-read-tools-and-unsigned-tier-records.md) records the two that change ADR-031). `ascent-ai` 0.1.1 and `ascent-security` 0.5.1 use a tier record only when it has every field and a person signed and dated it, and otherwise use tier 3 and say why (the operator's call of 2026-11-27); `AI-M1` no longer reads model names in trailing comments; red-team waivers are read as words, never as file names. `ascent-delivery` 0.3.1's hook sees through the project runners `uv run`, `uv tool run`, `poetry run`, `pdm run`, `pipenv run` and `hatch run`, and allows a GitHub MCP tool whose name ends in a read verb unless it starts with a write verb (the operator's call). `ascent-governance` 0.3.1 names each orphaned path whole in `GOV-A1` and never passes a tier folder `GOV-S1` rejects. `make/mutant-order.tsv` gains rows for the v0.4.27 controls.

---

### v0.4.27: The AI lifecycle, and an ASCENT code reviewer

**Status:** ✅ Complete (November 25, 2026)

The five actions of the 2026-11-22 AI-lifecycle review, in one release so CI runs once ([ADR-031](DECISIONS/ADR-031-ascent-ai-and-the-ai-lifecycle.md), [ADR-032](DECISIONS/ADR-032-code-reviewer-and-the-code-review-lens.md)). `ascent-ai` 0.1.0 recommends the least autonomy that does the job and checks AI applications by evidence: declarations against the code, eval and retrieval results against targets, and tracing, gateway and spend, several applications per repository. `ascent-governance` 0.3.0 adds the AI risk-tier record a person signs (`GOV-A1`–`A5`), which scales every AI rule, and runs the AI checks once per application. `ascent-security` 0.5.0 adds red-team results (`SEC-R1`–`R3`) and the AI threats (`SEC-T5`). The operator-boundary hook blocks paid compute and GitHub writes through MCP tools. `ascent-delivery` 0.3.0's `code-reviewer` reads a change in seven passes and never posts; the Correctness lens becomes Code review. A read-only trial on real AI repositories and a measured code-reviewer trial came before the release.

---

## Phase 4: Scaffolding scripts

**Goal:** Ship the executable scripts that perform scaffold, enhance, and migrate operations. Until this phase, the skill describes what to do; in this phase, it actually does it.

**Status:** 🔄 Go-signal received December 6, 2026; scoping and ADR drafts await approval

**Exit criteria:**

- [ ] `scripts/scaffold.py` copies template assets, performs slug substitution, writes `.ascent-meta.json`
- [ ] `scripts/bootstrap.py` runs after `gh repo create --template` to personalize the starter
- [ ] `scripts/enhance.py` makes additive changes for existing ASCENT projects
- [ ] `scripts/migrate.py` brings non-ASCENT projects to ASCENT
- [ ] All three modes are non-destructive (modify-not-overwrite invariant)
- [ ] Dry-run mode (`--dry-run`) shows planned changes without writing
- [ ] Three test scaffold operations succeed (one per mode) on representative inputs

**Version on completion:** v0.5.0

---

## Phase 5: Test harness

**Goal:** Build the eval scenario suite that proves the skill produces working projects. After this phase, regressions in skill behavior fail in CI.

**Status:** ⏸️ Awaiting Phase 4 completion

**Exit criteria:**

- [ ] `tests/scenarios/scaffold-basic.md` evals a basic scaffold operation and verifies ~30 assertions
- [ ] `tests/scenarios/enhance-add-endpoint.md` evals adding an endpoint to a scaffolded project
- [ ] `tests/scenarios/migrate-from-bare.md` evals migrating a non-ASCENT project
- [ ] `make test` runs all scenarios via Claude with the skill installed
- [ ] CI workflow `.github/workflows/eval-scenarios.yml` runs the test harness on every PR
- [ ] Variance analysis identifies flaky assertions; flakes either fixed or marked

**Version on completion:** v0.6.0

---

## Phase 6: Starter repo generation

**Goal:** Generate the paired `lloydbriantech-ascent-starter` repository from the skill via CI. Users can `gh repo create --template` for a 5-second working project.

**Status:** ⏸️ Awaiting Phase 5 completion

**Exit criteria:**

- [ ] `tools/build-starter.sh` produces a complete starter repo from the skill's assets
- [ ] The starter repo's `ascent-starter` slug is replaceable via the bootstrap script
- [ ] CI workflow `.github/workflows/release.yml` force-pushes the generated starter to `lloydbrian/lloydbriantech-ascent-starter` on every framework tag
- [ ] The starter repo is marked as a "Template repository" on GitHub
- [ ] `gh repo create --template lloydbrian/lloydbriantech-ascent-starter` produces a working project after running bootstrap

**Version on completion:** v0.7.0

---

## Phase 7: First production project

**Goal:** Use ASCENT to scaffold and ship a real project to production. This is the framework's first real-world validation. The project's success or failure determines whether v1.0 is warranted.

**Status:** ⏸️ Awaiting Phase 6 completion

**Exit criteria:**

- [ ] A real project (to be decided; likely lawn-care-app, family tooling, or NHPTC platform) scaffolded from ASCENT
- [ ] The project completes its own first phase gate per ASCENT phase-delivery protocol
- [ ] The project ships to production (ECS Fargate or local Podman deployment, depending on scope)
- [ ] At least one bug, gap, or rough edge in ASCENT identified and patched as a result of real use
- [ ] A `case-study.md` writeup of the experience added to `docs/framework/`

**Version on completion:** v1.0.0

This is the version that exits alpha. After v1.0, semver protections apply: breaking changes come only with major version bumps.

---

## Post-v1.0 ideas (not committed)

Things the author has considered but is not committing to:

- A `lloydbriantech-ascent-python` variant for Python-backend projects (FastAPI + SQLite + React)
- A `lloydbriantech-ascent-mobile` variant for React Native projects (unclear if ASCENT's invariants port cleanly)
- An IDE extension that surfaces `ascent-*` skills as commands and shows phase status in the status bar
- A web-based starter that runs the bootstrap interactively
- Multi-region deployment patterns
- Service-mesh integration patterns

These are speculation. The roadmap from v1.0 onward will be driven by real needs from real projects, not by hypothetical features.

---

## What happens at each phase gate

The phase-delivery protocol applies here too:

1. The owner verifies all exit criteria for the current phase
2. The owner updates `CHANGELOG.md` with the phase summary
3. The owner tags the release (`git tag v0.N.0 && git push origin v0.N.0`)
4. The release workflow creates the GitHub release with the CHANGELOG entry
5. The owner waits for explicit signal: **"Proceed with Phase N+1"**
6. Phase status updates in `CLAUDE.md` and this ROADMAP.md
7. Phase N+1 begins

Skipping a phase is not allowed. The dependency chain is explicit because the framework's quality depends on the earlier phases being solid before later phases build on them.

---

*This roadmap will be updated as phases complete. The latest version always reflects the current plan, not the original one. Phases can be revised, but only via the explicit phase-transition protocol.*
