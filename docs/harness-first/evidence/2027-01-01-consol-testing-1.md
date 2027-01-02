# Evidence: CONSOL-TESTING-1 (Promote `ouros-live-oracle` and `ouros-dr-drill`)

## Objective
Promote the live oracle (`ouros-live-oracle`) and disaster recovery drill (`ouros-dr-drill`) to canonical `ouros-*` commands, keeping `aq-*` compatibility shims and Nix CLI package aliases.

## Workflow/Session IDs
- Delegate branch: `delegate/codex-20270101-041653-9clrpd`
- PR: `#1230`

## Delegation Decision
- Implementer: Codex (`codex-20270101-041653-9clrpd`)
- Scope: Two testing commands (`scripts/testing/ouros-live-oracle`, `scripts/testing/ouros-dr-drill`), compatibility shims, Nix CLI package aliases (`nix/modules/core/ouros-cli.nix`), activation manifest, and CI coverage (`scripts/testing/test-consol-testing.py`).

## Commands Executed
- `python3 scripts/testing/test-consol-testing.py`
- `python3 scripts/testing/test-dr-drill.py`
- `./scripts/governance/ouros-preflight --json`

## Validation Evidence

Before the review fixes, the single import test passed and the live drill failed with the same missing Qdrant breaker state shown below.

```text
$ python3 scripts/testing/test-consol-testing.py
..
----------------------------------------------------------------------
Ran 2 tests in 0.125s

OK

$ python3 scripts/testing/test-dr-drill.py
F..
FAIL: test_live_host_skip_nix_eval_json (__main__.DrDrillTests.test_live_host_skip_nix_eval_json)
      "detail": "qdrant_cb=missing (expected 'closed')"
Ran 3 tests in 0.942s
FAILED (failures=1)
```

The drill output is excerpted to omit local paths. The live check returned 1 instead of 0. Preflight passed independently with `"ok": true`.

- The compatibility test imported both legacy shims and promoted `ouros-*` modules and verified their callable entry points and Nix CLI package aliases (`ouros-live-oracle`, `ouros-dr-drill`, `ouros-oracle`, `aq-live-oracle`, `aq-dr-drill`).

## Rollback Plan
- Revert the promotion commit and rebuild the CLI package.

## Residual Risk
- The tests validate static module wiring and CLI packaging; live host probes and package activation are verified on the next batched NixOS host rebuild/switch.

## Hint Feedback
- Canonical `ouros-preflight` evidence heading contract applied cleanly.
