# Traduction (français → anglais)

_Système mis en place le 11 décembre 2026. Le français est la langue source ; l'anglais est complet._

## Le système en bref

- **Identifiant d'un texte = son fichier + son texte français.** Rien à numéroter : une réplique de
  `data/recit/scenes/ch5_02.json` se traduit dans `data/i18n/en/recit/scenes/ch5_02.json`, une table
  `{ "texte français": "English text" }`. Changer une virgule du français rend la traduction
  « orpheline » et le texte « manquant » : la CI le voit tout de suite.
- **Quels textes ?** Toute chaîne de `data/` sauf ce que liste `data/i18n/regles.json` : fichiers
  exclus (bot, départs de débogage, réglages techniques), clés exclues (`id`, `si`, `verbe`, `dit`,
  `lieu`, `_doc`…), valeurs qui sont des identifiants (`ch5.etape`, `#1A2440`). La même règle sert au
  jeu (`core/i18n/i18n.gd`) et à l'outil (`tools/i18n.py`).
- **Au chargement** ([DataFile] → [I18n]) : en anglais, chaque texte traduisible du fichier est
  remplacé par sa traduction. Le reste du code ne sait rien de la langue.
- **Objectif en cours** : c'est un drapeau de la partie, donc il reste en français dans la
  sauvegarde (on change de langue sans rien perdre) et se traduit à l'affichage par
  `I18n.shown()`, depuis `data/i18n/en/_affichage.json` (clés `cles_a_l_affichage` des règles :
  `objectif`, même sous `pose`).
- **Textes du code** : `I18n.t("Texte français")` (avec `%` ou `.format()` après l'appel). Table
  `data/i18n/en/_code.json`. Les libellés des verbes du bouton d'action passent par
  `data/ui/verbes.json` (le verbe reste un identifiant français dans les données).
- **Langue du joueur** : Réglages → Partie → Langue. Premier lancement : la langue du téléphone
  (français si le téléphone est en français, anglais sinon) [D]. Changer de langue sauvegarde et
  revient à l'écran titre [D]. Option de lancement `--langue=en` (bot, captures).
- **Caches** : un `static var` qui garde des textes est vidé au changement de langue
  (`I18n.CACHES`) ; `test_i18n_caches` refuse un `static var` nouveau qui n'est ni dans la liste
  des caches ni dans celle des variables sans texte.

## La règle pour chaque fil (aussi dans CLAUDE.md)

1. Écrire le français comme d'habitude.
2. `python3 tools/i18n.py --maj` : ajoute les textes nouveaux avec `""` dans les tables anglaises
   et retire les traductions orphelines (il les affiche : utile quand on a seulement retouché une phrase).
3. Remplir les `""` en anglais, avec le glossaire ci-dessous.
4. `python3 tools/i18n.py` (contrôle de la CI) : aucun manquant, aucun orphelin, mêmes `{jetons}` et `%s`.

## Glossaire et ton

Ton : grave et épique, phrases simples et belles, jamais d'argot moderne. Contractions permises dans
les dialogues. « tu » et « vous » → *you*. Les guillemets « » → “ ”. Les didascalies entre
parenthèses restent entre parenthèses. Les noms africains gardent leurs accents (Kamé, Sékou,
Ndoumbé, Ebongué, Kélenga). Pas de noms ni de mots inventés pour « faire africain » : on garde ceux
du jeu, rien de plus.

| Français | Anglais |
|---|---|
| Le Trône vacant | The Empty Throne (titre validé, vision.md) |
| Ekondo (le royaume) | Ekondo |
| l'Aube (la cause des jumeaux), Maison de l'Aube, camp de l'Aube | the Dawn, House of Dawn, Dawn Camp |
| la Lance (l'armée d'Essomba) ; soldat de la Lance | the Spear ; Spear soldier |
| l'usurpateur | the usurper |
| Allégeance, serment, Serments | Allegiance, oath, Oaths |
| province, chef, cheffe | province, chief |
| maison (d'une épouse du roi) | house (House of …) |
| la Source, les Veilleuses de la Source, Sœur Ahou | the Spring, the Watchers of the Spring, Sister Ahou |
| les Monts Voilés, Maître Sékou, l'École | the Veiled Mountains, Master Sékou, the School |
| Hautes Savanes, Lacs de Brume, Collines de Fer, Forêt des Racines, Grand Fleuve, Hautes Terres | High Savannas, Mist Lakes, Iron Hills, Forest of Roots, Great River, Highlands |
| le Gué, Col des vents, Rive ouest / est | the Ford, Pass of Winds, West Bank / East Bank |
| le Grand Grenier, le Grand Fourneau | the Great Granary, the Great Furnace |
| la chambre scellée, la clé, la demi-clé | the sealed chamber, the key, the half-key |
| la technologie ancienne | the ancient technology |
| griot, cauris, pagne, fromager, harmattan | griot, cowries, wrapper, kapok tree, harmattan |
| Mère Aya, Dame Assiatou, Pa Tiémoko, le Doyen Tchakounté | Mother Aya, Lady Assiatou, Pa Tiémoko, Elder Tchakounté |
| le Traqueur Owona ; le percepteur | Owona the Tracker ; the tax collector |
| PV, Énergie | HP, Energy |
| Voies de Sika : Soin, Foudre, Rempart, Voile, Appel, Vision, Lien | Paths: Healing, Lightning, Bulwark, Veil, Call, Sight, Bond |
| Postures de Kamé : Assaut, Garde, Commandement | Stances: Assault, Guard, Command |
| Imprégnation (feu, vent, foudre, eau, terre, Souffle du roi) | Infusion (fire, wind, lightning, water, earth, King's Breath) |
| attaque liée | linked attack |
| Maîtrise, point de maîtrise, cran | Mastery, mastery point, tier |
| DÉFENDRE, PARADE, ESQUIVE | DEFEND, PARRY, DODGE |
| Avantage, Embuscade | Advantage, Ambush |
| secret du roi | king's secret |
| Chroniques, Les visages | Chronicles, Faces |
| foyer, forge, sac | hearth, forge, bag |
| pirogue, varan, lycaon, silure, calao | pirogue, monitor, painted wolf, catfish, hornbill |
| la Grande Couleuvre, la Borgne, Pénombre, Racines-chemins | the Great Serpent, One-Eye, Gloom, Root-Paths |
| les Vannes, la Pierre du serment, le Gué des Deux Rives | the Floodgates, the Oath Stone, the Ford of the Two Banks |
| Feu de berger, Lien vital, effets (Brûlure, Ralenti, Voilé…) | Shepherd's Fire, Life Bond, Burn, Slowed, Veiled… |
| Verbes du bouton : PARLER, EXAMINER, PRENDRE, OUVRIR, MONTER, SE CACHER, SE REPOSER, FORGER, SOIGNER, PARTIR, DESCENDRE, TOUCHER, VISION, VOILE, APPELER | TALK, EXAMINE, TAKE, OPEN, CLIMB, HIDE, REST, FORGE, HEAL, LEAVE, GO DOWN, TOUCH, SIGHT, VEIL, CALL |

Orthographe britannique [D] (armour, defence, favourable, colour, centre, sabre). Les noms
d'attaques liées, de quêtes et de lieux déjà traduits font foi : chercher dans `data/i18n/en/`
avant d'en inventer un.

Les choix de ce glossaire sont des valeurs par défaut [D] : Kevin peut en changer un, il suffit de
le remplacer partout dans `data/i18n/en/` (un `grep` suffit).
