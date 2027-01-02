## Objective
Restore compatibility telemetry and canonical source checks.
## Workflow/Session IDs
CONSOL-AI-CORE-1 / codex-20270101-063612-z0h9eu
## Delegation Decision
The orchestrator assigned this review fix to Codex.
## Commands Executed
```
git cherry-pick origin/main..delegate/codex-20270101-033908-8phfop
git commit --amend --no-edit
python3 scripts/testing/test-capability-integration-wiring.py
python3 scripts/testing/test-aq-qa-progress-heartbeat.py
bash scripts/testing/test-aq-router.sh
python3 scripts/testing/test-consol-ai-core.py
python3 scripts/testing/test-aq-usage-logging.py
bash scripts/testing/check-harness-first-static-gates.sh
bash scripts/governance/check-script-header-standards.sh --changed --base origin/main --head HEAD
bash scripts/governance/tier0.d/check-activation-manifest.sh
bash scripts/governance/tier0.d/check-contracts.sh --ci
```
## Rollback Plan
Revert the consolidation commit as a unit.
## Residual Risk
Canonical invocations share compatibility command labels.
## Hint Feedback
Inspect canonical source paths when checking implementation details.
## Validation Evidence
```text
$ python3 scripts/testing/test-capability-integration-wiring.py
PASS: ci-7 wiring (inference-bench hook, aq-eval 0.10.60 parity, hint rules, aq-prime, audit config)
```

```text
$ python3 scripts/testing/test-aq-qa-progress-heartbeat.py
ok aq-qa progress heartbeat wiring
```

```text
$ bash scripts/testing/test-aq-router.sh
PASS --commands includes discovered event + cascade
PASS auto-discovery routes + logs 'aq event' as discovered
PASS unknown command logged as unknown
PASS aq usage aggregates telemetry
PASS kill switch AQ_USAGE_TELEMETRY=0 disables logging
PASS shim logs direct aq-qa invocation
PASS shim suppresses double-log under router (AQ_VIA_ROUTER)
ALL PASS
```

```text
$ python3 scripts/testing/test-consol-ai-core.py
PASS: four canonical CLIs and compatibility shims
```

```text
$ python3 scripts/testing/test-aq-usage-logging.py
PASS: aq-* usage logging (hooks, schema, no arg values, kill switch, non-fatal, coverage, audit preference)
```

```text
$ bash scripts/testing/check-harness-first-static-gates.sh
==> scripts/testing/check-harness-first-runbook.sh
PASS: harness-first runbook contract validated
==> scripts/testing/check-harness-first-evidence-template.sh
PASS: harness-first evidence template contract validated
==> scripts/testing/check-harness-first-pr-evidence-gate.sh
PASS: no high-impact path changes; evidence file not required
PASS: harness-first static gates complete
```

```text
$ bash scripts/governance/check-script-header-standards.sh --changed --base origin/main --head HEAD
[script-header] PASS: header standards validated (7 files checked).
```

```text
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
```

```text
$ bash scripts/governance/tier0.d/check-contracts.sh --ci
[tier0.d/check-contracts] PASS: contracts (29 decisions, 2 endpoints, 9 tools, 344 exceptions; base ratchet applied)
[tier0.d/check-contracts] PASS: boundaries (1583 files scanned, 698 calls within the dated baseline, 0 new violations)
```

Follow-up on 2027-01-01. All commands exited 0.

```text
python3 scripts/testing/test-consol-ai-core.py
bash scripts/testing/test-aq-router.sh
bash scripts/testing/check-harness-first-static-gates.sh
bash scripts/governance/check-script-header-standards.sh --changed --base origin/main --head HEAD
bash scripts/governance/tier0.d/check-ci-test-coverage.sh
bash scripts/governance/tier0.d/check-activation-manifest.sh
python3 -m py_compile scripts/testing/test-consol-ai-core.py scripts/testing/test-agent-status-integration.py
bash -n scripts/ai/aq-qa
```

The QA shim forwarded --help through Bash. Router and static gates passed.
Header standards passed for 7 files. CI coverage counted 989 declared and 83 exempt tests.
Activation manifest checked 58 entries with zero failures and zero warnings.

`python3 scripts/testing/test-consol-ai-core.py` exited 1 before the fix.

```text
AssertionError: bash: /tmp/tmpoxoa_lag/ouros-qa: No such file or directory
```

The same command exited 0 after resolving the shim paths.

```text
PASS: four canonical CLIs and compatibility shims
PASS: aq-qa symlink --help
PASS: aq-hints symlink --help
PASS: aq-prime symlink --help
PASS: aq-resume symlink --help
PASS: aq-hints symlink import
```
