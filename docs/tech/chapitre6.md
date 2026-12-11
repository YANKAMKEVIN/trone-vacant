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
| torches / palissade / enclos | 18–19 | 96,5 % / 80,5 % / 84 % | 75–98 / 70–99 / 75–98 |
| paliers 1, 2, 3 | 19–20 | 100 % / 97,5 % / 97,5 % | 80–100 / 70–99 / 75–99 |
| Owona brume / jour | 21 | 89,5 % / 94 % | 60–95 |

Les combats d'Owona seront refaits au lot 2 avec ses règles propres (brume, volée, chute à l'eau).

## Valeurs par défaut [D]

- Tailles des lieux, tracés, hauteurs, paliers, trouvailles (baumes, remèdes, toniques, sels,
  cauris) ; nappe d'eau à −0,45 m, talus −1,6 m sur 3 m.
- Moments par défaut : chenal au matin, Mbanda le jour, rizières, îlot et puits la nuit, Grand
  Puits au matin, colonne le jour (les scènes du lot 3 décident).
- Stats des ennemis et de Coumba (niveau 12, croissance proche de Tano), techniques Remous
  (35 d'Énergie, puissance 70, recul 0,3), Enlacement, Gueule du Silure, Vague de vase.
- Composition des combats, fourchettes visées.
