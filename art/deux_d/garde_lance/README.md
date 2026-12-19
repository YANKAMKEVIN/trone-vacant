# Garde à la lance — peinture de combat 2D

La garde du 17 décembre approuvée par Kevin reste la référence d'identité.
Cinq nouvelles peintures créées avec l'outil **image_gen intégré à Codex**, une par
geste : élan, frappe, parade, coup reçu, victoire. Aucun service externe payant.
Sources RGBA sans perte, prompts et identifiants dans ce dossier. Le registre
des droits du projet contient la provenance. Les variantes de recul écartées
allongeaient excessivement la lance ou réduisaient la tête ; source retenue : v1.

`python3 tools/assets/garde_lance_2d.py` (Pillow) reconstruit la planche, son aperçu
et les repères de données. Le script ne génère ni ne repeint aucune image.
Assemblage livré réalisé avec Pillow 11.3. Les versions 11.3 et 13 ont été comparées :
le Lanczos RGBA de la victoire diffère très légèrement sur l'anticrénelage
(alpha maximal 12/255, RMS prémultiplié <0,19/255). Le test contrôle donc la
peinture prémultipliée et le contour à un pixel, avec miroirs livrés strictement identiques.
Les sources gardent leur alpha original ; l'assemblage retire la brume alpha ≤30
et normalise l'opacité du corps (254 →255), sans détourage par couleur.

Planche **2040 ×2048**, cases **680 ×512**, trois colonnes et deux lignes par
orientation : garde, élan, frappe / parade, touché, victoire. Droite en haut,
gauche en bas ; droite est le miroir exact des peintures tournées à gauche,
selon la convention existante du jeu (accessoires asymétriques également réfléchis).
Le filtre et la lumière du moteur restent ceux des autres combattants.

Calibrage [D] : adulte de 1,75 m, hauteur debout utile ≈450 px, contre 202 px avant ;
définition linéaire utile multipliée par ≈2,23. Grossissements des sources relevés
sur le personnage et son arme, pas sur la boîte alpha de chaque pose. Un élan
accroupi ne grandit pas artificiellement pour remplir sa case. Appuis distincts,
pointe et main de frappe, cible en garde et bloc sur la parade recalés en pixels.
Le pied arrière porte garde, élan, frappe et parade ; le pied avant reprend
le poids dans le recul sous le coup. La première revue native a écarté un
ancrage d'estoc sur le pied avant qui comprimait le duel et faisait reculer le buste.
La garde ne remplace que la planche de **combat** ; les poses d'exploration
conservent leur ancienne peinture et feront l'objet d'un lot séparé.

Ce sont six poses dessinées, pas une animation squelettique continue. Les contrôles
géométriques ne certifient pas à eux seuls la qualité d'un enchaînement : le banc
natif distant doit aussi montrer les douze cases, le duel, la parade et la nuit.
