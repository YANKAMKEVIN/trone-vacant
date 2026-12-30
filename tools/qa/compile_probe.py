#!/usr/bin/env python3
"""Compiler un probe avec les autoloads, sans lancer sa scène ni ouvrir le profil personnel."""
from __future__ import annotations

import argparse
import json
from pathlib import Path
import shutil
import subprocess
import tempfile

from campaign_audit import isolated_profile
from reference_audit import ERRORS

MARKER = "QA_SCRIPT_COMPILED"


def compile_probe(root: Path, script: str, *, engine: str | None = None,
                  timeout: int = 120) -> dict:
    root = root.resolve()
    target = (root / script.removeprefix("res://")).resolve()
    relative = target.relative_to(root)
    if target.suffix != ".gd" or not target.is_file() or not (root / "project.godot").is_file():
        raise ValueError("Projet ou script QA absent")
    engine = engine or shutil.which("godot")
    if not engine:
        raise RuntimeError("Godot introuvable")
    build = root / "build"
    build.mkdir(exist_ok=True)
    with tempfile.NamedTemporaryFile(mode="w", prefix="qa_compile_", suffix=".gd",
                                     dir=build, delete=False) as stream:
        entry = Path(stream.name)
        resource = json.dumps("res://" + relative.as_posix(), ensure_ascii=False)
        stream.write('extends SceneTree\nfunc _init():_check.call_deferred()\nfunc _check():\n'
                     f' var script=load({resource})\n'
                     ' if script==null or not script.can_instantiate():quit(1);return\n'
                     f' print("{MARKER}");quit(0)\n')
    try:
        # L’override existe AVANT Godot : Saves._ready ne peut ouvrir le profil du joueur.
        with isolated_profile(root):
            args = [engine, "--headless", "--path", str(root), "--audio-driver", "Dummy",
                    "-s", "res://" + entry.relative_to(root).as_posix()]
            result = subprocess.run(args, capture_output=True, text=True, timeout=timeout)
            log = result.stdout + result.stderr
            if result.returncode or MARKER not in log or any(tag in log for tag in ERRORS):
                raise RuntimeError("Compilation QA refusée :\n" + log)
            return {"ok": True, "script": relative.as_posix(), "profil_qa_isole": True,
                    "headless": True, "audio": "Dummy", "journal": log}
    finally:
        entry.unlink(missing_ok=True)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, required=True)
    parser.add_argument("script")
    args = parser.parse_args()
    print(json.dumps(compile_probe(args.root, args.script), ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
