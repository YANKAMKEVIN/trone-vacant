# Kossa — le soin d’Adjo est joué

Runtime : **`7ccec2d7`**, après les options de doigts (`f2f47347`), d’orientation (`52b952c6`) et d’approche (`4cdeea2c`). Même branche, aucune fusion. [Vidéo silencieuse, 22,208 s](soin-adjo.mp4). Capture construite avec le vrai dialogue, la vraie malade, les vrais témoins et le retour au contrôle ; les conditions des deux autres soins sont semées dans le profil QA pour montrer la réplique finale. Ce n’est pas à elle seule une traversée de C4.

![Adjo est écoutée](large-100.jpg)
![Les mains et les visages sont dégagés](large-310.jpg)
![Le souvenir de Ndèye garde un vrai corps et un regard détourné](large-450.jpg)

## Défauts corrigés et décisions visibles

Le soin était seulement décrit. Sika écoute maintenant Adjo, la rejoint, pose ses mains sur les siennes, laisse apparaître une lueur localisée puis retire les mains. Adjo ouvre les doigts, relève doucement le buste et réagit. Le soulagement reste sobre. La description canonique reste dans l’historique ; elle est encore lue en 2D, au passage rapide, en mouvements réduits et lors d’une ancienne reprise.

Les premiers essais étaient insuffisants : le bout des doigts pouvait frôler la peau avec les paumes encore éloignées, puis le rapprochement produisait des intersections. Les paumes d’Adjo sont mesurées sur le GLB Ahou existant pour ce rôle seulement ; tous les anciens profils restent inchangés. Le contrôle final exige de la vraie peau de **paume**, vérifie les arêtes dans les deux sens et couvre l’entrée, le maintien, le petit rire et le retrait. Écarts observés pendant le maintien : environ **2,37 à 3,29 mm**, sans traversée aux instants testés. Pas d’allongement des os.

La revue a aussi rejeté une réplique de Ndèye filmant Sika, puis des témoins agglutinés entre les mains. Ndèye et Tano sont désormais des compagnons visuels pendant les phases de Kossa / fièvre / digue, puis laissent place aux postes fixes existants. Aucun recrutement, statistique ou règle de combat modifié. Une entrée de 2,4 s les installe en retrait. La réplique de Ndèye garde son regard baissé / détourné ; les poses sont libérées à la fin de la scène, après la fin d’image normale du moteur.

Le premier déplacement avait un cap opposé au dernier pas et un segment trop rapide depuis l’arrière. Les virages précèdent désormais les pas. Une horloge optionnelle ajuste les durées à la distance et au plus court virage ; elle décale ensemble les poses, la lumière et les coupes. Pic de marche contrôlé à **≤ 1,63 m/s** sur les trois arrivées testées. Cette option ne modifie pas les prises qui ne la demandent pas.

## Validation réellement exécutée

| Contrôle | Résultat |
| --- | --- |
| Lot intégré : récit, contacts, témoins, marche, doigts, paumes, horloge et orientation | **6 scripts, 25 tests / 644 assertions**, 44,629 s ; journal propre |
| Géométrie haute qualité, mêmes parcours et contacts | **4 tests / 517 assertions**, 57,618 s ; recoupement des tests précédents, journal propre |
| Doigts + régression du premier soin existant, avant l’intégration Adjo | **21 / 445**, 18,099 s ; recoupement, journal propre |
| Option orientation seule | **1 / 12**, 1,490 s ; journal final propre après nettoyage du conducteur |
| Horloge seule | **3 / 16**, 0,465 s ; recoupement, journal propre |
| Données / taille / traductions | 2 131 données valides ; 1 906 fichiers de code ≤ 400 lignes ; 5 035 textes anglais complets |
| Assets | Aucun nouvel asset de jeu ; registre inchangé, 2 925 fichiers couverts |

Le premier test de fin attendait une libération synchrone et était rouge. Le moteur libère cette prise à la fin d’image : le test attend désormais cette échéance puis vérifie la disparition de la prise et la libération des vrais modèles. **Correction du conducteur de test**, pas changement du cycle de vie du jeu ; [rouge conservé](conducteur-attente-fin-image-rouge.log).

Captures natives **1170 × 540 et 960 × 540**, 533 images chacune, à 24 Hz de simulation, sources figées sans dérive (13 863 fichiers), fenêtres minimisées dès la création, audio Dummy. Les sept fichiers candidats du format large correspondent octet pour octet au commit livré ; le format 16:9 part directement de ce commit. [Traçabilité](livraison.json). Journal large propre. Le format 16:9 ferme avec **4 objets / 1 ressource** non attribués, malgré un geste et une progression identiques ; ce n’est pas déclaré corrigé.

La vidéo est examinée sur toute sa durée par échantillonnage toutes les deux secondes, puis à 4 images/s entre 8 et 10,5 s pour le dernier déplacement / virage ; contacts et moments critiques relus aussi dans les images natives. Aucun son présent. Ce n’est ni une mesure de performance réelle ni une validation humaine exhaustive de fluidité. Les preuves géométriques complètent la revue ; elles ne la remplacent pas.

## Critique restante et suite

La relation et le soin sont désormais compréhensibles sans la description. Les témoins ne cachent plus les mains et la réponse trouve le bon personnage. Le résultat reste stylisé : marche / idle génériques, pivots sans clip dédié, rire surtout porté par le buste et l’expression, visage d’Adjo et vêtements peu spécifiques. [Demande artistique précise](../../../../art/brief-sika-adjo-appuis.md). Le décor garde ses arbres polygonaux et une lumière parfois plate ; cette scène ne suffit pas à qualifier tout le jeu de 18/20.

Parcours natif continu C4 terminé depuis la vraie fin QA C3 : **321,161 s**, 93 repères, 19 536 images, 13 863 fichiers sans dérive. État final identique à C6 hors temps +8,5 s ; clé et équipe relues. C4 2D natif : 35,603 s, 40 sauvegardes relues, aucun échec moteur. [Revue ciblée du parcours et défauts suivants](../reprise18-continuite-7c/REVUE.md). Les deux autres malades et le tombeau restent à reprendre ; le regard fin de Ndèye doit aussi être porté par les deux autres ordres de soins.
