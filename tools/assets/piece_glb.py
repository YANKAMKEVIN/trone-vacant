"""Pièces de décor bâties par le calcul (numpy seul, sans Blender) pour la matière des régions
(`game/world/wind_kit.gdshader`) : couleur dans les sommets, UV = (métal, 1 - lueur lue par le jeu).
Même fichier que `tools/blender/jeu_savanes.py` : un maillage `corps_matiere` et un nœud `flotte` vide."""
from __future__ import annotations

import json
import struct
from pathlib import Path

import numpy as np

FINESSES = {"_haut": 2, "": 1, "_loin": 0}


def lineaire(hexa: str) -> np.ndarray:
    c = np.array([int(hexa[i:i + 2], 16) for i in (0, 2, 4)]) / 255
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def unitaire(v: np.ndarray) -> np.ndarray:
    return v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-9)


class Piece:
    """Triangles accumulés ; `ombre(y)` assombrit une couleur selon la hauteur (pied, creux)."""

    def __init__(self) -> None:
        self.pos, self.nrm, self.uv, self.col, self.tri = [], [], [], [], []
        self.n = 0

    def ajouter(self, pos, nrm, tri, couleur: str, metal: float = 0.0, lueur: float = 0.0, ton=1.0) -> None:
        pos, nrm, tri = np.asarray(pos, float), unitaire(np.asarray(nrm, float)), np.asarray(tri, int).reshape(-1, 3)
        # Le moteur retourne la lumière d'une face vue de dos : le sens suit toujours la normale.
        face = np.cross(pos[tri[:, 1]] - pos[tri[:, 0]], pos[tri[:, 2]] - pos[tri[:, 0]])
        dos = (face * nrm[tri].sum(1)).sum(1) < 0
        tri = np.where(dos[:, None], tri[:, ::-1], tri)
        self.pos.append(pos)
        self.nrm.append(nrm)
        self.uv.append(np.tile([metal, 1.0 - lueur], (len(pos), 1)))
        self.col.append(lineaire(couleur) * np.broadcast_to(np.asarray(ton, float).reshape(-1, 1), (len(pos), 1)))
        self.tri.append(tri + self.n)
        self.n += len(pos)

    def tour(self, profil, cotes: int, couleur: str, facettes: bool = False, tourne: float = 0.0, ton=None, **k) -> None:
        """Profil [(rayon, hauteur)] tourné autour de y ; [facettes] : arêtes vives (pierre taillée)."""
        a = tourne + np.arange(cotes + 1) * 2 * np.pi / cotes
        for (r0, y0), (r1, y1) in zip(profil, profil[1:]):
            pente = np.array([y1 - y0, r0 - r1])
            for i in range(cotes) if facettes else [None]:
                b = a if i is None else a[i:i + 2]
                m = b if i is None else np.full(2, b.mean())
                pos = np.concatenate([np.stack([r * np.cos(b), np.full(len(b), y), r * np.sin(b)], 1) for r, y in ((r0, y0), (r1, y1))])
                nrm = np.tile(np.stack([pente[0] * np.cos(m), np.full(len(b), pente[1]), pente[0] * np.sin(m)], 1), (2, 1))
                n = len(b)
                tri = [t for j in range(n - 1) for t in ((j, j + 1, n + j + 1), (j, n + j + 1, n + j))]
                if min(r0, r1) < 1e-6:  # pointe ou fond : un seul triangle par côté
                    tri = tri[1::2] if r0 < 1e-6 else tri[::2]
                nuance = 1.0 if ton is None else ton(pos[:, 1])
                self.ajouter(pos, nrm, tri, couleur, ton=nuance * (1.0 if i is None else 0.9 + 0.2 * ((i * 7) % 5) / 4), **k)

    def barre(self, points, rayon, cotes: int, couleur: str, ton=None, **k) -> None:
        """Tige ronde le long de [points] ; [rayon] : un nombre, ou un par point."""
        p = np.asarray(points, float)
        r = np.broadcast_to(rayon, len(p))
        sens = unitaire(np.gradient(p, axis=0))
        appui = np.array([0, 0, 1.0]) if abs(sens[:, 2]).max() < 0.8 else np.array([1.0, 0, 0])
        u = unitaire(np.cross(sens, appui))
        v = np.cross(sens, u)
        a = np.arange(cotes + 1) * 2 * np.pi / cotes
        nrm = np.cos(a)[None, :, None] * u[:, None] + np.sin(a)[None, :, None] * v[:, None]
        pos = p[:, None] + nrm * r[:, None, None]
        m = cotes + 1
        tri = [t for i in range(len(p) - 1) for j in range(cotes)
               for t in ((i * m + j, i * m + j + 1, i * m + m + j + 1), (i * m + j, i * m + m + j + 1, i * m + m + j))]
        pos = pos.reshape(-1, 3)
        self.ajouter(pos, nrm.reshape(-1, 3), tri, couleur, ton=1.0 if ton is None else ton(pos[:, 1]), **k)

    def triangles(self) -> int:
        return sum(len(t) for t in self.tri)

    def ecrire(self, chemin: Path) -> None:
        pos, nrm = np.concatenate(self.pos).astype("<f4"), np.concatenate(self.nrm).astype("<f4")
        uv = np.round(np.clip(np.concatenate(self.uv), 0, 1) * 65535).astype("<u2")
        col = np.concatenate([np.clip(np.concatenate(self.col), 0, 1), np.ones((len(pos), 1))], 1)
        col = np.round(col * 255).astype("u1")
        tri = np.concatenate(self.tri).astype("<u2").reshape(-1)
        vues, accesseurs, corps = [], [], b""
        for donnees, genre, sorte, plus in (
                (pos, 5126, "VEC3", {"min": pos.min(0).tolist(), "max": pos.max(0).tolist()}), (nrm, 5126, "VEC3", {}),
                (uv, 5123, "VEC2", {"normalized": True}), (col, 5121, "VEC4", {"normalized": True}), (tri, 5123, "SCALAR", {})):
            bloc = donnees.tobytes()
            vues.append({"buffer": 0, "byteOffset": len(corps), "byteLength": len(bloc), "target": 34963 if sorte == "SCALAR" else 34962})
            accesseurs.append({"bufferView": len(vues) - 1, "componentType": genre, "count": len(donnees), "type": sorte, **plus})
            corps += bloc + b"\0" * (-len(bloc) % 4)
        doc = {"asset": {"version": "2.0", "generator": "tools/assets/piece_glb.py"}, "scene": 0, "scenes": [{"nodes": [0, 1]}],
               "nodes": [{"mesh": 0, "name": "corps_matiere"}, {"name": "flotte"}],
               "meshes": [{"name": "corps_matiere", "primitives": [
                   {"attributes": {"POSITION": 0, "NORMAL": 1, "TEXCOORD_0": 2, "COLOR_0": 3}, "indices": 4}]}],
               "accessors": accesseurs, "bufferViews": vues, "buffers": [{"byteLength": len(corps)}]}
        tete = json.dumps(doc, separators=(",", ":")).encode()
        tete += b" " * (-len(tete) % 4)
        chemin.write_bytes(struct.pack("<4sII", b"glTF", 2, 28 + len(tete) + len(corps)) + struct.pack("<I4s", len(tete), b"JSON")
                           + tete + struct.pack("<I4s", len(corps), b"BIN\0") + corps)


def exporter(nom: str, dossier: Path, batir) -> dict:
    """Les trois finesses de [nom] ; [batir](piece, finesse) avec 2 = S24, 1 = S21, 0 = de loin."""
    compte = {}
    for suffixe, finesse in FINESSES.items():
        piece = Piece()
        batir(piece, finesse)
        piece.ecrire(dossier / f"{nom}{suffixe}.glb")
        compte[nom + suffixe] = piece.triangles()
    return compte
