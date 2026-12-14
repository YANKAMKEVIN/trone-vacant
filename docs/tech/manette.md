# Manette

_Jalon du 14 décembre 2026 (chantier n° 9 de `docs/design/a-voir-apres.md`, ligne « Manette » de
`vision.md`). Toute la disposition est [D], à valider par Kevin sur le S24 avec une manette
Bluetooth._

## Ce que voit le joueur

- **Reconnue, jamais exigée** : rien à régler. Dès qu'on touche un bouton ou qu'on pousse un stick
  au-delà de la moitié de sa course, la manette prend la main ; dès qu'on touche l'écran, le
  toucher la reprend. Une manette éteinte rend la main au toucher.
- **Exploration** : stick gauche pour marcher (au bout du stick, on court, comme au pouce ; L3
  court aussi), stick droit pour la caméra (zone morte, courbe douce, axe vertical non inversé
  [D]), **A** presse le bouton d'action (PARLER, EXAMINER…), **Start** ouvre le menu du royaume.
  L'anneau du joystick tactile disparaît ; le bouton d'action et le bouton du menu montrent leur
  bouton de manette dessiné sur leur bord.
- **Dialogues** : A passe à la suite (ou finit la phrase en cours), Y ouvre l'historique, A ou B le
  referme. Les cartes de choix se parcourent à la croix ; A allume la carte, A la valide (hors
  serment, la carte allumée se valide seule après 300 ms, comme au toucher). Cartons et génériques :
  un bouton montre PASSER, A ou B passe.
- **Menus et écrans** (menu du royaume et ses huit écrans, Réglages, écran titre, bilan de combat,
  terrain d'entraînement, foyer, forge, conseil de guerre, siège, plaque du mode photo) : la croix
  ou le stick gauche passent d'une cible à la plus proche dans la direction, un **cadre turquoise**
  qui respire montre la cible tenue (rien au toucher), A la presse, un curseur se règle à gauche
  et à droite, B revient en arrière comme le ‹ de l'écran. Revenir dans un écran retrouve la
  dernière cible tenue. Garder une direction répète le pas après 0,38 s, puis toutes les 0,11 s.
- **Combat actif** : la première grande action (FRAPPER) est tenue d'emblée ; pendant le choix de
  la cible, la croix passe d'un ennemi visable à l'autre (la cible proposée est tenue), A valide,
  B revient. Fenêtre d'attaque : **A** à l'impact, le bouton est dessiné à côté du bouton FRAPPER
  et l'aide dit « Appuyez… ». Fenêtre de défense : **RB** pare, **X** esquive, **Y** saute ; chaque
  bouton est dessiné au-dessus du sien. Le terrain d'entraînement donne ses consignes avec le nom
  des boutons.
- **Mode photo** : stick droit pour tourner, gâchettes pour zoomer, croix et A dans la plaque des
  réglages, **Y** cache ou montre la plaque, B referme. La ligne d'aide en bas dit ces gestes.
- **Aides des premières minutes** : à la manette, la bulle prend sa phrase de manette
  (`texte_manette`, avec le nom des boutons) et dessine le stick ou le bouton à son bord, qui
  pulse ; l'acquis se compte de la même façon (mètres marchés, caméra tournée, bouton pressé…).
- **Dessin des boutons** selon la marque reconnue au nom de la manette : Xbox (A, B, X, Y, LB, RB),
  PlayStation (croix, rond, carré, triangle dessinés ; L1, R1), Nintendo (le bouton du bas s'appelle
  B), sinon générique (comme Xbox). Disque NUIT_FORTE cerclé de LAITON, lettre en Barlow Bold
  IVOIRE ou forme gravée : aucune police n'est sûre d'avoir ✕○□△.

## Disposition [D]

`data/input/manette.json` double les actions de `data/input/actions.json` (et la navigation `ui_*`)
par position de bouton (« a » est toujours le bouton du bas, convention SDL de Godot) :

| Action | Manette |
|---|---|
| marcher (`move_*`) | stick gauche |
| courir (`run`) | stick gauche au bout, ou L3 |
| caméra (`camera_*`, créées par la manette) | stick droit |
| action (`interact`), valider (`ui_accept`) | A |
| retour (`ui_cancel`) | B |
| menu du royaume (`menu`) | Start |
| menus (`ui_up/down/left/right`) | croix et stick gauche |
| parade, esquive, saut | RB, X, Y |
| historique du dialogue, plaque du mode photo | Y |
| zoom du mode photo | gâchettes (RT avant, LT arrière) |

Parade, esquive et saut ne sont ni sur A ni sur B : B quitte le terrain d'entraînement, et A sert
déjà à l'attaque.

## Code

- `core/input/pad_layout.gd` ([PadLayout]) : lit les données, liaisons action → bouton ou axe,
  famille d'une manette d'après son nom, dessin de chaque bouton, réponse du stick droit
  (`look_delta` : zone morte radiale, courbe, vitesse, inversion). Logique pure.
- `core/input/pad_device.gd` ([PadDevice]) : l'appareil utilisé en dernier (« tactile »,
  « clavier », « manette ») ; un stick sous le seuil ou un toucher fabriqué par le moteur depuis la
  souris ne comptent pas. Logique pure.
- `core/input/pad_focus.gd` ([PadFocus]) : la cible voisine dans une direction (la ligne ou la
  colonne d'abord), le pas d'un stick, la répétition. Logique pure.
- `game/autoload/input_setup.gd` : ajoute les boutons et axes à l'InputMap (toutes les manettes),
  crée les actions propres à la manette.
- `game/autoload/manette.gd` (autoload `Manette`) : suit l'appareil, émet `device_changed`,
  reconnaît la famille, donne le stick droit, le nom écrit d'un bouton (`button_word`, `fill`
  pour les phrases à `{action}`), porte le parcours des écrans.
- `game/ui/pad/pad_navigator.gd` ([PadNavigator]) : un écran se déclare avec
  `PadNavigator.screen_root(self)` ; ses cibles sont ses boutons visibles et actifs, ses curseurs,
  et ce qui est déclaré avec `PadNavigator.target(control, geste)` (médaillons, cartes d'équipe,
  cases du bestiaire, boutons ronds, cartes de choix, cartes d'équipe en combat). L'écran du dessus
  (calque le plus haut, puis le dernier dans l'arbre) qui a des cibles est parcouru. Un écran peut
  répondre à `pad_allows` et `pad_default` (le combat le fait par [BattlePadRules]). A passe par
  `_unhandled_input` en dernier : un écran qui gère déjà A (fenêtre d'attaque, dialogue, bouton
  d'action) garde la priorité. L'exploration n'est pas un écran.
- `game/ui/pad/pad_focus_ring.gd` (cadre) et `game/ui/pad/pad_glyph.gd` (dessin des boutons et du
  stick).
- Branchements : `Player.read_input` (stick brut, zone morte de [PlayerMotor]), `TouchStick`
  (caméra au stick droit, anneau caché), `ContextButton`, `DialoguePanel`, `ChoiceCards`,
  `StoryHistory`, `StoryDream`, `MotionPlayer`, `AttackWindow`, `DefenseWindow`, `BattleHud`,
  `ActionPanel`, `PracticeScreen`, `PhotoMode`, `CoachHint`, `RoundButton`.

## Perf

Rien ne tourne au toucher : le parcours s'arrête dès que l'appareil n'est pas la manette. À la
manette, une recherche des cibles de l'écran du dessus par image (quelques dizaines de contrôles)
et un rectangle dessiné.

## Bots et tests

- `tools/bot.sh salle_du_trone --manette` ([PadBot]) : le parcours de la salle du trône avec des
  événements de manette seulement (`Input.parse_input_event`, comme une vraie manette) : stick
  gauche, A sur le bouton d'action et les répliques, croix et A sur les choix. Il ne pose jamais
  `forced_input` et échoue si la manette n'a pas été reconnue.
- `tools/bot_combat.sh essai_gardes manette` ([PadCombatBot]) : une rencontre jouée comme par une
  personne (pas d'IA pour l'équipe) : A sur FRAPPER, A sur la cible, A à l'impact, RB ou Y à
  l'impact ennemi, A sur « Continuer ». Le journal donne les boutons pressés et les jugements.
- Tests GUT : `test_pad_layout`, `test_pad_device`, `test_pad_focus` (logique pure),
  `test_manette` (InputMap, stick gauche, bouton d'action, parcours d'un écran, aides).

## À valider sur le S24

Avec une manette Bluetooth (Xbox ou DualSense) : la reconnaissance sans réglage, la marche et la
caméra (vitesse, courbe, sens vertical), le cadre dans chaque écran du menu, les choix, le combat
(parade à RB, esquive à X), le mode photo, les aides du prologue avec la phrase de manette, et le
retour au toucher dès qu'on touche l'écran.
