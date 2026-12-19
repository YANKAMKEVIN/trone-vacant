# Duel peint Kamé–garde : trois techniques lisibles

État du premier lot conservé ; la suite avec six dessins intermédiaires est décrite dans
[le bilan de fluidité](duel-2d-intermediaires.md).


## Périmètre

Même branche `codex/kame-garde-approche`, PR #339 en brouillon, sans fusion.
Les trois priorités du lot sont la cohérence des peintures, la décomposition du mouvement
et l'identité de Frapper, Percée et Balayage. Aucun changement de dégâts, de coût,
de fenêtres de saisie ni de marqueurs de contact. Garde adulte conservé à 1,75 m.

| Technique | Préparation | Contact | Réarmement |
| --- | --- | --- | --- |
| Frapper | Retour bref à la garde, lance armée au-dessus de l'épaule | Frappe historique à un bras | Parade, puis garde |
| Percée | Prise haute à deux mains | Nouveau dessin, estoc haut à deux mains | Prise de parade, puis garde |
| Balayage | Nouvelle pose basse, arme ramenée derrière le corps | Nouveau dessin, lame vers les jambes | Retour à la préparation basse, puis garde |

Le moteur conservait seulement le geste générique après résolution d'une technique.
Son identifiant arrive désormais jusqu'à la peinture. Les six poses historiques ne sont
pas redimensionnées : une texture complémentaire 1734 × 840 contient seulement les trois
nouvelles poses et leurs miroirs. Le montage de revue à neuf poses est dans `art/`, hors export.

Les appuis et les segments main–pointe sont calibrés par pose. Le placement initial respecte
la portée commune des trois attaques, y compris dans le duel isolé. Pendant l'attaque,
les racines ne glissent pas. L'ombre reste raccordée lorsque texture et grille changent
sans changement d'index. Le nom garde sa hauteur de repos. La tenue de frappe et le réarmement commencent
au contact réel ; la pose de contact réserve au moins deux deltas de rendu, y compris
à vitesse double / 30 images par seconde. Les coups reçus, les parades
et la chute invalident les rappels différés de l'ancienne attaque.

Le flash rouge couvrant est retiré sur le duo de référence : costume et visage gardent
leur peinture. Les petites étincelles, la pose blessée et les chiffres donnent le contact.
Les trois techniques évitent aussi le voile de couleur sur tout l'écran.

## Vérification

- **39 tests GUT / 460 assertions réussis** : six fichiers ciblant les techniques, les
  supports et ombres à droite/gauche, les vitesses ×1/×2, les interruptions, la hauteur du
  contact, le réarmement complet, la stabilité des noms, le menu et les autres peintures.
- **11 tests Python réussis** : trois pour le montage de Kamé, deux pour le garde déjà validé,
  quatre pour le contrat de preuve, deux pour le lanceur et le catalogue 2D existants.
- Données, budget des images, taille des fichiers, traductions et version vérifiés.
- Banc complet contrôlé en headless/Dummy : 14 actions, contacts réellement sur les lances,
  conséquences acceptées par les règles, riposte, parade et victoire après la dernière frappe.
- **Rendu natif final réussi** : [run 50042138310](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/50042138310),
  source `5b2cfde8`, **61 PNG relus et film muet de 23,67 s / 1280 × 720 / 30 images/s**.
  Survol de tout le film, puis inspection à 30 images/s de 17,56 à 17,76 s :
  le Balayage à vitesse double reste visible au contact et passe ensuite au réarmement.
  La première revue avait décelé la zone grise du banc, le voile rouge et la tenue trop
  courte à ×2 ; ils sont corrigés sur ce rendu final.

[Film complet](../../art/deux_d/kame_lance_duel/native/duel.mp4) ·
[Comparatif recadré](../../art/deux_d/kame_lance_duel/native/apercu.jpg) ·
[Manifeste](../../art/deux_d/kame_lance_duel/native/duel.json) ·
[Provenance et empreintes](../../art/deux_d/kame_lance_duel/native/provenance.json)

Les 61 PNG originaux sont dans l'artefact distant `duel-peint-kame-garde` (30 jours).
Le film, le comparatif et les vues menu/victoire/contact à ×2 sont conservés dans le dépôt.

## Protocole du comparatif

`tools/capture_duel_peint.sh` refuse de démarrer sans Xvfb et utilise le pilote audio Dummy.
Le MP4 est encodé avec `-an` ; le vérificateur exige une seule piste vidéo 1280 × 720,
les images de préparation/contact/réarmement/garde et un fond couvrant le viewport logique.
Aucun MovieWriter local, aucune fenêtre locale, aucun son ni essai sur téléphone.

« Avant » désactive les nouvelles séquences, sur les mêmes peintures et le même cadrage :
c'est un témoin de l'ancienne animation, pas un checkout de main. Un corps unique enchaîne
les trois techniques dans chacun des quatre cas : avant, après, vitesse double, nuit.
Le cas après comprend également une riposte du garde et une parade de Kamé.

Le banc maintient d'abord un plancher d'entraînement à 1 PV pour montrer les trois techniques
sans reconstruire les personnages ; les règles calculent les dégâts et aucun soin n'est
ajouté entre les actions. Ce plancher est retiré avant le Balayage final du cas après :
le garde tombe réellement, l'issue logique est « victoire » et Kamé prend sa pose de victoire.
La présentation des conséquences utilise `BattleScene.show_impact`, comme le combat du jeu.

## Sources artistiques et limites

Sources, prompts exacts, empreintes et calibrage :
[`art/deux_d/kame_lance_duel/`](../../art/deux_d/kame_lance_duel/).
Génération avec **ImageGen intégré, en mode édition depuis la planche canonique** ; montage
et nettoyage technique de l'alpha avec Pillow, sans dessiner ni déformer les anciennes poses.
Le registre des droits est mis à jour. Reproduction :
`/usr/bin/python3 tools/assets/kame_lance_duel_2d.py` (Pillow requis).

Ce lot livre une animation par poses peintes, avec anticipation, contact et récupération
propres. Il ne contient pas une animation dessinée image par image. Les intervalles entre
poses et des réactions encore plus spécifiques constituent le prochain travail artistique.
Le comparatif isolé ne valide pas toute la campagne, les autres armes, ni la fluidité sur
appareil. Les tests ne constituent pas une note artistique.
