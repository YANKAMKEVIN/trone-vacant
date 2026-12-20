# Premières minutes : les commandes apprises en jouant

_12 décembre 2026, jalon J3 de `docs/design/a-voir-apres.md` (manque n° 6), première partie._

Le prologue apprend les commandes hors combat sans mur de texte : une aide d'une phrase se pose
**sur la commande** (joystick, moitié droite de l'écran, bouton d'action, bouton du menu, sceau de
sauvegarde) avec le geste dessiné dessus, **seulement si le joueur ne l'a pas déjà fait**, et
disparaît dès qu'il le fait. Le combat a déjà son entraînement (`docs/tech/entrainement_combat.md`).

## Ce que voit le joueur

| Moment du prologue | Aide | Geste dessiné | Acquise quand |
|---|---|---|---|
| Cache-cache, après la première scène (3 s sans bouger) | « Pose le pouce à gauche et fais-le glisser pour marcher. » | pouce fantôme qui monte dans le joystick | 2,5 m marchés |
| Ensuite (5 s sans toucher la caméra) | « Glisse le pouce à droite pour regarder autour de toi. » | pouce qui balaie la moitié droite | 1,2 radian tourné au pouce |
| Le bouton d'action s'offre (0,6 s) | « Ce bouton apparaît près de ce qui compte. Touche-le. » | onde turquoise autour du bouton | une action faite |
| Première sauvegarde après une cachette trouvée | « Partie sauvegardée. Le jeu sauvegarde seul après chaque scène. » | le sceau d'or allumé | lue jusqu'au bout (4,5 s) |
| Deuxième manche (6 s sans courir) | « Pousse le pouce jusqu'au bord du cercle pour courir. » | pouce qui va jusqu'au bord | 1,5 s de course |
| Troisième manche (4 s) | « Le menu du royaume garde ton objectif, ton équipe et les réglages. » | onde autour du bouton du menu | menu ouvert |
| Couloir des servantes et forêt (gardes en ronde) | « Les gardes voient dans la lueur rouge au sol. Près d'une cachette, touche SE CACHER. » | aucun | caché une fois |

Plus tard dans l'aventure, à la première rencontre (lot 2) :

| Moment | Aide | Geste dessiné | Acquise quand |
|---|---|---|---|
| Le bouton PRENDRE s'offre sur un point de récolte (chapitre 1) | « Ce qui scintille se ramasse. Au foyer, herbes et résine deviennent remèdes et torches. » | onde autour du bouton | un point pris |
| Le bouton SE REPOSER s'offre (Refuge des Maîtres) | « Au foyer, l'équipe se repose et se soigne, et l'on y fabrique remèdes et torches. » | onde autour du bouton | repos pris |
| Le bouton FORGER s'offre | « À la forge, une arme monte de rang : ses techniques frappent plus fort. » | onde autour du bouton | forge ouverte |
| Les Serments s'ouvrent (chapitre 5, `serments.ouverts`) | « Les Serments sont ouverts : le menu montre ce que chaque province pense de toi. » | onde autour du bouton du menu | écran des Serments ouvert |

L'Allégeance reste muette avant les Serments (choix du chapitre 1 : « rien ne l'affiche ») ;
les écrans du foyer et de la forge ont déjà leurs lignes d'aide, l'aide les annonce seulement.
Une action ne compte que pour l'aide qui vise ce que le bouton offrait (prendre une herbe
n'apprend pas le foyer) : clés `verbe` et `offert` de l'aide.

- Une seule aide à la fois, 1,5 s d'écart entre deux ; rien pendant une scène, un plan de voyage,
  un combat, le foyer, la forge, le menu, le voile de chargement ou un fondu.
- Non acquise, une aide s'efface au bout de 7 s et revient au plus deux fois, 25 s plus tard.
- Acquise : coche turquoise, petit son de validation, fondu. L'acquis est gardé dans la partie
  (drapeaux `aide.<id>`) : il survit à la relance. Toutes les aides s'arrêtent avec le prologue
  (`!prologue.fini`).
- **Sceau de sauvegarde** : un petit soleil d'or sous le bouton du menu s'allume 1,6 s à chaque
  sauvegarde réussie (fin de scène, voyage) ; rien si l'écriture échoue (le menu le dit).
- **Réglages → Accessibilité → Aides à l'écran** (oui par défaut) coupe tout. Mouvements réduits :
  le geste ne boucle plus.

## Architecture

| Rôle | Fichier |
|---|---|
| Données (textes, ancres, gestes, conditions, délais) | `data/tutoriel/aides.json` (traduit dans `data/i18n/en/tutoriel/`) |
| Logique pure : quelle aide, quand, acquise ou non | `core/tutorial/tutorial_coach.gd` ([TutorialCoach]) |
| Branchement dans le lieu : ce que fait le joueur, état du moment | `game/ui/coach/coach_layer.gd` ([CoachLayer], `Place.coach`) |
| Bulle et geste dessinés | `game/ui/coach/coach_hint.gd` ([CoachHint]) |
| Sceau de sauvegarde | `game/ui/coach/save_seal.gd` ([SaveSeal]) |

Ce que le jeu donne au coach (`observe`) : mètres marchés et secondes de course ([Player]),
rotation de caméra au pouce (`TouchStick.camera_turned`), action avec ce que le bouton offrait
(bouton touché, scène lancée alors qu'un déclencheur était offert, point de récolte pris :
`HarvestSpots.taken`), menu ouvert (`MenuLayer.opened`), écran du menu ouvert
(`MenuLayer.entry_opened`), cachette ([StealthField]). L'état du moment (`step`) : occupé, bouton offert, gardes en ronde,
sauvegarde de moins de 3 s.

Ajouter une aide : une entrée dans `aides.json` (le test `test_real_data_is_valid` vérifie ancres,
gestes, acquis, moments et ordre « apres »), puis `python3 tools/i18n.py --maj` et l'anglais.

## Tests

- `tests/unit/test_tutorial_coach.gd` : délai, geste déjà fait (aide jamais vue), acquis en direct,
  drapeau de la partie, scène qui interrompt, rappels limités, « apres », condition du récit,
  bouton, aide lue, réglage coupé, priorité, validation, textes courts.
- `tests/integration/test_coach_layer.gd` : dans les appartements de l'Aube, aide posée sur le
  joystick puis acquise en marchant, caméra au pouce droit, bouton d'action (à gauche du bouton,
  acquise en agissant), sceau et aide de la sauvegarde, échec d'écriture, menu, scène, réglage
  coupé, fin du prologue.
- `tests/integration/test_coach_camp.gd` : au banc du foyer, récolte (acquise en prenant, sans
  apprendre le foyer), foyer, forge, Allégeance (le Sac ne l'apprend pas, les Serments oui).
- Bot `banc_foyer` : il doit acquérir `aide.recolte`, `aide.foyer`, `aide.forge`.
- Bot `prologue` : il doit acquérir la marche, le bouton et la cachette (`aide.*` dans ses
  `expect_flags`).

## Valeurs par défaut [D]

Tous les textes et chiffres ci-dessus ; bulle de 620 px de texte au corps du dialogue (suit la
taille du texte des réglages), panneau NUIT_FORTE à filet LAITON (TURQUOISE une fois acquise),
fondu 0,3 s, geste en boucle de 1,6 s, balayage de 150 px ; sceau de 72 px, 16 px sous le bouton
du menu ; « sauvegarde toute fraîche » = 3 s.

## Suite proposée (J3)

Gestes SAUTER/GRIMPER et nage, aide « appui long = historique » sur le panneau de dialogue ;
mode histoire et manette attendent l'avis de Kevin.
**À valider sur le S24** avec le prochain lot joué : lisibles, bien placées, jamais gênantes,
disparaissent au bon moment.

## Aides des mécaniques d'après le prologue (20 décembre 2026, point 40)

Même coach, mêmes règles (une seule fois, à la première occasion, jamais bloquante, coupée par
« Aides à l'écran ») ; l'acquis reste `aide.<id>` dans les drapeaux de la partie : **aucun champ de
sauvegarde neuf**, une ancienne partie voit simplement l'aide une fois. Conditions, délais et
textes [D], dans `data/tutoriel/aides.json` (anglais dans `data/i18n/en/tutoriel/`).

| Aide | Moment (`si`, `quand`) | Acquise quand |
|---|---|---|
| `carte` | `voyage.carte` (camp de l'Aube), 4 s ; ancre : menu | écran Carte ouvert |
| `partir` | bouton PARTIR (table de la carte) | PARTIR pris |
| `bannieres` | `ch12.etape=rallier`, 6 s | lue (9 s) |
| `voile` | bouton VOILE (`deblocage.voie.voile`) | VOILE pris |
| `conseil` | bouton OUVRIR de la tente (`chapitre13.fini & !ch14.etape`) | conseil ouvert |
| `bataille` | `ch14.etape=plaine`, 3 s | lue |
| `bestiaire` | `chapitre1.fini`, 30 s ; ancre : menu | Bestiaire ouvert |
| `chroniques` | `prologue.fini`, 60 s ; ancre : menu | Chroniques ouvertes |
| `photo` | `chapitre3.fini`, 30 s ; ancre : menu | Photo ouverte |

Les écrans du menu s'apprennent en les ouvrant (`TutorialCoach.SCREENS`, `entry_opened`). Non couvertes
(déjà annoncées ailleurs) : déblocages de combat (notification « progres » + entraînement), terrains
de combat (crue, Nuit glacée, Feu de berger : bannières de combat), artisanat/foyer/forge/Serments (lot 2).
Test : `tests/unit/test_coach_mecaniques.gd` (une aide = un test : paraît, acquise, ne revient pas, relance).
