# Pilote 2 — le Gardien des vannes

Nom provisoire. **Proposition, aucun boss, relais ou objectif ajouté.**

## Histoire et fonction

Ouvrage ancien conçu pour entretenir les conduits et maintenir une pression régulière,
il possède des bras de manutention et deux jambes larges, faites pour travailler sur les
passerelles. Son réseau est local : eau, contrepoids et réserve du site. Il n'attend pas
un ordre énergétique venu du palais pour se mouvoir.

Des soldats ont détourné son protocole de sécurité : il interdit désormais l'accès aux
commandes plutôt que de protéger les opérateurs. Il ne juge pas les habitants et ne poursuit
personne dans les villages. Une rencontre terminée le laisse en veille, avec ses outils
abaissés. Sa présence raconte la captation d'un service public, pas la malignité d'un esprit.

**Insertion proposée :** remplacer une partie de la garde de `ch9_vannes` par un pilote
dédié. Ne pas additionner le gardien, deux relais et les trois soldats actuels : le pilote
compte **trois cibles ennemies au total**, sans renforts.
Ne pas retirer les autres défenseurs d'un chapitre entier sur la base de cette proposition.

Après la rencontre, la séquence de la demi-clé dans `ch9_q_vannes_glyphes` reste nécessaire
pour fermer les Vannes et protéger les îles. Le gardien neutralisé libère l'accès ; il ne
remplace pas l'acte de Kamé ni la conséquence du retour des enfants aux funérailles.

**Introduction :** le gardien répare un clapet, puis se retourne lorsque les héros touchent
la passerelle. Un ancien signe d'accès est recouvert par celui de l'occupant.
Ekwalla, si présent : « Il entretenait le passage. Maintenant, il le garde contre nous. »
Une trace de maintenance doit suffire à comprendre sa fonction si Ekwalla n'est pas là.

## Apparence

- Humanoïde de pierre et de laiton, plus haut qu'un humain, silhouette verticale et outils
  latéraux. Plus étroit que le Colosse ; son identité est celle d'un opérateur, pas d'un poing géant.
- Deux pieds larges fixant le poids sur les passerelles, articulations lisibles sous des
  protections de céramique. Les bras évoquent levier, pince et contrepoids.
- Visage constitué d'un indicateur mécanique enchâssé, sans grimace humaine ni yeux rouges
  de « corruption ». Une position indique travail, une autre blocage d'accès.
- Eau déposée, calcaire et usure aux prises ; matériaux peints cohérents avec le fleuve.
  Les veines gravées suivent de vrais points de circulation et s'éteignent par sections.
- Deux relais bas et nettement distincts : **relais à ailettes** et **relais à anneau**.
  Forme, icône et nom les distinguent même sans couleur. Pas de petits boulons ciblables.

Sa hauteur et ses volumes finaux restent à éprouver dans le cadre mobile. Aucun budget
de polygones ou performance n'est déclaré mesuré. Les relais partagent une famille de
matériaux et peuvent être des props rigides, mais sont des assets supplémentaires réels.

## Mécanique centrale — lire la circulation

Un seul relais alimente la protection du gardien à la fois. L'autre est accessible.
Le relais actif porte son propre Bouclier fini ; le corps du gardien reçoit un Bouclier
fini lors de l'alimentation. Ni invulnérabilité, ni remise à plein à chaque image.

**Deux stratégies doivent rester valables :** user directement la protection du corps,
ou casser un relais pour préparer l'ouverture du cycle suivant.

| État | Information visible | Décision proposée |
|---|---|---|
| Alimentation par les ailettes | Volets ouverts, flux continu vers le gardien ; anneau relâché | Attaquer le corps, forcer le relais protégé ou préparer l'ouverture en frappant l'anneau |
| Bascule annoncée | Le gardien tourne son levier vers l'autre relais ; flèche de circulation | Anticiper la protection suivante ; une commande alliée minimum avant la bascule effective |
| Relais appelé déjà neutralisé | Flux interrompu, leviers sans pression, protection non renouvelée | Exploiter l'ouverture ; le gardien conserve son attaque mécanique simple |
| Aucun relais restant | Corps sans nouvelle alimentation | Terminer un combat plus direct ; pas de destruction supplémentaire du décor |

Neutraliser le relais actif arrête immédiatement son alimentation ; son Bouclier associé
sur le gardien est retiré. Neutraliser l'inactif ne coupe pas le flux actuel, mais prépare
une ouverture. Lorsqu'il reste un seul relais, le gardien continue à tenter une bascule
annoncée : il doit passer un tour propre sans alimentation avant de revenir au relais valide.
Ainsi, casser le premier relais a un effet sans exiger d'abattre tous les accessoires.

Un relais cassé ne repousse pas pendant le pilote. Aucun bouton d'interaction d'exploration
à chercher pendant la défense ; toutes les cibles se sélectionnent par les commandes du combat.

## Actions et rythme

| Action | Geste et silhouette | Effet proposé |
|---|---|---|
| **Balancier d'entretien** | Pieds plantés, outil latéral reculé puis arc horizontal et freinage | Un coup mécanique sur une cible annoncée, défendable |
| **Inverser le débit** | Levier tourné, clapets alternés | Annonce puis réalise une bascule ; pas de dégât caché dans le changement |
| **Chasse de pression** | Corps verrouillé, clapet dirigé vers la cible ; ouverture franche | Un impact renforcé, puis détente du conduit ; pas une pluie d'impacts non annoncés |

Premier cycle proposé : alimentation initiale visible, Balancier, annonce de bascule,
bascule, Chasse, récupération. Il s'agit des tours propres du gardien. Le prototype doit
éviter une longue suite de tours sans menace ou une bascule qui arrive avant toute réponse.
Durées et nombre exact d'actions de maintenance seront ajustés au plaisir de jeu, sans
les présenter comme des chiffres de production déjà validés.

La Chasse vise une cible annoncée, pas une zone dans laquelle il faudrait marcher en temps
réel. Classée comme coup dans le pilote : parade/esquive valides avec les règles du jeu.
Ne pas la convertir discrètement en attaque au sol exigeant un saut non introduit.

Le gardien peut être neutralisé en frappant seulement le corps. Dans cette branche, les
relais encore debout passent en état inerte à son arrêt ; leur présence ne prolonge pas
inutilement la bataille. Cela demande un objectif/traitement de fin explicite, non livré.
Le groupe du récit ne se résout qu'une fois, quel que soit l'ordre de neutralisation.

## Animation et cinématique

**Balancier :** anticipation par rotation du torse, arme-outil éloignée du défenseur,
contact puis contrepoids qui ramène le bras. Le poids ne se limite pas à une secousse caméra.

**Chasse :** détail bref des clapets pour la première utilisation ; retour au cadrage
montrant le gardien et la cible avant la défense. Le jet reste mince et directionnel.
Après l'impact, l'eau retombe et la pression baisse visiblement. Pas de mur opaque devant l'UI.

**Mouvement :** petits pas de maintenance ou pivot lourd ; aucun sprint humain jusqu'à
la cible. L'outil ou le jet assure la portée ; mesurer la portée du Balancier avant de
décider d'un déplacement. Pas de téléportation du gardien entre deux relais.

**3D :** rig humanoïde dédié aux bras-outils, clapets/relais rigides séparés, conduits à
géométrie stable. **2D :** dessins distinguant pivot, armement latéral, frappe, freinage,
ouverture du clapet et perte de pression ; circulation séparée de la silhouette peinte.
Les mêmes états, intentions et possibilités de défense doivent être lisibles dans les deux.

## Socle et extensions

Socle : ciblage, Bouclier fini, brise-bouclier, coups, défenses et groupes de récit.
Extensions : relais propriétaires d'un effet, contrôleur de bascule, neutralisation sans
repousse, inactivation des cibles accessoires à l'arrêt du gardien, résolution unique du groupe.
Le moteur ne possède pas un système complet de parties de boss du seul fait qu'il peut
afficher trois ennemis. Pas de récompense en double pour le gardien et ses deux mécanismes.

## Réception future

Lire quel relais alimente lequel sans texte long ; expliquer l'effet de la première rupture.
Tester corps seul, relais actif d'abord, inactif d'abord, les deux relais, et mort simultanée.
Pas de blocage si une cible disparaît pendant la bascule. Vision renseigne la règle connue,
sans être un péage obligatoire pour découvrir ce qui est déjà visible.
En sortie, protéger le raccord demi-clé → Vannes fermées → enfants revenus ; aucune
variation de ce résultat décidée ici. Aucun modèle, effet ou prototype produit.
