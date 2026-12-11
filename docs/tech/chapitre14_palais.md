# Chapitre 14, seconde moitié : le palais, le duel, les trois fins

Dossier 11 (v1, validé par Kevin le 9 décembre), sections 6.4 à 6.6, 8 et 9. Décision de Kevin du
11 décembre : le jeu garde 14 chapitres ; le chapitre 14 se construit à deux fils. Le fil du
chapitre 14 fait le conseil de guerre, la plaine et la brèche (6.1 à 6.3, `docs/tech/chapitre14.md`,
`core/army/`, `data/armee/`) ; ce fichier couvre la suite, du palais à l'épilogue.

## Lots

| Lot | Contenu | État |
|---|---|---|
| 1 | Antichambre du trône, duel contre Essomba en trois phases, Les Deux Moitiés (liée 15), combat avec l'équipe de la partie, éclairages du siège, de l'aube et du deuil, départs directs | livré (PR #99) |
| 2 | Récit : cour, portes, antichambre (Ebongué, Ngono, Akissi), porte (Les Deux Moitiés), duel, cour à l'aube, trois épilogues ; déclencheurs ; l'exil perdu au tour 30 ; trois bots en CI | livré (#104) |
| 3 | Yao et Koffi au couronnement (s'ils ont rejoint), Sékou seulement s'il est revenu ; Chroniques du chapitre 14 (récit du palais et des fins, visages d'Akissi, Ngono et Ebongué) | livré (cette PR) |
| 4 | Bakary rallié au duel (attend son profil de compagnon, fil du siège), mise en scène | à venir |

## Raccord avec le siège (accord entre les deux fils)

Le siège pose, et ce chapitre lit : `fin.issue` (couronnement, prix_fort, exil, calculée une seule
fois à l'entrée de la brèche [D]), `fin.etre_cher` (vide hors prix fort), `fin.etre_cher_blesse`,
`fin.force`, `ch14.bakary` (rallie, vaincu), `ch14.modou`, `ch14.kouassi`, `ch14.etonde`,
`ch14.ouvre` (kame, alma), `ch14.couloir_perdu`. À la jonction des fronts dans la grande cour, il
pose `ch14.siege=fini` (équipe commune reformée, l'être cher tombé ou relevé, et retiré de la
partie s'il est tombé). Ce fichier pose l'étape `ch14.palais` (palais, antichambre, porte, duel,
aube, epilogue) et, après l'épilogue, `chapitre14.fini`. Déclencheur de raccord :
`data/recit/declencheurs/grande_cour.ch14_palais.json`, si `ch14.siege=fini & !ch14.palais`.

Du chapitre 13, on lit `objet.testament`, `objet.lettre_essomba`, `objet.lettre_ndoumbe`,
`preuve.sage_femme`, `akissi.a_vu_preuve`, `ch13.koffi` et `ch13.yao`, et l'imprégnation
`deblocage.souffle_du_roi`.

## Lieux (lot 1)

| Lieu | Rôle | Note |
|---|---|---|
| `grande_cour` (prologue) | arrivée au soir du siège, scène calme de l'aube, épilogue du couronnement | éclairages `siege` (ciel embrasé) et `aube` ajoutés ; `fete` reste celui du prologue |
| `antichambre_trone` (neuf) | 6.4 : Ebongué, Ngono, Essomba, Akissi, vus depuis la porte | volumes neutres [D], forme des appartements de Ngono sans les lits ; capitale |
| `salle_du_trone` (prologue) | 6.5 : le duel ; épilogues du prix fort et de l'exil | éclairage `deuil` ajouté (jour pâle) ; la nuit du prologue pour le duel |

## Le duel (lot 1)

Essomba seul contre les jumeaux et l'équipe (section 9.3), en trois combats enchaînés par le
récit [D] : la lecture du testament coupe vraiment le combat, les PV repartent pleins à chaque
phase [D]. Placements `data/battle/placements/salle_du_trone.ch14_palais.json` (tous sur demande,
dans la nef, place du combat d'essai, vérifiée dégagée).

| Rencontre | Essomba | Fin du combat | Simulation (200) |
|---|---|---|---|
| `ch14_essomba_1` | le roi seul : Lame du palais, L'art du palais (toute l'équipe, Ralenti), Garde du palais sous 50 % | à genoux (inabattable) : Kamé tend le testament | 95 %, 53 tours |
| `ch14_essomba_2` | il a lu : plus fort, moins protégé (Force +, Défense −), La colère du roi tous les deux tours, vise le plus faible sous 50 % | à genoux | 92 %, 50 tours |
| `ch14_essomba_couronnement` | dernier souffle | à genoux : il pose son arme | 94 %, 42 tours |
| `ch14_essomba_prix_fort` | dernier souffle, abattable | il tombe (moment `mort_essomba`) | 94 %, 42 tours |
| `ch14_essomba_exil` | le maître, plancher de 60 % de ses PV | entraînement : l'équipe tombe, ou le roi l'emporte au tour 30 (moment `fin: "defaite"`, nouveau) ; l'histoire continue sans retour à la sauvegarde | 0 %, 28 tours |

Niveaux 56 et 57 [D] (le siège vise 55, « tout fait » 60). Expérience : 2 600, 2 600 puis 1 800.

**Équipe de la partie** (`equipe_partie`, [PartyTeam]) : ces cinq combats se jouent avec les
actifs et les remplaçants du joueur (quatre au plus), leurs armes, postures et imprégnations,
Kamé et Alma toujours actifs (`obligatoires`). Sans cela l'être cher tombé à la brèche
reviendrait dans une équipe écrite. La simulation et les tests gardent l'équipe écrite (`equipe`).

**Les Deux Moitiés** (liée 15) : Kamé (Souffle du roi) et Alma (voie Lien), 50 d'Énergie,
puissance 200 sur tous les ennemis, traverse les Boucliers, une fois par combat [D] ; drapeau
`deblocage.liee.les_deux_moities`, posé devant la porte de la salle du trône (lot 3).

## Récit (lot 2)

Étape `ch14.palais` : `palais` → `antichambre` → `porte` → `duel` → `aube` → `epilogue` → `fin`.

| Scène | Lieu, déclencheur | Pose |
|---|---|---|
| `ch14_palais_00_cour` | cour, « auto » à (0, 8,5), rayon 2,5 : part dès la fin de la jonction du siège | `ch14.palais=palais` |
| `ch14_palais_01_portes` | cour, OUVRIR la grande porte (0, −10,6) ; Awa ou une servante | `antichambre`, voyage |
| `ch14_palais_02_antichambre` | antichambre, à l'arrivée : trahison d'Ebongué, aveu de Ngono, Akissi | `porte`, `ch14.ngono=morte`, `ch14.ebongue=mort` |
| `ch14_palais_03_porte` | antichambre, OUVRIR (0, −7) : les mains jointes | Les Deux Moitiés, `duel`, voyage |
| `ch14_palais_04_duel` | salle du trône, à l'arrivée : trois combats, lecture du testament, réplique selon la trace | `ch14.essomba` (mort, exile, roi), `aube`, voyage |
| `ch14_palais_05_aube` | cour (éclairage `aube`), à l'arrivée : Étondè, l'être cher (`{nom:fin.etre_cher}`) | `epilogue`, voyage vers l'épilogue |
| `ch14_palais_06_<fin>` | couronnement : cour (éclairage `couronnement`, distinct de `fete` qui relance le prologue) ; prix fort : salle (`deuil`) ; exil : salle de nuit | `chapitre14.fini`, `jeu.fin=<fin>` |

Reprises de sauvegarde : `ch14_palais_porte_cour_vers_salle` et `ch14_palais_vers_salle`
(rejouables) ramènent à l'antichambre ou à la salle si la partie a été quittée entre deux
scènes. Les noms `{nom:…}` passent par `StoryText` (fil du siège). Répliques [D] hors des textes
clés du dossier, à retravailler avec Kevin.

Bot : `data/bot/chapitre14_palais*.json` (trois fins, tâche CI « Bot (chapitre 14, palais et
fins) », 95 s chacune en local). Le pilote du bot sait maintenant suivre un voyage vers le même
lieu (la cour à l'aube puis au couronnement : `BotJourney.arrive_next`).

**Chroniques** : `recit.chapitre14` dans `data/chroniques/chroniques.json` (le palais, le sort
d'Essomba, la fin jouée seulement) ; le fil du siège ajoute ses paragraphes en tête de la même
liste. Visages : Akissi, Ngono et Ebongué (nouveaux), lignes ajoutées à Essomba, Awa, Bakary,
Koffi, Yao et Étondè. `chapitre14` ajouté à `data/recit/chapitres.json` (même entrée que le fil
du siège).

## Départs directs

`--depart=chapitre14_palais` (fin du prix fort, force 14, Tidiane tombé, Bakary rallié),
`chapitre14_palais_couronnement` (force 21) et `chapitre14_palais_exil` (force 7, Bakary vaincu) :
grande cour au soir du siège, `ch14.siege=fini`, équipe commune au niveau 56, drapeaux des
chapitres 13 et 14 posés comme les deux fils les écrivent. Bakary et Yao n'entrent pas encore dans
l'équipe : leurs profils de compagnons viendront des fils des chapitres 13 et 14 (lot 2).

## Tests

`tests/unit/test_chapter14_duel.gd` (phases, fins, équipe de la partie, liée 15),
`tests/unit/test_party_team.gd` ([PartyTeam]), `tests/unit/test_chapter14_palais_story.gd` (étapes, déclencheurs, fins), `tests/integration/test_chapitre14_palais.gd`
(antichambre, budget, place du duel, éclairages, départs). Simulation :
`godot --headless --path . -s tools/sim/sim_combat.gd -- --combats=200 ch14_essomba_1 ch14_essomba_2 ch14_essomba_couronnement ch14_essomba_prix_fort ch14_essomba_exil`.
