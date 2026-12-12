#!/usr/bin/env python3
"""Allège la carte .exr d'une lumière cuite (docs/tech/lumiere.md, « Poids des cartes »).

La cuisson écrit des demi-flottants compressés PIZ où tout l'atlas est rempli : les texels hors
des îles des volumes (marge comprise) ne sont jamais lus, mais pèsent autant que les autres. On
les met à zéro, on arrondit la mantisse (6 bits gardés sur 10 : 0,8 % d'écart au plus, moins que
la compression BC6H/ASTC du téléphone) et on réécrit en ZIP, que Godot lit. Rien ne change à
l'écran. Les tranches de la fin que plus personne ne lit (celles des objets peints, retirés des
utilisateurs après la cuisson) sont ôtées : la carte pèse aussi moins en mémoire vidéo.

Usage : alleger.py <utilisateurs.json> <texels.raw> <tranches> <sortie.exr>
(fichiers d'entrée écrits par tools/lumiere/cartes_utilisees.gd). Écrit sur la sortie standard
le nombre de tranches gardées (à reporter dans `slices/vertical` du .import).
"""
from __future__ import annotations

import json
import struct
import sys
import zlib

import numpy as np

## Bits de mantisse retirés (sur 10) [D].
BITS_RETIRES = 4
## Texels gardés autour de chaque île (filtrage bilinéaire, blocs 4 × 4 de la compression) [D].
MARGE = 4


def arrondir(h: np.ndarray, bits: int = BITS_RETIRES) -> np.ndarray:
    """Arrondit la mantisse des demi-flottants au plus proche, sans jamais donner l'infini."""
    u = h.view(np.uint16).astype(np.uint32)
    signe = u & 0x8000
    grandeur = u & 0x7FFF
    if bits > 0:
        grandeur = ((grandeur + (1 << (bits - 1))) >> bits) << bits
    grandeur = np.minimum(grandeur, 0x7BFF)
    return (signe | grandeur).astype(np.uint16).view(np.float16)


def masque(utilisateurs: list, largeur: int, hauteur: int, tranches: int,
        marge: int = MARGE) -> np.ndarray:
    """Vrai sur les texels lus en jeu : le rectangle de chaque utilisateur, plus la marge."""
    cote = hauteur // tranches
    garde = np.zeros((hauteur, largeur), dtype=bool)
    for u in utilisateurs:
        x, y, w, h = u["rect"]
        base = int(u["tranche"]) * cote
        x0 = max(int(np.floor(x * largeur)) - marge, 0)
        y0 = max(int(np.floor(y * cote)) - marge, 0)
        x1 = min(int(np.ceil((x + w) * largeur)) + marge, largeur)
        y1 = min(int(np.ceil((y + h) * cote)) + marge, cote)
        garde[base + y0:base + y1, x0:x1] = True
    return garde


def _attribut(nom: str, genre: str, donnees: bytes) -> bytes:
    return nom.encode() + b"\0" + genre.encode() + b"\0" + struct.pack("<i", len(donnees)) + donnees


def ecrire_exr(chemin: str, rgb: np.ndarray) -> None:
    """EXR demi-flottant B, G, R par lignes, compression ZIP (16 lignes par bloc)."""
    hauteur, largeur, _ = rgb.shape
    canaux = b"".join(c.encode() + b"\0" + struct.pack("<iB3xii", 1, 0, 1, 1) for c in "BGR")
    boite = struct.pack("<4i", 0, 0, largeur - 1, hauteur - 1)
    tete = b"\x76\x2f\x31\x01" + struct.pack("<I", 2)
    tete += _attribut("channels", "chlist", canaux + b"\0")
    tete += _attribut("compression", "compression", bytes([3]))
    tete += _attribut("dataWindow", "box2i", boite)
    tete += _attribut("displayWindow", "box2i", boite)
    tete += _attribut("lineOrder", "lineOrder", bytes([0]))
    tete += _attribut("pixelAspectRatio", "float", struct.pack("<f", 1.0))
    tete += _attribut("screenWindowCenter", "v2f", struct.pack("<ff", 0.0, 0.0))
    tete += _attribut("screenWindowWidth", "float", struct.pack("<f", 1.0)) + b"\0"
    # Chaque ligne : tous les B, puis les G, puis les R.
    plan = np.ascontiguousarray(rgb[:, :, ::-1].transpose(0, 2, 1)).view(np.uint8)
    blocs = []
    for y in range(0, hauteur, 16):
        brut = plan[y:y + 16].reshape(-1)
        t = np.concatenate([brut[0::2], brut[1::2]]).astype(np.int16)
        d = t.copy()
        d[1:] = (t[1:] - t[:-1] + 128) & 0xFF
        z = zlib.compress(d.astype(np.uint8).tobytes(), 9)
        if len(z) >= brut.size:
            z = brut.tobytes()
        blocs.append(struct.pack("<ii", y, len(z)) + z)
    position = len(tete) + 8 * len(blocs)
    table = b""
    for bloc in blocs:
        table += struct.pack("<Q", position)
        position += len(bloc)
    with open(chemin, "wb") as f:
        f.write(tete + table + b"".join(blocs))


def tranches_lues(utilisateurs: list) -> int:
    """Nombre de tranches à garder : jusqu'à la dernière qu'un utilisateur lit (une au moins)."""
    return max([int(u["tranche"]) for u in utilisateurs] + [0]) + 1


def alleger(texels: np.ndarray, utilisateurs: list, tranches: int) -> np.ndarray:
    """Carte allégée : texels non lus à zéro, mantisse arrondie, tranches de la fin ôtées."""
    hauteur, largeur, _ = texels.shape
    garde = masque(utilisateurs, largeur, hauteur, tranches)
    sortie = arrondir(texels)
    sortie[~garde] = 0
    return sortie[:tranches_lues(utilisateurs) * (hauteur // tranches)]


def main(argv: list[str]) -> int:
    if len(argv) != 5:
        print(__doc__, file=sys.stderr)
        return 2
    with open(argv[1], encoding="utf-8") as f:
        info = json.load(f)
    largeur, hauteur = int(info["largeur"]), int(info["hauteur"])
    texels = np.fromfile(argv[2], dtype=np.float16).reshape(hauteur, largeur, 3)
    ecrire_exr(argv[4], alleger(texels, info["utilisateurs"], int(argv[3])))
    print(tranches_lues(info["utilisateurs"]))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
