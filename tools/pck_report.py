#!/usr/bin/env python3
"""Ce que contient un APK (ou un .pck) de Godot : poids par famille, et plus gros fichiers.

Usage : tools/pck_report.py build/trone-vacant-debug.apk   (ou un fichier .pck)
Sert à comprendre un APK qui grossit : textures compressées (etc2), cartes de lumière, modèles
(scn), tableaux et portraits (ctex), sons. Les noms viennent du répertoire du .pck : un fichier
importé s'y appelle `.godot/imported/<source>-<somme>.<format>`.
"""
from __future__ import annotations

import collections
import io
import struct
import sys
import zipfile


def read_pck(stream) -> list[tuple[str, int]]:
    """Liste (chemin, taille) des fichiers d'un .pck Godot 4 (format 2 ou 3)."""
    if stream.read(4) != b"GDPC":
        raise ValueError("pas un .pck Godot")
    stream.read(4 + 16)  # version du format, version de Godot, drapeaux
    _base, directory = struct.unpack("<QQ", stream.read(16))
    stream.seek(directory)
    count, = struct.unpack("<I", stream.read(4))
    entries: list[tuple[str, int]] = []
    for _ in range(count):
        length, = struct.unpack("<I", stream.read(4))
        path = stream.read(length).rstrip(b"\0").decode("utf-8", "replace")
        _offset, size = struct.unpack("<QQ", stream.read(16))
        stream.read(20)  # somme md5 et drapeaux
        entries.append((path, size))
    return entries


def family(path: str) -> str:
    name = path.rsplit("/", 1)[-1]
    if ".godot/imported/" not in path:
        return "fichiers du projet (données, scripts)"
    if ".exr-" in name:
        return "cartes de lumière cuite (exr)"
    if name.endswith((".etc2.ctex", ".astc.ctex")):
        return "textures 3D compressées (etc2/astc)"
    if name.endswith(".ctex"):
        return "images 2D, tableaux, portraits (ctex)"
    if name.endswith(".scn"):
        return "modèles 3D (glb → scn)"
    if "oggvorbis" in name or "mp3" in name or "wav" in name:
        return "sons"
    return "autres importés"


def load(path: str) -> list[tuple[str, int]]:
    if not zipfile.is_zipfile(path):
        with open(path, "rb") as f:
            return read_pck(f)
    with zipfile.ZipFile(path) as z:
        # Le paquet n'a pas toujours l'extension .pck dans l'APK : on cherche le plus gros
        # fichier qui commence par « GDPC ».
        for info in sorted(z.infolist(), key=lambda i: -i.file_size):
            with z.open(info) as f:
                if f.read(4) != b"GDPC":
                    continue
            with z.open(info) as f:
                return read_pck(io.BytesIO(f.read()))
    raise ValueError("aucun .pck dans l'APK")


def report(entries: list[tuple[str, int]], top: int = 8) -> str:
    families: collections.Counter[str] = collections.Counter()
    for path, size in entries:
        families[family(path)] += size
    total = sum(families.values())
    lines = [f"Contenu du paquet : {total / 1048576:.0f} Mo (avant compression de l'APK)"]
    for name, size in families.most_common():
        lines.append(f"  {size / 1048576:7.1f} Mo  {name}")
    lines.append(f"Plus gros fichiers ({top}) :")
    for path, size in sorted(entries, key=lambda e: -e[1])[:top]:
        lines.append(f"  {size / 1048576:7.2f} Mo  {path.rsplit('/', 1)[-1]}")
    return "\n".join(lines)


def main(argv: list[str]) -> int:
    if len(argv) < 2:
        print(__doc__)
        return 2
    print(report(load(argv[1])))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
