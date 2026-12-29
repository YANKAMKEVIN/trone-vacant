# Akissi — contact sur la vraie peau

## Défaut constaté et correction

L’ancien contrôle du poignet et d’un point de tête supposé masquait le défaut : la peau se trouvait à 63/68 mm des paupières peintes, avec une autre partie de l’index enfoncée de 33 mm dans le visage. Repères UV de la texture HD reconstruits avec les vrais poids / matrices de skinning, même image moteur pour la main et le visage ; triangles de peau et normales locales. L’erreur de reconstruction au repos reste sous 1 mm, aucun binding manquant.

Contact réorienté le long du visage ; index moins recroquevillé, pouce écarté avec ses vrais os. Aucun GLB / os / personnage remplacé. Le repère Head utilisé par le runtime inclut son décalage vertical publié : les nombres ne sont pas des coordonnées Blender. Deux prises, approche / récupération et durées conservées.

Mesure finale tenue : paume à environ **5,4 mm**, distances aux centres UV des yeux **26,3 / 14,7 mm**, enfoncement local maximal échantillonné **2,0 mm**. Tolérance de paupières resserrée de 40 à 30 mm, pénétration maximale 3 mm conservée. Ce sont des garde-fous : une vraie fermeture tactile de chaque paupière n’est pas prouvée. La ressource reste trop massive ; la demande artistique est actualisée, sans reconstruire l’ancien mauvais contact.

## Tests et essais rejetés

Même contrôle final sur copie figée 57be : **5 tests, 89/105 assertions, quatre tests rouges** (peau et nettoyage des paupières). Candidat : **5 tests / 105 assertions, 20,901 s**, tous verts, lecture normale, reprise, passage rapide et mouvements réduits. Le nettoyage est corrigé séparément par 183b74ee. Ouverture du vrai pouce : 2 tests / 5 assertions verts, pas d’os inventé.

Les grilles jointes conservent les essais : les rapprochements qui percent la joue sont rejetés ; des poses vertes mais trop loin du second œil ne sont pas retenues. Les anciennes assertions imposant une paume verticale et un contact au-dessus de Y=0,18 sont remplacées par une comparaison aux vrais yeux inclinés. Une première suite élargie a aussi échoué à créer son profil de logs ; interrompue et rejetée, jamais comptée comme validation. Le test du palais avait aussi laissé un récit d’arrivée automatique actif en remplaçant son runner : la tête restait en transition. Déclencheurs isolés, récit précédent terminé et cible relevée après le même frame de peau ; le script complet passe sur la copie indépendante (journal joint). Deuxième suite interrompue car déjà rouge sur cet ancien conducteur, troisième relance finale requise.

## Revue native et limites

Deux prises candidates de **429 images / 17,875 s**, dont une avec texte et nom masqués dans le moteur, vrai panneau conservé. Source SHA256 jointe. Avant : copie Git/assets 57be, même conducteur injecté uniquement dans build, 429 images. Fenêtres minimisées dès création, Dummy, MP4 sans audio ; aucun volume modifié. Sept textures GPU signalées à la fermeture de chaque banc. Un premier démarrage natif sandboxé sans image a été arrêté puis relancé correctement : défaut de conducteur, pas preuve de défaut du jeu.

Film candidat : contact / retrait revus de 13 à 17,5 s tous les 0,25 s ; natifs avant/après frame360 et retrait390. Version sans texte : ensemble relu 0–12 s tous les 2 s et contact / retrait 13–17 s chaque seconde ; on comprend l’agenouillement et le recueillement, mais les détails du dernier souffle et la finesse digitale restent faibles. La main s’approche du visage et se retire sans grand écrasement visible ; sa masse et les doigts restent insuffisants pour une scène de référence aboutie. Aucun 18/20. Cadence fixe non assimilée à la fluidité humaine.

Suite finale sur **4c5b2974 : 80 scripts / 480 tests / 12 043 assertions, 351,371 s**, tous verts ; quatre avertissements GUT, quatre dépréciations et 14 ObjectDB connus à la fermeture. Données / taille / droits / traductions : **2 127 / 1 848 / 2 922 assets / 5 035 textes**, contrôles réussis. Continuité **4c5b2974**, 13 344 fichiers Git / assets indépendants, zéro dérive après : **1 293,89 s bot / 169,35 s réelles**, session valide, payload final strictement identique à 1404 (temps joué compris), deux enveloppes / reconstructions valides. Films continus Ngono / serment 2 798 images et Essomba 498 images ; fenêtres exactes dans `continuite-4c5.json`. Paupières, contact / retrait et raccord à la suite confirmés ; sept textures GPU à la fermeture. Le châle reste une plaque rigide, les doigts / expressions restent insuffisants. Aucun 18/20. Aucun choix / gain / statistique / règle narrative modifié, aucune fusion.
