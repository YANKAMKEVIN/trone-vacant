# Pilote 1 — le Porte-conduit

Nom provisoire. **Proposition, aucun combattant ou clip ajouté.**

## Histoire et rôle

Ancien opérateur de forge recruté dans les unités de la Lance, il entretient une réserve
portable qui reçoit une quantité limitée d'énergie locale. Le palais a standardisé certains
assemblages, mais chaque porteur sait réparer le sien. Il ne fonctionne pas sur une
alimentation distante du palais et n'est pas une invention attribuée à la mère d'Essomba.

Un exemplaire civil sert à alimenter un outil d'atelier ; sa variante militaire concentre
la réserve dans la hampe d'une lance. Une trace de réparation ou un outil conservé dans la
tenue rappelle le métier. Le porteur n'est ni possédé ni invulnérable : son expérience,
sa discipline et l'usage de son matériel constituent le danger.

**Première place proposée :** une rencontre de garnison des Collines de fer, après que
les conduits et la Foudre sont introduits. Remplacer un soldat existant dans une future
rencontre pilote, pas ajouter une vague à chaque passage. Ne pas modifier le Colosse.
Le nombre exact de rencontres remplacées reste à sélectionner après simulation.

**Introduction courte :** une réserve civile refroidit près d'un établi. Dans le combat
suivant, l'ennemi vérifie le même assemblage puis verrouille sa lance.

Abena, si présente : « Ce conduit sert à la forge. Regarde ce qu'ils lui font porter. »
Sans Abena, un geste de maintenance et un objet examinable donnent l'information.

## Apparence

- Silhouette humaine élancée ; la lance et une réserve asymétrique distinguent immédiatement
  le porteur d'un garde ordinaire. Ne pas grossir toute son armure pour indiquer son rang.
- Réserve de laiton mat, céramique et attaches textiles, placée près de l'omoplate, assez
  latérale pour être visible au plan de combat. Anneau de remplissage mécanique gravé.
- Hampe épaisse à sa base ; un conduit rigide longe le manche. Aucun tuyau flottant
  susceptible de traverser le bras ou d'exiger une simulation permanente sur mobile.
- Vêtements et couleur de maison selon la garnison, peau et visage visibles. Matières
  peintes, usure aux prises. Pas d'armure moderne ni de viseur lumineux.
- À vide, seul le métal se lit. En charge, la lumière progresse depuis la réserve vers
  la lame ; le clapet et l'anneau changent aussi de position, pour une lecture sans couleur.

La réserve n'est **pas une cible séparée** dans le premier pilote. Un état visible de
charge/exposition appartient au combattant entier ; pas de minuscule point à toucher.

## Mécaniques proposées

**Rôle :** attaquant à préparation, dangereux mais prévisible. Défense moyenne, réserve
finie par cycle. Aucune faiblesse élémentaire ne remplace la lecture de son intention.
Il est battable par des attaques ordinaires et une défense prudente.

| Action | Intention et geste | Effet proposé | Réponse du joueur |
|---|---|---|---|
| **Pointe sèche** | Garde basse, pas offensif court, pointe directe | Un coup physique modéré sur une cible | Parade/esquive ordinaires, un impact annoncé |
| **Mettre sous pression** | Main au clapet, appui arrière, remplissage de la réserve | Prépare la prochaine attaque ; aucun dégât | Préparer sa garde, soigner ou interrompre la charge |
| **Lance sous pression** | Arme déjà armée, circulation jusqu'à la pointe, poussée lourde | Un coup renforcé sur la cible annoncée, suivi d'une exposition | Défendre puis exploiter la récupération, même sans interruption |
| **Purger** | Clapet ouvert, bras ramené près du torse | Retour à réserve vide, sans explosion de dégâts cachée | Une période sans nouvelle attaque lourde |

### Cycle lisible

Tour propre 1 : Pointe sèche. Tour 2 : Mettre sous pression. Tour 3 : Lance sous pression.
Tour 4 : Purger. Puis reprise. L'ordre est déterministe dans la première rencontre.
Il ne recharge pas en réaction gratuite au moindre dégât.

La cible de la charge est annoncée lors de la préparation ; si elle tombe ou disparaît,
l'action est annulée et la purge commence. Aucun remplacement silencieux par un autre héros.
Une action alliée au minimum doit être possible entre charge et exécution ; à vérifier
avec Ralenti, changements de vitesse et les équipes les moins rapides.

### Deux façons de passer le pic de danger

1. **Interruption tactique proposée :** une attaque portant `brise_bouclier` pendant la
   charge dérègle la réserve et entraîne la purge. Signaler cette possibilité dans la
   description d'intention. Un coup normal ne suffit pas à interrompre indéfiniment.
2. **Défense :** parade, esquive ou garde restent valables. Une réussite ne déclenche pas
   la purge par magie : la réserve est consommée par le coup, réussi ou non, et le porteur
   doit récupérer. La parade parfaite conserve son contre existant.

Une Paralysie effectivement appliquée pendant la charge pourrait également l'annuler :
c'est une extension proposée du contrôleur, pas un effet actuel garanti par le moteur.
La chance de Foudre ne constitue jamais l'unique moyen de survivre. Après annulation,
une purge empêche de recommencer immédiatement ; aucun empilement de charges.

**Réglage initial à éprouver :** Pointe sèche au niveau d'un garde voisin ; attaque chargée
sensiblement plus forte mais non létale à elle seule sur un allié en bonne santé dans la
difficulté de référence. Aucun montant de PV, puissance ou durée d'exposition définitif.
L'exposition doit permettre au moins une commande offensive utile, sinon son bénéfice est fictif.

## Identité de l'animation

**Pointe sèche :** trajectoire courte et droite, bassin engagé avant l'épaule, contact franc,
retour près du corps. Arme prête pendant l'approche ; pas de marche d'exploration ajoutée
entre l'intention et la frappe.

**Lance sous pression :** verrouillage lourd, jambes fléchies, poussée depuis le sol ; la
lumière confirme le mouvement plutôt qu'elle ne le remplace. Au contact, la réserve se vide
et le corps freine. Récupération avec respiration et contrôle de l'arme, pas de téléportation.

**Purge :** bras reculé et ouverture du clapet, distincts d'une blessure. Effet bref et
contenu ; jamais un nuage qui couvre les commandes ou le défenseur.

Cinématique signature : détail de la réserve et de la prise, puis retour au plan lisible
avant la fenêtre de défense. Voir [identité et cinématiques](identite-et-cinematiques.md).

## Réalisation 3D et 2D

**3D :** squelette humanoïde compatible, réserve attachée au dos, clapet et lumière séparés.
Clips propres garde, pas offensif, estoc court, charge, poussée, purge, parade, impact, chute.
Mesurer mains/hampe et appuis ; protéger les variantes visant petit/grand adversaire.

**2D :** même asymétrie, niveau de charge lisible à l'échelle de jeu. Dessins distincts pour
préparation, contact et récupération des deux frappes ; une seule pose recolorée ne suffit pas.
Conserver repères des pieds et ombre. La version miroir inverse le dessin, pas la règle de jeu.

## Socle existant et travail nécessaire

Disponible : coups simples, Bouclier et brise-bouclier, Paralysie, défenses actives et
contre parfait. À développer : état de charge entre deux tours propres, cible verrouillée,
annulation sur événement pertinent, purge, état d'exposition et IA déterministe de ce pilote.
Un `cycle.tous` générique ne livre pas ces garanties à lui seul.

## Réception future

- Identifier sans texte Pointe sèche et Lance sous pression.
- Lire la réserve sans cyan ; savoir qui sera visé avant l'exécution.
- Réussir avec ou sans brise-bouclier, sans imposer une voie ou un compagnon précis.
- Vérifier mort pendant la charge, cible disparue, Paralysie, accélération et interruption.
- Garder toute la phase défensive lisible sous caméra cinématique ou réduite.
- Aucun personnage, arme, clip, son ou donnée de cette fiche n'est produit à ce stade.
