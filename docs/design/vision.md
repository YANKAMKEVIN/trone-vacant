# Le Trône vacant — Vision & Constitution (v1)

> « Une nuit, deux enfants, sept ans, une guerre. Ce que tu sauves te suivra. »

Validée par Kevin le 2026-12-09. Ce document est la constitution du jeu et la **source de vérité du design**. Kevin est le directeur du jeu : toute décision de design qu'il ne couvre pas lui revient. Les valeurs marquées [D] sont des valeurs par défaut, modifiables sans redemander. Version relue : https://claude.ai/artifact/1u6vshFKxn2s8TrXh6P8ju

## Cadre

Le Trône vacant est un RPG d'aventure narratif en 3D, original de A à Z, fait pour être vendu sur le Play Store.

| Sujet | Valeur |
|---|---|
| Genre | RPG d'aventure narratif, exploration en 3D, combats d'équipe au tour par tour, grandes batailles en partie III |
| Plateforme | Android en paysage d'abord (Play Store), iOS ensuite |
| Téléphones | Galaxy S24 = référence ; **Galaxy S21 au minimum** (décision de Kevin du 11 décembre : A53 et A17 ne sont plus des cibles). Trois niveaux graphiques : haut (S24), moyen (S21), bas (téléphones plus anciens, au mieux) |
| Moteur | Godot 4, rendu mobile, 3D |
| Langues | français et anglais, tous les textes en données |
| Durée | 30 à 40 heures |
| Public | adolescents et adultes ; ton grave et épique, violence montrée par l'ombre et la chute, jamais par le sang (visée PEGI 12 [D]) |
| Modèle économique | essai gratuit (prologue et partie I, environ 6 h), puis un achat unique (9,99 € [D]) ; aucun achat qui donne de la puissance |
| Propriété | histoire, DA, personnages et musique appartiennent à Kevin ; un registre des droits liste chaque asset et sa licence commerciale ; un asset sans droit vérifié n'entre pas dans la version vendue |
| Titre | **Le Trône vacant** / **The Empty Throne** |

## Principe directeur

> **« Ce que tu sauves te suivra. »** Chaque village aidé, chaque promesse tenue, chaque frère convaincu revient à la fin, dans l'armée du siège ou contre toi.

Le jeu oppose deux façons de régner. Essomba tient le royaume par la peur. Kamé et Alma le regagnent par l'Allégeance. Le système signature est donc le thème de l'histoire, et tout le reste (combat, pouvoirs, exploration) le sert.

Pour chaque système, on se pose la question de Pokemake : **ce qui fait la force du genre, ce qui mérite d'être gardé, et comment on le ferait aujourd'hui sur un téléphone.** On garde l'ADN du RPG d'aventure ; on ne garde aucune de ses lourdeurs (menus en cascade, combats répétés pour monter de niveau, allers-retours vides).

**La boucle de jeu en une phrase :** explorer une province, aider ses habitants, vaincre ce qui la menace, recevoir son serment, et devenir assez fort et assez entouré pour reprendre le trône.

**Le système signature :** l'Allégeance. Chaque province, chef, compagnon et frère neutre a une loyauté qui bouge avec les actes du joueur, qui se lit dans le monde et qui décide de l'armée du siège et de la fin.

**Le rythme d'une province** (la même forme à chaque fois, un contenu différent) :

1. **Arrivée** dans un village : la province et son problème.
2. **Deux lieux d'aventure** : quêtes des habitants, combats, un compagnon possible.
3. **Un choix qui divise** la province, sans bonne réponse évidente.
4. **Un lieu fort** et son combat principal.
5. **Le serment** : le chef promet ou refuse son appui pour la guerre.

## Constitution (10 règles)

Toute décision de design se vérifie contre ces règles. Une idée qui en viole une est refusée, même belle.

1. **Ce que tu sauves te suivra.** Toute quête importante change une loyauté, et cette loyauté compte à la fin.
2. **Deux héros, un seul cœur.** Kamé et Alma ne disparaissent jamais plus de deux chapitres ; chacun a ses pouvoirs, ses amis et son ton.
3. **Un royaume inventé, une culture respectée.** Inspiré de l'Afrique centrale et de l'Ouest et d'un afrofuturisme général, jamais une copie d'un peuple, d'un rite, d'un objet sacré réel ni d'une œuvre existante (aucun nom, matériau ou costume de Wakanda).
4. **L'antagoniste a ses raisons.** Essomba n'est jamais un méchant gratuit ; ses choix restent les siens.
5. **Mobile d'abord.** Tout se joue au pouce, en paysage ; cibles tactiles de 48 dp au moins [D] ; une session de 10 à 20 minutes doit avoir un sens.
6. **On joue dès la première minute.** Aucune cinématique de plus de 90 secondes [D] sans que le joueur reprenne la main.
7. **Une seule main artistique.** Tout ce qui se voit (monde, personnages, combats, menus, effets) sort du même ADN visuel ; aucun élément provisoire n'est visible dans une version jouée par Kevin.
8. **Le combat reste lisible.** Quatre combattants au plus par camp en combat d'équipe ; on comprend toujours qui agit, sur qui, et pourquoi.
9. **Les données à part.** Personnages, techniques, objets, dialogues, quêtes, loyautés et cinématiques vivent dans des fichiers de données, jamais dans la logique ; la logique se teste sans écran.
10. **Chaque nouveauté répond à : « qu'est-ce que cela apporte au plaisir de jouer et à l'histoire ? »** Sinon, elle n'entre pas.

**Voyage (décision de Kevin du 22 décembre 2026)** : une région est un seul territoire, parcouru à pied sans écran noir, avec plusieurs chemins vers chaque but ; entre deux régions, un passage joué. Alma traverse en planant (son don), Kamé en courant (la Course du vent, apprise aux falaises). Première région : les Hautes Savanes, preuve avant les autres.

Corollaire : l'épique vient de l'histoire et de la mise en scène, pas de la taille du monde. Un lieu existe parce qu'il sert le récit, le combat ou l'Allégeance.

## Direction artistique : « tradition et technologie ancienne » (verrouillée)

> **Le Trône vacant, c'est une 3D stylisée aux textures peintes : un royaume africain imaginaire dont la pierre, le bois et le laiton sont veinés d'une technologie ancienne qui luit en turquoise et or.** Jamais photoréaliste. Jamais cartoon enfantin. Jamais science-fiction (ni vaisseaux, ni écrans, ni armures modernes).
> **La beauté vient d'abord de la lumière, ensuite de la matière, enfin du détail.**

Trois critères pour toute décision visuelle : **majestueux au premier regard, crédible quand on s'approche, vivant quand on reste.**

**Images cibles validées** (elles donnent la DA et la composition, jamais la vérité fonctionnelle ; si une image contredit ce document, l'écrit gagne). Elles sont dans `docs/design/reference/` (copie de `trone-vacant/art/out/`).

| Image | Ce qu'elle fixe |
|---|---|
| `DA_TRONE_ROYAL.png` | image cible de la salle du trône : trône aux têtes de lions, disque solaire, défenses d'ivoire, lions de pierre, vasques de feu, lune |
| `DA_TRONE_PROCHE.png` | même trône de près, référence de modélisation |
| `DA_SALLE_A.png` | la couleur de la technologie ancienne : turquoise et or |
| `DA_KAME.png` et Kamé dans `DA_SALLE_TRONE.png` | Kamé à 12 ans en prince : brassards, bracelets, anneaux aux chevilles, ceinture à franges dorées, demi-clé gravée |
| `PERSO_01_JUMEAUX.png` | les visages et l'esprit des jumeaux enfants |
| `DA_CAPITALE.png` | proposition pour la capitale, pas encore validée |

**La lumière est la signature.** Un même lieu porte des émotions différentes, et le moteur fait l'ambiance :

- **Fête** : lanternes et feux orangés, reflets chauds sur le bois et le laiton.
- **Drame** : lune froide, quelques torches, grandes ombres bleu-violet ; la technologie ancienne s'éteint, sauf une veine qui palpite.
- **Aube** : rose et or très doux, brume au sol, impression de refuge.
- **Jour** : lumière franche, ombres courtes, couleurs de la province.

**La technologie ancienne** suit trois règles [D] : elle est gravée dans les matériaux du royaume (glyphes, veines, cristaux, sphères de laiton), jamais posée dessus ; elle s'allume et s'éteint avec l'histoire (éteinte la nuit du coup d'État, rallumée par la clé réunie) ; elle est rare dans les provinces et dense au palais.

**Deux sciences (décision de Kevin du 22 décembre 2026).** Les villages ne sont pas des villages d'autrefois : Ekondo est en avance sur son temps, la capitale plus que tout autre lieu.

- **La science des habitants** : vent, eau, feu, aimant et cristaux taillés dans la région, une science par région, visible dans chaque village et au plus haut dans la capitale. Une forme familière qui fait une chose impossible (toit-fleur, grenier flottant), toujours utile à quelqu'un. Le Tribut d'Essomba emporte les cristaux : les machines s'arrêtent, et repartent quand la province est libérée, sauf quand un choix du récit veut qu'on éteigne (Grand Fourneau, chapitre 7).
- **La science des rois** : c'est la « technologie ancienne » ci-dessus. Ses trois règles ne changent pas ; seule la clé la réveille.

Les deux luisent en turquoise (décision de Kevin du 22 décembre). On les distingue par la force : petite lumière fixe et pâle dans les cristaux des habitants ; grands glyphes turquoise et or qui palpitent, courent dans le sol vers le héros, avec un son grave et une vibration, pour celle des rois.

Rien de Wakanda (aucun nom, matériau, costume ni bâtiment).

**Personnages** : modèles 3D tirés des illustrations validées, texturés dans la même main que le décor, sur un squelette humanoïde commun ; proportions légèrement stylisées, environ 6 têtes pour un adulte et 5 pour un enfant de 12 ans. Chaque maison a sa couleur (tableau du cahier de l'art), visible au moins sur une écharpe ou une bannière. Les deux moitiés de la clé sont toujours visibles au cou des jumeaux.

**Animation** : le plus haut niveau d'exigence du projet. Vraies captures de mouvement (Mixamo), pieds qui ne glissent jamais, mouvement secondaire (pagne, franges, cordon de la clé, cheveux), arrêt sur l'impact en combat. Une animation qui échoue à la grille d'animation (anticipation, amorti, décalage, arcs, poids) n'entre pas dans le jeu.

**Monde vivant** : flammes, bannières, feuillages, eau, poussière dans les rayons, foules qui bougent, caméra qui respire.

**Interface** : non pixel art et non skeuomorphe lourde. Elle reprend le langage du royaume (laiton fin, veine turquoise, motifs textiles réservés aux cadres), avec une typographie moderne et lisible. Son détail est dans la bible UI/UX (`docs/design/ui-ux-bible.md`).

**Interdits** : textures photo, effet plastique, néons, hologrammes, écrans, armes à feu, sang, texte dans les images, deux styles à l'écran en même temps.

**À faire** : le cahier de l'art v0 a été écrit pour la 2D peinte. Il passe en v1 pour la 3D (ADN des textures et des modèles, grille d'évaluation 3D, budget de polygones par niveau graphique) avant la production des personnages.

## Caméra et contrôles mobiles

Le jeu se tient en paysage, à deux pouces. En exploration, l'écran appartient au monde : presque aucune interface visible.

| Moment | Pouce gauche | Pouce droit | Caméra |
|---|---|---|---|
| Exploration | joystick flottant qui apparaît sous le pouce et s'efface au repos ; pousser à fond = courir | bouton d'action contextuel (parler, ouvrir, examiner, prendre) qui n'apparaît que près d'un élément ; glisser ailleurs = tourner la caméra | troisième personne, derrière et au-dessus du héros, qui suit seule ; cadrages fixes dans les petites pièces |
| Dialogue | rien | toucher n'importe où = texte suivant ; maintenir = accélérer | plans rapprochés sur les visages, champ et contrechamp |
| Combat | rien | grands boutons d'action en bas à droite, puis toucher la cible | caméra de combat qui cadre l'action et se rapproche sur les coups décisifs |
| Menus | ouverts par un bouton discret en haut à droite | toucher, glisser entre les onglets | le monde se fige et se floute derrière |

Règles :

- **Déplacement libre et analogique** en 3D, sans cases. Une grille ne sert qu'à la logique quand c'est utile (placement des PNJ, énigmes).
- **Rencontres** : ennemis visibles dans le monde, aucune rencontre aléatoire ; on peut les éviter ou les surprendre ; le combat se joue sur place, sans changer d'écran.
- **Le nom du lieu** s'affiche à l'arrivée, puis disparaît.
- **Le geste du combat** : on choisit l'action, on touche la cible, et l'impact répond (arrêt sur l'image, secousse, éclat, vibration).
- **Voix** : voix générées (ElevenLabs) sur les scènes clés ; ailleurs, texte et courtes exclamations.
- **Vibrations** courtes et rares, désactivables.
- **Manette** reconnue sur Android [D], sans être exigée.
- **Accessibilité** : taille du texte réglable, sous-titres de toutes les voix, aucune information portée par la couleur seule.

## Monde, histoire et structure

Le royaume d'Ekondo est dense plutôt que gigantesque : chaque lieu a une raison d'exister. Le détail de l'histoire est dans la bible narrative et dans le dossier du prologue ; ce document n'en garde que ce qui tient tout le jeu.

**Les lieux.** La capitale et son palais, cœur de la technologie ancienne. Les Monts Voilés, où Kamé apprend l'art de la guerre auprès de Maître Sékou. Le sanctuaire des Veilleuses de la Source, où grandit Sika. Six provinces, chacune avec sa couleur, son problème, son chef et sa peur cachée.

**La famille royale.** Le roi Ndoumbé a eu six épouses et quinze enfants. Chaque épouse fonde une maison, et les maisons décident des camps : 5 enfants avec l'usurpateur (dont Bakary, contraint), 4 tués, 2 neutres que le joueur peut gagner, 1 qui rejoint les héros, plus Kamé et Alma.

**La structure : un prologue et quatorze chapitres en trois parties.**

| Chapitres | Partie | Héros joué | Enjeu |
|---|---|---|---|
| Prologue | — | Kamé et Alma à 12 ans | la nuit du coup d'État, la fuite, la séparation (environ 25 min) |
| 1 à 2 | I. Grandir | Kamé | les Monts Voilés, l'apprentissage |
| 3 à 4 | I. Grandir | Sika (Alma) | les Veilleuses, le don qui s'éveille |
| 5 à 10 | II. Les provinces | en alternance | trois provinces chacun ; Modou contre Kamé, Bakary contre Sika |
| 11 | II. Les provinces | les deux | le piège d'Essomba, le combat entre jumeaux, les retrouvailles |
| 12 à 13 | III. La guerre | ensemble | rallier les alliés et les frères neutres, la chambre scellée |
| 14 | III. La guerre | ensemble | le siège, la trahison d'Ebongué, le duel, l'une des trois fins |

**Les règles du récit qui touchent au jeu :**

- **Les rêves partagés** font le passage d'un parcours à l'autre. Aucun des deux ne voit jamais le visage de l'autre : une silhouette dans la lumière, une voix lointaine, la moitié de clé qui brille.
- **Sika devient Alma à l'écran** au chapitre 11, quand les deux moitiés de la clé s'emboîtent. Avant, aucun texte du jeu ne dit « Alma » en parlant d'elle.
- **La clé réunie** ouvre la chambre scellée du roi et rallume la technologie ancienne du palais.
- **Règle de déblocage** (reprise de Pokemake) : un système n'existe pas pour le joueur avant que l'histoire l'ouvre, mais le jeu peut en enregistrer les données en silence. Exemple : les loyautés comptent dès le chapitre 1, l'écran « Serments » ne s'ouvre qu'avec la première province.
- **Les trois fins** : le couronnement, le couronnement au prix fort, l'exil. Elles découlent de l'Allégeance, jamais d'un choix unique au dernier moment.

## Systèmes en bref

Ce document fixe l'intention de chaque système ; le dossier des systèmes en fixe les règles, les chiffres et les écrans.

| Système | L'intention, en une phrase | Ce qui est déjà décidé |
|---|---|---|
| Allégeance (signature) | chaque acte du joueur se voit dans le monde et revient à la fin | loyauté par province, chef, compagnon et frère neutre ; peur cachée par province ; une trahison écrite (chapitre 9), une seconde évitable ; un serment = une unité au siège ; trois fins |
| Combat d'équipe | des choix tactiques lisibles, et chaque coup qui se sent | tour par tour, quatre actifs et des remplaçants, ordre selon la vitesse |
| Kamé | le guerrier qui commande | trois armes (lance, sabre, masse), trois postures (Assaut, Garde, Commandement), six imprégnations (feu, vent, foudre, eau, terre, Souffle du roi) |
| Sika / Alma | le don qui revient avec la mémoire | sept voies (Soin, Foudre, Rempart, Voile, Appel, Vision, Lien), ouvertes par des fragments de mémoire |
| Attaques liées | sentir que les deux parcours se rejoignent | après le chapitre 11, une par paire d'imprégnation et de voie |
| Compagnons | relier le combat aux provinces | quatre à cinq par héros, chacun avec une technique de sa province |
| Progression | grandir sans répéter des combats | niveaux 1 à 60 [D], un point de maîtrise tous les deux niveaux, nouveaux pouvoirs ouverts par l'histoire et jamais par le niveau seul |
| Équipement et secrets du roi | des récompenses qui racontent | armes forgées dans les provinces ; fragments de l'histoire du roi qui débloquent des techniques |
| Grandes batailles | la guerre vue d'en haut, les moments clés joués de près | partie III seulement ; ordres aux unités, moments clés en combat d'équipe |
| Sauvegarde | ne jamais perdre une partie | format versionné, migrations testées, copie de secours, sauvegarde à la mise en arrière-plan ; validée seule |

## Décisions de Kevin (2026-12-09)

| Décision | Détail |
|---|---|
| Le jeu est en 3D (définitif) | Godot 4 en 3D mobile, après le test jouable de Kamé dans la salle du trône |
| Animation par Mixamo | repos, marche et course validés ; Mixamo devient l'outil d'animation |
| DA « tradition et technologie ancienne » | turquoise et or (variante A) ; inspiration afrofuturiste générale, rien de Wakanda |
| Kamé en prince | parures de laiton aux bras et aux chevilles, ceinture à franges, demi-clé |
| Salle du trône validée | `DA_TRONE_ROYAL.png` et `DA_TRONE_PROCHE.png` |
| Musique générée par IA | Runway et ElevenLabs, puis Higgsfield |
| Téléphones | S24, puis S21 (minimum) |
| Priorité | Le Trône vacant est le projet prioritaire ; deux jalons en parallèle s'ils ne se touchent pas |
| Exigence | perfection de studio ; la qualité passe avant la vitesse |
| vision.md v1 | déplacement libre, caméra à la troisième personne qui suit seule, ennemis visibles sans rencontres aléatoires et combat sur place, voix générées aux scènes clés, proportions 6 et 5 têtes |

## Documents liés

- Document de conception v1 : https://claude.ai/artifact/DSAcYusNrzFpe5jKWnPoD8 (mis à jour pour la 3D le 2026-12-09 ; en cas de désaccord, ce document-ci gagne)
- Bible narrative v1 : https://claude.ai/artifact/KoipapLcy959rQmskxaVCA
- Dossier 00, le prologue : https://claude.ai/artifact/K8n8pceiu1RNBPg3jg6SDD
- Cahier de l'art v0 (à passer en v1 pour la 3D) : https://claude.ai/artifact/J4LDuHq3o68fshLk9xSytA
- Plan de production : https://claude.ai/artifact/4WoouoGjB6Djb9ap9ieSdG
- Climats et milieux v1 (validé le 2026-12-09) : https://claude.ai/artifact/S8tsZVZQJewVazMvqmH3oH
