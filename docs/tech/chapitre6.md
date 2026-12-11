# Chapitre 6 : les Lacs de Brume (Sika à 19 ans)

Source : dossier 06 v1, validé par Kevin le 9 décembre (https://claude.ai/artifact/8eA5c5r5puTUkAWmouKj2r) ;
carte du royaume (`docs/design/carte-royaume.md`, région à l'ouest, au-dessus de la Source) ;
« Climats et milieux » v1 (région `lacs_de_brume` de `data/climat/regions.json`).

Découpage en trois lots, comme le chapitre 4 :

1. **Lieux et bestiaire** (ce lot) : sept lieux tracés en volumes du moteur, bêtes et soldats des
   Lacs, Coumba, dix-huit combats réglés à la simulation.
2. **Systèmes** : la voie Voile en exploration (traverser une zone gardée sans être vue, temps
   limité), l'Appel du Héron (une fois par combat, Aile de brume), tomber à l'eau (un renversé perd
   son tour, combat d'Owona), la brume liée à l'heure et au choix (`lacs.puits_rallumes`), Owona qui
   disparaît dans la brume ou tient le sommet au soleil. La province à deux camps, le serment,
   l'écran des Serments et les peurs cachées viennent du fil du chapitre 5
   (`data/provinces/<province>.json`, drapeaux `allegeance.<province>.<camp>`, `serment.<province>`,
   `acte.*`, `indice.*`, logique `core/allegiance/`) : le chapitre 6 n'ajoute que son fichier.
3. **Histoire** : les douze étapes, le choix Brume ou Jour, Owona, le serment, le rêve de sortie ;
   bot `chapitre6` en CI par la Brume et par le Jour.

## Lot 1 : les lieux

Chaque lieu a un tracé (`trace`, `docs/tech/traces.md`) : une principale, au moins un détour qui
finit sur une trouvaille, des paliers plats pour les combats (rayon 5,4 m au moins, toutes les places
des combattants dessus). Les lieux d'eau posent une nappe (`zones`, surface `eau`) à −0,45 m et un
**talus négatif** (`hauteur` −1,6) : hors des voies, le sol plonge sous l'eau, et les chemins
deviennent des levées et des passerelles. Vérifiés par `tools/traces/verifier.gd` (0 problème) et
`tests/integration/test_chapitre6.gd`.

| Lieu | Étapes | Voies | Paliers de combat |
|---|---|---|---|
| `chenal_roseaux` | 1 | levée, roseaux (raccourci), nasse (cul-de-sac), tertre (belvédère) | anguilles, sanglier |
| `mbanda` | 2, 3, 7, 8, 12 | grande passerelle, ponton du conseil, greniers, embarcadère | (aucun : la place, le ponton) |
| `rizieres_terrasses` | 4 | diguette (monte de 4,4 m), riz haut, cabane des semences, crête | terrasse 1, terrasse 2, replat de Coumba |
| `ilot_pecheurs` | 5 | levée, roseaux (traversée Voilée), pointe des archers, barque | hameau, pointe des archers |
| `puits_eteints` | 6 | levée de pierre, roseaux, colonne couchée, trou du Silure | gué des anguilles, eau immobile (Héron), trou du Silure |
| `grand_puits` | 9 | allée du camp (assaut), roseaux de l'ouest (infiltration), enclos, réserve | poste des torches, palissade, enclos des otages |
| `colonne_puits` | 10, 11 | rampe en lacets (monte de 6 m), niche, balcon | trois paliers, sommet (Owona) |

Départ direct : `--depart=lacs_de_brume` (Sika et Ndèye au chenal, niveau 12, sans histoire).
Captures : `tools/capture/capture_chapitre6.gd`.

## Lot 1 : bestiaire et combats

Bêtes : anguille de vase (en banc, Enlacement qui Ralentit), sanglier des roseaux, Silure des
profondeurs (mini-boss, Vague de vase tous les deux tours). Soldats de la Lance (seule tache de
rouge sombre, figure du garde en attendant) : chercheur, archer sur pirogue, porteur de torche,
soldat. Le Héron de brume (épreuve : tenir six tours, il ne tombe pas). Owona, le Traqueur, sept
ans plus tard (`owona_lacs`, niveau 21). Coumba : briseuse à la perche ferrée (Frapper atteint le
second rang ; Remous : tous les ennemis Ralentis et repoussés).

Niveaux visés : 12 en entrant, 21 à la fin (`niveaux_vises` « 6 »). Verrous : Voile fermé jusqu'à
son fragment (étape 5), Appel jusqu'à l'épreuve du Héron (étape 6), Lien et Foudre fermés.

Simulation (200 combats, `tools/sim/sim_combat.gd`) :

| Rencontre | Niveau | Victoires | Visé |
|---|---|---|---|
| anguilles 1 / 2 | 12 | 100 % / 92,5 % | 85–100 / 80–100 |
| sanglier | 13 | 99,5 % | 80–100 |
| terrasse 1 / 2 | 14 | 91 % / 98 % | 80–100 / 75–98 |
| coumba | 15 | 100 % | 80–100 |
| îlot, archers | 15 | 92 % | 75–98 |
| gué des anguilles | 16 | 100 % | 85–100 |
| Silure | 17 | 92,5 % | 70–95 |
| Héron (tenir) | 17 | 100 % | 85–100 |
| torches / palissade / enclos | 18–19 | 96,5 % / 88 % / 94 % | 75–98 / 70–99 / 75–98 |
| paliers 1, 2, 3 | 19–20 | 100 % / 89,5 % / 94 % | 80–100 / 70–99 / 75–99 |
| Owona brume / jour | 21 | 77,5 % / 83,5 % | 60–95 |

(Chiffres repris après le lot 2, avec Aile de brume dans le jeu de Sika.)

## Lot 2 : les systèmes

Combat (`core/battle/battle_tricks.gd`, appelé par le combat, la résolution et la file) :

- **Aile de brume** (l'Appel du Héron, `aile_de_brume`) : une fois par combat (`une_fois_par_combat`,
  refus « Une fois par combat. »), tous les ennemis Brouillés : leur prochain coup a 50 % de chances
  de manquer, et Brouillé part avec ce coup, touché ou non. Se défendre ou soigner ne le consomme pas.
- **Owona dans la brume** (`owona_brume`, `disparait_tous` 2) : à la fin de chacun de ses deuxièmes
  tours il devient Voilé (on ne le vise plus, son coup suivant a le bonus du Voile, puis le Voile
  tombe) : un tour sur deux, comme le dossier. La Vision le voit et lui ôte son Voile ; l'IA de
  l'équipe (bot, simulation) le révèle d'abord, et se défend quand plus rien n'est visable.
- **Au bord de l'eau** (`eau` de la rencontre : le sommet au soleil) : un coup qui `renverse` (la
  perche de Coumba, le Crochet du Traqueur) fait tomber à l'eau ; le renversé perd un tour entier
  (`regles.eau.retard`). Ailleurs, c'est un simple recul.
- **Owona au soleil** (`owona_lacs` et deux archers du sommet qui tirent une volée tous les trois
  tours) ; Owona dans la brume n'a qu'un chercheur avec lui.

Exploration (`core/story/stealth.gd`, `game/story/stealth_field.gd`) : dans un passage discret, une
fois `deblocage.voie.voile` posé, le bouton **VOILE** suit Sika partout (hors des cachettes, où SE
CACHER suffit) : six secondes sans être vue, puis dix de recharge (`voile` du passage pour les
changer) ; les cônes de regard pâlissent pendant le Voile. Les passages des Lacs (la patrouille de
l'îlot avec la famille, l'infiltration du Grand Puits) arrivent avec l'histoire, au lot 3.

Brume : l'état `brume` de la province suit les moments (matin, soir) et s'allume à toute heure avec
`lacs.puits_rallumes` (le choix de la Brume) ; vérifié par `test_climate_resolver.gd`.

Tests : `test_battle_tricks.gd`, `test_stealth.gd` (Voile), `test_chapter6_bestiary.gd`.


## Lot 3 : l'histoire

Données écrites par un seul outil (gabarit du chapitre 4) : 26 scènes `ch6_*`
(`data/recit/scenes/`), les déclencheurs des sept lieux et `kelenga.ch6.json`, les combats placés
(`data/battle/placements/<lieu>.json`), deux passages discrets (`data/recit/discretion/ilot_pecheurs.json`
et `grand_puits.json`), la province `data/provinces/lacs_de_brume.json`, les départs directs
`chapitre6` et `chapitre6_jour`, les deux parcours du bot.

| Étape | Lieu | Ce qui se joue | `ch6.etape` |
|---|---|---|---|
| 0 | Kelenga | fin du ch. 5 : Kamé se repose au foyer (SE REPOSER), l'histoire passe à Sika [D] | → `chenal` |
| 1 | chenal | rêve, anguilles, sanglier | `chenal` |
| 2–3 | Mbanda | Owona passe ; Nanga refuse ; SOIGNER chez Bintou, Serments ouverts ; Sadio file | `mbanda`, `soins` |
| 4 | rizières (nuit) | deux terrasses ; Coumba rejoint au replat (`coumba.compagne`) | `sadio` |
| 5 | îlot (nuit) | fragment du Voile ; traversée Voilée avec la famille (`ch6.ilot_traverse`) | `ilot` |
| 6 | puits (nuit) | gué ; épreuve du Héron ; l'Appel | `puits` |
| 7 | Mbanda, ponton | otages ; choix **Brume** (puits rallumés) ou **Jour** | `conseil` |
| 8 | Mbanda (nuit) | indices lampe, tunique, pêcheur ; aveu de Nanga ; PARTIR | `nuit` |
| 9 | Grand Puits | Brume : entrée Voilée par les roseaux ; Jour : torches, souffle, palissade ; enclos, Ébéné | `camp` |
| 10–11 | colonne | trois paliers ; secret du roi ; Owona (brume ou soleil) ; repêcher ou laisser | `colonne` |
| 12 | Mbanda, ponton | Ébéné ramené ; serment ; Bintou ; Coumba part ; rêve de sortie | `serment` → `fin` |

Province (dossier 06, 4.2) : l'histoire seule fait 17,5 (refus poli), une quête d'habitant de
+25,5 à +32,5, Ébéné ramené +25.

## Quêtes d'habitants [D]

Les quatre quêtes du dossier (7.2), écrites par `ch6_q_*` : données à Mbanda pendant les soins
(étape 3) ou la nuit (étape 8), rendues la nuit, chacune avec son acte (`grenier`, `pirogue`,
`remedes`, `cache_cache`). Drapeaux `quete.lacs_*` (en cours → étape → `finie`), distincts de ceux
de Kossa.

| Quête | Donnée | Tâche | Récompense [D] |
|---|---|---|---|
| Le grenier brûlé | riziculteuse, place (soins) | semences au bout de la diguette des semences (terrasses) | acte, 1 remède |
| La pirogue du passeur | vieux passeur, embarcadère (soins) | battre le Silure (détour des puits), reprendre la pirogue | acte, 50 Cauris |
| Les remèdes de Mama Ékané | vieille des remèdes, place (soins) | feuille de lune sur la diguette haute (terrasses) | acte, 2 remèdes ; indice du ch. 13 |
| Cache-cache dans la brume | une enfant, place (nuit) | trois enfants trouvés à la VISION (paniers, ponton, greniers), puis VOILE | acte ; réplique de Sadio |

Reportés : la technique de Soin améliorée (remèdes) et le raccourci par les chenaux (pirogue).
Le bot de la Brume joue les quatre ; celui du Jour aucune (l'histoire seule, refus). Test :
`tests/unit/test_lacs_quests.gd`.

Expérience : sur le chemin de l'histoire, l'équipe passait de 12 à 18 seulement ; l'expérience des
bêtes et soldats des Lacs est relevée [D] pour arriver au niveau visé de chaque combat (21 au sommet
par la Brume, un peu plus par le Jour qui a deux combats de plus). Première terrasse et sanglier
recalés (niveau 13 et 12), palissade allégée (un soldat, un chercheur, deux archers).

Bot (`.github/workflows/ci.yml`, job « Bot (chapitre 6) ») : `chapitre6` par la Brume (indices,
aveu, Voile au camp, Ébéné convaincu, **serment juré**) et `chapitre6_jour` par le Jour (assaut,
**refus poli**). Tests : `test_chapter6_story.gd`, `test_province_lacs.gd`.

## Valeurs par défaut [D]

- Tailles des lieux, tracés, hauteurs, paliers, trouvailles (baumes, remèdes, toniques, sels,
  cauris) ; nappe d'eau à −0,45 m, talus −1,6 m sur 3 m.
- Moments par défaut : chenal au matin, Mbanda le jour, rizières, îlot et puits la nuit, Grand
  Puits au matin, colonne le jour (les scènes du lot 3 décident).
- Lot 3 : répliques hors dossier ; SE REPOSER au foyer de Kelenga pour passer au ch. 6 ; souffle des bateliers entre
  torches et palissade (foyer) ; refus froid ; Voile des passages (6 s) ; gardes et cachettes.
- Lot 2 : Brouillé 50 % de manque ; Aile de brume 30 d'Énergie ; chute à l'eau = un tour ;
  Remous ramené à 45 d'Énergie et puissance 45 ; Crochet du Traqueur (puissance 110, renverse) ;
  Owona brume 680 PV, Owona soleil 1000 PV, vitesse 74 ; Voile d'exploration 6 s, recharge 10 s.
- Stats des ennemis et de Coumba (niveau 12, croissance proche de Tano), techniques Remous
  (35 d'Énergie, puissance 70, recul 0,3), Enlacement, Gueule du Silure, Vague de vase.
- Composition des combats, fourchettes visées.
