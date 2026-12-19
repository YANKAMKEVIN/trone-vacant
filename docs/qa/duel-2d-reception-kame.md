# Duel 2D : réception de Kamé sur ses appuis

Même branche `codex/kame-garde-approche`, PR #339 en brouillon, sans fusion.
La réception précédente inclinait fortement Kamé et suspendait ses pieds. Trois nouveaux
dessins complètent sa planche à la lance : absorption, reprise d'équilibre, rassemblement.
Les peintures d'attaque et les six poses historiques ne sont pas remplacées.

## Mouvement et réglages

Le bassin descend entre les pieds, les genoux absorbent et le buste recule modérément.
Les deux sandales restent dessinées près du sol ; le pied arrière sert d'ancrage.
Le buste se replace ensuite au-dessus du bassin et les jambes se redressent par étapes.
L'ombre suit chaque changement de texture et de case, le nom conserve sa hauteur de garde,
et la palette ne reçoit pas de voile rouge. La racine ne se translate ni ne tourne.

Réglages [D] dans `data/deux_d/lance_reference.json` : 0,12 s d'absorption, 0,10 s de
reprise, 0,08 s de rassemblement, puis garde (durées divisées par la vitesse). La première
pose est tenue au moins jusqu'au rendu suivant, notamment à ×2 / 30 images/s. Le coup de
lance et les deux temps de Taillade utilisent cette réception à leur vrai contact.

Une parade, une nouvelle attaque, un second impact ou un changement d'arme invalide les
rappels précédents. Sur un coup fatal, la pose d'absorption reste pendant la disparition ;
les minuteries ne peuvent pas relever Kamé. Le relèvement du jeu réautorise les réceptions.
Les autres personnages et les autres planches d'arme gardent leur fonctionnement.
Aucun coût, dégât, statut, fenêtre défensive, marqueur offensif ni règle d'IA changé.

## Art et reproductibilité

**ImageGen intégré, mode édition**, depuis Kamé canonique et ses intermédiaires validés.
Trois sources finales, trois prompts et un prompt de nettoyage du halo sont archivés dans
[`art/deux_d/kame_lance_duel/reception/`](../../art/deux_d/kame_lance_duel/reception/),
avec empreintes et calibrage. Une planche complémentaire **1734 × 840**, orientations
réfléchies exactement ; deux semelles relevées par pose. Leur écart vertical de projection
reste inférieur à 7 pixels, contre des pieds nettement suspendus dans l'ancienne peinture.

[Planche intégrée](../../assets/deux_d/figures/kame_lance_reception.webp) ·
[Prompts exacts](../../art/deux_d/kame_lance_duel/reception/prompts.json).
Montage : `/usr/bin/python3 tools/assets/kame_reception_2d.py` (Pillow requis).
Le remonteur des intermédiaires offensifs conserve désormais les planches ajoutées après
lui ; sa régression s'exécute dans un dossier temporaire. Assets 2D : **89,5 Mo**, dans le budget.

## Validation

- **66 tests GUT / 1 226 assertions réussis** (11 scripts) : trois étapes visibles à ×1
  et ×2 / 30 images/s, vrais contacts des deux attaques adverses, racines et palette,
  deux orientations, appuis, ombre, nom, interruptions, second impact, chute et relèvement.
  Les coups et réactions du garde, attaques de Kamé, menu et partitions restent verts.
- **35 tests Python réussis** : 9 de fabrication de Kamé, 8 du garde, 18 des trois
  contrats de comparatif (dont rejet d'une ancienne réception, d'une phase manquante,
  d'une glissade, d'un coup reçu pendant une parade et d'un témoin aux attaques différentes).
- Données, budget, taille, traductions, version et diff vérifiés.
- Banc complet headless/Dummy : **25 actions** sans refus. Même garde et mêmes attaques
  dans le témoin et après, dégâts réels, deux contacts de Taillade, parades et victoire.
- CI complète précédente [50068950818](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/50068950818)
  verte sur `8d6440bb` ; nouvelle tête suivie séparément dans les contrôles de la PR.
- **187 PNG natifs relus**, film **52,13 s / 1280 × 720 / 30 images/s sans audio** :
  survol complet, réception normale inspectée à 15,15–15,60 s et ×2 à 27,08–27,38 s.
  [Run 50076394072](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/50076394072)
  réussi sur `99c5bced5b4bed6f1e67b03fcf010d9452eec513`.
  [Comparatif natif](../../art/deux_d/kame_lance_duel/reception/native/apercu.jpg),
  [film](../../art/deux_d/kame_lance_duel/reception/native/duel.mp4), manifeste et empreintes conservés.
  Les autres PNG restent dans l'artefact distant, qui expire le 16 janvier 2027.

## Protocole et limites

`--reception-kame` active cinq cas : avant, après, ×2, nuit et parade ×2. Seule la
réception de Kamé est désactivée dans le témoin. Le garde conserve sa préparation haute,
sa descente, ses deux contacts et ses appuis dans tous les cas. Les réceptions non parées
sont comparées à vitesse normale, double et de nuit ; le dernier cas vérifie qu'une
parade ne déclenche pas la peinture d'un coup reçu. Plusieurs preuves d'une même image
réutilisent le rendu courant, pour ne pas sauter une étape brève pendant la capture.

Le plancher d'entraînement à 1 PV sert à comparer les gestes ; il est retiré avant le
Balayage fatal du cas après. Aucun soin ni recharge d'Énergie entre les actions. Les
parades sont scriptées au contact ; ce banc ne mesure pas l'adresse humaine ni la latence.
Tests locaux exclusivement headless/Dummy, rendus uniquement sur Xvfb distant, MP4 sans
audio. Aucune fenêtre locale ni son, aucun essai sur téléphone.

Cette réception concerne Kamé peint à la lance. C'est une animation par poses enrichie,
pas une simulation physique ni un dessin différent à chaque image. Elle ne valide pas
l'ensemble de la campagne, une note de 18/20 ou les performances sur appareil.

Les silhouettes se recouvrent encore pendant les contacts de lance, comme dans le témoin.
Ce lot améliore la réception et les appuis de Kamé ; la portée et la chorégraphie offensive
du garde restent un axe de finition distinct.
