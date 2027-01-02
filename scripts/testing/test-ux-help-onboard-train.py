#!/usr/bin/env python3
"""Verify the local Help Center onboarding page."""
from pathlib import Path
import os
from unittest.mock import Mock, patch
import re
import runpy

module = runpy.run_path(str(Path(__file__).resolve().parents[1] / "ai/aq-help-center"))
page = module["HELP_HTML_TEMPLATE"]
for item in ("Quick Start &amp; Onboarding", "CLI &amp; Tools Reference",
             "Training &amp; Security Guides", "event.key === '/'", "query.focus()",
             "Model Onboarding", "Intelligence (Model Lifecycle)", "/v1/models", "tabular-nums"):
    assert item in page, item
assert page.count('type="checkbox"') == 3
local_palette = '<script defer src="/assets/ouros-command-palette.js"></script>'
assert page.count(local_palette) == 1
assert not re.search(r'(?i)https?://(?!127[.]0[.]0[.]1:)|telemetry|<script[^>]+src=', page.replace(local_palette, ''))
root = Path(__file__).resolve().parents[2]
handler = Mock(path="/", command="GET")
with patch.dict(os.environ, DASHBOARD_PORT="19001", LLAMA_PORT="19002"):
    module["HelpHandler"].do_GET(handler)
html = handler.wfile.write.call_args.args[0].decode()
assert ":19001/#" in html and ":19002/v1/models" in html
assert "__DASH__" not in html and "__MODEL__" not in html
panel = re.search(r"byId\('manager'\).href = '[^']+#([\w-]+)'", html).group(1)
assert re.search(fr"""id=["']panel-{panel}["']""", (root / "dashboard.html").read_text()), panel
unit = (root / "nix/modules/services/aq-help-center.nix").read_text()
assert 'DASHBOARD_PORT = toString ports.commandCenterApi;' in unit
assert 'LLAMA_PORT = toString ports.llamaCpp;' in unit
failure = page.split("for (const doc of data.results)", 1)[1].split("} catch {", 1)[1].split("};", 1)[0]
assert "results.append(status)" in failure and "status.textContent" in failure
assert not re.search(r"results\.(textContent|innerHTML|replaceChildren)", failure)
print("PASS Help Center navigation, search, onboarding and local assets")
