# Duel 2D : récupérations et attaques lisibles du garde

Même branche `codex/kame-garde-approche`, PR #339 en brouillon, sans fusion.
Ce lot poursuit le duel de référence avant d'étendre sa qualité au reste du jeu.

## Ce qui change

Trois dessins de récupération raccordent les réactions approuvées à la garde :
Frapper relâche les épaules, Percée replace le buste au-dessus des jambes fléchies,
Balayage remonte par une demi-flexion. Le coup fatal garde sa pose basse ; une nouvelle
intention annule les anciens rappels. Les durées de réception restent celles du lot précédent.

Le garde possède déjà **Coup de lance** (`frapper_garde`) et **Taillade**. Le premier
conserve son estoc horizontal et son marqueur à 0,60 s. Taillade arme maintenant au-dessus
de l'épaule puis coupe en diagonale, avec un marqueur peint à **0,95 s [D]** au lieu de
la frappe générique à 0,70 s. Ses **deux temps existants** restent défendables, y compris
après une parade du premier. Pas de nouvelle technique, coût, dégât, statut ou modification
à l'IA et aux partitions ; l'équilibrage logique et la 3D ne changent pas.

Pendant l'annonce défendable, le garde garde désormais son pied porteur fixe. Le témoin
reproduit son ancien recul de 35 cm. La préparation dessinée annonce le type d'attaque ;
la prédiction du cercle et le geste lisent le même marqueur. L'anticipation d'accessibilité,
les fenêtres de défense et les autres personnages conservent leurs réglages.

Six nouveaux dessins, deux planches complémentaires **2040 × 1280 chacune**,
repères relevés sur les semelles et sur le vrai segment de la lance. Les six poses
historiques et les trois réceptions précédentes restent intactes. L'ombre suit les nouvelles
textures ; noms et appuis vérifiés dans les deux orientations. Assets 2D : **89,0 Mo**.

## Sources et reproductibilité

**ImageGen intégré, mode édition**, à partir des deux planches approuvées du garde adulte.
Sources finales, six prompts, empreintes et calibrage dans
[`art/deux_d/garde_lance/suite/`](../../art/deux_d/garde_lance/suite/).
Montage : `/usr/bin/python3 tools/assets/garde_suite_2d.py` (Pillow requis).
Les remonteurs des six poses et des trois réceptions préservent les ajouts ultérieurs,
y compris les récupérations déclarées ; régression exécutée dans un dossier temporaire.

## Validation

- **59 tests GUT / 1 085 assertions réussis** (10 scripts) : annonce/contact, portée,
  appuis, ombres, noms, les six dessins, deux temps de Taillade à ×1 et ×2, interruption,
  chute et non-régression des coups de Kamé, du menu et des partitions.
- **20 tests Python réussis** : 8 de fabrication du garde et de ses compléments,
  6 du comparatif précédent, 6 du nouveau contrat (refus, second contact absent,
  récupération absente, pied qui glisse ou silhouette d'estoc réutilisée).
- Données, budget, taille, traductions, version et diff vérifiés.
- CI complète du lot précédent [50062268437](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/50062268437)
  réussie sur `626c0046` ; contrôles complets de la nouvelle tête suivis séparément dans la PR.
- Banc headless/Dummy : **20 actions** sans refus, quatre ambiances/cadences,
  deux contacts par Taillade, parades, dégâts réels et victoire. Plancher d'entraînement
  à 1 PV pour la comparaison, retiré avant le Balayage final du cas après. Aucun soin
  ni recharge d'Énergie entre les actions. Les parades sont scriptées au contact ;
  le banc n'évalue pas l'adresse d'un joueur humain ni la latence tactile.
- **124 PNG natifs relus**, film **43,27 s / 1280 × 720 / 30 images/s sans audio** :
  survol complet, détails de Taillade (16,50–17,50 s), récupération de Percée
  (20,10–20,60 s) et de Balayage ×2 (30,65–31,50 s) inspectés.
  [Run 50067305237](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/50067305237)
  réussi sur `aad8056be67bf36f4f20e6786086d534cbd965b0`.
  [Planche native](../../art/deux_d/garde_lance/suite/native/apercu.jpg),
  [film](../../art/deux_d/garde_lance/suite/native/duel.mp4), manifeste et empreintes conservés.
  Les autres PNG restent dans l'artefact distant (expiration le 16 janvier 2027).

## Comparaison et limites

Le mode `--suite-garde` garde les attaques de Kamé et les trois réactions spécifiques
identiques entre les témoins. Avant : sans les dessins de récupération ni les nouveaux
gestes du garde, avec son ancienne annonce qui recule. Après : nouveaux raccords et
annonce ancrée. Les durées propres aux nouvelles attaques ne sont donc pas identiques
au témoin ; le film compare leur mise en scène, pas des performances sur appareil.

Les cas avant/après montrent les coups reçus sans parade ; les cas ×2 et nuit montrent
les deux attaques parées. Tous suivent la partition du jeu et la résolution logique,
sans remplacer les combattants entre les techniques d'un même cas.

Tests locaux exclusivement headless/Dummy ; images et film natifs uniquement sur Xvfb
distant, MP4 sans piste audio. Aucune fenêtre locale ni son, aucun essai sur téléphone.
Il s'agit toujours d'animation par poses enrichie, pas d'une animation dessinée à chaque
image. La qualité de toute la campagne et une note de 18/20 restent à démontrer par le jeu
et par des essais extérieurs ; ce lot ne les annonce pas comme acquises.

## Prochain point de rendu

La réception de Kamé reste générique et très inclinée, avec des pieds qui paraissent
suspendus. Elle est visible dans le témoin comme dans le nouveau duel. À traiter dans
un prochain lot avec ses propres dessins d'absorption, de parade et de récupération ;
les nouvelles attaques du garde ne suffisent pas à finaliser les deux côtés du combat.

Suite : la [réception ancrée de Kamé](duel-2d-reception-kame.md) remplace sa pose aérienne dans le duel à la lance.
