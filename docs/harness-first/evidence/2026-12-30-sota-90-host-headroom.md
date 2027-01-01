## Objective

Increase Nix store free-space thresholds to 30 and 60 GiB and collect generations older than three days daily.

## Workflow/Session IDs

sota-90-host-headroom-R2 / codex-20261230-154941-bs9w1h

## Delegation Decision

Codex handled the four-file slice. The orchestrator owns review and integration.

## Commands Executed

```sh
python3 -m unittest scripts/testing/test-host-headroom-config.py && bash scripts/governance/tier0.d/check-ci-test-coverage.sh && nix-instantiate --parse nix/modules/core/base.nix >/dev/null
XDG_CACHE_HOME=/tmp/headroom-nix nix eval --json .#nixosConfigurations.ouros-vm-ai-dev.config.nix.gc
python3 -m py_compile scripts/testing/test-host-headroom-config.py
```

## Validation Evidence

The validation chain and Python compilation exited zero.

```text
..
----------------------------------------------------------------------
Ran 2 tests in 0.051s

OK
[tier0.d/check-ci-test-coverage] PASS (1055 tests: 967 declared, 88 exempt)
```

VM evaluation exited zero with a dirty Git tree warning.

```json
{"automatic":true,"dates":["daily"],"options":"--delete-older-than 3d","persistent":true,"randomizedDelaySec":"0"}
```

## Rollback Plan

Revert the slice and apply the previous NixOS configuration. Previously collected generations require restoration from backup.

## Residual Risk

The shorter retention window reduces rollback history. Host activation and reclaimed space remain unverified.

## Hint Feedback

The scope guidance helped keep memory tuning outside the GC change.
