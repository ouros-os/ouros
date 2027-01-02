# Model promotion verification

## Objective

Require a successful GGUF audit before dashboard promotion and check declared hashes and remote publishers.

## Workflow/Session IDs

SOTA-90-MODEL-VERIFY-1, sota-90-crypto-weight-gate, codex-20270101-064602-rtdbiu

## Delegation Decision

One bounded Codex implementation with orchestrator review.

## Commands Executed

```sh
python3 scripts/testing/test-ouros-model-verify.py
python3 -m py_compile dashboard/backend/api/routes/models.py scripts/security/ouros-model-verify scripts/testing/test-ouros-model-verify.py
nix eval --no-write-lock-file .#nixosConfigurations.hyperd-ai-dev.config.systemd.services.command-center-dashboard-api.path --apply 'p: builtins.length p'
bash scripts/governance/tier0.d/check-activation-manifest.sh
bash scripts/governance/tier0.d/check-ci-test-coverage.sh
bash scripts/testing/check-harness-first-static-gates.sh
bash scripts/governance/check-script-header-standards.sh --changed --base origin/main --head HEAD
bash scripts/governance/tier0.d/check-contracts.sh --ci
```

## Validation Evidence

```text
..........
----------------------------------------------------------------------
Ran 10 tests in 3.434s

OK
22
[activation-manifest] unfinished (no production consumer): 6
[activation-manifest] 59 entries, 0 fail, 0 warn
[tier0.d/check-ci-test-coverage] PASS (1071 tests: 988 declared, 83 exempt)
```

Python compilation exited zero. Nix reported a dirty tree. Host activation awaits the next switch.

## Rollback Plan

Revert the slice commit and rebuild the CLI package and dashboard together.

## Residual Risk

The file can change between audit and promotion. Deployment and live promotion await integration.

## Hint Feedback

The GGUF audit returns the digest needed for pin comparison and publisher checks.
