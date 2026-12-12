# Cinématiques en motion design

_Lot du 11 décembre 2026 : l'intro du jeu, « la légende d'Ekondo »._

Les récits qui se racontent mieux en tableaux qu'en scène jouée (intro, légendes du royaume,
cartons de chapitre, carte du voyage, souvenirs, générique) sont des **cinématiques en motion
design** : des illustrations peintes, animées dans le moteur (mouvement de caméra lent, fondus,
poussière dorée, texte écrit mot à mot), sur la musique du jeu. Les scènes où Kamé et Alma
parlent ou se battent restent dans le moteur 3D, pour ne jamais mêler deux styles à l'écran
(vision.md, interdits).

Pourquoi dans le moteur plutôt qu'en vidéo : le texte reste net et se traduit (français et
anglais), le paquet reste léger (huit WebP ≈ 2 Mo au lieu d'une vidéo de 80 s), et rien ne
dépend des lecteurs vidéo d'Android (Godot ne lit que l'OGV Theora).

## L'intro

Jouée après « Nouvelle partie » (`data/ui/titre.json`, clé `intro`), avant le prologue, sur
« Le Trône vacant » (thème de la salle du trône). Environ 80 s (règle 6 de la vision : 90 s au
plus), PASSER à tout moment. Huit tableaux, puis le titre gravé :

| Tableau | Récit (FR) | Caméra |
|---|---|---|
| Ekondo au crépuscule | Avant la guerre, il y avait Ekondo. / Un royaume où la pierre gardait une lumière ancienne. | avance vers le palais |
| Ndoumbé, roi guerrier | Le roi Ndoumbé l'unit par la lance. / Ses guerres durèrent dix ans. | glisse vers le roi, lance levée |
| Le roi de paix | Puis le roi guerrier choisit la paix. / Il pardonna à ses ennemis et allégea les tributs. | avance vers le trône |
| Les six maisons | Six épouses fondèrent six maisons. / Quinze enfants grandirent à l'ombre du trône. | glisse le long de la galerie |
| Essomba | Essomba, son aîné, commandait par la peur. / Et le roi ne le regardait pas. | avance sur lui |
| Les jumeaux | Puis naquirent les jumeaux, Kamé et Alma. / « Deux moitiés d'un même destin », chantait le peuple. | glisse vers la mère et les nouveau-nés |
| La clé | Le roi cacha ses volontés au cœur du palais. / Et confia à Nalé une clé en deux moitiés. | avance sur la clé |
| La nouvelle lune | À la nouvelle lune, il nommerait ses héritiers. / Ce soir-là, le palais faisait encore la fête. | recule |

Texte **validé par Kevin le 11 décembre**, tiré de la bible narrative v1 (chronologie, indices du prologue : le regard froid
du roi, la clé en deux moitiés, la chanson des jumeaux). Il ne dévoile ni la rumeur sur la
naissance d'Essomba (semée au chapitre 5), ni le testament (chapitre 13). La dernière ligne mène
au prologue, qui s'ouvre sur la fête.

## Données

`data/cinematiques/<id>.json` : `musique` (id de `data/audio/audio.json`), `fondu` (s), `plans`
(chacun : `image`, `duree`, `camera.de` et `camera.a` = `[zoom, x, y]`, `lignes` =
`{texte, debut, fin}` en secondes dans le plan) et `titre` (`texte`, `duree`). Les textes se
traduisent comme le reste (`data/i18n/en/cinematiques/<id>.json`).

Règles vérifiées par `MotionReel.problems()` (tests) : 90 s au plus ; un plan dure plus que ses
deux fondus ; le cadrage ne montre jamais le bord du tableau (décalage ≤ (zoom − 1) / 2) ; une
ligne tient en 90 caractères, reste au moins 1,2 s + 1 s par 15 caractères (lisible sur
téléphone), ne chevauche pas la suivante et finit avant le fondu de son plan.

## Code

- `core/cinematic/motion_reel.gd` ([MotionReel]) : logique pure. `frame(t)` dit quels tableaux
  se voient (opacité, zoom, décalage), quelles lignes s'affichent (progrès de chaque mot), où en
  est le titre. Deux plans voisins se recouvrent de `fondu` secondes ; le premier sort du noir,
  le dernier y retourne, le titre suit après 0,6 s de noir.
- `game/cinematic/motion_player.gd` ([MotionPlayer]) : l'applique. Tableaux en plein écran
  (cadrage « couvrir », puis zoom et glissement), vignette, voile bas sous le texte, 36 grains de
  poussière dorée (CPUParticles2D), mots en Marcellus IVOIRE qui montent de 18 px et s'éclairent
  l'un après l'autre (0,07 s d'écart), titre en Marcellus OR avec le rail du palais. Un toucher
  montre PASSER (3 s) ; PASSER fond au noir en 0,4 s. Images chargées en arrière-plan, une
  d'avance, trois au plus en mémoire (budget du S21).
- `game/boot/boot.gd` : `play_intro()` entre l'écran titre et le prologue.

## Fabrication des tableaux

1. Prompts dans les fichiers du projet (`trone-vacant/intro/prompts.txt`) : un style commun
   (peinture à l'huile et gouache, « fresque royale », pierre ocre rouge, laiton, veines turquoise
   et or, architecture sahélienne, glyphes géométriques jamais lettrés, aucun texte) + un sujet.
2. Génération illimitée Higgsfield (Nano Banana Pro, 16:9, 2K, 0 crédit).
3. `tools/assets/tableaux_cinematique.py <dossier des PNG> intro` : WebP de 2048 px, qualité 86.
4. Captures de relecture : `xvfb-run -a godot --path . --rendering-driver opengl3 --resolution
   2340x1080 -s tools/capture/capture_cinematique.gd -- [--langue=en]` → `build/captures/`.

## Cartons de chapitre et carte du voyage (lot du 11 décembre, suite)

Quand un chapitre commence, une courte cinématique l'ouvre, **à l'arrivée dans son premier lieu**
(avant le plan de découverte et le nom du lieu) : si le héros a changé de région, la **carte du
voyage** d'abord (le royaume de `data/monde/carte.json`, le trajet du chapitre qui se trace en
courbe douce de la région quittée à la nouvelle, une lueur à sa tête, les noms qui s'allument),
puis le **tableau** de la région avec « CHAPITRE 5 » en capitales espacées et le titre du
chapitre (`data/recit/chapitres.json`) écrit mot à mot au-dessus du rail du palais. Sans
tableau, le titre se pose sur la carte, qui s'assombrit derrière lui. 12 s environ avec la
carte, 7 s sans ; PASSER comme l'intro.

| Chapitre | Carte du voyage |
|---|---|
| 1 | Kamé : la capitale → la forêt du fleuve → les Monts Voilés |
| 2 | les Monts Voilés (lieu seul) |
| 3 | Sika : la capitale → la forêt du fleuve → la Source |
| 4 | la Source → Kossa |
| 5, 7, 9 | Kamé : Monts → Hautes Savanes → Collines de Fer → Grand Fleuve |
| 6, 8, 10 | Sika : Source → Lacs de Brume → Forêt des Racines → Hautes Terres |
| 11 | les deux trajets ensemble vers le Gué (Kamé du Grand Fleuve, Sika des Hautes Terres) |
| 12 | le Gué → le camp de l'Aube |
| 13, 14 | le camp de l'Aube → la capitale |

Couleur du trajet : brun-rouge pour Kamé, bleu-vert pour Sika ; les noms de départ et d'arrivée
le disent aussi (jamais la couleur seule). Le prologue n'a pas de carton : l'intro l'ouvre.

- **Quand** : [ChapterCards] `due(flags)` = le chapitre en cours ([Chapters]) s'il a un carton
  et que le drapeau `cinematique.carton` ne le nomme pas encore. Le drapeau est posé avant de
  jouer (une partie coupée pendant le carton ne le rejoue pas en boucle). Un départ direct
  (`--depart=chapitreN`) marque le chapitre de départ comme vu ; les suivants se jouent.
- **Données** : `data/cinematiques/cartons.json` (tableau, caméra, voyage ou lieu par chapitre ;
  carte peinte et son cadre ; durées [D]). Contrôlé par `ChapterCards.problems()` (tests).
- **Code** : `core/cinematic/chapter_cards.gd` construit la cinématique (trajets en courbes de
  Bézier, caméra qui glisse vers le milieu du voyage sans montrer le bord) ;
  `core/cinematic/motion_cards.gd` dit l'état des cartons et de la carte à chaque instant ;
  `game/cinematic/motion_map.gd` dessine la carte (parchemin, fleuve, mer, signes des régions)
  et `motion_card_view.gd` le carton gravé ; `game/cinematic/cinematic_gate.gd` les joue
  par-dessus le lieu (commandes coupées, `StoryDirector.motion`).
- **Bot** : un toucher montre PASSER, puis il le touche (rapport : `cinematiques`).
- **Tableaux** : `assets/cinematiques/cartons/cNN_*.webp`, un par chapitre, et `carte.webp` (la
  carte peinte d'après `tools/assets/guide_carte.py`, retouchée une fois : point brun et dômes ôtés) (prompts et PNG dans
  `trone-vacant/cartons/` des fichiers du projet), peints sur le **site** Higgsfield en illimité
  avec le tableau « royaume » de l'intro en référence de style. L'illimité est refusé au
  connecteur (« free trial has ended ») mais ouvert sur le site avec le compte de Kevin, **deux
  images à la fois pour tout le compte** : les fils qui peignent se partagent la file.

## Générique

Joué après « Fin. » dans les trois fins (étape `{"evenement": "motion", "id": "generique"}`,
n'importe quelle scène peut lancer ainsi une cinématique de `data/cinematiques/`). Cinq tableaux
(Monts, Savanes, Fleuve, camp de l'Aube, puis l'aube sur le royaume),
dix cartons (rôle + nom), puis le titre ; 66 s. Il porte les **mentions obligatoires** du registre
des droits : chœur FluidR3_GM de Frank Wen (CC BY 3.0), licence MIT de Godot, polices OFL.
Texte validé par Kevin le 12 décembre. Reste à faire avant la sortie : un écran « À propos » avec le texte
complet des licences (MIT de Godot, OFL).

## Ensuite

Les souvenirs et les légendes du royaume : un fichier de données et ses tableaux, joué par
l'étape « motion », sans code nouveau. Voix off (ElevenLabs) :
possible plus tard, payante, sur accord de Kevin.
