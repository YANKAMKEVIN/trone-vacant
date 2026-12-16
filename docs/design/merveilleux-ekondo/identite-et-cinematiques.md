# Identité des attaques, approches et mises en scène signatures

Volet ajouté à la demande de Kevin pendant la préparation du dossier. **Conception seulement.**
Les attaques du jeu ne possèdent pas encore toutes une animation propre. La matrice des
225 techniques n'est pas une preuve de 225 gestes distincts. Aucune cinématique ou approche
de combat décrite ici n'est livrée par l'existence de ce document.

## Une identité vérifiable pour chaque action pilote

| Action | Préparation identifiable | Contact ou résultat | Récupération et choix du joueur |
|---|---|---|---|
| Pointe sèche | Lance près du corps, petit appui offensif, réserve vide | Une pointe directe, un impact | Retour court ; défense sur le geste, pas sur un flash |
| Mettre sous pression | Main au clapet, stance basse, progression du niveau | Réserve armée, aucune blessure | État maintenu lisible ; préparer une interruption ou une défense |
| Lance sous pression | Arme verrouillée, circulation vers la pointe, poussée depuis les jambes | Un impact lourd sur la cible annoncée | Freinage et vidage ; occasion de contre-attaque |
| Purger | Clapet tiré, arme retirée contre le corps | Pression dissipée, aucune explosion cachée | Retour à garde ; période sans nouvelle charge |
| Balancier d'entretien | Outil franchement armé sur le côté, bassin tourné | Arc mécanique horizontal | Contrepoids et freinage lourds ; défendre un contact lisible |
| Inverser le débit | Main-outil au levier, position du relais annoncé | Circulation basculée | Arrêt du levier ; anticiper l'ouverture plutôt que parer un faux coup |
| Chasse de pression | Pieds plantés, clapet orienté vers sa cible | Jet bref avec un impact | Détente de pression et gouttes ; préparer le prochain choix de relais |
| Tresser une garde | Boucle large et main ouverte vers un allié | Bouclier fini, pas de dégâts | Geste relâché ; choisir entre la protection et son auteur |
| Nouer les souffles | Deux repères puis mains ramenées sur un nœud | Paire visible de héros liés, pas de dégâts à la pose | Tension tenue ; purifier, défendre ou attaquer la source |
| Trait de fil | Tension courte près du torse, regard sur une cible | Libération sèche, un impact | Reprise du fil ; le lien éventuel est un effet de statut annoncé |

Le matériau, le son et les particules confirment ces gestes. Réception future sans texte,
sans son et sans grosses particules : identifier l'action, son auteur, sa cible et le moment
utile. Ne pas promettre que chaque technique future demandera un rig entièrement différent.

## Approche 3D — constat et direction demandée

Kevin observe une marche avant la frappe. Lecture du code actuel :
`game/battle/battle_approach.gd::close` rapproche la figure avant l'horloge offensive ;
`_move` appelle `KameModel.animate`, dont le graphe utilise marche/course d'exploration.
Pour les autres `CharacterModel`, `_locomotion` demande `run` puis `idle`.
L'observation est donc cohérente avec l'implémentation. Ce constat n'est pas une nouvelle
revue vidéo du rendu à chaque version de `main`.

Le déplacement répond à la portée réelle de l'arme. L'approche doit désormais être conçue
comme une phase du geste offensif, avec l'arme prête, et non une locomotion neutre entre
une commande et un clip. Simplement accélérer la marche ne finalise pas cette intention.

| Situation | Intention d'animation proposée | Garde-fou |
|---|---|---|
| Cible déjà à portée | Frappe depuis la garde, éventuellement transfert de poids | Aucun trajet artificiel ajouté pour montrer une animation |
| Petit écart à combler | Pas offensif court, bassin et arme déjà engagés | Même pied porteur entre approche et clip, pas de pose idle intermédiaire |
| Écart important | Avancée de combat adaptée : foulée de lance, charge lourde, déplacement léger | Pas de sprint humain universel ; ni téléportation ni accélération illisible |
| Attaque à distance ou soutien | Pivot et placement minimal si nécessaire | Aucun aller-retour à pied jusqu'à la cible |
| Retour après contact | Retrait ou réarmement contrôlé, toujours attentif à l'adversaire | Pas de recul élastique ou de reprise immédiate de la promenade |

La distance de ces catégories dépendra de l'arme, de la taille et de la portée mesurées,
pas d'un seuil universel inventé ici. Les ennemis bas, les changements de cible et les
attaques liées exigent une réception spécifique. Le gardien ne reçoit pas une course
humaine par commodité ; le Tisseur travaille depuis sa place pour ses techniques à portée.

Un déplacement doit avoir **une source d'autorité** : animation de racine ou trajet moteur
synchronisé avec les appuis du clip. Ne pas cumuler avance du clip, tween de déplacement
et correction procédurale sans contrat. Garder les marqueurs de contact et les fenêtres
actuelles jusqu'à validation d'une révision de gameplay.

Cette reprise nécessite clips d'approche/retrait, données de portée et raccords propres.
Aucun changement de `BattleApproach`, rig ou clip n'est appliqué dans ce lot documentaire.

## Cinématiques signatures

Objectif : valoriser une technique par un enchaînement bref de cadrages dans le moteur.
Pas de film pré-rendu déclenché à chaque attaque ni de nouveau système d'ultimes implicite.
Les durées ci-dessous sont des intentions de montage à éprouver, pas des temps de jugement.

| Signature | Montage de découverte proposé | Répétitions |
|---|---|---|
| Lance sous pression | Détail réserve/prise, appui du porteur, retour à un plan montrant cible et pointe | Une accentuation brève de la réserve suffit ; geste complet conservé |
| Chasse de pression | Circulation dans les deux conduits, clapet orienté, plan du gardien et du défenseur | Même intention visible dans un plan stable ; pas de coupe nécessaire sur chaque relais |
| Nouer les souffles | Mains qui ferment le nœud, puis découverte commune des deux héros liés | Pose lisible depuis le plan de combat, fil et icônes conservés |

La première présentation peut comporter environ 1 à 3 secondes de montage explicatif [D].
Éviter de rejouer un gros plan à chaque cycle. La répétition garde la mécanique et
l'information, pas forcément toutes les coupes. Pour les héros, les attaques liées des
jumeaux constituent une priorité future ; aucun nouveau clip héroïque n'est créé ici.

### Déroulement protégeant le combat actif

1. L'action et ses cibles sont déterminées et annoncées.
2. L'insert éventuel montre une préparation, sans consommer des tours ou effets cachés.
3. La caméra revient avant l'anticipation jouable ; arme, corps et cible sont lisibles.
4. Fenêtre de défense, contact et jugement restent synchronisés sur le même marqueur.
5. La caméra peut souligner la conséquence après le jugement, puis montre la récupération.

Une pose sans dégât ne présente pas un faux bouton de parade. Une attaque multiple doit
laisser voir et défendre tous ses impacts. Ne pas déplacer la seconde cible derrière une
coupe surprise, ni provoquer une contre-attaque pendant que le défenseur est hors champ.

L'insert se place hors de l'horloge jouable ou la suspend avec tous les états concernés.
Sauter un insert termine ce montage seulement ; cela ne saute jamais le contact, une
fenêtre de défense, un choix ou une phase de boss. Les commandes de passage doivent être
distinguées des touches de parade ; une saisie tardive ne devient pas un coup gratuit.
Ce contrôle temporel est un besoin de développement, pas une fonctionnalité déjà validée.

### Réglages proposés

Complètes : première découverte détaillée, répétitions courtes. Courtes : inserts réduits.
Réduites : plan de combat stable, aucune coupe obligatoire. Les mouvements réduits
imposent leur limite aux secousses, zooms et déplacements, même si les cinématiques sont
réglées sur Complètes. La vitesse accélérée ne rétrécit pas en silence les aides d'accessibilité.

Le résultat du combat ne dépend pas du choix de présentation. Pas de bonus de dégâts pour
avoir regardé le montage. Pas de contrôle tactile supplémentaire imposé par une cinématique.

## Différence de réalisation 3D / 2D

**3D :** cadrages du moteur, personnages réellement animés, prise d'arme et appuis suivis.
Rester du côté lisible de l'action ; ne pas traverser un décor pendant une glissée. Un gros
plan ne sert pas à cacher une approche encore marchée, un pied qui glisse ou un mauvais contact.

**2D :** dessins de préparation/contact/récupération et inserts peints adaptés. Superposition
de plans, cadrage et mouvement limité cohérents avec les images existantes. Ne pas simuler
une rotation complète avec un seul sprite étiré, ni substituer une image fixe à tout le geste.
Une coupe peut montrer un détail peint puis revenir au vrai champ de combat, sans faux contact.

**Dans les deux :** lisibilité sans son, cibles et UI protégées, filigrane technique absent,
retour de caméra sans saut, même information tactique et mêmes possibilités de défense.

## Réception future

Comparer version complète, courte et réduite à décisions égales. Vérifier la première et
la dixième utilisation, la vitesse accélérée, les mouvements réduits, le mode automatique,
les interruptions et la disparition d'une cible pendant l'insert. Filmer attaque sans
effets puis avec effets ; relire approche → contact → retrait en continu, sans montage
qui masque un défaut. Aucun de ces essais n'a été exécuté pour les nouveaux pilotes.
