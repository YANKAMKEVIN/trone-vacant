# Essai d'identité v1 — hors version jouée

16 décembre 2026, outil **imagegen intégré**, sans API/CLI ni crédit Higgsfield utilisé.
Fichier : `identite-v1.png`. Prompt exact : `prompt-identite-v1.txt`. Provenance des références
et leurs SHA dans `../brief.md` ; style complémentaire : capture native 2D du Fourneau
`007_combat.png`, run `49878325218`, source `fc766783`.

Première lecture : silhouette massive, épaules et avant-bras lourds, petites jambes et
masque métallique reconnaissables ; fer martelé, rivets bronze et lumière turquoise.
Personnage entier, orienté vers la droite, pas de décor ni d'arme inventée. Le dessin
s'appuie plus fortement sur les gravures et veines du portrait que sur leur faible relief
dans le GLB : cette différence doit rester visible dans la comparaison de production.

PNG RGBA 1107 × 1421, 1 538 172 octets ; vraie transparence. Les très faibles valeurs alpha
aux bords doivent être contrôlées sur clair/sombre avant une intégration. Alpha conservé,
aucun détourage de fortune effectué. Ce dessin n'est ni une planche de marche ni six poses
de combat. Droits de la nouvelle sortie à documenter avant entrée dans `assets/`.

La référence debout sert à stabiliser l'identité avant une série. Aucun raccord du boss ni
remplacement de la silhouette annoncé comme livré à ce stade.

## Série de mouvement — première lecture

| PNG | Statut | Observation |
|---|---|---|
| `identite-v1.png` | Candidat de garde | Masse et matières lisibles ; comparaison avec le GLB conservée |
| `elan-v1.png` | Candidat de préparation | Poing du bras proche ramené en arrière, cible à droite |
| `contact-bras-inverse-v1.png` | **Rejeté** | Frappe avec l'autre bras, continuité rompue avec la préparation |
| `contact-v2.png` | Candidat de contact | Même bras proche traverse le torse vers la droite ; poing entier mais marge droite faible |
| `recuperation-v1.png` | Candidat de réarmement | Même bras replié, pieds visuellement conservés par rapport au contact |
| `parade-v1.png` | Candidat de protection | Avant-bras en barrière, tête et yeux visibles au-dessus |

Outil intégré pour toutes les sorties. Chaque prompt est sauvegardé sous
`prompt-<nom>.txt`, y compris l'essai rejeté. Les références du contact corrigé et du
réarmement sont les PNG précédents de cette série. Les fichiers sources générés restent
également dans le dossier `generated_images` du poste ; les copies de travail sont ici.

Le contact et la récupération conservent les appuis à la première lecture ; la garde et
l'élan n'ont pas encore reçu d'alignement mesuré sur une toile commune. Aucun film ni atlas
de cette série n'a été validé. Pas encore de coup reçu, de victoire, de charge/décharge
électrique ou de genou au sol. Ces six fichiers ne remplacent pas les six gestes moteur.

Conditions de source consultées le 16 décembre 2026 :
[OpenAI, Europe Terms of Use, Content](https://openai.com/policies/eu-terms-of-use/).
Le texte attribue les sorties à l'utilisateur dans les limites légales, tout en rappelant
les droits nécessaires sur les entrées et l'absence d'unicité garantie. Cette vérification
ne constitue ni une promesse d'exclusivité ni la validation artistique de ces candidats.
Avant intégration commerciale : renseigner le registre du projet pour la chaîne réelle
de références et les sorties retenues. Aucun fichier de cette série n'entre dans `assets/`.
