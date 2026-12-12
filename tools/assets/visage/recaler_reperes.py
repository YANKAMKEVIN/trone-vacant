#!/usr/bin/env python3
"""Recale une tête repeinte sur la vue d'origine par les repères du visage (lot A14).

Quand la repeinture change la coiffure (locks à la place de mèches, tresses plus épaisses), la
tête repeinte grandit et ses contours ne ressemblent plus à ceux de la vue : `recaler_traits.py`
n'y trouve pas d'accord sûr. Les repères du visage (MediaPipe Face Landmarker : 478 points,
yeux, nez, bouche, menton) se lisent en revanche aussi bien sur le rendu flou de TRELLIS que sur
la repeinture. On estime la similitude (échelle, rotation, décalage) qui porte les repères de la
repeinture sur ceux de la vue, au sens des moindres carrés (Umeyama), et l'on y transforme
l'image repeinte.

Dépendance d'outil seulement (rien n'entre dans le jeu) : `pip install mediapipe`, et le modèle
`face_landmarker.task` (Apache 2.0, Google) téléchargé au premier usage dans `build/modeles/`.
Sans elles, `reperes()` rend None et `cadrer_repeint.py` se replie sur `recaler_traits.py`.
"""
from __future__ import annotations

import tempfile
import urllib.request
from pathlib import Path

import numpy as np
from PIL import Image

RACINE = Path(__file__).resolve().parents[3]
MODELE = RACINE / "build" / "modeles" / "face_landmarker.task"
URL_MODELE = ("https://storage.googleapis.com/mediapipe-models/face_landmarker/"
              "face_landmarker/float16/1/face_landmarker.task")
# Erreur moyenne admise après recalage, en part de l'écart des yeux de la vue [D].
ERREUR_MAX = 0.12
_DETECTEUR = None


def _detecteur():
    global _DETECTEUR
    if _DETECTEUR is None:
        from mediapipe.tasks import python as mpp
        from mediapipe.tasks.python import vision
        if not MODELE.exists():
            MODELE.parent.mkdir(parents=True, exist_ok=True)
            urllib.request.urlretrieve(URL_MODELE, MODELE)
        options = vision.FaceLandmarkerOptions(
            base_options=mpp.BaseOptions(model_asset_path=str(MODELE)), num_faces=1,
            min_face_detection_confidence=0.1, min_face_presence_confidence=0.1)
        _DETECTEUR = vision.FaceLandmarker.create_from_options(options)
    return _DETECTEUR


def reperes(image: Image.Image) -> np.ndarray | None:
    """Les 478 repères (x, y) en pixels, ou None (pas de visage, ou MediaPipe absent)."""
    try:
        import mediapipe as mp
        detecteur = _detecteur()
    except (ImportError, OSError):
        return None
    with tempfile.NamedTemporaryFile(suffix=".png") as f:
        image.convert("RGB").save(f.name)
        resultat = detecteur.detect(mp.Image.create_from_file(f.name))
    if not resultat.face_landmarks:
        return None
    w, h = image.size
    return np.array([(p.x * w, p.y * h) for p in resultat.face_landmarks[0]])


def similitude(source: np.ndarray, cible: np.ndarray) -> tuple[float, np.ndarray, np.ndarray]:
    """Échelle s, rotation R (2×2) et décalage t tels que cible ≈ s·R·source + t (Umeyama)."""
    ms, mc = source.mean(0), cible.mean(0)
    a, b = source - ms, cible - mc
    u, d, vt = np.linalg.svd(b.T @ a / len(a))
    signe = np.diag([1.0, np.sign(np.linalg.det(u @ vt))])
    r = u @ signe @ vt
    s = float(np.trace(np.diag(d) @ signe) / (a ** 2).sum(1).mean())
    return s, r, mc - s * r @ ms


def appliquer(image: Image.Image, s: float, r: np.ndarray, t: np.ndarray, fond: tuple,
              taille: tuple[int, int] | None = None) -> Image.Image:
    """Image transformée par x' = s·R·x + t, dans un cadre `taille` (par défaut le sien) ; PIL
    attend la transformation inverse."""
    inverse = np.linalg.inv(s * r)
    t_inv = -inverse @ t
    coef = (inverse[0, 0], inverse[0, 1], t_inv[0], inverse[1, 0], inverse[1, 1], t_inv[1])
    return image.transform(taille or image.size, Image.AFFINE, coef, Image.BICUBIC, fillcolor=fond)


def recaler(vue: Image.Image, cadre: Image.Image, fond: tuple) -> tuple[Image.Image, dict] | None:
    """Tête repeinte `cadre` (déjà dans le cadre de la vue) portée sur les repères de la vue ;
    None si les repères manquent ou s'accordent mal. `detail["transfo"]` garde (s, R, t)."""
    rv, rp = reperes(vue), reperes(cadre)
    if rv is None or rp is None:
        return None
    s, r, t = similitude(rp, rv)
    erreur = np.linalg.norm((s * (r @ rp.T)).T + t - rv, axis=1).mean()
    yeux = np.linalg.norm(rv[33] - rv[263])
    detail = {"reperes": True, "echelle": round(s, 3), "decalage": [round(float(t[0])), round(float(t[1]))],
              "erreur": round(float(erreur / yeux), 3)}
    if erreur / yeux > ERREUR_MAX:
        detail["garde"] = False
        return None
    detail["garde"] = True
    return appliquer(cadre, s, r, t, fond), dict(detail, transfo=(s, r, t))
