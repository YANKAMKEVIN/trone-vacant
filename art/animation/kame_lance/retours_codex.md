# Revue de la livraison Blender — 16 décembre 2026

## Approche armée dans le jeu — lot Codex du 16 décembre

Source de combat `255df74f`, depuis main `9fc7ec4c`. Preuve :
[run 49919621806](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/49919621806),
artefact `lance-blender-kame` (21 PNG, manifeste et `comparatif.mp4`). Film 28,5 s,
1170×540 à cadence fixe 30 images/s, sans piste audio ; écran virtuel Xvfb/Dummy distant.
Ce n'est pas une mesure de performance sur téléphone.

![Trois techniques : avance, frappe et retrait](approche_garde_native.jpg)

Les 21 vues ont été relues : deux pendant l'avance, trois autour du contact, deux au
retrait pour Frapper, Percée et Balayage. Film échantillonné sur toute sa durée (0–27 s,
toutes les trois secondes), puis avance 0,50–1,75 s à 4 images/s et retrait 6–7,50 s à 2.
La course d'exploration, bras libre et lance oscillante, est remplacée par une garde
propre à chaque technique. Le recul reste face à l'adversaire et rejoint le départ.

Le premier prototype `aab88a10` gardait la lance, mais ses petits pas rapides n'étaient
pas retenus artistiquement (film 21,4 s, run `49916725060`). Les pas ont été allongés et
la cadence plafonnée : mesure réelle 12,86 → 4,50 appuis/s sur trois transitions.
Sur la seconde capture, les appuis se lisent mieux et le raccord avec la frappe est conservé.
Le temps de déplacement est plus long ; le marqueur offensif commence toujours après l'approche.

Le haut du corps reste très fixe pendant ces pas : prochaine passe artistique souhaitable,
avec transfert de poids et respiration construits autour d'une vraie prise à deux mains.
Les clés Blender des attaques, leurs contacts et leur récupération ne sont pas modifiés.
Le poignet, les doigts et le pagne conservent les limites documentées ci-dessous ; les vues
larges avec effets ne suffisent pas à les déclarer corrigés. Ce lot corrige l'approche du
pilote Kamé enfant face au garde, sans certifier tout le catalogue ni une qualité finale 16/20.

## Historique de la livraison et de l'intégration

Source : branche `claude/kame-lance-animations`, `7684c160` (reprise sur Codex sans fusion
vers main). Vidéo de 32,95 s, trois vues, 60 images/s, sans piste audio. Échantillons relus :
ensemble du film puis fenêtres estoc 1,20–2,70 s, Percée 12,60–14,10 s et Balayage 24,35–25,75 s.
Ce contrôle de rendu ne constitue pas une validation finale de fluidité au jeu.

## État technique

Les trois clips se reciblent sans appliquer la recette procédurale des bras. Marqueurs :
0,60 s, 0,60 s, 0,67 s ; durées : 1,55 s, 1,55 s, 1,40 s. L'intégration pilote conserve
la prise proposée, dans le creux des doigts, uniquement pour ces gestes et leur garde dérivée.
Les autres porteurs ne reçoivent pas cette prise. Les cibles basses et Kamé adulte gardent
leurs gestes existants : les clips livrés sont des frappes au torse d'un humain enfant/adulte.

Comparaison complémentaire des fichiers : 13 904 sommets dans les deux GLB. Toutes les
positions ont une correspondance à 0,1 mm ; écart maximal des influences d'os ~0,00010,
écart maximal des matrices inverses de liaison ~0,000034. Pas d'indice d'une réaffectation
massive des poids lors de cet export. Les déformations visibles doivent donc être examinées
sur le modèle source et dans les poses, plutôt qu'attribuées sans preuve à un export cassé.

## Points artistiques à reprendre

| Priorité | Observation | Travail demandé / critère de sortie |
|---|---|---|
| Haute | Bas du vêtement anguleux et très ouvert près des cuisses, particulièrement dans la fente de Percée vers 13,10 s | Examiner pondération et articulation des panneaux du vêtement sur le modèle source. Corriger la déformation avant d'accentuer encore la fente ; pas de triangles qui semblent rigides au-dessus des cuisses |
| Haute | Les deux estocs gardent une silhouette de bras et de buste assez proche | Comparer les poses de préparation et de contact côte à côte : estoc court et précis, Percée réellement engagée par le bassin, sans seulement creuser les genoux |
| Moyenne | Le fond gris et la lumière uniforme ne permettent pas de juger l'intégration artistique dans Ekondo | Garder cette vue technique, mais la compléter par le film natif dans la cour. Ne pas corriger le geste uniquement pour embellir un rendu de studio |
| Moyenne | Mains et doigts peu lisibles dans les vues larges | Ajouter une vue rapprochée de la prise pendant préparation, contact et extraction ; vérifier également le glissement intentionnel de la main avant |
| À vérifier en mouvement | Accélération, freinage et retour en garde | Revoir une attaque à vitesse réelle, puis au ralenti, sans effets ni caméra mobile ; elle doit exprimer le poids sans casser les appuis |

Le modèle de base et ses matériaux restent ceux du jeu. La bonne compatibilité du squelette
ne remplace ni une correction de peau ni une passe d'animation artistique. Ces trois gestes
sont un pilote d'intégration, pas une preuve que le catalogue entier atteint 16/20.

## Intégration Codex

### Revue native dans la cour (16 décembre)

Run `49837327608`, code `2f012d7b` : le film réparé montre bien les trois gestes et leurs
retours, avec les modèles et les effets Godot. Neuf PNG relus et revue échantillonnée du film
muet (23,97 s) : vue d'ensemble à 0,25 i/s et fenêtres à 2 i/s autour des trois contacts.
Le carton noir du premier banc est supprimé ; cette preuve remplace les films presque noirs.

La lecture artistique reste limitée : Kamé est petit dans le cadre, vu près de l'axe de la
lance pour les estocs ; les étoiles blanches et le flash de cible masquent une partie du
contact. Conserver cette vue de jeu mais lui joindre un profil/ trois quarts plus proche,
sans effets, avant de juger les doigts, le poids et la fluidité fine. Ne pas déformer le geste
pour compenser un angle de caméra peu démonstratif. La brume de la cour et les zones très
claires du lointain sont des sujets de décor/éclairage séparés de l'animation livrée.

Ces images valident l'exploitabilité du banc et l'intégration pilote, pas la qualité finale
de Kamé. La reprise de l'estoc dans Blender reste la priorité artistique convenue avec Kevin.

- Lire les trois clips originaux dans une bibliothèque dédiée, conserver les pistes de Blender.
- Préparer la distance avant la frappe, laisser la racine fixe et ne pas superposer les appuis
  procéduraux ou le souffle de repos au geste original.
- Attendre la récupération réelle avant le retrait ; une chute garde sa priorité.
- Dériver la garde du début du clip pour éviter un raccord vers une autre position de main.
- Tester aussi les replis : adulte, autre technique, autre arme, cible basse et défense existante.
- Toute reprise artistique ultérieure doit conserver les temps de contact ou livrer un nouveau
  manifeste explicitement coordonné avec les fenêtres du combat.

## Nouvelle livraison `28a6e284` — revue et intégration du 16 décembre

Estoc repris par Claude (`02fc9e69`, README `30f754b1`, preuve native `28a6e284`). Le squelette,
les parents et repos restent compatibles ; les clés de Percée et Balayage sont numériquement
identiques à celles du GLB précédent (écart maximal 0). Le comparateur structurel ne compare
pas les attributs du maillage ni les poids : son libellé est précisé pour ne pas affirmer une
identité de maillage qu'il ne vérifie pas.

Revue effectuée : sept poses × trois angles, quatre planches de gros plans (mains D/G,
pieds, pagne), aperçu du comparatif à 0,25 i/s et contact ralenti 7–8,3 s à 3 i/s ; fenêtre
native fournie 3–4,2 s à 3 i/s. Les deux MP4 sont sans audio (24,13 et 23,03 s). La preuve
Godot fournie appartient à la branche d'essai de Claude, pas à l'intégration Codex.

Allonge et pas avant plus lisibles, reprise de garde présente. Limites visibles : flexion
marquée du poignet droit, doigts sculptés peu mobiles, panneaux anguleux du pagne. Les mains
et les coudes restent une cible artistique ; aucune validation « parfait » n'est donnée.
Les corrections de poids ne sont présentes que dans le GLB livré ; le jeu en extrait les
animations et conserve les maillages de base, donc elles ne corrigent pas son pagne.

Intégration : prise `poing` uniquement pour Frapper ; `creux` pour les deux autres gestes.
Le point de placement est désormais la **pointe** au contact, conformément au manifeste :
1,8112 / 1,6658 / 1,3223 m. Les anciennes valeurs des deux gestes inchangés plaçaient le
milieu du fer, 0,1256 m plus près. Marqueurs 0,60 / 0,60 / 0,67 s conservés.

Tests sur le vrai équipement : deux mains sur le manche, changements de prise et garde,
parade qui restaure sa prise, pointe à portée du torse, racine fixe et récupération entière :
12 tests / 652 assertions réussis. Nouveau film natif de cette intégration encore requis.
