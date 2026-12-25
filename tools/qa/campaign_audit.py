#!/usr/bin/env python3
"""Contrôles 3D de campagne, séquentiels, headless et muets ; aucune note artistique."""
from __future__ import annotations

import argparse
from contextlib import contextmanager
from datetime import datetime, timezone
import json
from pathlib import Path
import os

import reference_audit as audit

MAIN = ("prologue",) + tuple("chapitre12_capitale" if i == 12 else f"chapitre{i}_region" for i in range(1, 15)) + ("chapitre14_palais_region",)
BRANCHES = ("chapitre5_region_vent", "chapitre6_region_jour", "chapitre7_region_fourneau",
            "chapitre8_region_paix", "chapitre9_region_racheter", "chapitre10_region_renvoi",
            "chapitre14_palais_couronnement", "chapitre14_palais_exil")


@contextmanager
def isolated_profile(root: Path):
    """Ne jamais écraser une configuration appartenant à un autre travail."""
    path = root / "override.cfg"
    contents = ('[application]\nconfig/use_custom_user_dir=true\n'
                f'config/custom_user_dir_name="CodexCampaignQA_{os.getpid()}"\n')
    with path.open("x") as stream:
        stream.write(contents)
    try:
        yield
    finally:
        if path.exists() and path.read_text() == contents:
            path.unlink()


def manifest(root: Path, routes: tuple[str, ...]) -> None:
    for route in routes:
        for folder in ("bot", "debug_start"):
            path = root / "data" / folder / f"{route}.json"
            if not path.is_file():
                raise ValueError(f"Parcours incomplet : {path}")
            json.loads(path.read_text())


def summary(source: str, routes: tuple[str, ...], results: list[dict]) -> dict:
    return {"source": source, "parcours_demandes": routes, "resultats": results,
            "ok": len(results) == len(routes) and all(r["ok"] for r in results),
            "enchainement_sans_reinitialisation": False,
            "revue_visuelle": "a_faire", "son_ecoute": False,
            "essai_humain": False, "note_artistique": None}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--branches", action="store_true", help="Ajouter huit variantes de choix/fins")
    parser.add_argument("--routes", help="Sous-ensemble explicite, séparé par des virgules")
    parser.add_argument("--timeout", type=int, default=900, help="Délai réel par parcours")
    args = parser.parse_args()
    root = audit.ROOT
    routes = MAIN + (BRANCHES if args.branches else ())
    if args.routes:
        routes = tuple(args.routes.split(","))
        if any(route not in MAIN + BRANCHES for route in routes):
            parser.error("Parcours hors manifeste de campagne")
    manifest(root, routes)
    source = audit.source(root)
    stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    out = root / "build/qa-campagne" / f"{stamp}-{source[:8]}"
    out.mkdir(parents=True, exist_ok=False)
    results: list[dict] = []
    report = out / "campagne.json"
    report.write_text(json.dumps(summary(source, routes, results), ensure_ascii=False, indent=2))
    with isolated_profile(root):
        for route in routes:
            result = audit.run(root, "3d", route, control=True, timeout=args.timeout,
                               output=out / route)
            results.append(result)
            report.write_text(json.dumps(summary(source, routes, results), ensure_ascii=False, indent=2))
            print(f"{'OK' if result['ok'] else 'ÉCHEC'} {route} ({result['secondes_reelles']} s)", flush=True)
    print(report, flush=True)
    return 0 if all(result["ok"] for result in results) else 1


if __name__ == "__main__":
    raise SystemExit(main())
