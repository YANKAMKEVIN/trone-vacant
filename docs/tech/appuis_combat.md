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
du retour à sa place. La caméra revient au plan large dès le début du retrait : le porteur
ne sort plus du gros plan de contact pendant sa marche arrière. L’annonce ne ramène plus le corps à son ancienne place après l’approche.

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
corrige l’écart d’environ 0,2 s révélé par le contrôle des captures. Régression sur l’instant
du contact dans l’horloge moteur utilisée par les tweens, sans changer le vol ni les dégâts.
Le temps mur ne sert pas au verdict : une pause du système ne doit pas simuler un défaut
du trajet. Le test échoue bien pour les deux anciennes prévisions (0,188 et 0,200 s) ;
la tolérance reste 0,06 s. Deux images après le préchauffage
isolent aussi les tweens du grand delta de l’image qui a fabriqué les clips.

## Budgets des parcours automatiques

Le budget global du bot compte aussi le temps passé en combat. L’approche et le retrait
complets allongent donc les parcours, sans blocage de progression. Six parcours rejoués
entièrement à 60 images simulées/s sur `0182573c` passent avec tous leurs drapeaux attendus :

| Parcours | Durée simulée mesurée (s) | Budget global (s) |
| --- | ---: | ---: |
| chapitre2 | 641,66 | 850 |
| chapitre5_justice | 978,45 | 1 250 |
| chapitre5_pardon | 864,27 | 1 100 (conservé) |
| chapitre7 | 1 076,72 | 1 400 |
| chapitre7_fourneau | 590,22 | 750 |
| chapitre11 | 607,16 | 800 |

Les plafonds gardent environ 25 % de marge, arrondie vers le haut. Les délais de déplacement
de chaque étape, le contrôle d’immobilité et les drapeaux de fin restent inchangés. Ces
secondes de simulation ne sont pas le délai externe réel `BOT_TIMEOUT` des travaux CI.
Validation locale sans fenêtre et audio Dummy ; les six rapports ont `ok: true`.
