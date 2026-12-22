# Régions continues

Une région est un seul lieu de 300 × 300 m parcouru à pied (décision du 22 décembre 2026). Première : les
Hautes Savanes, en **volumes gris** (`savanes_region`, hors de l'histoire), pour régler distances, chemins et
combats avant le décor.

| Élément | Où |
|---|---|
| Générateur (relief, chemins, village, volumes, parcours du bot) | `tools/region/savanes.py [apercu.png]` |
| Relief calculé d'avance, une hauteur et une matière par mètre | `data/regions/<id>.json`, lu par [RegionMap] |
| Terrain en morceaux de 50 m, deux finesses, une collision | `game/world/region_builder.gd` |
| Lieu | `data/lieux/savanes_region.json` : champ `region`, volumes `blocs` (`absolu` : hauteur propre, pour un pont) |
| Combats | `data/battle/placements/savanes_region.json` |

Essayer : `--depart=savanes_region` ; bot : `tools/bot.sh savanes_region --depart=savanes_region`
(BOT_TIMEOUT=560). Vues : `capture_vitrine.gd -- savanes_region <étiquette> soir`.

**Règles tirées du premier essai** : pente ≤ 0,8 sur tout chemin ; un rebord de 10 cm arrête le héros ; un
combat se tient sur un palier de 5 m de rayon ; le budget se compte depuis un point de vue
(`SceneStats.collect(lieu, œil)`), car le téléphone ne dessine que ce qui est proche.

**Alma plane, Kamé court** (décision de Kevin du 22 décembre). Dans une région, après 0,8 s de course, Kamé se
lance (5,6 m/s) ; avec le Vent appris aux falaises (`deblocage.vent`), la Course du vent (7,4 m/s, traits de
souffle, champ de la caméra ouvert). Ses compagnons forcent l'allure. Réglages : `data/player/motor.json`.

**Caméra** : départ à −14° dans une région, inclinaison jusqu'à +32° pour voir le ciel (le bras s'arrête à
−6°, la caméra seule lève les yeux). Réglages : `data/player/camera.json`.

**Reste à faire** : horaires des habitants, chargement par
morceaux des objets, lumière cuite d'une région. Toutes les tailles et places sont [D].
