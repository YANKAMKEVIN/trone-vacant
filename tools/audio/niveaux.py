"""Niveaux sonores du jeu : inventaire des sons tirés des données, mesure du volume perçu
(norme EBU R128 / ITU-R BS.1770, filtre `ebur128` de ffmpeg) et calcul du niveau joué.

Bibliothèque standard seulement (ffmpeg n'est appelé que pour mesurer). Utilisé par
`tools/audio/mesure_niveaux.py` (mesure et correction) et `tools/check_audio.py` (contrôle CI).
Détail : docs/tech/mixage.md.

Niveau joué = niveau du fichier + `volume_db` de la donnée (les bus restent à 0 dB tant que le
joueur ne touche pas ses réglages ; les sons 3D sont pris à la source, avant l'éloignement).
"""
from __future__ import annotations

import hashlib
import json
import math
import os
import re
import subprocess

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DATA = os.path.join(ROOT, "data")
AUDIO_ASSETS = os.path.join(ROOT, "assets", "audio")
MIXAGE = "audio/mixage.json"
MESURES = "audio/niveaux.json"
SOURCES = ("audio/audio.json", "climat/sons.json", "monde/faune_voix.json")
# Les fichiers de moins de 400 ms n'ont pas de fenêtre « momentanée » complète : on les
# prolonge de silence pour que ffmpeg les mesure (un clic très court reste discret, c'est juste).
PAD_S = 0.5
_FRAME_M = re.compile(r"\bM:\s*(-?[\d.]+|nan|-?inf)\b")
_SUMMARY_I = re.compile(r"^\s*I:\s*(-?[\d.]+) LUFS", re.M)
_SUMMARY_PEAK = re.compile(r"^\s*Peak:\s*(-?[\d.]+|-inf) dBFS", re.M)


def res_to_path(res: str) -> str:
    return os.path.join(ROOT, res.replace("res://", "", 1))


def sha1(path: str) -> str:
    h = hashlib.sha1()
    with open(path, "rb") as f:
        for block in iter(lambda: f.read(1 << 16), b""):
            h.update(block)
    return h.hexdigest()


def _num(text: str) -> float:
    return -math.inf if "inf" in text else float(text)


def parse_ebur128(log: str) -> dict:
    """Résumé d'un journal `ebur128=peak=true:framelog=info` : intégré, momentané max, crête."""
    moments = [float(m) for m in _FRAME_M.findall(log) if m not in ("nan",) and "inf" not in m]
    integrated = _SUMMARY_I.findall(log)
    peak = _SUMMARY_PEAK.findall(log)
    if not integrated or not peak:
        raise ValueError("journal ebur128 incomplet")
    m_max = max(moments) if moments else -120.0
    return {
        "lufs_i": round(_num(integrated[-1]), 1),
        "lufs_m_max": round(max(m_max, -120.0), 1),
        "crete_dbtp": round(max(_num(peak[-1]), -120.0), 1),
    }


def measure(path: str) -> dict:
    """Mesure un fichier avec ffmpeg (volume perçu intégré, momentané max, crête réelle)."""
    cmd = ["ffmpeg", "-nostats", "-hide_banner", "-i", path, "-af",
           f"apad=pad_dur={PAD_S},ebur128=peak=true:framelog=info", "-f", "null", "-"]
    out = subprocess.run(cmd, capture_output=True, text=True, check=True)
    result = parse_ebur128(out.stderr)
    probe = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration",
                            "-of", "csv=p=0", path], capture_output=True, text=True, check=True)
    result["duree_s"] = round(float(probe.stdout.strip() or 0.0), 2)
    result["sha1"] = sha1(path)
    return result


def load_json(rel: str) -> dict:
    with open(os.path.join(DATA, rel), encoding="utf-8") as f:
        return json.load(f)


def inventory(sources: dict[str, dict] | None = None) -> list[dict]:
    """Tous les sons réglés dans les données, avec leur famille de mixage.

    Chaque entrée : id, famille, source (fichier de données), chemin (clés JSON jusqu'à l'objet
    qui porte `volume_db`), fichiers (res://) et volume_db. Une variante d'espèce de la faune
    qui fixe son propre volume_db est une entrée à part entière."""
    src = sources or {rel: load_json(rel) for rel in SOURCES}
    audio, climat, faune = (src[r] for r in SOURCES)
    out: list[dict] = []

    def add(ident, famille, source, chemin, fichiers, volume):
        out.append({"id": ident, "famille": famille, "source": source, "chemin": chemin,
                    "fichiers": fichiers, "volume_db": float(volume)})

    battle = {audio.get("combat", {}).get("musique", ""), *audio.get("combat", {}).get("musiques_de_combat", [])}
    for key, e in audio.get("musiques", {}).items():
        add("musique/" + key, "musique_combat" if key in battle else "musique", SOURCES[0], ["musiques", key], [e["fichier"]],
            e.get("volume_db", 0.0))
    for key, e in audio.get("sons", {}).items():
        files = e.get("fichiers", [])
        if e.get("bus") == "interface":
            fam = "interface"
        elif any("/combat/" in f for f in files):
            fam = "combat"
        elif any("/objets/" in f for f in files):
            fam = "objets"
        elif e.get("boucle"):
            fam = "monde_boucle"
        else:
            fam = "pas"
        add("son/" + key, fam, SOURCES[0], ["sons", key], files, e.get("volume_db", 0.0))
    for key, e in climat.get("boucles", {}).items():
        add("ambiance/" + key, "ambiance", SOURCES[1], ["boucles", key], [e["fichier"]],
            e.get("volume_db", -18.0))
    for key, e in climat.get("ponctuels", {}).items():
        add("ponctuel/" + key, "ponctuel", SOURCES[1], ["ponctuels", key], [e["fichier"]],
            e.get("volume_db", -20.0))
    sons = faune.get("sons", {})
    for key, e in sons.items():
        add("faune/" + key, "faune", SOURCES[2], ["sons", key], [e["fichier"]],
            e.get("volume_db", -10.0))
    for species, events in faune.get("especes", {}).items():
        for event, e in events.items():
            if "volume_db" in e and e.get("son") in sons:
                add(f"faune/{species}.{event}", "faune", SOURCES[2],
                    ["especes", species, event], [sons[e["son"]]["fichier"]], e["volume_db"])
    return out


def file_level(mesure: dict, famille: dict) -> float:
    """Niveau perçu d'un fichier selon la mesure de sa famille (intégré ou momentané max)."""
    return mesure["lufs_i"] if famille["mesure"] == "integre" else mesure["lufs_m_max"]


def played(entry: dict, mesures: dict, famille: dict) -> dict:
    """Niveau joué d'une entrée : moyenne des fichiers (perçu) et pire crête, `volume_db` compris."""
    levels = [file_level(mesures[f], famille) for f in entry["fichiers"]]
    peaks = [mesures[f]["crete_dbtp"] for f in entry["fichiers"]]
    return {
        "lufs": round(sum(levels) / len(levels) + entry["volume_db"], 1),
        "crete_dbtp": round(max(peaks) + entry["volume_db"], 1),
        "fichier_lufs": round(sum(levels) / len(levels), 1),
        "fichier_crete": round(max(peaks), 1),
    }


def target(entry: dict, famille: dict, mixage: dict) -> float:
    """Niveau visé : cible de la famille + écart voulu de l'entrée (`ecarts` de mixage.json,
    la hiérarchie dans la famille : un coup critique plus fort qu'un souffle), borné à la plage."""
    low, high = bounds(entry, famille, mixage)
    wanted = famille["cible_lufs"] + float(mixage.get("ecarts", {}).get(entry["id"], 0.0))
    return min(max(wanted, low), high)


def _half_down(x: float) -> float:
    return math.floor(x * 2.0 + 1e-6) / 2.0


def _half_up(x: float) -> float:
    return math.ceil(x * 2.0 - 1e-6) / 2.0


def corrected_volume(entry: dict, mesures: dict, famille: dict, mixage: dict) -> float:
    """`volume_db` qui amène l'entrée sur son niveau visé sans dépasser la crête permise
    (arrondi au demi-décibel ; vers le bas quand c'est la crête qui limite)."""
    lvl = played(entry, mesures, famille)
    low, high = bounds(entry, famille, mixage)
    vol = round((target(entry, famille, mixage) - lvl["fichier_lufs"]) * 2.0) / 2.0
    # L'arrondi au demi-décibel ne doit pas faire sortir de la plage...
    vol = min(max(vol, _half_up(low - lvl["fichier_lufs"])),
              _half_down(high - lvl["fichier_lufs"]))
    # ... et la crête permise passe avant tout (un son trop crête reste plus bas).
    vol = min(vol, _half_down(float(mixage["crete_max_dbtp"]) - lvl["fichier_crete"]))
    return max(vol, -60.0)


def limiter_plan(entries: list[dict], mesures: dict, mixage: dict,
                 marge_db: float = 0.5) -> dict[str, dict]:
    """Sons bridés par leur crête : pour chaque fichier à retoucher, l'écart crête − niveau
    (`ecart_max`, en dB) qu'il doit tenir pour que son entrée puisse monter à son niveau visé
    sans dépasser la crête permise, et la mesure de niveau qui compte (`mesure` de la famille).

    Raboter la crête d'un son très sec baisse aussi un peu son niveau : c'est donc l'écart
    crête − niveau qui est visé, pas une crête fixe. Le volume voulu est arrondi au demi-décibel
    comme `corrected_volume` ; `marge_db` couvre la crête que l'encodage peut rajouter. Dans une
    entrée à plusieurs fichiers, chacun garde sa place autour de la moyenne. Un fichier partagé
    par plusieurs entrées prend l'écart le plus serré."""
    plan: dict[str, dict] = {}
    ceiling = float(mixage["crete_max_dbtp"])
    for e in entries:
        fam = mixage["familles"][e["famille"]]
        lvl = played(e, mesures, fam)
        want = round((target(e, fam, mixage) - lvl["fichier_lufs"]) * 2.0) / 2.0
        if want <= _half_down(ceiling - lvl["fichier_crete"]):
            continue
        allowed = ceiling - want - marge_db - lvl["fichier_lufs"]  # crête − niveau moyen
        for f in e["fichiers"]:
            level = file_level(mesures[f], fam)
            gap = round(allowed - (level - lvl["fichier_lufs"]), 1)
            if mesures[f]["crete_dbtp"] - level > gap:
                old = plan.get(f)
                if old is None or gap < old["ecart_max"]:
                    plan[f] = {"ecart_max": gap, "mesure": fam["mesure"]}
    return plan


def intended_offsets(entries: list[dict], mixage: dict) -> dict[str, float]:
    """Écarts voulus tirés des volume_db d'origine : dans une famille qui garde ses écarts,
    l'écart de chaque son à la moyenne de sa famille (les volumes avaient été posés à l'aveugle,
    mais leur ordre dit l'intention : un souffle sous un coup, une averse sur une bruine)."""
    out: dict[str, float] = {}
    for name, fam in mixage["familles"].items():
        if not fam.get("garder_ecarts"):
            continue
        members = [e for e in entries if e["famille"] == name]
        if len(members) < 2:
            continue
        mean = sum(e["volume_db"] for e in members) / len(members)
        for e in members:
            off = round((e["volume_db"] - mean) * 2.0) / 2.0
            if off:
                out[e["id"]] = off
    return out


def family_means(entries: list[dict], mesures: dict, mixage: dict) -> dict[str, float]:
    """Niveau joué moyen de chaque famille (pour les rapports entre familles)."""
    sums: dict[str, list[float]] = {}
    for e in entries:
        fam = mixage["familles"].get(e["famille"])
        if fam and all(f in mesures for f in e["fichiers"]):
            sums.setdefault(e["famille"], []).append(played(e, mesures, fam)["lufs"])
    return {k: round(sum(v) / len(v), 1) for k, v in sums.items()}


def check(entries: list[dict], mesures: dict, mixage: dict) -> list[str]:
    """Erreurs de mixage : son hors de la plage de sa famille, crête jouée trop haute, fichier
    non mesuré ou changé depuis la mesure (le contrôle ne lance jamais ffmpeg)."""
    errors: list[str] = []
    familles = mixage["familles"]
    crete_max = float(mixage["crete_max_dbtp"])
    for e in entries:
        fam = familles.get(e["famille"])
        if fam is None:
            errors.append(f"{e['id']} : famille « {e['famille']} » absente de {MIXAGE}")
            continue
        missing = [f for f in e["fichiers"] if f not in mesures]
        if missing:
            errors.append(f"{e['id']} : {missing[0]} non mesuré "
                          "(lancer python3 tools/audio/mesure_niveaux.py)")
            continue
        lvl = played(e, mesures, fam)
        low, high = bounds(e, fam, mixage)
        if not low <= lvl["lufs"] <= high:
            errors.append(f"{e['id']} ({e['source']}) : {lvl['lufs']} LUFS joué, hors de la "
                          f"plage {e['famille']} [{low} ; {high}]")
        if lvl["crete_dbtp"] > crete_max:
            errors.append(f"{e['id']} ({e['source']}) : crête jouée {lvl['crete_dbtp']} dBTP, "
                          f"au-dessus de {crete_max} dBTP (le son sature)")
    means = family_means(entries, mesures, mixage)
    for r in mixage.get("rapports", []):
        a, b = means.get(r["famille"]), means.get(r["reference"])
        if a is None or b is None:
            continue
        if a - b < float(r["ecart_min_lu"]):
            errors.append(f"rapport : {r['famille']} ({a} LUFS en moyenne) devrait être au moins "
                          f"{r['ecart_min_lu']} LU au-dessus de {r['reference']} ({b} LUFS)")
    return errors


def bounds(entry: dict, famille: dict, mixage: dict) -> tuple[float, float]:
    """Plage permise du niveau joué : cible ± tolérance de la famille ; une exception nommée
    dans mixage.json (fichier trop crête pour atteindre la cible) abaisse le plancher."""
    low = famille["cible_lufs"] - famille["tolerance_lu"]
    high = famille["cible_lufs"] + famille["tolerance_lu"]
    exc = mixage.get("exceptions", {}).get(entry["id"])
    if exc:
        low = float(exc["plancher_lufs"])
    return low, high


def set_volume_text(text: str, chemin: list[str], volume: float) -> str:
    """Remplace `volume_db` sur la ligne de l'entrée désignée par ses clés, sans reformater le
    reste du fichier (les données gardent leur mise en page, le diff reste lisible)."""
    pos = 0
    for key in chemin:
        m = re.compile(r'"%s"\s*:\s*\{' % re.escape(key)).search(text, pos)
        if m is None:
            raise KeyError("/".join(chemin))
        pos = m.end()
    end = _object_end(text, pos)
    line = text[pos:end]
    new_line, n = re.subn(r'("volume_db"\s*:\s*)-?\d+(?:\.\d+)?', r"\g<1>%s" % fmt_db(volume),
                          line, count=1)
    if n != 1:
        raise KeyError("/".join(chemin) + " : pas de volume_db dans l'entrée")
    return text[:pos] + new_line + text[end:]


def _object_end(text: str, pos: int) -> int:
    """Position de l'accolade qui ferme l'objet ouvert juste avant [pos] (chaînes ignorées)."""
    depth, i, in_str = 1, pos, False
    while i < len(text):
        c = text[i]
        if in_str:
            if c == "\\":
                i += 1
            elif c == '"':
                in_str = False
        elif c == '"':
            in_str = True
        elif c == "{":
            depth += 1
        elif c == "}":
            depth -= 1
            if depth == 0:
                return i
        i += 1
    raise ValueError("objet JSON non fermé")


def fmt_db(v: float) -> str:
    v = 0.0 if abs(v) < 1e-9 else v
    return f"{v:.1f}"
