## Objective

Reduce passive BlueZ traffic and give concurrent BLE HID and audio connections more time to recover.

## Scope

Independent HUD processes share an atomic JSON snapshot at OUROS_BT_CACHE_PATH, defaulting to XDG_RUNTIME_DIR/ouros-bt-cache.json. Without an explicit path, the HUD skips file caching when XDG_RUNTIME_DIR is unset to avoid using shared /tmp. Only successful parsed responses replace the file. The test checks failed and malformed responses, one call across two module loads and expiry at OUROS_BT_POLL_TTL_S. The HUD caches one GetManagedObjects snapshot for 15 seconds by default. The LE defaults are 18.75 ms maximum interval and 6 seconds supervision timeout. CI runs the regression test for changes to either file.

## Verification

```text
...
----------------------------------------------------------------------
Ran 3 tests in 0.712s

OK
```

Python compilation passed. The test runs Nix parsing when nix-instantiate is available. The test uses simulated BlueZ responses. Hardware validation remains pending.
