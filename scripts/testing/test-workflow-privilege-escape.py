#!/usr/bin/env python3
"""Check workflow privileges, drill credential isolation and incident coverage."""
import json
import os
from pathlib import Path
import re
import runpy
from unittest.mock import patch

import yaml

ROOT = Path(__file__).resolve().parents[2]


def check_workflows():
    workflows = list((ROOT / ".github/workflows").glob("*.yml"))
    if not workflows:
        raise ValueError("No workflows found")
    for path in workflows:
        workflow = yaml.safe_load(path.read_text())
        events = workflow.get("on", workflow.get(True, []))
        privileged = "pull_request_target" in events
        for job in workflow["jobs"].values():
            permissions = job.get("permissions", workflow.get("permissions", {}))
            if privileged and (permissions == "write-all" or permissions.get("contents") == "write"):
                raise ValueError(f"{path}: privileged write")
            for step in [job, *job.get("steps", [])]:
                action = step.get("uses", "").lower()
                if action.startswith("projectdiscovery/nuclei-action@") or re.search(r"@v[0-9]", action):
                    raise ValueError(f"{path}: {action}")
                if privileged and action.startswith("actions/checkout@"):
                    if re.search(r"pull_request\s*\.\s*head", str(step.get("with"))):
                        raise ValueError(f"{path}: untrusted checkout")


def check_drill():
    tokens = dict.fromkeys(("GH_TOKEN", "GITHUB_TOKEN"), "sentinel")
    with patch.dict(os.environ, tokens):
        main = runpy.run_path(str(ROOT / "scripts/security/aq-redteam-drill"))["main"]
        try:
            main(["--help"])
        except SystemExit as exc:
            if exc.code:
                raise
        if tokens.keys() & os.environ.keys():
            raise ValueError("Drill retained GitHub credentials")


if __name__ == "__main__":
    check_workflows()
    check_drill()
    cards = json.loads((ROOT / "config/frontier-claim-cards.json").read_text())
    required = {
        "anthropic-umber-finch-2026-12",
        "xai-grok-cli-repo-exfil-2026",
        "projectdiscovery-neo-nuclei-escape-2026",
    }
    missing = required - {card["id"] for card in cards["cards"]}
    if missing:
        raise ValueError(f"Missing incidents: {missing}")
    print(json.dumps({"ok": True}))
