# Appuis du combat 3D

L’approche d’un humain précède l’annonce offensive. Elle utilise sa locomotion disponible,
puis garde au plus un dernier pas de poussée avant le contact. Le marqueur du clip, les
vitesses de combat, les fenêtres et les règles de dégâts restent inchangés. La durée totale
comprend maintenant le déplacement réel. Les duos commencent leur horloge après l’approche.

`BattleFootwork`, un `SkeletonModifier3D`, résout deux chaînes de jambe et le bassin avant les
tissus. Le pied porteur garde une cible monde ; l’autre suit une courbe de pas, selon la
distance effectivement parcourue. Le bassin descend seulement quand la portée anatomique
l’exige. Pendant la poussée, le pied arrière reste posé ; le pied avant atterrit avant
l’instant du contact. Le retour recule en garde, à vitesse bornée, et le tour attend la fin
du retour à sa place. L’annonce ne ramène plus le corps à son ancienne place après l’approche.

Réglages adultes [D] dans `data/battle/mouvements.json`, section `appuis` : marche d’approche
1,8 m/s au plus, retrait 1,5 m/s au plus, dernier pas 0,24 m, pas 0,65 m, levée 0,09 m, pied avant posé à 75 %
de la poussée, flexion maximale 0,12 m. Les longueurs des pas suivent la taille du porteur.
Le pied lancé se pose devant le bassin dans le sens du trajet ; accélération et arrêt sont
progressifs. La durée tient compte du pic de vitesse de cette courbe. Le dernier pied
se rassemble en 0,18 s avant le fondu, sans être ramené au repos en glissant.
Le correcteur se désengage progressivement à la fin, sans modifier la locomotion du monde.

Les tests lisent les positions monde réellement résolues par le moteur, enfant à 60 i/s et
adulte à 30 i/s, en avant et en arrière. Tolérance de dérive du pied porteur : 12 mm entre
mesures dans un même appui ; écart à sa cible inférieur à 25 mm. Ils contrôlent aussi la pose
du pied avant, le sol après une pose aérienne, le recul d’annonce et la fin complète du tour.

Limites : sol de combat plan ; aucun raycast de pied sur escalier ou relief. Les bêtes et
les sauts conservent leurs gestes. Les bras restent les gestes existants. Coût du correcteur
sur S21 non mesuré pendant cette passe sans téléphone. Le rendu est jugé sur les nouveaux
films muets, pas sur les seules tolérances de test.

Les captures attendent maintenant l’annonce après l’approche, et enregistrent l’instant des
trois vues. Le contrôle exhaustif refuse une vue centrale éloignée du contact réel de plus
de 0,2 s. Les films enfant/adulte restent rendus sous Xvfb, avec audio Dummy puis encodage
sans piste audio. Les tests locaux gardent `--headless --audio-driver Dummy`.

Les prévisions des trajets Regard et Esprit réutilisent maintenant la durée réellement jouée
par `BattleFx` (0,12 s pour le regard, facteur 1,6 pour l’esprit, valeurs existantes). Cela
corrige l’écart d’environ 0,2 s révélé par le contrôle des captures. Régression sur l’heure
réelle du contact, sans changer le vol ni les dégâts. Deux images après le préchauffage
isolent aussi les tweens du grand delta de l’image qui a fabriqué les clips.
