#!/usr/bin/env python3
"""Purpose: Verify Nix store min-free/max-free and daily GC headroom defaults."""
import subprocess
import unittest
from pathlib import Path


BASE = Path(__file__).resolve().parents[2] / "nix/modules/core/base.nix"


class HostHeadroomTest(unittest.TestCase):
    def test_defaults(self):
        source = BASE.read_text()
        for section, assignments in {
            "nix.settings": (
                "min-free = lib.mkDefault (30 * 1024 * 1024 * 1024);",
                "max-free = lib.mkDefault (60 * 1024 * 1024 * 1024);",
            ),
            "nix.gc": (
                'dates = lib.mkDefault "daily";',
                'options = lib.mkDefault "--delete-older-than 3d";',
            ),
        }.items():
            block = source.split(section + " = {", 1)[1].split("};", 1)[0]
            lines = [line.strip() for line in block.splitlines()]
            for assignment in assignments:
                self.assertIn(assignment, lines)

    def test_parse(self):
        subprocess.run(["nix-instantiate", "--parse", BASE], check=True,
                       stdout=subprocess.DEVNULL)


if __name__ == "__main__":
    unittest.main()
