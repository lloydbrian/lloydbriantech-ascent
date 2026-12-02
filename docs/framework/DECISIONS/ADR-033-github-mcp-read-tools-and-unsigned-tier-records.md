# ADR-033: GitHub MCP read tools by the shape of their name, and an unsigned tier record at tier 3

**Status:** Accepted
**Date:** 2026-11-27 (America/New_York)
**Decider:** lloydbriantech

## Context

The final review of v0.4.27 deferred seven minor findings. The operator ruled on two of them on 2026-11-27, and both change a decision of [ADR-031](ADR-031-ascent-ai-and-the-ai-lifecycle.md), which is accepted and so is not rewritten.

- **GitHub MCP read tools.** ADR-031 decision 9 lets a tool `mcp__<server>__<action>` on a GitHub server through only when its action starts with get, list, search or view. GitHub's own MCP server also names read tools with the verb last: `pull_request_read`, `issue_read`, `actions_list`, `actions_get`, `projects_list`. The hook blocked those reads as writes, so reading a pull request through MCP needed the operator.
- **Unsigned tier records.** ADR-031 decision 5 makes the AI risk tier a record a person signs, and every AI rule scales with it: tier 2 one level lighter, tier 1 two. A checker run on its own (`check-ai-design.sh`, `check-ai-evidence.sh`, `check-ai-runtime.sh`, `check-redteam.sh`) read the tier of any record, signed or not. A drafted tier-1 record with no `decided_by` lowered every severity two levels before anyone had decided the tier. `ascent-governance` failed such a record (`GOV-A3`), but only in `check-audit.sh`.

## Decision

1. **A GitHub MCP tool is also a read when its action ends in a read verb** (`ascent-delivery` 0.3.1). This amends ADR-031 decision 9.
   - A tool on a GitHub server is allowed when its action's first word is get, list, search or view, as before.
   - It is also allowed when the action's last word is read, get, list or search and its first word is not a write verb. The write verbs are add, create, update, delete, remove, merge, push, mark, set, dismiss, assign, close, reopen, fork, submit, request, rerun, cancel, run, trigger, star, unstar, lock, unlock, edit and write.
   - So `pull_request_read` and `actions_list` pass. `mark_all_notifications_read`, `pull_request_review_write`, `issue_write` and `actions_run_trigger` are still blocked.
   - Everything else on a GitHub server is still blocked. Only the tool name is read, never its input.
2. **A tier record counts only when it is whole and signed** (`ascent-ai` 0.1.1, `ascent-security` 0.5.1). This refines ADR-031 decision 5.
   - A checker uses the record's tier only when the record has every field of the template, a `decided_by` that is not empty, `_` or `# guess`, and a `decided_on` that is a real date.
   - Otherwise it uses tier 3, the base, and its summary line says why: `tier 3 (<file> is not signed: decided_by is empty)`.
   - When a field has two rows, the last one counts, as `ascent-governance` reads the record.
   - `GOV-A3` still fails an unsigned record in `check-audit.sh`. The `ai-reviewer` and `security-auditor` agents, and the `ai-review` and `security-test` skills, rate the same way.

## Alternatives considered

- **An exact list of GitHub's read tools.** Rejected: the server adds and renames tools between releases, so the list would go stale and block new reads, or need a release for each new name.
- **Keep the first-word rule only.** Rejected: it blocks the server's consolidated read tools, which pushes the operator to turn the hook off for MCP or to read through `gh` instead.
- **Read the tool's input** (a `method` argument, for example). Rejected: ADR-031 decision 9 reads only the name, so no tool input reaches the hook's rules, and each server shapes its input differently.
- **Trust the record's tier as written** (v0.4.27). Rejected: a draft lowers severities before a person has decided.
- **Stop the checker (exit 2) on an unsigned record.** Rejected: the checker's findings are still evidence, and the signature is `GOV-A3`'s finding, not the checkers'.
- **Use the lowest tier the record's reasons imply.** Rejected: that is `GOV-A5`'s computation, and four checkers would each need a copy of it.

## Consequences

- Claude can read pull requests, issues and workflow runs through GitHub's MCP server. A future read tool named `<write verb>_…_read` is refused until the verb list changes.
- A write tool whose name ends in read, get, list or search and does not start with a listed write verb would pass. None was known on 2026-11-27; the operator accepted that risk with this rule.
- Until a person signs the tier record, a checker run on its own rates at tier 3: more findings at higher severities. `AI-A5` (an irreversible tool at tier 1 or 2) waits for a signed record.
- The scripts, the agents and the skills read a record the same way. `test-ai-rules.sh` (R12) and `test-live-rules.sh` (R10) hold the agents and skills to it.

## Cost implications

- No runtime cost: both rules are a few comparisons in awk.
- The write-verb list is kept by hand in `operator-boundary.sh`; a new GitHub tool with an unlisted write verb needs a release.
- Tests and negative controls: the hook cases in `test-operator-boundary.sh`, the tier cases in the three `ascent-ai` checker suites and `test-check-redteam.sh`, and controls in `make/test-mutants.sh` for each condition.
