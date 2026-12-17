# Cour d’Ekondo — végétation dense et lumière

Même branche `codex/cour-ekondo-3d`, PR #340, sans fusion.

## Changements [D]

Cinq arbres conservés, de 1 680 à 3 360 feuilles chacun, longueur nominale 26 à 34 cm.
Feuille pliée à deux triangles au lieu de quatre : coût des canopées inchangé.
Six massifs de 240 feuilles derrière les murs, regroupés en un seul MultiMesh ;
axe du passage est dégagé. Palette plus verte et variée, vent conservé.
Soleil du matin : énergie 1,25 → 1,65, élévation 28° → 38°, azimut 250° → 235° ;
soleil chaud et ambiance bleutée plus faible pour séparer lumière et ombre.
Brume basse 0,08 → 0,012 ; aucune règle météorologique ni autre lieu modifié.

## Vérification

Plafonds de la salle inchangés : <160 appels /220 000 triangles. Estimation :
54 appels /216 550 triangles (53 /213 670 auparavant). Aucun nouvel asset externe.
Tests locaux headless/Dummy, rendu distant Xvfb/Dummy ; pas de fenêtre locale ni son.
Résultats et revue des images à compléter après le rendu natif.
