# Garde 2D : réactions propres aux trois attaques

Même branche `codex/kame-garde-approche`, PR #339 en brouillon, sans fusion.
Les trois techniques étaient distinctes côté Kamé, mais le garde recevait toujours
la même peinture. Trois nouvelles poses complètent ses six poses approuvées.

| Coup reçu | Réaction | Retour [D], à vitesse ×1 |
| --- | --- | --- |
| Frapper | Tressaillement bref, buste presque droit, deux pieds au sol | 0,16 s de tenue puis 0,12 s en parade |
| Percée | Buste et épaules renversés en arrière, poids reçu sur le pied arrière | 0,26 s puis 0,18 s en parade |
| Balayage | Genou avant plié, bassin bas, buste vers l'avant pour retrouver l'équilibre | 0,30 s puis 0,22 s en parade |

Le choix provient de la technique au vrai événement de contact. Son contexte est consommé
une fois, associé à la source et au jeton de geste du garde. Une parade, une nouvelle
intention, une source différente ou une technique inconnue ne réutilise pas la réaction
précédente. Les autres coups conservent leur présentation générique.

Les racines restent fixes pendant les réactions non fatales ; les appuis sont relevés
sur les semelles des nouvelles peintures. La lance reste tenue, la palette est conservée,
l'ombre et le nom restent raccordés. Aucun dégât, coût, statut ou étourdissement ajouté.
La tenue minimale protège la lisibilité à ×2 / 30 images/s.

Un coup fatal conserve sa réaction pendant la disparition : Balayage ne remplace plus
le genou plié par la réception générique debout. Les minuteries de parade et de garde
sont invalidées avant la chute ; elles ne peuvent pas relever le garde.

## Sources et montage

**ImageGen intégré, édition depuis les peintures approuvées du garde adulte.**
Un halo clair parasite de la proposition Percée a été retiré par une édition dédiée.
Les trois sources finales, prompts, empreintes et repères sont archivés dans
[`art/deux_d/garde_lance/reactions/`](../../art/deux_d/garde_lance/reactions/).
Montage reproductible : `/usr/bin/python3 tools/assets/garde_reactions_2d.py` (Pillow requis).
Une seule texture complémentaire 2040 × 1024 ; les six peintures historiques ne changent pas.
Le remontage du garde initial conserve les déclarations et appuis des réactions.
Assets 2D : 87,7 Mo, dans le budget.

## Vérification

- **47 tests GUT / 847 assertions réussis** : trois réactions au vrai contact à ×1 et ×2
  / 30 images/s, contexte consommé, source différente et technique inconnue, parade,
  appuis droite/gauche, ombres, noms, couleur et coup fatal sans retour intempestif.
  Les contrôles précédents des attaques et du menu restent verts.
- **11 tests Python réussis** : trois du nouvel atlas, deux du garde initial, six du
  contrat de preuve (dont rejet d'une réaction répétée ou d'un garde relevé après le coup fatal).
- Données, budget, taille, traductions et version vérifiés.
- Banc complet contrôlé en headless/Dummy à cadence fixe de 30 images/s : 14 actions,
  réception générique dans le témoin et trois poses spécifiques après / ×2 / nuit,
  retour en garde après les coups non fatals, réaction basse conservée sur la victoire.
- **85 PNG natifs relus**, à ×1, ×2 et de nuit. Film muet de **25,20 s**, 1280 × 720,
  30 images/s : survol complet et détails Frapper, Percée et Balayage fatal inspectés.
  [Rendu distant 50058975811](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/50058975811),
  source `298506bd8a94e409921f75d13f99ea2d35adc460`.
  [Comparatif](../../art/deux_d/garde_lance/reactions/native/apercu.jpg),
  [film](../../art/deux_d/garde_lance/reactions/native/duel.mp4) et manifeste conservés avec leurs empreintes.

## Comparatif et limites

Le mode `--reactions` conserve les attaques et leurs intermédiaires dans les deux versions.
Il désactive seulement les réactions spécifiques dans le témoin « avant » ; le cadrage et
les durées offensives sont communs. Dégâts, parade et chute utilisent la présentation du jeu.
Le plancher d'entraînement à 1 PV est retiré avant le Balayage final du cas après.

Tests locaux headless/Dummy ; rendus uniquement sur Xvfb distant, MP4 sans piste audio.
Aucun MovieWriter ni fenêtre locale, aucun son ni essai sur téléphone. La cadence fixe
est un protocole de comparaison, pas une mesure de fluidité sur appareil.

Ces trois réactions restent une animation par poses : elles ne constituent pas une
simulation physique ni un dessin différent à chaque image. Elles concernent le garde
peint frappé par ces techniques de Kamé ; les autres adversaires ne sont pas redessinés.

Suite : [récupérations dessinées et attaques lisibles du garde](duel-2d-garde-en-mouvement.md).
