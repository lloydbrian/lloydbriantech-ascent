# ascent-delivery

The ASCENT delivery loop as a plugin, for any repository. It takes a change through these steps:

decide → build with a file-modification audit → test with negative controls → gate → independent parallel review checked by a finding verifier → fix and re-test → definition of done → a hand-off runbook **the operator runs** → beta verification → a person's acceptance sign-off → prod → release record.

It is part of the [ASCENT framework](../../README.md), and you don't need an ASCENT project to use it. ASCENT owns the delivery standard, and this plugin is its executable form.

| Component | Type | What it does |
|---|---|---|
| `delivery-loop` | skill | The loop, Steps 0–7, with the project contract, the definition of done and the release record. Use it with "run the delivery loop", "ship this change" or "write the hand-off runbook". |
| `finding-verifier` | agent (read-only) | Re-checks every reviewer finding against the code. Returns CONFIRMED, REJECTED or UNCONFIRMED with `file:line` evidence. |
| `code-reviewer` | agent (read-only) | The Code review lens: intent, changed lines, callers and contracts in unchanged files, project rules, environments, hot-path performance and maintainability, filtered to findings a senior engineer would act on. Never posts to a pull request. |
| `operator-boundary` | hook (`PreToolUse`, Bash) | Blocks git writes, gh writes and deploys before they run, and tells Claude to put them in the runbook. |
| `check-acceptance.sh` | script (read-only) | Checks an acceptance record: every criterion has evidence (DEL-A1), a person accepted it by name and date (DEL-A2), and that person is a listed acceptor (DEL-A3). `--draft` checks the evidence only. Any failure stops prod. |
| `contract-template.yml` | reference | The `delivery:` section of `.ascent/contract.yml`. |
| `runbook-template.md`, `acceptance-template.md`, `review-lenses.md` | references | The runbook step format with [C] and [O] labels, the acceptance record, and the review lenses with their fallback prompts. |

## Install

Claude Code CLI, or the Claude Code extension in VS Code:

```
/plugin marketplace add lloydbrian/lloydbriantech-ascent
/plugin install ascent-delivery@lloydbriantech-ascent
```

From a local clone, use the clone's path instead of `lloydbrian/lloydbriantech-ascent`.

Cowork: Customize → Plugins → Add marketplace → `lloydbrian/lloydbriantech-ascent`, then install `ascent-delivery`.

Call the skill as `/ascent-delivery:delivery-loop`. Claude also loads it when your request matches its description. To turn the plugin on for everyone working in a repository, add it to that repository's `.claude/settings.json` under `enabledPlugins`.

## The operator boundary

Claude **never** runs git write operations, deploys or paid compute, and never writes to GitHub through an MCP tool, in any project where this plugin is enabled. The operator commits, pushes, merges, tags and deploys, from the runbook Claude writes. There is no "unless asked" exception.

This is enforced by a hook, not just by the instructions. **The hook applies to every session where the plugin is enabled, whether or not the delivery loop is running.** It inspects each Bash command and each MCP tool call before it runs, and blocks with a reason (exit code 2) when the command contains any of these:

- **git writes**: commit, push, tag creation or deletion, merge, rebase, reset, revert, cherry-pick, am, apply, stash, checkout or switch, branch create/delete/rename, clean, restore, rm, mv, add, pull, worktree add/remove, update-ref, config writes, and any git subcommand or alias that is not on the read-only list.
- **gh writes**: pr create/merge/close/edit/review, release create/delete/edit, repo create/delete/edit, workflow run, secret set, `gh api` with a write method or fields (which imply POST), GraphQL mutations, and `gh auth token`, which would print a credential.
- **deploys**: every command under `deploy_beta` and `deploy_prod` in the project's contracts, all of them (the `delivery:` section of `.ascent/contract.yml` and of `.claude/contract.yml`, and `.delivery-loop.yml`), and well-known deploy and publish verbs. These include terraform/tofu apply, destroy and import; kubectl/oc writes and `rollout restart`; helm install, upgrade, uninstall and rollback; aws cloudformation deploy and `*-stack`; `aws s3 cp|sync|mv` to `s3://`; npm/pnpm/yarn/bun publish; uv, poetry, hatch and pdm publish, with the runner's own options before `publish` (0.3.3); docker/podman push; cdk, sam and serverless deploy; `vercel --prod`; `netlify deploy --prod`; firebase, fly and wrangler deploy; `gcloud … deploy`; cargo publish; twine upload; gem push; and mvn deploy.
- **paid compute** (0.3.0, [ADR-031](../../docs/framework/DECISIONS/ADR-031-ascent-ai-and-the-ai-lifecycle.md)): training, tuning, batch and endpoint jobs (`aws sagemaker create-training-job`, `create-hyper-parameter-tuning-job`, `create-processing-job`, `create-transform-job` and `create-endpoint`; `aws bedrock create-model-customization-job`, `create-provisioned-model-throughput` and `create-model-invocation-job`; `gcloud ai custom-jobs create`, `hp-tuning-jobs create` and `endpoints deploy-model`; `az ml job create`; `openai api fine_tuning.jobs.create` and `openai fine_tuning jobs create`; `together fine-tuning create`), GPU job platforms (`hf jobs run`, `huggingface-cli jobs run`, `modal run` and `deploy`, `sky launch` and `sky jobs launch`, `runpodctl create pod`), and evaluation and red-team runs (`promptfoo eval`, `promptfoo redteam run` and `eval`, `garak` and `lighteval` with anything but their help, version and listing options). A run against a local model is blocked too: there is no allow list, and the runbook carries it.
- **GitHub writes through MCP tools** (0.3.0): any tool `mcp__<server>__<action>` on a GitHub server (`github`, or a server name with `github` joined to other words by `_` or `-`, such as `github_<x>`, `<x>_github` or `github-mcp-server`) whose action does not start with `get`, `list`, `search` or `view`, and does not end with `read`, `get`, `list` or `search` without starting with a write verb (0.3.1, ADR-033: `pull_request_read` and `actions_list` are reads; `mark_all_notifications_read` is not). That covers comments, inline comments, reviews, merges, pushes, file edits and creating or updating branches, issues, pull requests and releases. Only the tool name is read, never its input. Other MCP servers pass.

It **asks** (0.3.4, [ADR-036](../../docs/framework/DECISIONS/ADR-036-ask-for-release-scripts-and-check-anchors-first.md)) before a release-like project script, one it cannot see into: `npm run deploy`, `npm run-script release`, `pnpm run publish:docs`, `yarn deploy`, `bun run upload-assets`, and the command a project runner runs (`hatch run publish`, `pdm run release`, `poetry run ship`, `uv run deploy.py`, `uv run npm run deploy`). Options that pick a package or a directory (`pnpm -F web`, `yarn --cwd web`, `npm --prefix web`) and yarn's workspace prefixes (`yarn workspace web`, `yarn workspaces foreach -A`) are read past, for the ask and for the `publish` block alike. The script's commands live in `package.json` or `pyproject.toml`, which the hook does not read. A name is release-like when it is `publish`, `release`, `deploy`, `upload` or `ship`, alone or followed by `-`, `_`, `:` or `.`. Claude Code shows the operator a permission prompt with the reason: approve when the script does not publish, release or deploy; otherwise decline and run it from the runbook. A block anywhere in the same line still wins, and a script listed under `deploy_beta` or `deploy_prod` is still blocked.

It **allows** read-only git (status, diff, log, show, blame, grep, ls-files, rev-parse, describe, branch and tag listing, `remote -v`, config reads, `stash list`, and `fetch` without a refspec that writes a local branch) and read-only gh (pr view/list/checks/diff/status; issue, run, workflow, release and repo view and list; search; `gh api` GET).

It looks through compound commands (`&&`, `||`, `;`, `|`, newlines), subshells, `$( )` and backticks (including heredocs inside them), `$(( ))`, `bash -c`, `su -c`, `script -c`, `trap '…'`, `eval`, `find -exec`, `parallel`, `env` and `VAR=x` prefixes, and wrappers such as `sudo`, `time`, `timeout`, `nice`, `stdbuf`, `setsid`, `flock`, `xargs`, `npx`/`npm x`/`uvx`, the project runners `uv run`, `uv tool run`, `poetry run`, `pdm run`, `pipenv run`, `hatch run` and `hatch env run`, with the runner's own options before `run` (0.3.1) and `hatch run`'s `+py=3.12` matrix selectors (0.3.3), and `python -m`. It also sees through `git -C dir`, `git -c key=cmd` for keys that run a command, `hub` and `git-push`-style binaries.

Quoted text and quoted-delimiter heredoc bodies (`<<'EOF'`) are data, so `git commit -m "push later"` is reported as a commit, and writing a runbook that contains `git push` is allowed. Unquoted heredoc bodies (`<<EOF`) are checked for `$( )` and backticks, because the shell runs those.

A shell that reads commands from stdin is checked too. This covers `bash <<'EOF'`, `bash <<< '…'`, `cat <<'EOF' | bash` and `echo '…' | sh`. When the input piped into a shell cannot be read, as in `curl … | bash`, the command is blocked.

Commands over 512 KB are blocked with a request to split them, so a slow check can never time out and let a command through.

**Known limits.** The hook is a guard rail for an honest assistant, not a sandbox:

- Commands hidden inside scripts, make targets or npm scripts are blocked only when the contract lists them; a project script with a release-like name asks first, any other name runs. Add your deploy entry points to `deploy_beta` and `deploy_prod`.
- A command word built at run time (`$GIT push`, shell aliases, functions) is not resolved.
- Other interpreters (`python -c`, `node -e`) are not inspected. Of the MCP tools, only GitHub's are checked, by name: a GitHub server registered under a name with no `github` word is not recognized.
- Dry runs of deploy verbs (`npm publish --dry-run`, `kubectl apply --dry-run=client`) are blocked too. That is conservative by design: the hook does not trust flags to make a deploy harmless, so the runbook carries the dry run as well.
- Contract entries match by command name plus the entry's positional words, wherever they appear and whatever flags surround them. For an `&&` or `;` chain, only the last command is a deploy rule. A command that reaches the deploy under a different name, or a make target that depends on the deploy target, is not caught.
- Not resolved: brace expansion (`{git,push}`), arrays used as commands (`"${cmd[@]}"`), commands built from variables, and `xargs`/`parallel` input that supplies the subcommand.
- If the hook itself fails, it reports an error and does not block (exit 1). The behavior tests run on mawk, gawk and BWK awk (the macOS awk).

To lift the boundary you have to disable the plugin. There is no bypass variable.

## Review providers it wraps

At the review step, the skill uses the first provider of each lens that is installed, and a built-in single-lens prompt when none is. The ASCENT agents are this plugin's `code-reviewer` and those of [ascent-security](../ascent-security/README.md), [ascent-architecture](../ascent-architecture/README.md), [ascent-ux](../ascent-ux/README.md), [ascent-ops](../ascent-ops/README.md), [ascent-quality](../ascent-quality/README.md) and [ascent-ai](../ascent-ai/README.md). Provider output is passed through under a thin header, not rewritten:

| Lens | Providers, first installed wins |
|---|---|
| Code review | `ascent-delivery:code-reviewer`, `engineering:code-review` |
| Security and privacy | `ascent-security:security-auditor` |
| Architecture and cost | `ascent-architecture:architecture-reviewer` |
| Accessibility | `ascent-ux:ux-reviewer`, `design:accessibility-review` |
| UX and navigation | `ascent-ux:ux-reviewer` |
| Operational and deploy impact | `ascent-ops:ops-reviewer`, `engineering:deploy-checklist` |
| Tests | `ascent-quality:quality-reviewer`, `engineering:testing-strategy` |
| AI behavior | `ascent-ai:ai-reviewer` |
| Decisions | `ascent-adr:decision-reviewer` |
| Documentation | `ascent-docs:docs-reviewer` |

The list is owned by the framework's [ownership registry](../../docs/framework/OWNERSHIP.md).

## The project contract

The skill reads the `delivery:` section of `.ascent/contract.yml` (or of `.claude/contract.yml` where ASCENT-named files are not allowed), beside the other plugins' sections. It lists the gate, the fast gate, the browser and mutation tests, smoke, the deploy commands, the build-stamp check, prompting scripts, the hand-off docs, the release log, where acceptance records go, and who may accept a change. If the section is missing, the skill proposes one, detected from `package.json` scripts, Makefile targets and CI config, and asks you to confirm it once. Schema: [`references/contract-template.yml`](references/contract-template.yml).

A project that still has `.delivery-loop.yml`, with the same keys at its top level, keeps working: the skill reads it when there is no `delivery:` section. When both exist, the skill uses the section and the hook blocks the deploy commands of both, so neither file can unblock what the other lists.

## Acceptance sign-off

Each change gets an acceptance record, `docs/delivery/acceptance/<date>-<slug>.md` by default (`acceptance_dir`), with one row per acceptance criterion: the criterion, its evidence (a test at `path:line`, or a `manual:` check), who accepted it, and when ([ADR-024](../../docs/framework/DECISIONS/ADR-024-acceptance-sign-off-and-delivery-contract-section.md)).

- Claude drafts the criteria and the evidence. **Only a person fills in "Accepted by" and "Accepted on"**, after checking the criterion on beta. Claude never does, even when asked.
- The definition of done runs `check-acceptance.sh --draft`, which checks the evidence.
- Before prod, the full check runs, with the contract's `acceptors` when it lists them. Any failure stops prod: the prod runbook's first step is that check, and its Stop-if is any `FAIL`.

Runbook steps are labelled **[C]** (read-only, no credential: Claude may run it and report) or **[O]** (writes, deploys or credentials: the operator only).

## Privacy

- Secrets never pass through Claude. Runbooks have the operator declare them into shell variables (`read -rs VAR`) or load them from a secret store, and include a `redact` helper for any output pasted back.
- The skill and the agent never store credentials, account ids, hostnames, home paths or personal data in docs, memory or chat.
- The agent's tools are limited to Read, Grep and Glob. The skill pre-approves only those same read tools; Claude asks before anything else, including `check-acceptance.sh`.
- An acceptance record names the people who accepted a change, by the name or handle they sign with. Use a handle where a name should not be committed; never an email address or phone number.

## How this plugin is built

Unlike `ascent-security`, the skill is **hand-written**. The delivery loop is not a project-embedded template skill, so there is no template source to generate it from. Every other plugin gate check still applies to it, and the hook and `check-acceptance.sh` have their own behavior tests in `tests/plugins/ascent-delivery/`, run by `make test-plugins` (T11) and guarded by negative controls in `make test-mutants`. See [ADR-010](../../docs/framework/DECISIONS/ADR-010-delivery-loop-plugin-and-operator-boundary-hook.md).
