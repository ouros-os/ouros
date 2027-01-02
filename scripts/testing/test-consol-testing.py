#!/usr/bin/env python3
"""Test the live oracle and disaster recovery drill."""

import unittest
from importlib.machinery import SourceFileLoader
from pathlib import Path
from types import ModuleType


class TestingCommands(unittest.TestCase):
    def test_cli_package(self):
        cli = Path(__file__).resolve().parents[2] / "nix/modules/core/ouros-cli.nix"
        lines = {line.strip() for line in cli.read_text().splitlines()}
        for command in ("ouros-live-oracle", "ouros-dr-drill"):
            source = "${../../../scripts/testing/" + command + "}"
            self.assertIn(f'install -m 0755 {source} "$out/bin/{command}"', lines)

        for alias, target in (
            ("ouros-oracle", "ouros-live-oracle"),
            ("aq-live-oracle", "ouros-live-oracle"),
            ("aq-dr-drill", "ouros-dr-drill"),
        ):
            self.assertIn(f'ln -sf {target} "$out/bin/{alias}"', lines)

    def test_legacy_imports(self):
        for name, entry in (("live-oracle", "main"), ("dr-drill", "run_drill")):
            path = Path(__file__).with_name("aq-" + name)
            loader = SourceFileLoader(name, str(path))
            module = ModuleType(name)
            module.__file__ = str(path)
            loader.exec_module(module)
            self.assertTrue(callable(getattr(module, entry)))
            self.assertEqual(Path(module.__file__).name, "ouros-" + name)


if __name__ == "__main__":
    unittest.main()
