# Combat 2D de référence : Kamé enfant et le lancier

Premier duo de référence devant la cour d’armes peinte, avec les peintures existantes de
Kamé à la lance et du garde d’Essomba. La logique de combat et ses fenêtres ne changent pas.
Les repères du pied porteur, de la main avant et de la pointe sont relevés dans les cases des
planches (`data/deux_d/lance_reference.json`, pixels de la rangée droite, gauche réfléchie).
Les temps de contact restent ceux des clips de combat, aux vitesses du jeu.

## Disposition et gestes

Quand Kamé enfant tient sa lance face à un garde peint à la lance, le premier de chaque camp
est placé à portée de ses armes avant le combat. Les voisins gardent leurs écarts, puis les
contrôles existants resserrent le rang si nécessaire. Pour ce duo, les frappes se jouent depuis
la stance : aucun déplacement de racine à travers l’arène. La portée vient du geste peint.
Le point d’impact est pris sur le segment main-pointe qui traverse la cible, et non au milieu
des pieds. Les autres figures, armes et cibles conservent leurs gestes existants.
Les coups de base du duo utilisent six petites étincelles peintes dorées (trois en mouvements
réduits), sans halo blanc ni éclair plein écran qui masquerait la lance. Les techniques
magiques gardent leurs propres effets. La colonne des commandes occupe un intervalle libre
entre les silhouettes et remonte au-dessus des cartes d’équipe ; son emplacement suit la
largeur réelle des commandes et du paysage.

À chaque pose, l’origine de l’image est recalée sur son pied porteur ; le pied ne saute plus
avec les marges différentes des cases. L’ombre portée suit aussi ce nouveau décalage. La
préparation, la frappe, une courte pose de réarmement (parade) puis la garde utilisent les
vrais dessins. Le tour attend cette fin de geste. Une parade du duo reste campée, sans tirer
la racine vers l’arrière ; le lancier réarme aussi sa lance après un blocage, sans conserver
le dessin de frappe tendue à travers le défenseur. Un coup reçu utilise la pose peinte et son éclat, sans secousse de
la racine. Aucune nouvelle peinture, interpolation d’image ou déformation de personnage.

## Rappels d’animation fiables

Chaque nouveau geste invalide les rappels du précédent : une ancienne réaction ne peut plus
remettre la garde au milieu d’une frappe ; une ancienne frappe ne peut plus effacer une
parade, une victoire ou une chute. Changer d’arme invalide aussi ces rappels. Une pose terminale
refuse les coups tardifs jusqu’à une relève explicite. Ces protections s’appliquent aux poses
peintes de tout le jeu 2D, indépendamment du duo de référence.

## Réglages et validation

Valeurs [D] : marge de portée 0,96, réarmement 0,08 s. Les repères dépendent de la peinture :
si une planche est remplacée ou redimensionnée, les relever à nouveau. Aucun changement de
règles, de dégâts, de sauvegarde ni de texte affiché. La 3D garde sa chorégraphie.

45 tests ciblés / 530 assertions passent : poses existantes, annulation des anciens rappels,
contact dans le segment peint dans les deux sens, pied et ombre alignés, réaction et parade
sans déplacement de racine, chute qui ne revient pas en garde, commandes hors des silhouettes. Import et tests locaux avec
`--headless --audio-driver Dummy`, aucune fenêtre ni son ; pas de téléphone.

`tools/capture/capture_reference_2d.gd` rejoue avant/après, riposte, parade et vitesse double.
Le banc utilise les vrais corps, le HUD, le directeur et la résolution du combat. Il mesure
le contact annoncé et le mouvement de racine. Contrôle silencieux : cinq cas passent ;
l’ancienne disposition déplaçait Kamé de 2,94 m, le duo de référence reste à 0 m.
La CI produit les captures et le film comparatif sous Xvfb et audio Dummy, puis vérifie le
MP4 sans piste audio. Rendu natif `eb6d3a10` relu le 16 décembre : garde avec commandes,
impact et parade ; réarmement confirmé, aucune lance laissée tendue au blocage. Film de
10,97 s, une piste vidéo et aucune piste audio. [CI et captures](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/49802776454)
(artefact `combat-2d-reference`). Suite complète locale : 2 097 tests / 149 818 assertions,
réussite en 1 332 s. Elle a démarré sur `29639c47` avant le dernier raccord de parade ;
les 45 tests ciblés / 530 assertions passent sur `eb6d3a10`, également soumis à la CI complète.
Les avertissements de ressources à la fermeture du banc ne font pas échouer les tests.
Après intégration de `main` (`20998e60`), 53 tests ciblés / 588 assertions passent :
poses, référence, commandes et régressions de lisibilité apportées par main.

Limites : pilote sur Kamé enfant et le lancier ; les poses de l’adulte et les autres armes
ne sont pas repeintes dans ce lot. Ce sont les poses dessinées existantes, sans nouvelles
images intermédiaires. Le contact suit le segment peint, sans simulation de collision.

Le lanceur `tools/capture_reference_2d.sh` crée les dossiers avant d’ouvrir le film : une
copie neuve sans `build/` est couverte par `tools/test_capture_reference_2d.py`, sans moteur
ni écran. Le banc montre les commandes pendant la garde, puis les range pendant le coup.


## Menu d’attaque (16 décembre)

Frapper en pleine largeur (344 px [D]), puis secondaires sur deux colonnes (164 px chacune),
Défendre à part (240 px). Toutes les cibles gardent au moins 128 px de côté ; les cadres
peints du palais restent dans les autres menus. Filets fins de laiton, frappe turquoise,
icônes vectorielles de familles d’armes. Les détails secondaires apparaissent sur une ligne commune sous la grille au survol,
au focus clavier ou manette ; son emplacement reste réservé pour ne déplacer aucune cible.
Les commandes retirées sont détachées avant leur destruction différée pour éviter un double
menu si deux reconstructions ont lieu dans la même image (régression dédiée).

Fondu commun de 180 ms [D], sans cascade ni déplacement de boutons ; immédiat en mouvements
réduits. Réglages dans `data/ui/tokens.json`. 65 tests ciblés / 828 assertions passent,
y compris géométrie bilingue, icône après changement d’arme, manette et scènes de combat.
Le banc natif ajoute `menu_manette.png` et `menu_anglais.png` au comparatif muet ; rendu
uniquement distant sous Xvfb et Dummy, aucune fenêtre locale ni validation téléphone.

Revue native `3b1dddf2` : les commandes occupent moins de hauteur et restent hors des corps.
La troncature du rappel dans la petite case a motivé la ligne commune ; les libellés
secondaires sont à 28 px [D], dans leurs cibles (contrôle FR/EN). Retour du focus vers une
commande précédente éprouvé : l'ancienne ne masque plus son rappel. La vue anglaise traduit
également Défendre. Rendu natif `084b5e09` relu : rappel complet et Défendre anglais confirmés.
Le rappel reçoit aussi le contour sombre commun au combat pour rester lisible sur un sol
clair. Aucun son dans le MP4 relu.
