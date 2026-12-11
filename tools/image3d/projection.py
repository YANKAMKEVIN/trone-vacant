"""Calcul pur (bibliothèque standard seulement) de la projection d'une image sur une forme 3D.

La forme sort de Hunyuan3D sans couleur. On la colore en projetant l'image source de face :
à chaque hauteur, la largeur de la forme est calée sur la largeur de l'objet dans l'image (le
dessin n'est pas une vue orthographique exacte, un calage global laisse des bords vides). Le dos
reçoit la même image (en miroir vu de derrière). Testé par test_projection.py.
"""
from __future__ import annotations

from typing import Sequence

TRANCHES = 64


def bords_par_ligne(masque: Sequence[Sequence[bool]]) -> dict[int, tuple[float, float]]:
	"""Pour chaque ligne de l'image qui touche l'objet : (gauche, droite) en coordonnées 0..1."""
	bords: dict[int, tuple[float, float]] = {}
	for r, ligne in enumerate(masque):
		cols = [c for c, v in enumerate(ligne) if v]
		if cols:
			largeur = len(ligne)
			bords[r] = (cols[0] / largeur, (cols[-1] + 1) / largeur)
	if not bords:
		raise ValueError("masque vide : l'objet n'a pas été détouré")
	return bords


def largeurs_par_tranche(points: Sequence[tuple[float, float]], tranches: int = TRANCHES):
	"""points = (x, z) des sommets. Retourne (z0, z1, [(xmin, xmax) | None par tranche])."""
	zs = [p[1] for p in points]
	z0, z1 = min(zs), max(zs)
	if z1 - z0 < 1e-9:
		raise ValueError("forme plate : hauteur nulle")
	ext: list[tuple[float, float] | None] = [None] * tranches
	for x, z in points:
		k = tranche(z, z0, z1, tranches)
		e = ext[k]
		ext[k] = (x, x) if e is None else (min(e[0], x), max(e[1], x))
	# Une tranche vide (forme creuse ou fine) reprend la plus proche qui ne l'est pas.
	pleines = [k for k, e in enumerate(ext) if e is not None]
	for k in range(tranches):
		if ext[k] is None:
			ext[k] = ext[min(pleines, key=lambda q: abs(q - k))]
	return z0, z1, ext


def tranche(z: float, z0: float, z1: float, tranches: int = TRANCHES) -> int:
	return max(0, min(tranches - 1, int((z - z0) / (z1 - z0) * tranches)))


def uv(x: float, z: float, z0: float, z1: float, ext, bords: dict[int, tuple[float, float]],
		hauteur_image: int, inverser: bool = False) -> tuple[float, float]:
	"""Coordonnée de texture d'un sommet (x, z). v compte depuis le bas de l'image (Blender)."""
	lignes = sorted(bords)
	hz = (z - z0) / (z1 - z0)
	v0, v1 = lignes[0] / hauteur_image, (lignes[-1] + 1) / hauteur_image
	v = v0 + hz * (v1 - v0)
	r = int(v * hauteur_image)
	if r not in bords:
		r = min(lignes, key=lambda q: abs(q - r))
	a0, a1 = bords[r]
	m0, m1 = ext[tranche(z, z0, z1, len(ext))]
	t = (x - m0) / max(1e-9, m1 - m0)
	t = min(1.0, max(0.0, t))
	if inverser:
		t = 1.0 - t
	return a0 + t * (a1 - a0), v
