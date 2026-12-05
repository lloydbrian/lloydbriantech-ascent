# ADR-035: Adapter controls scoped to the checker they break

**Status:** Accepted
**Date:** 2026-12-02 (America/New_York)
**Decider:** lloydbriantech

**Amends:** [ADR-023](ADR-023-ci-runs-what-a-change-can-affect.md) (the path rules). Keeps [ADR-029](ADR-029-learned-order-one-baseline-and-gov-l1-severity.md) decision 4.

## Context

- **The time limit.** The macOS job for the `ascent-governance-adapters` control group hit its 150-minute limit in the full-mode run 45941248407 on 2026-11-27. In the scheduled run of 2026-11-30 it took 71 minutes. [ADR-022](ADR-022-ux-principles-flow-integrity-and-reliability.md) decision 10 says a group that runs too long is split, not given more time.
- **The operator's request (2026-11-27, confirmed 2026-12-02).** The job should "adapt and run only what's necessary based on what skill was executed", in two ways:
  - each control runs only what its checker needs;
  - a pull request runs only the adapter controls of the plugins it changed.
- **What a survey of the adapters group found:**
  - only 17 of its controls belong to one checker: 14 rows of the adapters table and 3 lines in other plugins' checkers. The others change shared code (`adapt.awk`, `check-audit.sh`).
  - 8 more controls in `ascent-governance-ai-2` and `-ai-3` break one AI checker's adapter row.
  - today a change under `plugins/ascent-ux/` runs none of the adapter controls tied to `ascent-ux`. Only the controls on the changed file itself run.

## Decision

1. **Split the group.** `ascent-governance-adapters` becomes `-adapters-1`, `-2` and `-3`, 20 controls each, at one-line boundaries.
2. **A control may name its checker.** The prefix `ADAPTS=<plugin>/<checker>` marks the 25 controls that break exactly one checker's adapter: 17 in the adapters groups and 8 in `-ai-2` and `-ai-3`.
   - The harness refuses an `ADAPTS` that names no checker in `plugins/ascent-governance/scripts/lib/adapters.tsv`, and refuses `ADAPTS` set in the environment. Both exit 2 before any control runs. An unknown checker would fail the test and read as a kill; a value from the environment would narrow every control.
3. **In fast mode, such a control runs only its checker's part of `test-adapters.sh`** (`ASCENT_ADAPTER_ONLY`).
   - Running fewer tests can only make a control harder to kill, so no survivor is hidden.
   - The fast baseline also runs `test-adapters.sh` narrowed to each checker the run's tied controls name, on the unmodified copy. A check that fails only when narrowed is then a failed baseline, never a kill.
   - Full-mode reruns stay whole, as ADR-029 decision 4 requires. The harness always passes `ASCENT_ADAPTER_ONLY` itself, empty outside a tagged fast run, and `make/test-plugins.sh` refuses it outside fast mode (exit 2), so a value in the caller's environment never narrows a gate.
4. **A change under `plugins/<p>/` or `tests/plugins/<p>/` also selects the controls whose `ADAPTS` plugin is `<p>`.** This amends ADR-023's rule for plugin paths.
   - The selected controls run in the `selected` job.
   - A change under `plugins/ascent-governance/` still runs every adapters group whole, as groups of that plugin, because its shared code can break any adapter.
5. **The manifest gains a 9th column,** the `ADAPTS` plugin or `-`. `test-gate-scope.sh` checks it, and checks what the real tags select for a change to `ascent-ux`, `ascent-docs`, `ascent-delivery` and `ascent-ai`.

## Alternatives considered

- **More time for the job.** Rejected by ADR-022 decision 10.
- **Narrow full-mode reruns as well.** Rejected:
  - ADR-029 decision 4 keeps the full rerun whole, so that a survivor is judged by the whole gate;
  - narrowing it is reserved to the harness group.
- **Infer the checker from the control's name.** Rejected: the names are not uniform. P1333 and P1706 are named `adapt-checker-*` but concern `ascent-docs`.
- **Assign the shared-code controls to checkers by hand.** Rejected: a shared-code change can break any adapter, so a hand-picked checker would wrongly narrow what can kill them.

## Consequences

- **Time.** Measured on the operator's Mac, each adapters group takes 333–364 seconds in fast mode, against 794 for the old group whole. Full mode is 20 controls a job instead of 60.
- **More coverage.** A pull request that changes one plugin now runs the adapter controls tied to it, which it did not before.
- **One more piece of scope logic to keep tested.** The `ADAPTS` column and its gate-scope rule carry their own tests and controls: P2291–P2298.

## Cost implications

- **A missing tag isn't caught.** A control tied to a checker but left without `ADAPTS` simply runs the whole test: slower, never wrong. Nothing checks that every tied control is tagged.
- **Three jobs pay three baselines.** The three groups together take more machine time than the one group did, in exchange for each fitting its limit. Each fast baseline also runs one narrowed `test-adapters.sh` per tied checker, 14 to 65 seconds each on a Mac, all at once.
