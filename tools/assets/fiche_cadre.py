"""Champ orthographique : Blender ajuste le plus grand côté de la résolution."""


def orthographic_scale(height: float, width: float, aspect: float, margin: float = 1.08) -> float:
    assert height > 0 and width > 0 and aspect > 0 and margin >= 1
    return max(height * max(1.0, aspect), width * max(1.0, 1.0 / aspect)) * margin
