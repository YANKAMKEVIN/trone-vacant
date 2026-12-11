# Chapitre 11 : le piège et les retrouvailles

Dossier 11 (v1, validé par Kevin le 9 décembre), section 3. Les deux héros, ≈ 1 h 30, niveaux
38 → 42. Le chapitre ferme la partie II et ouvre la III : Essomba envoie un faux messager à Kamé
et un faux réfugié à Sika, les jumeaux se battent au Gué des Deux Rives sans se reconnaître, la clé
s'emboîte (Sika devient Alma à l'écran, la voie Foudre s'ouvre), puis Kouassi referme la seconde
mâchoire du piège et les jumeaux se battent pour la première fois côte à côte.

## Lots

| Lot | Contenu | PR |
|---|---|---|
| 1 | Trois lieux en volumes neutres, six combats calibrés, départ direct, niveau visé 42 | en cours |
| 2 | Le nom « Alma », l'équipe commune, attaques liées 1 et 2 ouvertes par l'histoire | en cours |
| 3 | Récit des huit étapes, raccord sur `chapitre10.fini`, bot en CI | à venir |

## Lieux (lot 1)

Région du climat `gue_et_camp` (orage sec le soir). Volumes neutres [D] : ils valident la
mécanique, jamais le rendu (règle 10). Générés par recopie d'un lieu qui joue le même rôle, puis
teintés de gris d'orage et d'ardoise.

| Lieu | Repris de | Rôle | Combats (paliers) |
|---|---|---|---|
| `rive_est` | piste du limon | Kamé remonte le fleuve vers le gué (étape 1) | éclaireurs (berge), chacals (marais) |
| `rive_ouest` | col des Vents | Sika descend des Hautes Terres (étape 2) | éclaireurs (replat) |
| `gue_deux_rives` | gué des Hippopotames | le gué : jumeaux, clé, retrouvailles, Kouassi, nuit (étapes 3 à 8) | combats de l'histoire au milieu du gué |

Portes : chaque rive mène à sa berge du gué (Kamé arrive au sud du lieu, Sika au nord) et le gué
ramène sur chaque rive. Paliers : `camp` (ancien banc des hippopotames, la nuit au gué), `gue`,
`rive_est`, `rive_ouest`.

## Combats (lot 1)

| Rencontre | Niveau | Équipe | Ennemis | Visé | Simulation (200) |
|---|---|---|---|---|---|
| `ch11_eclaireurs_est` | 38 | Kamé | 2 éclaireurs, 1 archer de Kouassi | 85–100 % | 100 %, 34 tours |
| `ch11_chacals_est` | 38 | Kamé | 3 chacals d'orage | 85–100 % | 100 %, 37 tours |
| `ch11_eclaireurs_ouest` | 38 | Sika | 1 éclaireur, 2 archers | 85–100 % | 100 %, 35 tours |
| `ch11_jumeaux_kame` | 39 | Kamé | « la guérisseuse au collier » (inabattable), « l'archère du sanctuaire » | imperdable | 44 tours |
| `ch11_jumeaux_sika` | 39 | Sika | « le chasseur » (inabattable), « le garde du chasseur » | imperdable | 47 tours |
| `ch11_kouassi` | 41 | commune : Kamé, Sika, Tidiane, Ndèye | Kouassi (inabattable), éclaireur, archer | 75–100 % | 100 %, 56 tours |

Interprétations [D] :

- **Le combat des jumeaux en deux moitiés** (décision de Kevin) : chaque moitié est un combat
  d'équipe imperdable contre l'autre héros et un de ses compagnons ; elle finit gagnée quand
  l'autre héros tombe à genoux (moment `a_terre`, `fin: "victoire"`). Personne ne meurt, personne
  ne gagne vraiment. Les adversaires portent un nom vu de l'autre rive (« la guérisseuse au
  collier », « le chasseur ») : aucun texte ne dit « Alma » avant la clé.
- **Kouassi se retire** (la bible le fait tuer au siège) : inabattable, le combat finit quand il
  est à terre. Deux phases (la seconde mâchoire se referme à mi-vie).
- Équipe commune du combat de Kouassi : Kamé et Sika, plus Tidiane et Ndèye [D] (le joueur
  choisira ses quatre actifs au lot 2). La Lance d'orage compte Sika parmi ses participants.
- Chacals d'orage faibles au Feu, sans résistance (la Foudre de Kamé doit rester utile).
- Expérience : environ 6 000 par héros sur le chapitre, assez avec le rattrapage ×2 pour passer de
  38 à 42 (niveau visé du chapitre 11 dans `progression.json`).

Données : `data/battle/combattants.json`, `techniques.json`, `rencontres.json` (clés `ch11_*`,
bestiaire en fin de fichier), placements `data/battle/placements/{rive_est,rive_ouest,gue_deux_rives}.json`.

## Systèmes (lot 2)

| Quoi | Règle | Où |
|---|---|---|
| Sika devient Alma | drapeau `alma.nommee` : le nom change partout (combat, équipe, répliques, plaque du menu « Maison de l'Aube », la clé réunie [D]) ; l'identifiant reste `sika` (sauvegarde, maîtrise, voies) | `HeroNames`, `data/partie/heros.json` (`renommage`) |
| Équipe commune | drapeau `equipe.commune` : l'équipe rangée de Sika rejoint celle de Kamé, qui la mène ; Alma prend la deuxième place active [D], les autres places actives restent, tous les autres vont en réserve ; réglages gardés, sacs et Cauris additionnés | `HeroSwitch.merge` (appelé par `sync`) |
| Lance d'orage (liée 1) | Kamé (Foudre) et Sika (voie Foudre ouverte) ; s'ouvre par `deblocage.liee.lance_d_orage` (au gué, la clé) | `techniques.json`, `deblocages.json` |
| Braise de vie (liée 2) | Kamé (Feu) et Sika (Soin) : soigne toute l'équipe, retire Brûlure et Ralenti, Bouclier léger [D] ; `deblocage.liee.braise_de_vie` (la nuit au gué) | idem |
| Voie fermée | une attaque liée n'est possible que si la voie de son participant est ouverte ; sans partenaire dans l'équipe, elle n'apparaît pas | `BattleRules`, `BattleMenu` |

Le prologue garde sa Lance d'orage telle qu'elle a été validée (les déblocages ne comptent
qu'après le prologue ; la Braise de vie n'est pas pour la petite Alma).

## Départ direct

`--depart=chapitre11` : rive est, le soir, Kamé, Tidiane, Nafi et Abena au niveau 38 (Ekwalla en
réserve) ; l'équipe de Sika (Sika, Ndèye, Coumba, Yandé, niveau 38) rangée dans `equipes`. Tamo,
compagnon du chapitre 10, la rejoindra quand le chapitre 10 sera fusionné.

## Récit et bot (lot 3)

| Étape | Scène | Lieu | Ce qui se passe |
|---|---|---|---|
| raccord | fin de `ch10_12_serment` | Mbéhla → rive est | carton, Kamé reprend la main (`heros`), `ch11.etape = rive_est` |
| 1 | `ch11_01_message` | rive est | le messager : la clé est au gué ; éclaireurs et chacals sur la rive |
| 2 | `ch11_02_bascule`, `ch11_02_rumeur` | rive ouest | Sika, le réfugié et la même rumeur ; éclaireurs sur la rive |
| 3 | `ch11_03_gue_porte`, `ch11_03_gue` | gué | les deux équipes arrivent ; `duel_kame` |
| 4 | `ch11_04_kame`, `ch11_04_sika` | gué | les deux moitiés du combat des jumeaux, puis la clé : `alma.nommee`, voie Foudre, Lance d'orage ; retrouvailles, `equipe.commune` |
| 7 | `ch11_07_kouassi` | gué | Kouassi, la seconde mâchoire, se retire blessé |
| 8 | `ch11_08_nuit` | gué, la nuit | Braise de vie, la chanson, « Fin de la partie II », « Partie III. La guerre. », `chapitre11.fini` |

Aucun texte ne dit « Alma » avant la clé (test). La rencontre des chacals sur la rive ouest a été
retirée [D] : un seul combat de terrain par rive suffit au rythme ; les identifiants de groupes
sont uniques (`combat.<id>` est global). Bot : `tools/bot.sh chapitre11 --depart=chapitre11`
(job CI « Bot (chapitre 11) ») et `--depart=chapitre11_gue` pour le gué seul. Correctif du pilote
du bot : un voyage dans le même lieu recharge le lieu, le combat automatique est rebranché sur la
nouvelle instance.

## Raccord

Fait : la dernière scène du chapitre 10 (`ch10_12_serment`, Mbéhla à l'aube) pose
`chapitre10.fini`, puis enchaîne le carton du raccord, `heros = kame`, `ch11.etape = rive_est` et
le voyage vers la rive est (comme le chapitre 9 enchaîne sur le 10). Tamo, gagné au chapitre 10,
reste dans l'équipe de Sika ; le départ direct `chapitre11` le met en réserve [D]. Les bots du
chapitre 10 finissent sur la rive est.

## Tests

`tests/integration/test_chapitre11.gd` (lieux, carte, tracé, paliers, portes, budget, départ
direct) et `tests/unit/test_chapter11_bestiary.gd` (rencontres, niveaux, jumeaux, Kouassi, Lance
d'orage), `tests/unit/test_chapter11_twins.gd` (nom d'Alma, équipe commune, attaques liées), `tests/unit/test_chapter11_story.gd` (scènes, étapes, Alma jamais nommée avant la clé). Simulation : `godot --headless --path . -s tools/sim/sim_combat.gd -- --combats=200 ch11_kouassi`.

## Combats et coins facultatifs [D]

Ajoutés le 11 décembre pour la durée de jeu, sans toucher à l'histoire :

| Coin | Lieu | Groupe | Trouvaille |
|---|---|---|---|
| Le grenier à sel (replat neuf) | rive est (Kamé) | `ch11_grenier_chacals` : deux chacals d'orage, un éclaireur | 2 baumes (déjà là) |
| L'abri (replat neuf) | rive ouest (Sika) | `ch11_abri_chacals` : deux chacals d'orage, un éclaireur | baume (déjà là) |
| Le banc de sable (fausse route neuve, depuis le gué) | gué des deux rives | aucun | 2 remèdes |

Le bot `chapitre11` livre les deux combats. Simulation : 100 % (visé 80 à 100 %).
