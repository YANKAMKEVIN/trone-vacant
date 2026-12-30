#!/usr/bin/env python3
"""Audit reproductible : contrôles locaux muets, images uniquement sous Xvfb."""
from __future__ import annotations

import argparse
import json
import os
from pathlib import Path
import shutil
import signal
import subprocess
import time

ROOT = Path(__file__).resolve().parents[2]
REGION_ROUTES = ("chapitre5_puits", "chapitre5_cristal", "chapitre5_epilogue", "chapitre5_region", "chapitre5_region_vent", "chapitre5_kelenga",
                 "chapitre5_conseil", "chapitre5_retour", "chapitre5_reliques", "chapitre5_grenier", "chapitre5_assiatou",
                 "chapitre5_epreuve", "chapitre5_massamba")
THREE_D_ROUTES = REGION_ROUTES + ("prologue_fuite", "chapitre1_entree", "chapitre1_foret", "chapitre1_refuge", "chapitre1_saut")
ROUTES = THREE_D_ROUTES + ("prologue", "chapitre1", "chapitre7", "chapitre7_fourneau", "chapitre11",
          "chapitre14_palais", "chapitre14_palais_couronnement", "chapitre14_palais_exil")
ERRORS = ("ERROR:", "SCRIPT ERROR", "Parse Error", "SHADER ERROR", "BOT ÉCHEC", "Failed to load script", "CADRAGE_NOIR",
          "introuvable dans ce lieu : la scène reprend.")


def command(root: Path, dimension: str, route: str, control: bool, out: Path,
            env: dict[str, str], fps: int = 60) -> list[str]:
    if dimension == "2d" and route in THREE_D_ROUTES:
        raise RuntimeError("Ce parcours de revue est réservé à la 3D")
    engine = shutil.which(env.get("GODOT", "godot"))
    if engine is None:
        raise RuntimeError("Godot introuvable")
    args = [engine, "--audio-driver", "Dummy", "--path", str(root)]
    if control:
        args += ["--headless", "--fixed-fps", str(fps)]
        if dimension == "2d":
            args += ["res://game/deux_d/boot_2d.tscn"]
    else:
        screen = shutil.which(env.get("XVFB", "xvfb-run"))
        if screen is None:
            raise RuntimeError("Xvfb requis : aucune fenêtre native locale autorisée")
        args = [screen, "-a"] + args + ["--resolution", "1170x540", "--disable-vsync", "--fixed-fps", str(fps),
            "-s", f"res://tools/qa/qa{'3d' if dimension == '3d' else ''}_parcours.gd"]
    args += ["--", f"--bot={route}", f"--depart={route}", "--langue=fr"]
    if not control:
        args += ["--vitesse=1", "--max=400", "--dialogues", f"--sortie={out}"]
    return args


def source(root: Path) -> str:
    result = subprocess.run(["git", "rev-parse", "HEAD"], cwd=root,
                            capture_output=True, text=True, check=False)
    return result.stdout.strip() if result.returncode == 0 else "non-versionne"


def run(root: Path, dimension: str, route: str, control: bool = False,
        timeout: int = 900, env: dict[str, str] | None = None, fps: int = 60, output: Path | None = None) -> dict:
    environment = dict(os.environ if env is None else env)
    folder = output if output is not None else root / "build/audit_reference" / ("controle" if control else "natif") / dimension / route
    # Vérifier le garde-fou avant d'effacer une éventuelle preuve précédente.
    args = command(root, dimension, route, control, folder, environment, fps)
    folder.mkdir(parents=True, exist_ok=True)
    # Écarter les anciennes images : un nouveau parcours ne les valide pas à nouveau.
    for old in folder.glob("*.png"):
        old.unlink()
    log = folder / "moteur.log"
    started = time.monotonic()
    timed_out = False
    with log.open("w") as stream:
        process = subprocess.Popen(args, cwd=root, env=environment, stdout=stream,
                                   stderr=subprocess.STDOUT, start_new_session=True)
        try:
            process.wait(timeout=timeout)
            code = process.returncode
        except subprocess.TimeoutExpired:
            timed_out = True
            code = 124
            # Le groupe est créé pour ce seul audit : ferme aussi Godot derrière Xvfb.
            try:
                os.killpg(process.pid, signal.SIGTERM)
            except ProcessLookupError:
                pass
            try:
                process.wait(timeout=5)
            except subprocess.TimeoutExpired:
                os.killpg(process.pid, signal.SIGKILL)
                process.wait()
    text = log.read_text(errors="replace")
    errors = [line for line in text.splitlines() if any(tag in line for tag in ERRORS)]
    succeeded = any(line.startswith("BOT RÉUSSI") for line in text.splitlines())
    images = sorted(p.name for p in folder.glob("*.png"))
    ok = code == 0 and not errors and succeeded and (control or len(images) >= 3)
    report = {"source": source(root), "dimension": dimension, "parcours": route,
              "mode": "headless" if control else "Xvfb", "audio": "Dummy", "cadence_fixe": fps,
              "code": code, "delai_depasse": timed_out, "progression_reussie": succeeded,
              "ok": ok, "captures": images, "erreurs": errors,
              "secondes_reelles": round(time.monotonic() - started, 2),
              "revue_visuelle": "a_faire" if not control else "non_applicable",
              "essai_humain": False, "son_ecoute": False}
    (folder / "audit.json").write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n")
    return report


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--dimension", choices=("2d", "3d"), required=True)
    parser.add_argument("--route", choices=ROUTES, required=True)
    parser.add_argument("--controle", action="store_true")
    parser.add_argument("--fps", type=int, choices=(15, 30, 60), default=60,
                        help="Cadence du banc et du contrôle associé ; pas une mesure de fluidité")
    parser.add_argument("--timeout", type=int, default=900)
    args = parser.parse_args()
    try:
        report = run(ROOT, args.dimension, args.route, args.controle, args.timeout, fps=args.fps)
    except RuntimeError as error:
        parser.exit(2, str(error) + "\n")
    print(json.dumps(report, ensure_ascii=False))
    return 0 if report["ok"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
