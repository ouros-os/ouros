#!/usr/bin/env python3
"""Check canonical CLI syntax and compatibility dispatch."""
import importlib.machinery
import importlib.util
import tempfile
import os
import subprocess
from pathlib import Path

AI = Path(__file__).resolve().parents[1] / "ai"

for name in ("qa", "hints", "prime", "resume"):
    target = AI / f"ouros-{name}"
    shim = AI / f"aq-{name}"
    for path in (target, shim):
        assert path.is_file() and os.access(path, os.X_OK), path
        if name == "qa":
            subprocess.run(["bash", "-n", path], check=True)
        else:
            compile(path.read_bytes(), str(path), "exec")
    source = shim.read_text()
    if name == "qa":
        assert f'/ouros-{name}" "$@"' in source and "exec bash " in source
        subprocess.run(["bash", str(shim), "--help"], check=True, stdout=subprocess.DEVNULL)
    else:
        assert f'runpy.run_path(str(Path(__file__).resolve().with_name("ouros-{name}")), run_name="__main__")' in source

print("PASS: four canonical CLIs and compatibility shims")

with tempfile.TemporaryDirectory() as directory:
    for name in ("qa", "hints", "prime", "resume"):
        link = Path(directory) / f"aq-{name}"
        link.symlink_to(AI / link.name)
        result = subprocess.run([link, "--help"], capture_output=True, text=True)
        output = result.stdout + result.stderr
        assert result.returncode == 0, output
        assert output.strip(), link
        print(f"PASS: {link.name} symlink --help")

    loader = importlib.machinery.SourceFileLoader("aq_hints", str(Path(directory) / "aq-hints"))
    spec = importlib.util.spec_from_loader(loader.name, loader)
    module = importlib.util.module_from_spec(spec)
    loader.exec_module(module)
    assert module._exports
    print("PASS: aq-hints symlink import")
