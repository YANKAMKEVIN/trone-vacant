"""Contrôle reproductible sans fenêtre, sans audio et sans sauvegarde personnelle."""
import os
import shutil
import subprocess
import sys
from pathlib import Path

root = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(root / "tools/qa"))
from campaign_audit import isolated_profile

engine = os.environ.get("GODOT_QA_BIN") or shutil.which("godot")
if not engine:
    raise SystemExit("Indiquer Godot 4 via GODOT_QA_BIN.")
folder = root / "build/qa-campagne/akissi-mains"
folder.mkdir(parents=True, exist_ok=True)
log = folder / "controle.log"
with isolated_profile(root):
    with log.open("w") as output:
        result = subprocess.run(
            [engine, "--headless", "--path", str(root), "--audio-driver", "Dummy",
             "-s", "addons/gut/gut_cmdln.gd",
             "-gconfig=res://art/animation/akissi_mains/controle.json", "-gexit"],
            stdout=output, stderr=subprocess.STDOUT, timeout=120)
report = log.read_text()
invalid = any(word in report for word in ["Ignoring script", "SCRIPT ERROR", "Parse Error"])
print(log)
raise SystemExit(result.returncode if result.returncode else int(invalid or "1/1 passed." not in report))
