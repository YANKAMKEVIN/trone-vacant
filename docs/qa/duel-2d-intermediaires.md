# Attaques 2D : images intermédiaires de Kamé

## Ce qui change

Même branche `codex/kame-garde-approche`, PR #339 en brouillon, sans fusion.
Les silhouettes de contact étaient distinctes, mais les passages préparation → frappe
et frappe → garde restaient brusques. Six dessins supplémentaires donnent maintenant
une extension et un retrait propres à chacune des trois techniques.

| Technique | Extension avant contact | Retrait après contact |
| --- | --- | --- |
| Frapper | Épaule engagée, coude encore plié, bras libre en contrepoids | Coude ramené, hampe encore dirigée vers la cible |
| Percée | Deux mains, coudes pliés, arme à hauteur d'épaule | Prise conservée, arme retirée en diagonale |
| Balayage | Rotation basse, arme déjà vers l'avant sans atteindre la cible | Relèvement progressif depuis la fente basse, puis parade |

Le retrait de Balayage mène vers la garde debout ; il ne repasse plus par sa préparation
accroupie. Les temps de contact, les dégâts et les coûts restent identiques. Réglages [D] :
extension 0,20 s avant le marqueur ; récupération de 0,28 s / 0,30 s / 0,36 s selon la
technique, moitié retrait, moitié parade. La tenue de frappe part toujours du contact réel
et protège la lisibilité à ×2 / 30 images/s. Le tour suivant attend la récupération entière.

Les six nouveaux dessins sont répartis dans trois textures 1156 × 840, environ 0,8 Mo de
plus pour les assets 2D (87,0 Mo au total). Les planches validées restent intactes. Chaque
pose a son appui relevé sur une semelle visible ; les racines restent fixes, les ombres et
les noms suivent correctement les changements de planche. Un coup reçu ou une chute
annule les anciennes transitions. Le remontage des premières poses préserve ces ajouts.

## Sources et reproduction

Génération avec **ImageGen intégré en mode édition depuis les peintures canoniques**.
La hampe d'une première proposition était trop courte : une édition ciblée l'a corrigée.
Aucun fondu entre deux silhouettes ni déformation des personnages n'est utilisé.

Sources finales, prompts exacts, empreintes et calibrage :
[`art/deux_d/kame_lance_duel/intermediaires/`](../../art/deux_d/kame_lance_duel/intermediaires/).
Montage reproductible (Pillow requis) :
`/usr/bin/python3 tools/assets/kame_lance_intermediaires_2d.py`.

## Validation

- **42 tests GUT / 768 assertions réussis** : séquences réellement observées à ×1 et ×2
  / 30 images/s, ordre extension/contact/retrait, appuis droite/gauche, textures et ombres,
  stabilité des noms, interruption pendant l'extension et garde entièrement retrouvée.
  Les contrôles précédents du menu, des contacts et des autres peintures restent verts.
- **13 tests Python réussis** : trois nouveaux contrôles du montage (sources, miroirs,
  semelles et conservation des déclarations lors du remontage initial), cinq du contrat de
  capture et cinq du montage antérieur de Kamé et du garde.
- Données, budget, taille des fichiers, traductions et version vérifiés.
- Banc complet contrôlé en headless/Dummy à cadence fixe de 30 images/s : 14 actions,
  identités conservées des deux côtés du comparatif, nouvelles poses présentes seulement
  dans les cas après / ×2 / nuit, dégâts réels, parade et victoire après retrait du plancher.
- **Revue native réussie** : [run 50055123028](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/50055123028),
  source `418aa598`, **79 PNG relus et film 25,20 s / 1280 × 720 / 30 images/s sans audio**.
  Survol complet, puis Frapper ×1 de 6,65 à 7,35 s à 10 images/s et Balayage ×2 de
  18,60 à 18,96 s à 15 images/s. Les six nouvelles poses sont présentes à ×1, ×2 et la nuit.

[Film complet](../../art/deux_d/kame_lance_duel/intermediaires/native/duel.mp4) ·
[Décomposition des trois attaques](../../art/deux_d/kame_lance_duel/intermediaires/native/apercu.jpg) ·
[Manifeste](../../art/deux_d/kame_lance_duel/intermediaires/native/duel.json) ·
[Provenance](../../art/deux_d/kame_lance_duel/intermediaires/native/provenance.json)

Les 79 PNG originaux sont dans l'artefact distant `duel-peint-kame-garde`, conservé 30 jours.
Le film, la décomposition et trois images de détail sont conservés dans le dépôt.

## Comparatif et limites

Le mode `--intermediaires` conserve l'identité des trois attaques dans le témoin « avant ».
Il désactive seulement les poses intermédiaires ; cadrage, peintures de contact et réglages
de durée sont communs. Il ne prétend pas rejouer une ancienne version de main.
La présentation des dégâts, de la parade et de la chute utilise le code du jeu.
Le plancher d'entraînement à 1 PV est retiré avant le Balayage final du cas après.

Rendu uniquement sur Xvfb distant, audio Dummy, film encodé sans piste audio. Aucun
MovieWriter local ni fenêtre locale, aucun son ni essai sur téléphone. La cadence fixe
sert à comparer les gestes ; elle n'est pas une mesure de fluidité sur appareil.

Il s'agit de six vrais dessins supplémentaires et d'un rythme affiné, pas d'une animation
complète dessinée à 24 images différentes par seconde. Les réactions du garde restent
communes aux trois coups ; leur variété et la mise en scène constituent d'autres chantiers.
Aucune nouvelle note du jeu entier n'est déduite des tests.

Suite : les réactions du garde sont désormais distinctes ; voir le [bilan dédié](duel-2d-reactions-garde.md).
