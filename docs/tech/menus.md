# Écran titre et menus hors combat

Bible UI/UX v0 (validée le 9 décembre) : menu du royaume « Sceau solaire », écrans du menu, réglages.
L'écran titre n'est pas décrit par la bible : sa composition est une valeur par défaut [D].

## Ce qui existe (lot 1)

| Écran | Fichiers | Données |
|---|---|---|
| Écran titre : la vraie salle du trône la nuit, caméra qui avance vers le trône, blason lion et soleil, jumeaux de dos devant le trône, rayon de lune et braises (`TitleSet`), titre gravé, CONTINUER / NOUVELLE PARTIE / RÉGLAGES | `game/ui/title/` | `data/ui/titre.json` |
| Bouton du menu (haut droite, 128 px, 60 %) et menu du royaume : monde figé et flouté, plaque de Kamé, six médaillons, bandeau d'or (objectif, sauvegarde), ouverture animée du médaillon | `game/ui/menu/` | `data/ui/menu_royaume.json` |
| Réglages : niveau graphique (haut S24, moyen S21, bas plus anciens), quatre volumes, vitesse et taille du texte, vibrations, mouvements réduits, gaucher, retour à l'écran titre | `game/ui/menu/settings_screen.gd`, autoload `Settings` | `data/ui/reglages.json` |

Logique sans écran : `core/menu/kingdom_menu_model.gd` (entrées ouvertes ou fermées, carte de Kamé,
ligne de sauvegarde qui ne ment jamais), `core/menu/title_model.gd` (Continuer, protection d'une
partie illisible ou plus récente, deux touchers pour effacer), `core/settings/player_settings.gd`.

## Équipe et Sac (lot 2)

- Logique : `core/party/` ([PartyState], [TeamModel] avec son `Picker` « toucher puis toucher »,
  [BagModel] : onglets, fiche, soin hors combat, objets jetés, objets de l'histoire tirés des
  drapeaux `objet.<id>`). Données : `data/partie/` (départ, objets), `data/ui/equipe.json`,
  `data/ui/sac.json`.
- Écrans : `game/ui/menu/team_screen.gd`, `member_card.gd`, `bag_screen.gd`, `bag_detail.gd` ;
  ouverts par les médaillons Équipe et Sac (`ecran` de `menu_royaume.json`). Chaque changement
  appelle `Saves.save_now()`.
- Tests : `test_party_state`, `test_bag_team_models`, `test_team_bag_screens` ; bot `menus`.

## Chroniques (lot 3)

`ChroniclesScreen` (`game/ui/menu/chronicles_screen.gd`, page `chronicles_page.gd`), logique pure
`ChroniclesModel` (`core/chronicles/`) et `Chapters` (`core/story/chapters.gd`). Ouvert par
`prologue.fini`. Quatre onglets : Le récit, Secrets, Visages, Lexique (`docs/tech/lexique.md`) ; rien ne s'y modifie. Chaque paragraphe
et chaque ligne d'un visage a sa condition « si » (celles des scènes) ; `check_data.py` vérifie que
chaque scène citée existe et ne se rejoue pas (sinon son drapeau `recit.<id>` n'est jamais posé).
Tests : `test_chronicles.gd`, `test_chronicles_screen.gd` ; captures : `capture_menus.gd`.

## Bestiaire

Septième médaillon (grille 4 + 3) : `BestiaryScreen`, logique `BestiaryModel`. Voir
`docs/tech/bestiaire.md`.

## Mode photo

Huitième médaillon, en 3D seulement (absent du menu 2D) : il ferme le menu sur le mode photo,
le monde restant figé. Voir `docs/tech/photo.md`.

## Règles appliquées

- Ouvrir le menu met l'arbre en pause (`get_tree().paused`) ; le menu, le bouton et l'audio
  tournent en `PROCESS_MODE_ALWAYS`. Le joystick lâche ses doigts à la pause et ignore les
  touchers posés sur le bouton du menu (`TouchStick.blockers`).
- Le menu suit le lieu en cours à chaque voyage (`MenuLayer.set_place`).
- Le bouton du menu se cache pendant une scène du récit (`place.story.is_playing()`) et un combat
  (nœud `Rencontres` qui répond `busy`).
- Une entrée fermée reste visible, grisée, avec sa raison ; la toucher fait trembler le médaillon
  (pas de fenêtre). Équipe et Sac sont ouvertes mais leurs écrans arrivent au lot 2.
- Nouvelle partie = début du prologue (`data/ui/titre.json`, « nouvelle_partie_depart » →
  `data/debug_start/prologue.json`).
- Nouvelle partie sur une partie existante : premier toucher = carte en BRAISE avec
  l'avertissement, second toucher dans les 3 s = effacement. Une partie illisible ou plus récente
  ne peut pas être effacée depuis l'écran titre.
- Réglages appliqués tout de suite et gardés dans `user://reglages.json` (pas la partie ; la clé
  `graphics_tier` du socle est reprise telle quelle). Vibrations coupées = `UiStyle.vibrate` ne
  vibre plus nulle part (le son d'interface reste).
- Bus audio (`default_bus_layout.tres`) : Musique, Effets, Ambiances, Voix, Interface (curseur Général = Master).
- Pour le récit : `Settings.values.characters_per_second()` et `text_scale()` donnent la vitesse
  et la taille du texte choisies.

## Vérifier

```bash
tools/test.sh -f menu,player_settings   # modèles, menu, réglages, écran titre
tools/bot.sh menus                       # le bot traverse titre, menu et réglages avec de vrais touchers
xvfb-run -a godot --path . --rendering-driver opengl3 --resolution 2340x1080 -s tools/capture/capture_menus.gd
```

Les options `--depart`, `--bot`, `--recit` et `--combat` vont toujours droit au jeu, sans écran titre.

## Valeurs par défaut [D]

Écran titre : caméra de (0 ; 2,2 ; 11,5) à (0 ; 2,6 ; 4,5) en 40 s, aller et retour, champ 48° ;
titre 112 px espacé ; blason de 180 px de haut, bloc du titre à 3 % du haut ; jumeaux à x = ±0,38 m, z = −0,5 m, de dos ; rayon de lune de (0 ; 8,8 ; −6,5) vers le trône, intensité 0,35, tache 4 ; 90 braises de 6 cm ; trois cartes de 420 × 152 px ; musique de la salle dès le titre ; apparition
1,6 s. Menu : médaillons de 216 px, plaque de 560 px, bandeau de 84 px, flou 2,5, voile 0,25 s ;
plaque en marbre du sol de la salle (jeton PIERRE_ROUGE) ; Équipe et Sac affichent « seul » et
« vide » tant que la partie ne garde ni équipe ni sac. Raisons des entrées fermées : Serments
« s'ouvre avec la 1re province » (bible), Carte « s'ouvre en quittant le palais », Chroniques
« s'ouvre après la nuit du palais ». Réglages : musique 80 %, effets 90 %, voix 100 %,
interface 60 % (bible), texte normal (45 caractères/s), taille 100 %, vibrations oui.

## Suite

1. Sauvegarde v2 (sac, équipe, Cauris), validée seule sur téléphone (règle 1).
2. Écrans Équipe et Sac (bible : plaques de pierre rouge, portraits en médaillons).
3. Style final des panneaux et boutons : celui que Kevin retiendra pour le combat (inspiré de
   Pokemake), partagé par `UiStyle` / `UiSkin`.
