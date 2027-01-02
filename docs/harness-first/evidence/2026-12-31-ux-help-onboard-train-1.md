## Objective

Unify Help Center navigation and model onboarding.

## Workflow/Session IDs

UX-HELP-ONBOARD-TRAIN-1

- Initial implementation `codex-20261231-191824-0au9x1`
- Evidence follow-up `codex-20270101-065226-0pybb5`

## Delegation Decision

The orchestrator delegated the evidence correction and preflight checks to Codex.

## Scope

Three section links, keyboard search and a local checklist. The test inspects the HTML template.

## Commands Executed

- `python3 scripts/testing/test-ux-help-onboard-train.py`
- `bash scripts/testing/check-harness-first-evidence-template.sh`
- `bash scripts/testing/check-harness-first-static-gates.sh`
- `bash scripts/governance/check-script-header-standards.sh --changed --base origin/main --head HEAD`
- `bash scripts/governance/tier0.d/check-ci-test-coverage.sh`
- `bash scripts/governance/tier0.d/check-activation-manifest.sh`

## Validation Evidence

```
$ python3 scripts/testing/test-ux-help-onboard-train.py
PASS Help Center navigation, search, onboarding and local assets
exit 0
$ bash scripts/testing/check-harness-first-evidence-template.sh
PASS: harness-first evidence template contract validated
exit 0
$ bash scripts/testing/check-harness-first-static-gates.sh
==> <worktree>/scripts/testing/check-harness-first-runbook.sh
PASS: harness-first runbook contract validated
==> <worktree>/scripts/testing/check-harness-first-evidence-template.sh
PASS: harness-first evidence template contract validated
==> <worktree>/scripts/testing/check-harness-first-pr-evidence-gate.sh
PASS: harness-first PR evidence gate satisfied (1 evidence file(s))
PASS: harness-first static gates complete
exit 0
$ bash scripts/governance/check-script-header-standards.sh --changed --base origin/main --head HEAD
[script-header] PASS: header standards validated (1 files checked).
exit 0
$ bash scripts/governance/tier0.d/check-ci-test-coverage.sh
[tier0.d/check-ci-test-coverage] PASS (1072 tests: 989 declared, 83 exempt)
exit 0
$ bash scripts/governance/tier0.d/check-activation-manifest.sh
[activation-manifest] deferred: Private factory CI runner for Ouroboros (2026-12-09)
[activation-manifest] deferred: operator steering queue (aq-agent-send -> control_channel -> agent_executor) (2026-11-27)
[activation-manifest] deferred: cross-lane live steering (codex, gemini, claude and direct-lane tasks) (2026-11-27)
[activation-manifest] deferred: durable runtime (idempotent effect ledger, aq-durable) (2026-10-28)
[activation-manifest] deferred: RSI convene expert rounds (Codex, Gemini, local design-only seats) (2026-11-06)
[activation-manifest] deferred: verified zstd archiver and worktree retirement CLI (aq-archive, S8) (2026-11-27)
[activation-manifest] deferred: workflow-deviation receipt broker (aq-workflow-deviation client, workflowDeviationBroker socket) (2026-12-03)
[activation-manifest] deferred: aq-decide offline retraining timer (aqDecide.train.timer) (2026-12-03)
[activation-manifest] deferred: Declarative encrypted Restic backups (mySystem.backups.restic -> services.restic.backups.ouros-state) (2026-12-25)
[activation-manifest] deferred: Declarative opt-in multi-host cluster mesh & remote GPU burst (mySystem.cluster -> /etc/ouros/cluster-gpu-nodes.json, Tailscale, nix.buildMachines) (2026-12-25)
[activation-manifest] deferred: Opt-In Fleet GitOps & Attic Binary Cache Module (mySystem.fleet.atticCache + mySystem.fleet.cominGitOps) (2026-12-25)
[activation-manifest] deferred: Declarative Ouros NetWatch Tetragon egress & /proc audit module (mySystem.security.netwatch.enable) (2026-12-28)
[activation-manifest] deferred: Optional OpenSnitch eBPF per-process egress monitor (mySystem.security.netwatch.enableOpenSnitch) (2026-12-28)
[activation-manifest] deferred: Optional /proc hidepid=2 process-visibility hardening with tetragon proc group membership (mySystem.security.netwatch.hideProcPid) (2026-12-28)
[activation-manifest] unfinished (no production consumer): 6
[activation-manifest]   unfinished: cross-lane live steering (codex, gemini, claude and direct-lane tasks)
[activation-manifest]   unfinished: aq-activation-sign owner signer (store-installed, sudo password required)
[activation-manifest]   unfinished: aq-baseline measurement snapshots (experience-capture S-M1)
[activation-manifest]   unfinished: verified zstd archiver and worktree retirement CLI (aq-archive, S8)
[activation-manifest]   unfinished: workflow-deviation receipt broker (aq-workflow-deviation client, workflowDeviationBroker socket)
[activation-manifest]   unfinished: aq-decide offline retraining timer (aqDecide.train.timer)
[activation-manifest] 58 entries, 0 fail, 0 warn
exit 0
```

Static gate output uses `<worktree>` for the local checkout path.

## Rollback Plan

Revert the evidence correction independently. To roll back the Help Center changes, revert the routing fix before the initial implementation.

## Residual Risk

The template checks leave keyboard focus and search behavior in a live browser unverified.

## Hint Feedback

The preflight identified the missing session heading. Checking the full policy list revealed six more missing headings.
