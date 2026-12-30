# Sika et Adjo — locomotion de soin, pivots et soulagement

Demande artistique pour prolonger le lot `7ccec2d7`. La scène est fonctionnelle et ses contacts sont mesurés ; les prochains gains doivent venir du jeu corporel. [Vidéo réelle silencieuse et revue](../qa/captures/campagne-2026-12-24/reprise18-adjo/REVUE.md).

## Intention et personnages

Sika a 19 ans dans cette séquence de C4. Elle entend une femme âgée préférer les enfants à elle-même, choisit de la soigner et l’aborde avec calme. Le geste passe par leurs mains. Adjo accepte, découvre la chaleur puis laisse échapper un petit rire de soulagement. Ndèye et Tano observent en retrait. La réponse de Ndèye évoque sa mère ; son regard se baisse / se détourne. Garder les textes, identités, âges et conséquences actuels.

## Sources réelles à conserver

- Sika jouable : `assets/personnages/alma_adulte/soin/alma_adulte.glb`, dérivé du corps adulte `assets/personnages/alma_adulte/alma_adulte.glb` ; taille de jeu 1,68 m. Le nom interne de l’asset ne change pas le nom narratif Sika à ce chapitre.
- Adjo : modèle Ahou existant `assets/personnages/ahou/ahou.glb`, rôle `vieille_remedes`, taille de jeu **1,54 m** ; tenue `assets/personnages/variantes/vieille_remedes.jpg`. La taille du rôle diffère de celle d’Ahou. Préserver ce raccord.
- Jeu actuel : `data/recit/interpretation_3d.json`, prises `kossa_adjo_ecoute` et `kossa_soin_adjo`.
- Paumes mesurées : `data/personnages/mains.json`, entrées `alma_adulte` et `vieille_remedes` ; liaisons des contacts dans la prise. Les décalages sont exprimés dans le monde du jeu : les lire avec le vrai plateau, pas dans une scène Blender réorientée.
- Plateau : `source_region`, Adjo `[111.6, 80.2]`, Sika au contact `[111.6, 79.7]`. La hauteur vient du terrain. Les trajectoires et le temps de l’approche s’adaptent à l’arrivée réelle.

Conserver noms d’os Mixamo, hiérarchie, matrices de repos, unités, axes et poids de peau des sources. Les mains utilisent notamment `Left/RightArm`, `ForeArm`, `Hand`, `HandIndex1` et les vraies phalanges. Fournir les changements de maillage ou de rig séparément pour recalibrage ; garder une livraison d’animations intégrable sur les corps actuels.

## Lot A — marche calme et écoute de Sika

Produire une marche en boucle et en place, utilisable autour de 0,7–1,1 m/s moyens. Le code borne actuellement le pic à environ 1,6 m/s. Sika doit poser le talon, transférer son poids puis dérouler l’avant du pied ; légère flexion du genou, bassin stable, épaules détendues, bras peu balancés. Préparer l’arrêt par un raccourcissement du dernier pas. La longueur de foulée doit correspondre au déplacement mesuré à 1,68 m de taille.

Fournir aussi une écoute de 3 à 4 secondes bouclable : équilibre réparti entre les pieds, respiration discrète, poitrine détendue et mains souples. Le regard de Godot reste dirigé vers Adjo. L’idle actuel arque trop le dos et donne parfois une pose de mannequin ; la nouvelle intention doit être celle d’une soigneuse attentive.

Livrer un tableau de vitesse naturelle en mètres par seconde de clip, la durée de boucle et les instants pied gauche / pied droit au sol. Le code pourra ajuster la cadence sans accélérer artificiellement les gestes des bras.

## Lot B — véritables pas de rotation

Fournir des pivots en place gauche / droite à 90°, puis une solution à 180° si elle reste naturelle. Cible indicative : 0,65–0,95 s pour 90°, 1,05–1,35 s pour 180°, ajustable à l’intégration. Le déplacement global reste piloté par Godot ; indiquer précisément comment extraire / neutraliser la rotation de racine pour éviter de la jouer deux fois.

Le pied porteur doit rester identifiable. L’autre pied se dégage et se repose vers la nouvelle direction ; le bassin suit le transfert de poids, puis les épaules et le regard rejoignent Adjo. Préserver les longueurs d’os. Critères au rendu Godot : pénétration visible du sol ≤ 3 mm, glissement du pied porteur ≤ 15 mm pendant l’appui, aucune rotation des deux pieds collés au sol comme un socle.

Tester les trois arrivées utilisées par la QA : Sika `[109.8,78.8]`, `[113.2,79.8]`, `[110.8,81.4]`. La chronologie du soin ne doit pas dépendre d’une durée de marche unique. Utiliser les marqueurs sémantiques « arrivée », « orientation acquise », « mains tendues », « premier contact », « soulagement », « mains retirées ».

## Lot C — Adjo reçoit le soin et rit doucement

Préparer les mains sans hausser brusquement les épaules : elles s’offrent, les doigts se détendent, puis le poids du buste se relâche. Conserver la possibilité d’un maintien IK au contact. La tête et le thorax doivent pouvoir réagir sans faire décrocher les mains.

Le rire est bref, retenu et lié au soulagement : petite expiration visible, ouverture légère de la bouche si le rig existant le permet, menton qui remonte de quelques degrés puis revient, épaules qui se délient. Terminer sur un sourire calme et une posture naturelle. Fournir la liste des éventuelles possibilités faciales sans imposer un remplacement du système d’expression existant. Aucun audio requis pour cette livraison.

Pendant le maintien, les contacts de vraies peaux doivent rester à 1–8 mm, sans traversée de paume, pouce, phalanges ou avant-bras dans les deux sens. Le résultat doit rester lisible lorsque la lueur est désactivée. Les vérifications existantes sont `test_kossa_adjo_contact.gd` ; elles mesurent la peau skinnée, pas seulement la distance entre deux os.

## Livraison et validation

Dossier proposé : `art/animation/sika_adjo/`, avec fichier Blender éditable, clips GLB séparés, manifeste des sources et réglages d’export, marqueurs, vitesse naturelle, os animés et consignes de retargetage. Conserver les sources actuelles disponibles pour comparaison. Une prévisualisation studio seule ne valide pas le lot.

Comparer dans le vrai Godot depuis les trois arrivées ci-dessus, avec les personnages et le panneau réels, aux formats 1170×540 et 960×540. Fournir une vidéo comparative silencieuse et les instants critiques : appui du pivot, dernier pas, premier contact, rire, retrait et retour en garde / repos. Tests en profil QA isolé, audio Dummy, captures minimisées dès la création, sans changement du volume système. Livraison sur branche distincte, sans fusion automatique.
