# Revue de la livraison Blender — 16 décembre 2026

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

- Lire les trois clips originaux dans une bibliothèque dédiée, conserver les pistes de Blender.
- Préparer la distance avant la frappe, laisser la racine fixe et ne pas superposer les appuis
  procéduraux ou le souffle de repos au geste original.
- Attendre la récupération réelle avant le retrait ; une chute garde sa priorité.
- Dériver la garde du début du clip pour éviter un raccord vers une autre position de main.
- Tester aussi les replis : adulte, autre technique, autre arme, cible basse et défense existante.
- Toute reprise artistique ultérieure doit conserver les temps de contact ou livrer un nouveau
  manifeste explicitement coordonné avec les fenêtres du combat.
