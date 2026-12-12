# Essai : tête de Ramata refaite à part

- `source_buste.png` : recadrage 520×520 de l'image en pose T (x 764, y 60), agrandi à 1024.
- `ramata_buste_brut.glb` : TRELLIS, graine 1, simplify 0.90, texture 2048 (44 504 triangles).
- `ramata_tete_posee.glb` : tête seule, coupée au cou, à l'échelle et dans le repère de
  `tmp/a13/ramata.glb` (18 228 triangles, sans squelette). À lier à l'os Head.
- `poser_tete.py` : recalage sur la tête du corps, coupe et rendu. `avant_apres.png` : avant en haut.

Reste à faire : raccord du cou (fente et teinte), lumière cuite dans la texture (reflets, nuque
sombre), allègement, chignon au lieu de la tresse longue du corps actuel.
Cadrage serré sur la tête seule : essayé, écarté (visage déformé).
