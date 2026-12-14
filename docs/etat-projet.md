# État du projet

_Mis à jour le 2026-12-14._

## Appuis du combat (14 décembre, même branche, PR #219)

Approche humaine avant l’horloge offensive, dernier pas limité à 24 cm adultes [D]. Les pieds
alternent selon la distance réelle, le pied porteur reste fixé en coordonnées monde et le
bassin fléchit pour garder une portée anatomique. La poussée garde le pied arrière au sol ;
le pied avant se pose avant l’impact. Retrait à vitesse bornée en garde, fin attendue avant
le tour suivant. Les marqueurs et fenêtres du coup restent inchangés ; l’action dure plus
longtemps pour laisser marcher le corps. Sol de combat plan, bêtes et sauts conservés.
Régressions sur les pieds réellement calculés (enfant 60 i/s, adulte 30 i/s, avant/arrière),
le contact et le recul d’annonce. Sauts/chutes libèrent les jambes ; les coups reçus
restent à la position actuelle. Durées Regard/Esprit partagées entre prévision et effet,
corrigeant les décalages de 0,2 s révélés par les captures. Captures recalées sur l’annonce après l’approche, avec
contrôle de leur proximité au contact réel. Tests headless/audio Dummy, rendu Xvfb en CI.
Les 225 fiches passent le contrôle silencieux, y compris le recalage des vues au contact.
Détail et résultats complets : PR #219, `docs/tech/appuis_combat.md` ; coût S21 non mesuré.

## Lance à deux mains (14 décembre, branche codex/lance-kame-deux-mains)

Estoc et balayage de la lance : main avant liée au vrai axe du manche, préparation,
poussée/coupe et retour en garde propres. Les prises sont cuites sur Kamé enfant et adulte,
sans IK par image. Le retour remplace l’esquive accroupie et se préchauffe avant l’horloge.
Les variantes à deux mains libèrent la main du bouclier ; les attaques d’autres armes et les
marqueurs sont conservés. Appuis moins hauts [D], portée ajustée à la lance ; aucun nouveau
modèle ni texture. Tests sur les deux mains pendant tout le clip et sur la direction réelle
dans l’arène. Validation silencieuse, captures sous Xvfb en CI ; pas de fusion ni téléphone.
Reprise sur main `92502f15` ; films CI de l’estoc et du balayage, Kamé adulte et enfant.
Le lanceur crée le dossier du rapport JUnit sur une
copie neuve ; régression sans écran ni moteur. Détail : `docs/tech/qualite_animations_3d.md`.

## Icône de l'appli (14 décembre)

Choix de Kevin : « couronne sur tabouret royal » (proposition Codex n°2 sur dix). Posée sur les deux appareils 3D et 2D : icône classique 192 px, icône adaptative Android (avant-plan + fond, la couronne reste dans la zone sûre du masque rond), icône du projet. Maître 1 024 px dans `docs/design/icone/`, fabrication par `tools/assets/icone_android.py`. **À vérifier sur téléphone** (rendu du masque du lanceur Samsung) ; l'export n'a pas pu être lancé ici (pas de Godot).

## Poids de l'APK 3D (14 décembre)

L'APK 3D était passé de 186 Mo (10/12) à 552 Mo. Mesuré en exportant le paquet : textures 3D
compressées ≈ 327 Mo, cartes de lumière 124 Mo (très compressibles : ≈ 14 Mo une fois l'APK
zippé), modèles 3D 71 Mo, **images 2D et tableaux 122 Mo**, sons 21 Mo. Ces 122 Mo venaient
de `assets/deux_d` (88 Mo, jamais lus par la 3D : la 2D a son appli) et des tableaux de
`cinematiques` et portraits, stockés « sans perte » (× 5 à 7 leur source WebP). Corrigé, sans
perte visible : `deux_d` exclu du préset Android (`check_budget.py` le garde), tableaux et
portraits en WebP qualité 0,95 (PSNR ≥ 45 dB contre la source). **Paquet : 672 → 538 Mo
(≈ − 110 Mo d'APK).** `tools/pck_report.py <apk>` (et la CI) détaille le poids par famille.
Pistes restantes, qui touchent au rendu (à choisir par Kevin) : normales et rugosités 1 024 → 512
sur les accessoires (≈ − 35 Mo), ciels 2 048 → 1 024 (≈ − 29 Mo), personnages secondaires
2 048 → 1 024 (≈ − 30 Mo).

**Fluidité du combat sur S21** : `tools/profile_device.sh --combat essai_gardes` joue la rencontre
(IA, vitesse normale) et mesure dès la première image (`frame_ms_max`, `frames_lentes`) : à lancer
sur le S21 pour voir la cuisson des gestes (PR 214). Pas de téléphone dans cet environnement :
mesure non faite.
