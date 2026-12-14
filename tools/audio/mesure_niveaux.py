#!/usr/bin/env python3
"""Passe de mixage mesurée : mesure le volume perçu (LUFS) et la crête réelle (dBTP) de chaque
fichier de assets/audio avec ffmpeg (filtre ebur128), puis montre le niveau joué de chaque son
des données (`volume_db` compris) face aux cibles de data/audio/mixage.json.

Usage :
  python3 tools/audio/mesure_niveaux.py              mesure (seulement les fichiers changés) et affiche
  python3 tools/audio/mesure_niveaux.py --tout       remesure tous les fichiers
  python3 tools/audio/mesure_niveaux.py --corriger   règle les volume_db des données sur les cibles
  python3 tools/audio/mesure_niveaux.py --markdown   tableau pour docs/tech/mixage.md

Les mesures sont gardées dans data/audio/niveaux.json (avec l'empreinte de chaque fichier) :
le contrôle de la CI (tools/check_audio.py) les relit sans lancer ffmpeg.
Les fichiers audio ne sont jamais retouchés : seuls les volume_db des données changent.
"""
from __future__ import annotations

import argparse
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import niveaux as nv  # noqa: E402

DOC = ("Mesures des fichiers de assets/audio (tools/audio/mesure_niveaux.py, ffmpeg ebur128) : "
       "lufs_i = volume perçu intégré, lufs_m_max = volume momentané le plus fort (fenêtre "
       "400 ms), crete_dbtp = crête réelle, sha1 = empreinte du fichier mesuré. Fichier généré : "
       "ne pas modifier à la main, relancer l'outil quand un son change.")


def all_audio_files() -> list[str]:
    found = []
    for base, _dirs, files in os.walk(nv.AUDIO_ASSETS):
        for name in files:
            if name.endswith((".ogg", ".wav", ".mp3")):
                rel = os.path.relpath(os.path.join(base, name), nv.ROOT).replace(os.sep, "/")
                found.append("res://" + rel)
    return sorted(found)


def load_mesures() -> dict:
    path = os.path.join(nv.DATA, nv.MESURES)
    if not os.path.exists(path):
        return {}
    with open(path, encoding="utf-8") as f:
        return json.load(f).get("fichiers", {})


def save_mesures(mesures: dict) -> None:
    lines = ["{", f'  "_doc": {json.dumps(DOC, ensure_ascii=False)},', '  "fichiers": {']
    keys = sorted(mesures)
    for i, k in enumerate(keys):
        sep = "," if i < len(keys) - 1 else ""
        lines.append(f"    {json.dumps(k)}: {json.dumps(mesures[k], sort_keys=True)}{sep}")
    lines += ["  }", "}", ""]
    with open(os.path.join(nv.DATA, nv.MESURES), "w", encoding="utf-8") as f:
        f.write("\n".join(lines))


def update_mesures(tout: bool) -> dict:
    old = load_mesures()
    new = {}
    for res in all_audio_files():
        path = nv.res_to_path(res)
        prev = old.get(res)
        if not tout and prev and prev.get("sha1") == nv.sha1(path):
            new[res] = prev
            continue
        print(f"mesure {res}", file=sys.stderr)
        new[res] = nv.measure(path)
    save_mesures(new)
    return new


def table(entries, mesures, mixage, markdown: bool) -> str:
    fams = mixage["familles"]
    rows = []
    for e in entries:
        fam = fams[e["famille"]]
        lvl = nv.played(e, mesures, fam)
        low, high = nv.bounds(e, fam, mixage)
        ok = low <= lvl["lufs"] <= high and lvl["crete_dbtp"] <= mixage["crete_max_dbtp"]
        rows.append((e["id"], e["famille"], lvl["fichier_lufs"], e["volume_db"], lvl["lufs"],
                     lvl["crete_dbtp"], "ok" if ok else "HORS"))
    if markdown:
        out = ["| Son | Famille | Fichier (LUFS) | volume_db | Joué (LUFS) | Crête (dBTP) |",
               "|---|---|---:|---:|---:|---:|"]
        out += [f"| {r[0]} | {r[1]} | {r[2]} | {nv.fmt_db(r[3])} | {r[4]} | {r[5]} |"
                for r in rows]
        return "\n".join(out)
    out = [f"{'son':38} {'famille':12} {'fichier':>8} {'vol':>6} {'joué':>7} {'crête':>6}"]
    out += [f"{r[0]:38} {r[1]:12} {r[2]:8.1f} {r[3]:6.1f} {r[4]:7.1f} {r[5]:6.1f}  {r[6]}"
            for r in rows]
    return "\n".join(out)


def correct(entries, mesures, mixage) -> int:
    """Règle chaque volume_db sur son niveau visé, sans toucher à la mise en page des données."""
    fams = mixage["familles"]
    texts = {rel: open(os.path.join(nv.DATA, rel), encoding="utf-8").read() for rel in nv.SOURCES}
    new_vol = {e["id"]: nv.corrected_volume(e, mesures, fams[e["famille"]], mixage)
               for e in entries}
    changed = 0
    for e in entries:
        v = new_vol[e["id"]]
        if abs(v - e["volume_db"]) >= 0.05:
            texts[e["source"]] = nv.set_volume_text(texts[e["source"]], e["chemin"], v)
            print(f"{e['id']:38} {nv.fmt_db(e['volume_db']):>6} -> {nv.fmt_db(v)}")
            changed += 1
    srcs = {rel: json.loads(text) for rel, text in texts.items()}  # la donnée reste du JSON
    for e in nv.inventory(srcs):  # chaque volume a atterri à sa place, et seulement là
        if abs(e["volume_db"] - new_vol[e["id"]]) > 0.05:
            raise RuntimeError(f"{e['id']} : volume mal écrit")
    for rel, text in texts.items():
        with open(os.path.join(nv.DATA, rel), "w", encoding="utf-8") as f:
            f.write(text)
    return changed


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawTextHelpFormatter)
    ap.add_argument("--tout", action="store_true", help="remesurer tous les fichiers")
    ap.add_argument("--corriger", action="store_true", help="régler les volume_db sur les cibles")
    ap.add_argument("--markdown", action="store_true", help="tableau Markdown")
    ap.add_argument("--ecarts", action="store_true",
                    help="afficher les écarts voulus tirés des volume_db actuels (pour mixage.json)")
    args = ap.parse_args()
    mesures = update_mesures(args.tout)
    mixage = nv.load_json(nv.MIXAGE)
    if args.ecarts:
        print(json.dumps(nv.intended_offsets(nv.inventory(), mixage), ensure_ascii=False))
        return 0
    if args.corriger:
        n = correct(nv.inventory(), mesures, mixage)
        print(f"{n} volume(s) corrigé(s)", file=sys.stderr)
    entries = nv.inventory()
    print(table(entries, mesures, mixage, args.markdown))
    errors = nv.check(entries, mesures, mixage)
    means = nv.family_means(entries, mesures, mixage)
    print("moyennes jouées : " + ", ".join(f"{k} {v}" for k, v in means.items()), file=sys.stderr)
    for err in errors:
        print("  " + err, file=sys.stderr)
    print(f"{len(errors)} erreur(s) de mixage", file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
