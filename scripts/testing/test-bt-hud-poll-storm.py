#!/usr/bin/env python3
"""Check passive BlueZ polling, cache expiry and BLE HID defaults."""

import json
import runpy
import shutil
import tempfile
import subprocess
import unittest
from pathlib import Path
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]


class BluetoothTest(unittest.TestCase):
    def test_poll(self):
        def load():
            return runpy.run_path(str(ROOT / "scripts/system/ouros-quickshell-telemetry"))["_read_bluetooth"]
        objects = {"/adapter": {"org.bluez.Adapter1": {"Powered": {"data": True}}}}
        for index in range(3):
            properties = dict(Address=str(index), Name="Mouse", Paired=index < 2,
                              Connected=index != 1, Icon="input-mouse")
            objects[f"/device{index}"] = {
                "org.bluez.Device1": {k: {"data": v} for k, v in properties.items()}
            }
        output = json.dumps({"type": "a{oa{sa{sv}}}", "data": [objects]})
        run = unittest.mock.Mock(side_effect=[(1, output), (0, "{"), (0, output), (0, output)])
        with tempfile.TemporaryDirectory() as directory, \
             patch.dict("os.environ", XDG_RUNTIME_DIR=directory, OUROS_BT_REFRESH="0", OUROS_BT_CACHE_PATH=str(Path(directory) / "cache"), OUROS_BT_POLL_TTL_S="15"), \
             patch("time.monotonic", side_effect=[0, 0, 0, 14.99, 15]):
            read, second = load(), load()
            read.__globals__["_run"] = second.__globals__["_run"] = run
            for _ in range(2):
                self.assertFalse(read()["powered"])
                self.assertFalse((Path(directory) / "cache").exists())
            run.reset_mock()
            state = read()
            self.assertTrue(state["powered"])
            self.assertEqual(len(state["paired"]), 2)
            self.assertEqual(state["connected_count"], 1)
            self.assertEqual(state["paired"][0]["icon"], "input-mouse")
            self.assertEqual(second(), state)
            run.assert_called_once_with([
                "busctl", "--json=short", "call", "org.bluez", "/",
                "org.freedesktop.DBus.ObjectManager", "GetManagedObjects",
            ], timeout=0.5)
            read()
            self.assertEqual(run.call_count, 2)

    def test_refresh(self):
        read = runpy.run_path(str(ROOT / "scripts/system/ouros-quickshell-telemetry"))["_read_bluetooth"]
        def snapshot(powered):
            return 0, json.dumps({"data": [{"/adapter": {
                "org.bluez.Adapter1": {"Powered": {"data": powered}}
            }}]})

        run = unittest.mock.Mock(side_effect=[snapshot(True), snapshot(False)])
        read.__globals__["_run"] = run
        with tempfile.TemporaryDirectory() as directory, patch.dict(
            "os.environ", XDG_RUNTIME_DIR=directory, OUROS_BT_CACHE_PATH="", OUROS_BT_REFRESH="0"
        ):
            self.assertTrue(read()["powered"])
            with patch.dict("os.environ", OUROS_BT_REFRESH="1"):
                self.assertFalse(read()["powered"])
            self.assertFalse(read()["powered"])
            self.assertEqual(run.call_count, 2)

    def test_nix(self):
        hud = ROOT / "nix/home/base.nix"
        subprocess.run(["nix-instantiate", "--parse", hud], stdout=subprocess.DEVNULL, check=True)
        source = hud.read_text()
        self.assertIn('root.refreshTelemetry(actionProc.command[0] === "bluetoothctl")', source)
        self.assertIn('[root.telemetryBin, "--refresh-bt"]', source)
        path = ROOT / "nix/modules/hardware/bluetooth-hid-stability.nix"
        if shutil.which("nix-instantiate"):
            subprocess.run(["nix-instantiate", "--parse", path], stdout=subprocess.DEVNULL, check=True)
        self.assertIn("MaxConnectionInterval = lib.mkDefault 15;", path.read_text())
        self.assertIn("ConnectionSupervisionTimeout = lib.mkDefault 600;", path.read_text())


if __name__ == "__main__":
    unittest.main()
