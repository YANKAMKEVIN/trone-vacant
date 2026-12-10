# Chapitre 3 : l'enfant de la Source (dossier 02)

Le chapitre 3 du dossier 02 (« Sika, chapitres 3 et 4 », v1 validé par Kevin le 9 décembre,
https://claude.ai/artifact/AH9JfHr6bPXtZs8Jqn5jTq) : Sika, 12 ans, chez les Veilleuses de la
Source. Le chapitre 4 (Sika à 19 ans) est construit par un autre fil sur ce socle.

## Le héros joué (lot 1)

- **Drapeau `heros`** (absent = Kamé, `"sika"`) : une scène passe à Sika avec
  `{"pose": {"heros": "sika"}}`, de préférence juste avant un voyage (le modèle change au
  chargement du lieu). [HeroSwitch] (`core/party/hero_switch.gd`) fait suivre l'équipe ; il est
  appelé à la construction de chaque lieu.
- **Une équipe par héros** (sauvegarde **v6**) : `party.chef` dit qui mène l'équipe de la
  partie ; l'équipe de l'autre héros (compagnons, sac, Cauris, expérience, rangs) attend dans
  `equipes`. La première fois, Sika part de son équipe de `data/partie/heros.json` (son bâton,
  deux baumes [D]). Témoin `tests/fixtures/save/v6.json` ; v5 → v6 donne l'équipe à Kamé.
- **Modèle** : `data/partie/heros.json` → `locomotion` (Sika : `data/player/locomotion_sika.json`,
  modèle `alma`, foulées mesurées par `tools/assets/mesurer_foulees.gd -- sika`).
- **Menu du royaume** : la plaque de Sika (`menu` de `heros.json`) : « Novice de la Source »,
  « Demi-clé, sous la tunique » [D]. Jamais « Alma » ni « Aube » (test).

## Sika et les siens en combat

`data/battle/combattants.json` : `sika` (figure et portrait d'`alma`, bâton, voies, Recueillement),
`ndeye` (14 ans, fronde [D] en attendant l'arc de ses 21 ans, « Pierre de veille » : frappe au
second rang), `tano` (pilon, lourd, « Coup de pilon »), `ahou` (Sœur Ahou, invitée, bâton ferré,
« Garde de la Source » : Bouclier sur tous les alliés). Chiffres [D], rencontre d'essai
`essai_source`.

**Voies fermées par l'histoire** : clé `voie.<voie>` dans `data/recit/deblocages.json`
(BattleRules.voie_key) ; une voie fermée est refusée (« Pas encore appris. ») et absente du menu
VOIES. Soin s'ouvre au fragment 1 (`deblocage.voie.soin`), Vision au fragment 2, Rempart au
fragment 3 (chapitre 4) ; la Foudre reste fermée jusqu'au chapitre 11. Le prologue garde son
combat (rien n'est fermé avant `prologue.fini`). Tests : `test_hero_switch`, `test_sika_voies`.

## Les lieux de la Source (lot 2, volumes neutres)

Six lieux sous le climat `source` (chapitre 3 : fin des pluies), rattachés à la région `source`
dans `data/monde/carte.json`. Objets et textures repris du prologue et du chapitre 1 en attendant
le lot peint (règle 10 : on y valide la mécanique, pas le rendu).

| Lieu | Ce que c'est | Rôle |
|---|---|---|
| `cour_novices` | terrasse : dortoir, salle commune, foyer (0, 3), terrain d'exercice, petit autel | hub ; portes vers le Bassin (nord), la Maison des soins (est), la Gorge (sud), le Chemin (sud-est), les Terrasses (ouest) |
| `maison_soins` | longue salle de nattes et de lampes | le calme (ét. 5), le vieux pèlerin |
| `bassin_source` | bassin rond (solide), bornes et piliers aux glyphes éteints | la clé (ét. 2), les grandes scènes avec Mère Aya |
| `terrasses_source` | trois paliers en gradins, ruches (tracé) | cueillette et quêtes courtes (surtout ch. 4) |
| `gorge_echos` | défilé qui descend de 6 m (tracé) : trouée des chiens, fougères, grotte de la cascade, passerelle de bambou, belvédère sur Kossa, clairière du fond | aventure, le premier Soin (ét. 4) |
| `chemin_pelerins` | sentier de 8 m de dénivelé, trois autels, belvédère, pont emporté vers Kossa (tracé) | les chercheurs (ét. 6) ; la route du départ (ch. 4) |

Les Portes sont le lieu du prologue `portes_veilleuses`. Vérifier un tracé :
`godot --headless --path . -s tools/traces/verifier.gd -- gorge_echos` ; captures :
`xvfb-run godot --path . --rendering-driver opengl3 -s tools/capture/capture_chapitre3.gd`.
