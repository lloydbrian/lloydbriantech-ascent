<h1>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/ascent-banner-dark.svg">
  <img alt="ASCENT: disciplined delivery for Claude Code, from first commit to long after launch. Plugins: security, delivery, architecture, ux, ops, quality, adr, session, docs, governance and ai. 11 plugins, 55 components, 28 project skills, 81 test suites, 2440 negative controls, 36 ADRs." src="docs/assets/ascent-banner-light.svg" width="100%">
</picture>
</h1>

<p align="center">
  <a href="https://github.com/lloydbrian/lloydbriantech-ascent/actions/workflows/validate-skills.yml"><img alt="CI status (validate-skills workflow)" src="https://github.com/lloydbrian/lloydbriantech-ascent/actions/workflows/validate-skills.yml/badge.svg"></a>
  <a href="https://github.com/lloydbrian/lloydbriantech-ascent/releases"><img alt="Latest release" src="https://img.shields.io/github/v/release/lloydbrian/lloydbriantech-ascent?sort=semver&label=release"></a>
  <a href="#plugins-for-any-repository"><img alt="Plugins: 11" src="https://img.shields.io/badge/plugins-11-0b6e4f"></a>
  <a href="LICENSE"><img alt="License: MIT OR Apache-2.0" src="https://img.shields.io/badge/license-MIT%20OR%20Apache--2.0-blue"></a>
</p>

<p align="center">
  <a href="docs/framework/CAPABILITY-MAP.md">Capability map</a> ·
  <a href="#plugins-for-any-repository">Plugins</a> ·
  <a href="#quick-start">Quick start</a> ·
  <a href="#how-it-works">How it works</a> ·
  <a href="#scaffold-a-new-project">Scaffold</a> ·
  <a href="#status-and-roadmap">Roadmap</a> ·
  <a href="#documentation">Docs</a>
</p>

ASCENT is an opinionated engineering framework for [Claude Code](https://claude.com/claude-code). It turns the habits that keep software healthy for years into checks Claude can run: architecture against measurable targets, accessibility with WCAG evidence, operations that someone else can run, security baselines, and a delivery loop where Claude builds and verifies while you own every commit and deploy.

> [!TIP]
> **New in v0.4.32:** Claude now asks before running a project script that could publish or deploy, and the security checks raise fewer false alarms. [What changed](#recent-releases)

You can use it in two ways:

| Aspect | **Plugins** | **Parent skill** |
|---|---|---|
| For | Any repository, ASCENT or not | Starting, enhancing or migrating a project |
| You get | Review plugins, read-only by default, the delivery loop, and a launch-readiness check | A scaffolded project with 28 embedded `ascent-*` skills |
| Install | Two commands in Claude Code | `make install` from this repository |

## Why ASCENT

Most frameworks stop at the scaffold. ASCENT is for **what comes after**: the years in production when decisions turn into lore, documentation drifts from the code, and quality slips under fatigue, handoffs and deadlines. ASCENT turns those patterns into checks against your own targets, each finding tied to a file and line and rated from a fixed severity table. Every check serves one of four outcomes:

| Pillar | What the checks cover |
|---|---|
| **Business value** | Flows that work, quality attributes against measurable targets, tests that cover what matters, a delivery loop that ships |
| **Compliance** | WCAG 2.2 AA evidence, a dated accessibility law map, ADRs for every decision and waiver, waivers with review dates, dated review records and launch records a person signs, operations that pass an audit |
| **Trust and security** | Secrets, credentials, hardened containers, supply chain and vulnerability scans, and a hard line: Claude never commits or deploys |
| **Resilience** | Runbooks someone else can run, restore and failover proven by drill records, load tests held to latency and throughput targets |

[PILLARS.md](docs/framework/PILLARS.md) maps each quality attribute to the plugin or skill that checks it, the evidence it produces and the gaps that remain. The framework is built with its own rules: an ADR for every decision, phase-gated delivery and a gate of negative controls. [PHILOSOPHY.md](docs/framework/PHILOSOPHY.md) has the full rationale.

## Plugins for any repository

#### 🧭 Plan and decide

| Plugin | Version | Pillars | Ask Claude | What it does |
|---|---|---|---|---|
| [`ascent-architecture`](plugins/ascent-architecture/README.md) | 0.2.4 | Business value, resilience | "is this production-ready?" | Checks the design against your targets for speed, reliability and cost, and compares ways to deploy it with dated cost estimates |
| [`ascent-adr`](plugins/ascent-adr/README.md) | 0.1.4 | Compliance, business value | "do our ADRs conform?", "write an ADR for this" | Writes decision records in your repository's own format and checks that the code still follows them |
| [`ascent-ai`](plugins/ascent-ai/README.md) | 0.1.2 | Business value, trust and security, resilience | "should this be an agent?", "do our evals prove it works?", "what does it cost per task?" | Helps design AI features with the least autonomy that works, and proves with evidence that they behave, stay safe and stay within budget |

#### 🛠️ Build and ship

| Plugin | Version | Pillars | Ask Claude | What it does |
|---|---|---|---|---|
| [`ascent-delivery`](plugins/ascent-delivery/README.md) | 0.3.4 | Business value, trust and security, resilience | "ship this change" | Takes a change from decision to production (build, test, independent review, a person's sign-off) and writes the runbook you run. Claude never commits or deploys |
| [`ascent-quality`](plugins/ascent-quality/README.md) | 0.2.2 | Business value, resilience | "are we testing the right things?" | Checks that the tests cover what matters and run in CI, including load tests against your speed targets |

#### 🛡️ Check and harden

| Plugin | Version | Pillars | Ask Claude | What it does |
|---|---|---|---|---|
| [`ascent-security`](plugins/ascent-security/README.md) | 0.6.2 | Trust and security, compliance | "any secrets committed?", "are our dependencies safe?", "is our beta hardened?" | Finds leaked secrets, unsafe settings and vulnerable dependencies, maps the threats to your system, and tests a running app's defences |
| [`ascent-ux`](plugins/ascent-ux/README.md) | 0.3.3 | Compliance, business value | "is this UI accessible?", "do our flows work and keep the user's work?" | Checks that people can finish every core flow, in every browser, without losing their work, and proves accessibility (WCAG 2.2 AA) with evidence |

#### 🚀 Launch

| Plugin | Version | Pillars | Ask Claude | What it does |
|---|---|---|---|---|
| [`ascent-governance`](plugins/ascent-governance/README.md) | 0.3.4 | Business value, compliance | "are we ready for prod?", "which reviews are due?", "draft the launch record" | Answers "are we ready to go live here?" with GO, NO-GO or GO WITH CONDITIONS, citing every reason, in a record a person signs |

#### ⚙️ Run and keep it running

| Plugin | Version | Pillars | Ask Claude | What it does |
|---|---|---|---|---|
| [`ascent-ops`](plugins/ascent-ops/README.md) | 0.4.1 | Resilience, compliance, trust and security | "is this operable?", "can we restore?" | Checks that someone else could run, fix and restore the service: secure infrastructure settings, scripts, runbooks, manuals and recovery drills |
| [`ascent-docs`](plugins/ascent-docs/README.md) | 0.1.3 | Business value, compliance | "are our docs current?", "do the docs still match the code?", "onboard me" | Keeps documentation findable and true to the code, and walks new people through the project |
| [`ascent-session`](plugins/ascent-session/README.md) | 0.1.1 | Business value, resilience | "where did we leave off?", "capture the session", "write a handoff" | Picks up where the last session left off, from the project's own records, and hands work over cleanly |

Every review plugin but `ascent-session` has a read-only reviewer agent for delivery-loop reviews and second opinions. Not sure which to install? [Which plugins do I need?](docs/framework/OWNERSHIP.md#which-plugins-do-i-need) maps what your repository contains to the plugin that checks it. Each plugin works on its own, and one you have not installed leaves its review unmeasured, never blocked.

Every finding carries a plugin-qualified rule id, such as `OPS-S3` or `UX-D2`, so you can always tell which plugin raised it.

### What a run costs

Rough context-token ranges, so you know what to expect. They are estimated from file sizes (characters ÷ 4 for prose, ÷ 3.2 for code and tables, so expect ±25%), from script output measured on the test fixtures, and from modelled file reads. "Small" means about 30 source files and one core flow; "medium" means about 300 files, three flows and two browser engines. Your numbers depend mostly on how many files a review opens and on the browser pass.

| | Small repo | Medium repo |
|---|---|---|
| **Installed, every session** (skill and agent descriptions) | all ten plugins ≈ 6.2K; a scaffolded project's 28 skills ≈ 2.5K, plus its CLAUDE.md ≈ 1K | same |
| A focused check (`test-check`, `runbook-check`, `env-audit`, `doc-drift` …) | 5–9K | 10–23K |
| An entry review (`architecture-review`, `ops-review`, `quality-review`, `security-audit`, `dependency-check`, `adr-check`, `docs-review`) | 9–17K | 16–37K |
| Session records (`session-resume`, `session-capture`, `handoff`) | 3–6K | 5–12K |
| A launch-readiness check with every review current (`launch-readiness`, `governance-review`) | 6–10K | 8–14K |
| A UI review with the Playwright browser pass (`ux-review`, `flow-check`, `accessibility-audit`) | 27–52K | 110–190K (up to ~250K) |
| `design-directions` (six mocks, screenshots, a gallery) | 60–80K | 100–170K |
| `delivery-loop`, on top of the change itself | 16–25K | 25–40K |
| A reviewer agent (`*-reviewer`, `security-auditor`, `finding-verifier`) | 1–2.5K returned to you; it works in its own context | same |
| Parent skill `lloydbriantech-ascent` | 8–9K for a conventions question | ~20K for a multi-role feature |

The scripts print one line per rule or finding, usually under 1K tokens. A launch-readiness check runs the other plugins' scripts, which cost no tokens, and reads their one-line results; each review that is due adds that review's own cost, and `check-audit.sh` in CI costs none. The browser pass is the costly part: every page snapshot is 1–8K and every screenshot about 1K. To keep a UI review cheap, list fewer core flows and engines in the contract, or ask for the static checks only. Prefer the `*-reviewer` agents when you only need the verdict, since their reading stays out of your session. The descriptions are kept in full on purpose: they are what tells Claude, and you, when each skill applies (ADR-027).


## Quick start

**Start here.** Pick the line that sounds like you, install that plugin, and ask Claude the question.

| If you… | Install | Then ask Claude |
|---|---|---|
| Lead a team or own the architecture | `ascent-architecture` | "is this production-ready?" |
| Write and ship the code | `ascent-delivery` | "ship this change" |
| Approve launches | `ascent-governance` | "are we ready for prod?" |
| Build AI features | `ascent-ai` | "should this be an agent?" |
| Keep the service running | `ascent-ops` | "can we restore?" |

In Claude Code (CLI, VS Code extension or desktop app):

```
/plugin marketplace add lloydbrian/lloydbriantech-ascent
/plugin install ascent-architecture@lloydbriantech-ascent
```

Install any of the eleven the same way. Then ask in plain language, for example "review the architecture" or "is this operable?". Start with the reviews; add `ascent-delivery` when you want Claude to take changes from decision to a runbook you run.

> [!NOTE]
> While `ascent-delivery` is enabled, its hook blocks Claude from committing, pushing, tagging, merging and deploying in every session. That is the point: you run those steps from the runbook Claude writes.

## How it works

```mermaid
flowchart LR
    accTitle: How ASCENT works
    accDescr: The review plugins read your repository and the targets in your contract, and pass findings with file and line to the delivery loop. The finding verifier checks them, and the loop hands you fixes and a runbook. You commit, merge and deploy.
    SRC["Your repository<br/>code · IaC · UI · scripts"] --> R
    C[".ascent/contract.yml<br/>your targets"] --> R
    R["Review plugins<br/>architecture · ux · ops · quality · security"] -->|"findings with file:line"| D["Delivery loop<br/>build · test · gate · review"]
    D --> V["Finding verifier"]
    V -->|"fixes and a runbook"| O(["You, the operator"])
    O -->|"commit · merge · deploy"| SRC
```

In words: the review plugins read your repository against the targets in your contract and report findings with `file:line`. The delivery loop fixes what the finding verifier confirms and writes a runbook. You run the commits, merges and deploys.

<details>
<summary><strong>For contributors: the four patterns the plugins follow</strong></summary>

The plugins follow four patterns proven in the embedded skills ([patterns.md](skills/lloydbriantech-ascent/references/patterns.md)):

| Pattern | What it means | Example |
|---|---|---|
| Sibling | Skills that check overlapping areas read the same sources and never invoke each other | `env-audit` and `security-audit` |
| Hybrid aggregator | An entry-point review runs light surface checks and recommends a deeper skill only where one flags a concern | `ops-review` → `iac-config-check` |
| Detect, don't ask | A skill proposes its configuration from what the repository declares, then asks once to confirm | the contract proposal in the architecture, ux and ops reviews |
| Enumerate / summarize | One skill lists findings; a sibling rates the overall stance | `security-audit` and `sec-posture` |

A fifth, **conductor**, is a candidate with two uses: the delivery loop orchestrates reviewers and the verifier, and `ascent-governance` runs the other plugins' checkers and reads their review records, without doing their work.

</details>

## Scaffold a new project

The parent skill, `lloydbriantech-ascent`, starts new projects, enhances ASCENT projects and migrates others. It routes each request to one of nine engineering roles (delivery lead, architect, UI/UX designer, developer, data engineer, AI engineer, tester, devops, cybersecurity) and one of three modes (scaffold, enhance, migrate).

```bash
gh repo clone lloydbrian/lloydbriantech-ascent ~/Developer/repositories/lloydbriantech-ascent
cd ~/Developer/repositories/lloydbriantech-ascent
make install        # symlinks the skill into ~/.claude/skills/
```

Then, in an empty directory in Claude Code: *"Use lloydbriantech-ascent to scaffold this as my-new-project."* Claude asks a short set of questions and builds the project from the template, with slugs derived from the one name you give it.

```
my-new-project/
├── .ascent-meta.json              # project identity and phase
├── .claude/skills/ascent-*/       # 28 project-embedded skills
├── backend/                       # Express + SQLite (WAL), containerized
├── frontend/                      # React + Vite, containerized
├── docker-compose*.yml            # dev, prod and distribution stacks
├── nginx/                         # reverse proxy with security headers
├── Makefile + make/*.mk           # SDLC-sectioned operator vocabulary
├── docs/architecture/decisions/   # starter ADRs and an index
└── docs/delivery/                 # session state and working memory
```

`make dev-up` starts the stack; the API answers on `/-/health` and `/-/ready`.

> [!IMPORTANT]
> Scaffolding today is guided: Claude writes the project from the template. Scripts that build, update and convert projects the same way every time are in progress (Phase 4), and a one-click GitHub template repository follows (Phase 6). See the [roadmap](docs/framework/ROADMAP.md).

<details>
<summary><strong>The 16 principles every ASCENT project holds</strong></summary>

| # | Principle | What it enforces |
|---|---|---|
| §1 | Containerization-first | The dev environment is the container; `make dev-up` from a bare host |
| §2 | Make as operator vocabulary | One `make` target per operation, the same name in dev, CI and runbooks |
| §3 | SDLC-sectioned help | `make help` groups targets by lifecycle stage |
| §4 | Stub-first naming | Future targets ship under their final name from the start |
| §5 | `.env` discipline | `.env` never committed; `.env.example` with empty defaults only |
| §6 | Strict backend layering | routes → controllers → services → storage; only storage writes |
| §7 | ADR discipline | Every constraining decision gets an ADR |
| §8 | Phase-gated delivery | Numbered phases, exit criteria, an explicit go-signal |
| §9 | Label-based scoping | Every container, volume and network carries the project label |
| §10 | Engine compatibility | Podman or Docker, detected; no hard-coded runtime |
| §11 | Context-aware execution | Skills adapt to the current phase and project state |
| §12 | Graceful shutdown | SIGTERM with a configurable grace period |
| §13 | Dev-status family | `make dev-status` reports containers, database and endpoints |
| §14 | Persona-segmented docs | Every doc names its reader; three clicks to anything |
| §15 | Session resumption | Working state and decisions survive across sessions |
| §16 | Behavior verification | Tests prove behavior, not that documentation mentions it |

Full text and rationale: [PRINCIPLES.md](docs/framework/PRINCIPLES.md).

</details>

<details>
<summary><strong>The 28 project-embedded skills</strong></summary>

**Baseline (always scaffolded):** `ascent-self-audit` · `ascent-layering-check` · `ascent-env-audit` · `ascent-observability-check` · `ascent-delivery-status` · `ascent-feature-intake` · `ascent-standup` · `ascent-adr-write` · `ascent-doc-stub` · `ascent-make-target` · `ascent-reflect` · `ascent-handoff` · `ascent-onboard` · `ascent-health`

**Specialized and conditional:** `ascent-data-health` · `ascent-doc-sweep` · `ascent-dependency-health` · `ascent-adr-conformance` · `ascent-skills-doctor` · `ascent-qa` · `ascent-release-readiness` · `ascent-security-audit` · `ascent-sec-posture` · `ascent-cost-posture` · `ascent-vitality` · `ascent-ai-evals` · `ascent-design-system-audit` · `ascent-persona-coverage`

Each has a behavior test that runs on macOS and Linux (`make test-skills`); negative controls in `make/mutants.tsv` prove 13 of those tests can fail, and the rest are on the list. The security skills also ship as the `ascent-security` plugin, generated from the same source ([ADR-009](docs/framework/DECISIONS/ADR-009-plugins-generated-from-template-skills.md)).

</details>

## Built to be trusted

Every plugin makes the same promises:

- **Read-only by default.** Reviews never edit your files. Skills that write, such as `ops-manuals` or `design-directions`, write only the files they name and never commit.
- **Evidence or it is not a finding.** Every finding cites `path/to/file:line`, or the paths searched when something is absent, plus a failure scenario and a fix.
- **Ratings from a table.** Each review plugin rates findings only from its fixed severity table, so the same problem always gets the same rating.
- **Your targets, not an ideal.** The project contract, `.ascent/contract.yml`, holds your measurable targets: speed, availability, accessibility level, test coverage, what each launch needs. With no contract, the plugins propose one from what the repository declares and rate against enterprise defaults until you confirm it.
- **You own every write.** Claude never commits, pushes, tags, merges or deploys. It writes a numbered runbook and you run it; `ascent-delivery`'s hook enforces this.
- **No personal data.** Secret values, account ids and contact details never appear in a report.

Before release, every plugin clears the same bar:

1. Hardened source, with severity tables pinned by the plugin gate (`make test-plugins`).
2. Behavior tests for every script and rule (Principle §16), run on macOS and Linux; scripts also run under the stock macOS `/bin/bash` 3.2.
3. Negative controls (`make test-mutants`): every rule is broken on purpose, and a named test must fail.
4. A version bump for any change, enforced by `make/plugins.lock`, so installed copies always update.
5. A read-only trial on real repositories, with calibration rounds until the findings hold up.
6. A release record: CHANGELOG entry, ADR and tag.

## Status and roadmap

**Where ASCENT is.** ASCENT is pre-1.0. All eleven plugins are released and work in any repository today. The project template is complete, and Claude builds new projects from it in a guided conversation. Next come scripts that build projects the same way every time, then automated proof that they work.

| | What | Status |
|---|---|---|
| **Now** | v0.4.32: Claude asks before running a project script that could publish or deploy, security checks raise fewer false alarms, and a missed database-encryption setting is now caught | ✅ Released |
| **Next** | Phase 4 (v0.5.0): scripts that create, update and convert projects the same way every time, show every change before making it, and never overwrite your files. Phase 5 (v0.6.0): automated tests that prove those projects work | 🔄 In progress |
| **Later** | A Node.js stack plugin, a ready-to-use GitHub template repository, and the first production project built with ASCENT (v1.0) | 🗓️ Planned |

✅ released · 🔄 in progress · 🗓️ planned

### Recent releases

What each release changed for people using ASCENT. The technical detail of every release is in the [CHANGELOG](CHANGELOG.md).

| Release | Date | What changed for you |
|---|---|---|
| v0.4.32 | Dec 7, 2026 | Claude asks before running a project script that could publish or deploy. Security checks raise fewer false alarms, and a database left unencrypted by a template setting is now caught |
| v0.4.31 | Dec 4, 2026 | Behind the scenes: the framework's own test runs check only what a change can affect, so they finish within their time limits |
| v0.4.30 | Dec 3, 2026 | More dependable checks: the decision-record check no longer stops early on large repositories, and two tests no longer fail on particular dates |
| v0.4.29 | Dec 3, 2026 | An audit against 20 common app-security standards, and checks for the seven a script can decide cheaply, such as data left unencrypted at rest, pages that need sign-in, HTTPS redirects, cookie settings and weak password storage |
| v0.4.28 | Nov 27, 2026 | Seven small fixes from the AI release, including a safe default when no one has signed an AI application's risk level |
| v0.4.27 | Nov 25, 2026 | AI applications: a new plugin helps design them with the least autonomy that works and proves they behave, a code reviewer joins the delivery loop, and Claude can no longer start paid compute |
| v0.4.26 | Nov 23, 2026 | A check that crashes now blocks a launch instead of letting it through |
| v0.4.25 | Nov 20, 2026 | Fairer launch answers: minor findings give "go with conditions" instead of a hard no. The framework's own tests run faster |
| v0.4.24 | Nov 20, 2026 | Launch readiness: "are we ready to go live here?" answered GO, NO-GO or GO WITH CONDITIONS, every reason cited, in a launch record only a person signs |
| v0.4.23 | Nov 18, 2026 | Three plugins: decision records kept complete and true to the code, sessions that pick up where the last one stopped, and documentation kept findable and current |
| v0.1–v0.4.22 | May–Nov 2026 | The foundation, the project template with 28 built-in skills, and the first six plugins: security (with live security tests), delivery, architecture, accessibility and UX, operations, and testing quality |

The full plan, with each phase's exit criteria, is in [ROADMAP.md](docs/framework/ROADMAP.md). Every plugin, skill, rule family and next step is in **[the capability map](docs/framework/CAPABILITY-MAP.md)**.

## Documentation

| If you want to… | Read |
|---|---|
| Understand why ASCENT exists | [PHILOSOPHY.md](docs/framework/PHILOSOPHY.md) |
| See the invariants every project holds | [PRINCIPLES.md](docs/framework/PRINCIPLES.md) |
| Check whether ASCENT fits your project | [SCOPE.md](docs/framework/SCOPE.md) |
| See which quality attributes each plugin checks, by pillar | [PILLARS.md](docs/framework/PILLARS.md) |
| Learn how the framework and plugins are built | [ARCHITECTURE.md](docs/framework/ARCHITECTURE.md) |
| Read the decisions and their trade-offs | [DECISIONS/INDEX.md](docs/framework/DECISIONS/INDEX.md) |
| See everything ASCENT can do today, and what is next | [CAPABILITY-MAP.md](docs/framework/CAPABILITY-MAP.md) |
| Follow the roadmap and its exit criteria | [ROADMAP.md](docs/framework/ROADMAP.md) |
| Contribute a fix, a skill or a plugin | [CONTRIBUTING.md](CONTRIBUTING.md) |
| See what changed | [CHANGELOG.md](CHANGELOG.md) |

Documentation is organized by reader; the persona map is in [audience-mapping.md](skills/lloydbriantech-ascent/references/audience-mapping.md).

## Contributing

Issues and proposals are welcome: [report a bug](https://github.com/lloydbrian/lloydbriantech-ascent/issues/new?template=skill-bug.md) in a plugin or skill, [propose a plugin](https://github.com/lloydbrian/lloydbriantech-ascent/issues/new?template=plugin-proposal.md) or [propose a skill](https://github.com/lloydbrian/lloydbriantech-ascent/issues/new?template=new-skill-proposal.md). [CONTRIBUTING.md](CONTRIBUTING.md) explains the contribution bar, including what a plugin needs before it ships. ASCENT is maintained by `lloydbriantech`.

## Support

ASCENT is free and open source. If it saves you time, support is appreciated and never expected: ☕ [buymeacoffee.com/lloydbriantech](https://buymeacoffee.com/lloydbriantech)

## License

Dual-licensed under [MIT](LICENSE-MIT) or [Apache 2.0](LICENSE-APACHE), at your option ([ADR-006](docs/framework/DECISIONS/ADR-006-dual-licensing.md)). Unless you state otherwise, any contribution you submit is dual-licensed the same way, with no additional terms.
