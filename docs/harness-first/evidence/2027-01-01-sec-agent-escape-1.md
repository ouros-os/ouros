## Objective

Keep the four-card ranking test independent of new frontier claims.

## Workflow/Session IDs

SEC-HARDEN-AGENT-ESCAPE-1 / codex-20270101-152654-6mzi39

## Delegation Decision

The delegate owns the ranking test and this evidence record.

## Commands Executed

- `python3 -m py_compile scripts/testing/test-ouros-frontier-triage.py`
- `python3 scripts/testing/test-ouros-frontier-triage.py`
- `python3 scripts/testing/test-workflow-privilege-escape.py`
- `python3 scripts/governance/ouros-preflight --json`

## Validation Evidence

All four commands exited 0. Frontier triage reported `Ran 13 tests in 3.825s` and `OK`. Workflow privilege escape reported `{"ok": true}`. Preflight returned

```json
{"ok": true, "checks": {"activation-manifest": [], "ci-coverage": [], "nix-format": [], "install-order": [], "workflow-groups": [], "evidence": [], "script-headers": []}}
```

## Rollback Plan

Revert the slice commit to restore the previous fixture and evidence state.

## Residual Risk

The ranking assertion covers four cards. Changes to their order can change the fixture.

## Hint Feedback

Limit the CLI input and the strict zip to the same four cards so the expected ranking covers every input.
