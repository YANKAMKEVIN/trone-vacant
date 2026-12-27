#!/usr/bin/env python3
"""Sort des modèles du décor les images que Godot a déjà extraites à côté, sans rien réencoder.

À l'import, Godot extrait chaque image contenue dans `<nom>.glb` vers `<nom>_<image>.jpg` et n'affiche
que cette copie : l'octet embarqué ne sert plus et compte deux fois dans `assets/`. L'outil remplace
l'image embarquée par une adresse vers sa copie, seulement si les deux sont identiques à l'octet près.

    python3 tools/assets/textures_externes.py                 # contrôle : liste les doublons restants
    python3 tools/assets/textures_externes.py --ecrire [chemins]
"""
from __future__ import annotations

import json
import struct
import sys
from pathlib import Path
from urllib.parse import quote

RACINE = Path(__file__).resolve().parents[2]
# Les personnages gardent leurs images : les outils de visage et de coiffure les relisent dans le GLB.
# Exception : les deux modèles qui ne servent qu'à leurs animations.
DOSSIERS = ("assets/decor", "assets/animations")
MODELES = ("assets/personnages/kame/kame_lance.glb",)


def lire(chemin: Path) -> tuple[dict, bytes]:
    data = chemin.read_bytes()
    taille = struct.unpack_from("<I", data, 12)[0]
    return json.loads(data[20:20 + taille]), data[28 + taille:]


def copie(chemin: Path, octets: bytes) -> Path | None:
    """L'image extraite à côté du modèle, identique à l'octet près."""
    for voisin in sorted(chemin.parent.glob(f"{chemin.stem}_*")):
        if voisin.suffix in (".jpg", ".jpeg", ".png") and voisin.stat().st_size == len(octets) \
                and voisin.read_bytes() == octets:
            return voisin
    return None


def doublons(chemin: Path, gltf: dict, corps: bytes) -> dict[int, Path]:
    out = {}
    for index, image in enumerate(gltf.get("images", [])):
        if "bufferView" in image:
            vue = gltf["bufferViews"][image["bufferView"]]
            debut = vue.get("byteOffset", 0)
            trouve = copie(chemin, corps[debut:debut + vue["byteLength"]])
            if trouve:
                out[index] = trouve
    return out


def _references(objet) -> list[dict]:
    """Tous les dictionnaires du document qui désignent un `bufferView`."""
    out = []
    if isinstance(objet, dict):
        if isinstance(objet.get("bufferView"), int):
            out.append(objet)
        for valeur in objet.values():
            out += _references(valeur)
    elif isinstance(objet, list):
        for valeur in objet:
            out += _references(valeur)
    return out


def sortir(chemin: Path) -> int:
    """Réécrit le modèle sans ses doublons ; rend les octets gagnés."""
    gltf, corps = lire(chemin)
    trouves = doublons(chemin, gltf, corps)
    if not trouves:
        return 0
    avant = chemin.stat().st_size
    for index, voisin in trouves.items():
        image = gltf["images"][index]
        del image["bufferView"]
        image.pop("mimeType", None)
        image["uri"] = quote(voisin.name)
    refs = _references({k: v for k, v in gltf.items() if k != "bufferViews"})
    gardes = sorted({r["bufferView"] for r in refs})
    sortie, vues = bytearray(), []
    for ancien in gardes:
        vue = dict(gltf["bufferViews"][ancien])
        debut = vue.get("byteOffset", 0)
        sortie += b"\0" * (-len(sortie) % 4)
        vue["byteOffset"] = len(sortie)
        sortie += corps[debut:debut + vue["byteLength"]]
        vues.append(vue)
    for ref in refs:
        ref["bufferView"] = gardes.index(ref["bufferView"])
    sortie += b"\0" * (-len(sortie) % 4)
    gltf["bufferViews"] = vues
    gltf["buffers"] = [{"byteLength": len(sortie)}]
    entete = json.dumps(gltf, separators=(",", ":"), ensure_ascii=False).encode()
    entete += b" " * (-len(entete) % 4)
    chemin.write_bytes(struct.pack("<4sII", b"glTF", 2, 28 + len(entete) + len(sortie))
                       + struct.pack("<I4s", len(entete), b"JSON") + entete
                       + struct.pack("<I4s", len(sortie), b"BIN\0") + sortie)
    return avant - chemin.stat().st_size


def modeles() -> list[Path]:
    return sorted([p for d in DOSSIERS for p in (RACINE / d).rglob("*.glb")] + [RACINE / m for m in MODELES])


def restes(chemins: list[Path] | None = None) -> list[Path]:
    """Modèles qui embarquent encore une image déjà posée à côté."""
    return [p for p in (modeles() if chemins is None else chemins) if doublons(p, *lire(p))]


def main(argv: list[str]) -> int:
    chemins = [Path(a).resolve() for a in argv if not a.startswith("--")] or modeles()
    if "--ecrire" in argv:
        print(f"{sum(sortir(p) for p in chemins) / 1e6:.1f} Mo gagnés")
        return 0
    trouves = restes(chemins)
    for p in trouves:
        print(f"{p} : image embarquée et extraite en double (--ecrire)", file=sys.stderr)
    return 1 if trouves else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
