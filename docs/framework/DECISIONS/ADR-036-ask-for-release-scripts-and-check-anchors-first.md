# ADR-036: Ask for release-like project scripts, and check control anchors first

**Status:** Accepted
**Date:** 2026-12-06 (America/New_York)
**Decider:** lloydbriantech

**Amends:** [ADR-010](ADR-010-delivery-loop-plugin-and-operator-boundary-hook.md) and [ADR-031](ADR-031-ascent-ai-and-the-ai-lifecycle.md) (the hook's answers: allow, block, and now ask). Adds to [ADR-018](ADR-018-fast-negative-control-harness.md) (a mode of the harness that runs no gate) and [ADR-023](ADR-023-ci-runs-what-a-change-can-affect.md) (a cheap check on every pull request).

## Context

- **Scripts the hook cannot see into.** The operator-boundary hook reads the command line. `npm run deploy`, `hatch run publish` and `pdm run release` run a script whose commands are in `package.json` or `pyproject.toml`. The hook does not read those files, so such a command ran without a word unless a contract listed it under `deploy_beta` or `deploy_prod`. v0.4.31 deferred this as a minor. The operator ruled on 2026-12-06: "document but should there be an output message with the right notification if the command gets executed?" Then they confirmed the prompt proposed here.
- **Anchors that held on one platform.** The first CI run of PR #85 failed three Linux control jobs, after about 90 minutes. One cause was GNU sed reading `$)` as an end anchor where BSD sed reads a literal. Another was two control anchors left stale by a version bump. Local runs had been macOS-only. A sweep of every anchor under both seds then took a one-off script.
- **Pipes that end a script.** v0.4.30 removed process substitutions and `| head` from `ascent-adr`'s scripts. Under `set -e` and `pipefail`, either can end a checker before its summary. Twenty more remained in six other plugins, outside the check that `ascent-adr`'s own test runs.

## Decision

1. **The hook has a third answer, ask.** A release-like project script asks the operator through Claude Code's PreToolUse `ask` decision, with the reason, and is not run silently. The runners are `npm run`/`run-script`, `pnpm`, `yarn` and `bun` (with or without `run`), and the inner command of `uv`, `poetry`, `pdm`, `pipenv` and `hatch` `run`, an npm-family command among them. Options that pick a package or a directory (`-F`, `--filter`, `--cwd`, `--prefix`) and yarn's `workspace <name>` and `workspaces foreach` prefixes are read past, for the ask and for the existing `publish` block. A name is release-like when it is `publish`, `release`, `deploy`, `upload` or `ship`, alone or followed by `-`, `_`, `:` or `.`.
   - Blocks keep priority. A block anywhere in the same line wins, and a contract's `deploy_*` entry is still blocked.
   - The reason is one JSON string, with control characters dropped and `\` and `"` escaped.
2. **`make test-mutants ANCHORS=1` checks anchors without running any control.**
   - It applies every control's edit to a copy of its file with the platform's own sed. An edit that changes nothing fails.
   - A control that expects `ANCHOR MISS` passes only when it misses.
   - It runs in CI's gate job on Linux and macOS, before each negative-control job, and in `make gate-changed`.
3. **Controls that name a version match any version**, so a bump never makes them stale.
4. **The pipe check covers every plugin.** `make test-plugins` T11 fails a plugin script or hook that uses `< <(` or `| head`, commented lines aside. The twenty are rewritten as here-strings, temporary files (for NUL-separated output), `awk 'NR <= n'` or `find -print -quit`.

5. **The README stays readable for every reader.** The operator asked on 2026-12-06 for a README that functional and non-technical readers can follow. The ownership gate's T13.12 holds the README's status, release and plugin summaries to a short plain summary of at most 250 characters, with no backticked names, rule ids or ADR numbers, and fails when a table has no rows. The Now row and the "New in" line must name the Makefile's version. Every CHANGELOG release from 0.4.32 on, pre-releases included, opens with an "**In short:**" line held to the same rules, which the release workflow puts first in GitHub's release notes.

## Alternatives considered

- **Read `package.json` and `pyproject.toml` and block what the script runs.** This was rejected. The hook would have to parse two formats on every command and follow scripts that call other scripts, and it would still miss a script that calls a shell file. A prompt costs one click when the script is harmless.
- **Block every release-like script.** This was rejected because most `npm run deploy:preview` and `hatch run release-notes` scripts are harmless. The operator would have to run them all from a runbook.
- **Document the limit only.** This was rejected by the operator, who asked for a notification when such a command runs.
- **Run every control on Linux before each hand-off.** This was rejected as the only defence. It takes hours, and it found nothing that the anchor check, which takes seconds, does not find first. The changed groups still run on Linux before the hand-off (CONTRIBUTING.md).
- **A readability rule written in CONTRIBUTING only.** This was rejected because the README had already drifted into release notes under a written convention. Only a check with negative controls holds it.
- **Keep the pipe check per plugin.** This was rejected because each plugin's test would repeat the same lines. The gate already reads every plugin's scripts.

## Consequences

- An `npm run deploy` that ran silently before now stops for a click. A block still stops without one.
- A control edit that changes nothing on one platform fails the pull request in the gate job, before any control job runs.
- `npm run deploy:preview`, which the hook allowed before, now asks.
- The hook's tests tell ask from allow: an allow must print nothing.
- A release's README row and "In short:" line are written for a reader who does not read code; the engineering detail stays in the CHANGELOG body.

## Cost implications

- About 35 seconds of CI time per platform for the anchor check on every pull request, and a few seconds per control job.
- One prompt per release-like script run by Claude.
- No dependency, no new contract key.
