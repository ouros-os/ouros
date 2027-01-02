#!/usr/bin/env python3
"""Tests for ouros-frontier-triage claim-card scoring and retroactive re-evaluation."""

import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CLI = ROOT / "scripts/ai/ouros-frontier-triage"
REGISTRY = "config/frontier-claim-cards.json"


class Triage(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        (self.root / "config").mkdir()
        self.data = json.loads((ROOT / REGISTRY).read_text())
        self.card = self.data["cards"][0]

    def cli(self, *args, real=False, fail=False):
        command = [sys.executable, CLI, *args]
        if not real:
            (self.root / REGISTRY).write_text(json.dumps(self.data))
        command.extend(["--repo-root", str(ROOT if real else self.root)])
        env = os.environ.copy()
        env.pop("OUROS_REPO_ROOT", None)
        result = subprocess.run(command, check=False, capture_output=True, text=True, cwd=self.root, env=env)
        self.assertEqual(result.returncode != 0, fail, result.stderr)
        return result.stderr if fail else result.stdout

    def test_topics(self):
        domains = json.loads(self.cli("--topics", "--json", real=True))
        self.assertEqual(set(domains), {
            "agentic_protocols",
            "ml_rsi_evolution",
            "parity_and_evals",
            "local_inference",
            "supply_chain_and_pqc",
            "formal_assurance",
            "os_and_hardening",
            "privacy_and_opsec",
            "devex_and_factory",
            "sovereign_ecosystems",
            "software_meta_factory",
            "human_intent_and_sovereignty",
            "ci_cd_and_systems_engineering",
            "data_storage_and_memory",
            "networking_and_packet_telemetry",
            "hardware_energy_and_edge",
            "monitoring_observability_and_alerting",
        })
        taxonomy = json.loads((ROOT / "config/frontier-topic-taxonomy.json").read_text())
        self.assertEqual(taxonomy["adversarial_and_failure_signals"], [
            "postmortem", "root-cause", "cve", "bypass", "sandbox-escape",
            "anti-pattern", "regression",
        ])
        for domain in domains.values():
            topics = domain["topics"]
            self.assertEqual(len(topics), len(set(topics)))
        for name, required in {
            "agentic_protocols": {"utcp", "agent-skills", "agent-plugins"},
            "ml_rsi_evolution": {"recursive-self-improvement", "dspy", "grpo"},
            "devex_and_factory": {"mergiraf"},
        }.items():
            self.assertLessEqual(required, set(domains[name]["topics"]))
        filtered = self.cli("--topics", "--domain", "devex_and_factory", "--json", real=True)
        self.assertEqual(json.loads(filtered), {"devex_and_factory": domains["devex_and_factory"]})
        self.cli("--topics", "--domain", "unknown", real=True, fail=True)

    def test_hygiene(self):
        subprocess.run(["git", "init", "-q"], cwd=self.root, check=True)
        (self.root / ".gitignore").write_text(".agents/delegation/*/\n")
        (self.root / ".agent").mkdir(exist_ok=True)
        for name in ("CLAUDE.md", "AGENTS.md", ".agent/GEMINI.md", ".agent/CODEX.md", ".agent/LOCAL-AGENT.md"):
            (self.root / name).write_bytes(b"x" * 16000)
        for size, code in ((16000, 0), (16001, 1), (24001, 1)):
            (self.root / "AGENTS.md").write_bytes(b"x" * size)
            result = subprocess.run([sys.executable, CLI, "--repo-root", self.root, "--hygiene-audit", "--json"],
                                    capture_output=True, check=False)
            self.assertEqual(result.returncode, code, result.stderr)
            report = json.loads(result.stdout)
            self.assertEqual(report["rule_bytes"]["AGENTS.md"], size)
            self.assertEqual("AGENTS.md" in report["hard_failures"], size > 24000)
            self.assertTrue(all(report["ignored"].values()))

    def test_copilot(self):
        content = (ROOT / ".github/copilot-instructions.md").read_bytes()
        self.assertLess(len(content), 6000)
        for term in ("Rule 13", "Rule 12", "archive", "nix/modules/core/options.nix", "personal usernames",
                     "personal paths", "ruff check", "basedpyright", "nix fmt", "independent cross-model review"):
            self.assertIn(term, content.decode())

    def test_ttl(self):
        features = [{"feature": label, "date": stamp} for label, stamp in (
            ("AI", "2026-11-29"), ("Nix", "2026-09-30"),
            ("security", "2026-11-30"), ("OS", "2026-10-01"),
        )]
        (self.root / "config/activation-manifest.json").write_text(json.dumps({"features": features}))
        report = json.loads(self.cli("--ttl-audit", "--now", "2026-12-29", "--json"))
        self.assertEqual(report["due_for_reeval"], 2)
        self.assertEqual([row["tier"] for row in report["due"]], ["fast_30d", "core_90d"])

    def test_budget(self):
        path = self.root / "checkpoint.json"
        for used, total, status, code in [(1, 5, "within_budget", 0), (2, 5, "over_budget", 1),
                                          (1, None, "unknown_baseline", 0)]:
            path.write_text(json.dumps({"rsi_slices": used, "total_slices": total}))
            result = subprocess.run([sys.executable, CLI, "--rsi-budget-check", "--json",
                                     "--checkpoint", path], capture_output=True, check=False)
            self.assertEqual(result.returncode, code)
            self.assertEqual(json.loads(result.stdout)["status"], status)

        for total in (0, False):
            path.write_text(json.dumps({"rsi_slices": 3 if total == 0 and type(total) is int else 1,
                                        "total_slices": total}))
            self.cli("--rsi-budget-check", "--json", "--checkpoint", str(path), fail=True)

    def test_dry_run(self):
        result = subprocess.run([sys.executable, ROOT / "scripts/system/ouros-live-flush", "--dry-run", "--json"],
                                capture_output=True, check=True)
        self.assertEqual(result.stderr, b"")
        self.assertTrue(json.loads(result.stdout)["dry_run"])

    def test_hooks(self):
        for name in ("ai/aq-radar-ingest", "system/ouros-live-flush"):
            source = (ROOT / "scripts" / name).read_text()
            compile(source, name, "exec")
            self.assertIn('"--reeval-all", "--include-shipped", "--json"', source)
            self.assertIn("skip: triage script not found", source)

    def test_real(self):
        self.cli("--check", real=True)
        self.assertIsInstance(json.loads(self.cli("--diff-prds", "--json", real=True)), list)

    def test_adopted(self):
        self.card["status"] = "adopted"
        for value in ("", "   "):
            with self.subTest(value=value):
                self.card["supersedes"] = value
                self.assertIn("supersedes", self.cli("--check", fail=True))

    def test_bounds(self):
        self.card["scores"]["effort"] = 6
        self.assertIn("effort", self.cli("--check", fail=True))

    def test_rank(self):
        cards = self.data["cards"][:4]
        self.data["cards"] = cards
        for card, tier, effort in zip(cards, "ABBA", (5, 2, 1, 4), strict=True):
            card["class"] = tier
            card["scores"]["effort"] = effort
        rows = json.loads(self.cli("--rank", "--json"))
        self.assertEqual([r["id"] for r in rows], [cards[i]["id"] for i in (3, 0, 2, 1)])

    def test_diff(self):
        agent = self.root / ".agent"
        agent.mkdir()
        self.card["class"] = "B"
        name = self.card["target_prds"][0]
        (agent / name).write_text("status: active\n" + "\n" * 24 + "Status: Completed")
        (agent / "WORKAROUND-REGISTER.md").write_text(
            f"## [FIXED] {self.card['supersedes']}\n## [OPEN] {self.card['supersedes']}")
        rows = json.loads(self.cli("--diff-prds", "--json"))
        self.assertEqual(rows[0]["prd"], name)
        self.assertEqual(len(rows), 2)
        self.assertTrue(rows[1]["workaround"].endswith(":2"))
        self.assertIn("Compress", rows[1]["action"])
        for status in ("**Status:** Retired", "- **Status:** Completed", "- **Status**: Archived"):
            with self.subTest(status=status):
                (agent / name).write_text(status)
                rows = json.loads(self.cli("--diff-prds", "--json"))
                self.assertFalse(any(row.get("prd") == name for row in rows))


    def test_lifecycle(self):
        agent = self.root / ".agent"
        agent.mkdir()
        self.card.update(target_subsystem="widget", supersedes="manual widget", **{"class": "A"})
        (agent / self.card["target_prds"][0]).write_text("**Status:** Completed")
        (agent / "WORKAROUND-REGISTER.md").write_text("## Manual widget")
        (self.root / "config/activation-manifest.json").write_text(
            json.dumps({"features": [{"id": "widget"}]}))
        rows = json.loads(self.cli("--reeval-all", "--include-shipped", "--json"))
        self.assertEqual({r["action"] for r in rows}, {
            "REOPEN_SUPERSEDE", "CHALLENGE_SHIPPED_CODE", "COLLAPSE_WORKAROUND"})
        self.data["cards"] = [self.card]
        rows = json.loads(self.cli("--reeval-all", "--json"))
        self.assertEqual({r["stratum"] for r in rows}, {"workaround"})
        status = self.card["status"]
        for excluded in ("adopted", "watchlist"):
            self.card["status"] = excluded
            self.assertEqual(json.loads(self.cli("--reeval-all", "--include-shipped", "--json")), [])
        self.card["status"] = status
        out = self.root / "drafts"
        args = ("--trigger-pivots", "--include-shipped", "--out-dir", str(out), "--json")
        self.card["evidence_tier"] = "paper"
        self.assertTrue(all(r["action"] == "SHADOW_BAKEOFF_REQUIRED"
                            for r in json.loads(self.cli(*args))))
        self.assertFalse(out.exists())
        for tier, grade in (("poc", "A"), ("production", "B")):
            self.card.update(id=tier, evidence_tier=tier, **{"class": grade})
            self.cli(*args, "--dry-run")
            rows = json.loads(self.cli(*args))
            self.assertEqual(len(rows), 3)
            for row in rows:
                body = (out / f"PIVOT-{tier}-{row['dedup_key']}.md").read_text()
                for word in ("DRAFT_PIVOT", "Given", "When", "Then", "Proof Gate", "Rollback Plan"):
                    self.assertIn(word, body)
            self.assertTrue(all(r["skipped_existing"] for r in json.loads(self.cli(*args))))
        self.assertEqual(len(list(out.iterdir())), 6)


if __name__ == "__main__":
    unittest.main()
