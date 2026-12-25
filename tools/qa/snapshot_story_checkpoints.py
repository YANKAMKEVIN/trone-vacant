#!/usr/bin/env python3
"""Extrait les récits canoniques de commits Git pour build_story_checkpoints.gd."""
from __future__ import annotations

import argparse
import io
import json
from pathlib import Path
import subprocess
import tarfile

ROOT = Path(__file__).resolve().parents[2]
DEFAULT_REVISIONS = ("143ef044", "6540ccee")


def snapshot(revision: str) -> dict:
    archive = subprocess.run(
        ["git", "archive", revision, "data/recit", "data/regions"],
        cwd=ROOT, check=True, stdout=subprocess.PIPE,
    ).stdout
    scenes, takes = [], {}
    with tarfile.open(fileobj=io.BytesIO(archive)) as files:
        for member in files:
            name = member.name
            is_scene = name.startswith("data/recit/scenes/") and name.endswith(".json")
            is_takes = name in (
                "data/recit/interpretation_3d.json",
                "data/regions/savanes_interpretation.json",
            )
            if not member.isfile() or not (is_scene or is_takes):
                continue
            stream = files.extractfile(member)
            if stream is None:
                raise ValueError(f"Entrée illisible : {name}")
            data = json.load(stream)
            if is_scene:
                scenes.append(data)
            else:
                takes.update(data.get("scenes", {}))
    if not scenes:
        raise ValueError(f"Aucun récit dans {revision}")
    return {"source": revision, "scenes": sorted(scenes, key=lambda x: x["id"]), "takes": takes}


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--revisions", nargs="+", default=DEFAULT_REVISIONS)
    parser.add_argument("--output", type=Path, default=ROOT / "build/qa-campagne/reprise-ch3/sources-legacy.json")
    args = parser.parse_args()
    result = {"versions": [snapshot(revision) for revision in args.revisions]}
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(result, ensure_ascii=False), encoding="utf-8")
    print(args.output)


if __name__ == "__main__":
    main()
