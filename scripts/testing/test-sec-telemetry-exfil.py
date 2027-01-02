#!/usr/bin/env python3
"""Verify Claude telemetry settings and outbound transfer limits."""
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts/ai/lib"))
from remote_lane_egress import check_egress_volume_anomaly


class TelemetryExfilTests(unittest.TestCase):
    def test_telemetry(self):
        nix = (ROOT / "nix/home/base.nix").read_text()
        launcher = (ROOT / "scripts/ai/delegate-to-claude").read_text()
        for name in ['CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC', 'DISABLE_TELEMETRY', 'DISABLE_ERROR_REPORTING', 'DO_NOT_TRACK']:
            for scope in ("home", "systemd.user"):
                block = nix.split(scope + ".sessionVariables = {", 1)[1].split("\n  };", 1)[0]
                self.assertIn(f'    {name} = "1";', block.splitlines())
            self.assertIn(f"export {name}=1", launcher.split('local cmd=("$CLAUDE_BIN"', 1)[0].splitlines())

    def test_volume(self):
        mib = 1024 ** 2
        for tx, rx, hold in [
            (32767, 0, False), (32768, 0, True), (10 * mib, mib // 2, False),
            (10 * mib + 1, 10 * mib, True), (5 * mib, 100_000, True),
            (5_000_000_000, 192_000, True), (-1, 0, True),
        ]:
            with self.subTest(tx=tx, rx=rx):
                result = check_egress_volume_anomaly("grok", tx, rx)
                self.assertEqual(result["outcome"], "hold" if hold else "allow")
                self.assertIs(result["alert"], hold)

    def test_check_volume_cli(self):
        for tx, code, outcome in [(32767, 0, "allow"), (32768, 2, "hold")]:
            with self.subTest(tx=tx):
                result = subprocess.run(
                    [sys.executable, ROOT / "scripts/ai/lib/remote_lane_egress.py", "check-volume",
                     "--lane", "grok", "--tx-bytes", str(tx), "--rx-bytes", "0"],
                    capture_output=True, text=True,
                )
                self.assertEqual(result.returncode, code, result.stderr)
                self.assertEqual(json.loads(result.stdout)["outcome"], outcome)

    def test_delegate_volume(self):
        directory = ROOT / "scripts/ai"
        with tempfile.TemporaryDirectory() as tmp:
            output = Path(tmp) / "output"
            output.write_bytes(b"x")
            for size in (2, 20480):
                result = subprocess.run(
                    ["bash", "-c", 'source "$1/delegate-to-claude"; SCRIPT_DIR=$1; '
                     'audit_egress_volume "$3" "$2"', "bash", directory, output, "é" * size],
                    capture_output=True, text=True, check=True,
                )
                if size == 2:
                    self.assertEqual(result.stderr, "")
                else:
                    warning = json.loads(result.stderr)
                    self.assertEqual(warning["event"], "claude_volume_warning")
                    self.assertEqual(warning["tx_bytes"], 40960)
                    self.assertEqual(warning["rx_bytes"], 1)
                    self.assertTrue(warning["verdict"]["alert"])

    def test_background_volume(self):
        with tempfile.TemporaryDirectory() as tmp:
            output = Path(tmp) / "output"
            registry = Path(tmp) / "registry"
            registry.write_text('{"id":"test"}\n')
            result = subprocess.run(
                ["bash", ROOT / "scripts/ai/lib/claude-background-worker.sh",
                 output, "/dev/null", "", registry, "test", "worker", "brief",
                 "bash", "-c", "printf x", "stub", "-p", "x" * 40960],
                capture_output=True, text=True, check=True,
            )
            self.assertEqual(output.read_bytes(), b"x")
            self.assertIn("claude_volume_warning", result.stderr)
            warning = json.loads(result.stderr)
            self.assertEqual(warning["event"], "claude_volume_warning")
            self.assertEqual((warning["tx_bytes"], warning["rx_bytes"]), (40960, 1))

    def test_missing_limits(self):
        self.assertEqual(check_egress_volume_anomaly("grok", 1, 1, {})["action"], "hold")


if __name__ == "__main__":
    unittest.main()
