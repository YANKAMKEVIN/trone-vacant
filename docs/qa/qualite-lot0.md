# Qualité 16/20 — lot 0 : référence et inventaire

État du 16 décembre 2026. Lot lancé à la demande de Kevin, sur la branche Codex, sans fusion.
Canon conservé : douze ans au prologue, dix-neuf après l'ellipse. Aucun test sur téléphone.

## Preuves de progression

Quatre parcours exécutés localement en headless et audio Dummy, code jeu `43eac81c`
(main `d88bddcc` intégré). Les bots vérifient leurs drapeaux et relisent la sauvegarde.

| Version | Parcours | Résultat | Durée réelle du contrôle |
|---|---|---|---:|
| 2D | prologue | réussi | 7,84 s |
| 2D | chapitre 1 | réussi | 11,53 s |
| 3D | prologue | réussi | 8,48 s |
| 3D | chapitre 1 | réussi | 16,11 s |

Ces temps sont ceux d'une exécution accélérée, pas la durée d'une partie humaine. Aucun
échec de script. Rapports : `build/audit_reference/controle/<version>/<parcours>/audit.json`.
Chaque rapport indique explicitement : aucune image, aucune revue visuelle, aucun essai
humain et aucun son écouté. Une réussite de bot ne donne pas une note artistique.

## Revue native à produire

`tools/qa/reference_audit.py` : mode `--controle` local exclusivement headless ; mode natif
refusé sans Xvfb. Captures à chaque lieu, dialogue et phase de combat, journal, manifeste
avec version, progression et erreurs. La limite d'images ou un code de sortie zéro ne
remplacent pas le marqueur de réussite du bot. Les anciennes images sont retirées avant
un nouvel essai. À l'expiration du délai, seul le groupe du processus de cet audit est fermé.
Sept tests Python sans vrai moteur couvrent ces garde-fous.

Le déclenchement CI `audit_qualite=true` lance uniquement les quatre références natives,
deux à la fois, sans audio. Les PR et la CI ordinaire gardent leurs contrôles habituels.
La capture 3D peut arrêter le bot sur chaque réplique pour la relire, comme le banc 2D.

## Inventaire de départ et priorités

| ID | Version | Constat | Preuve / état | Priorité et responsable |
|---|---|---|---|---|
| Q0-01 | les deux | Progression prologue et ch1 | quatre contrôles réussis ; visuel à relire | pas de correctif préventif |
| Q0-02 | les deux | Souvenirs du gué à huit ans | corrigés en 12 ans FR/EN, `854b7676`, 15 tests / 249 assertions | résolu |
| Q0-03 | les deux | Menu massif, icône de lame pour la lance | repris dans cette branche ; 65 tests / 828 assertions, rendu natif relu | résolu dans le lot UI |
| Q0-04 | 2D | Rapport QA disant les ch12–14 absents | ajout documenté dans l'état du projet, routes et cartes présentes | corriger le statut périmé, Codex |
| Q0-05 | 2D | Figures masquées sans peinture | `figures.json` : Ebongué, Ngono, Issa, fille de la sage-femme | production artistique ; masquage ≠ réalisation |
| Q0-06 | 3D | Lieux neutres, cadrages et nuits signalés | rapport `qa-3d.md`, correctifs récents sur dix intérieurs | requalifier par captures ; ne pas compter comme tous corrigés |
| Q0-07 | les deux | Variété insuffisante des gestes | profils partagés ; trois clips Blender livrés sur une branche distincte | intégration pilote Kamé enfant, Codex |
| Q0-08 | les deux | Reconnaissance d'Alma, rôle du testament et retours des choix | scènes charnières lues, campagne non relue entièrement | propositions narratives, Kevin/Codex |

## Première passe native et correction du banc

Run `49821412412`, code `109c0a8f` : chapitre 1 2D réussi (79 captures, 233,64 s réelles) ;
prologue 2D non validé (56 captures, 244,65 s, délai du bot dépassé dans la forêt, 24 reprises).
Ce dernier résultat reste conservé, il n'est pas présenté comme une réussite.

Cause isolée dans le protocole : pendant la pause destinée à lire un dialogue, le bot seul
était arrêté ; les patrouilles continuaient d'avancer. Le parcours furtif, calibré sur une
horloge continue, repartait donc avec un décalage. Le banc fige désormais la simulation
pendant cette lecture, garde le calque UI actif puis restaure les deux modes. La référence
native utilise la même horloge fixe 60 Hz, vitesse ×1, que le contrôle de progression.
Régression : un compteur physique reste inchangé pendant la lecture dans les deux bancs,
puis le monde et l'UI reprennent leur mode initial (1 test / 8 assertions). Sept tests Python
vérifient également le lanceur. Cela corrige un biais du banc, sans changer les patrouilles
du jeu ; la robustesse d'une partie humaine reste une vérification distincte.

Premières images relues : prologue `p00`, `p08`, `p12`, `p13` (appartements, couloir,
assassinat, combat et séparation), fin du chapitre 1 `p19`. Les autres planches sont à relire.
Les écrans de transition ne sont pas classés comme décors cassés.

| ID | Version | Observation native | Qualification |
|---|---|---|---|
| Q0-09 | 2D | Prologue bloqué pour le bot de capture après les pauses de lecture | biais du banc corrigé et testé ; nouvelle passe requise, pas de blocage humain affirmé |
| Q0-10 | 2D | `053_dlg_045_fatou.png` : changement brusque de format, grand buste → portrait encadré, au milieu de la séparation | cohérence de mise en scène à revoir ; pas un échec technique |
| Q0-11 | 2D | `052_dlg_044_soldat_lance.png` : portrait fixe peu expressif pour la colère annoncée | besoin artistique, distinct d'un défaut de plaque de nom |

Revue complémentaire du même run : 3D prologue `p00`, `p08` ; 3D chapitre 1 `p00`, `p12` ;
2D chapitre 1 `p08`, `p16`. Prologue 3D terminé (56 images, 618,68 s), chapitre 1 3D incomplet
(63 images, délai réel de 900 s). Nouvelle passe `49832057463` avec pause du monde corrigée
et plafond de 1 500 s ; son résultat reste à vérifier.

| ID | Version | Observation native | Qualification |
|---|---|---|---|
| Q0-12 | 3D | Premiers plans du prologue et du chapitre 1 centrés sur le sol, puis gros plans parfois très serrés | à requalifier après correction de la pause : la caméra de scène doit finir son mouvement avant capture |
| Q0-13 | les deux | `2d-chapitre1/067_lieu_foret_brumes.png` : consigne de torche sur une ligne, coupée à droite | bandeau partagé corrigé : retour à la ligne, marges et lecture ; 2 tests / 52 assertions ; nouvelle preuve native requise |
| Q0-14 | 3D | `3d-chapitre1/048_combat.png` : hautes herbes au premier plan sur les jambes | gêne de cadrage à travailler ; personnages et signal de défense restent visibles sur cet échantillon |

Le banc a ensuite été affiné : pendant la pause du monde, `MiseEnScene` et `CameraScene`
peuvent finir leur raccord. Leurs modes de traitement sont restaurés après capture. Le test
étendu vérifie à la fois caméra 2D/3D active, patrouille figée et restauration (1 test / 16
assertions). La passe `49832057463` précède cet affinement ; ne pas lui attribuer cette validation.

Le film Blender du run `49826444042` était presque noir malgré ses contrôles techniques.
Il est rejeté comme preuve artistique. Cause : carton de chapitre figé dans son calque
séparé ; banc corrigé et seuil de rejet d'image presque noire ajouté (1 test Godot / 10
assertions, 2 tests Python). Cela ne corrige ni le vêtement ni la chorégraphie des clips.

Passe récit appliquée : notifications du gué après la conversation, phrases de blessure et
de deuil compatibles avec tous les compagnons FR/EN ; 18 tests / 287 assertions. Les autres
réécritures du document pilote restent proposées, non appliquées.


## Revue du 16 décembre — résultats intermédiaires vérifiés

- Suite locale sur la première reprise : 2 185 tests / 150 743 assertions réussis.
  Les corrections ultérieures du cadre de focus, de hauteur et des outils ont leurs tests
  ciblés ; une nouvelle suite complète du code `f0b703cf` est lancée, sans cumul de résultats
  présenté comme une validation de cette dernière version.
- Run `49832057463`, source `a1b5f2e` : 2D prologue réussi (60 images, 296,39 s),
  chapitre 1 réussi (81 images, 478,28 s). Les 141 images ont été parcourues sur 12 planches
  d'ensemble ; les répliques centrales et les défauts ont aussi été examinés en plus grand.
  Cela couvre les images produites, pas chaque réplique du jeu ni une partie humaine.
- 3D prologue du même run : 14 images puis délai de 1 500 s ; dernier dialogue capturé :
  Mariam dans la grande cour. Aucun succès de parcours natif n'est revendiqué. La version
  courante du protocole termine le prologue en headless (132,39 s de jeu). Un nouveau rendu
  ponctuel conserve l'horloge fixe et évite de dessiner chaque image de simulation sur le GPU
  logiciel ; lectures de viewport sérialisées et journal continu. Nouvelle preuve requise.
- Film lance `49837327608`, source `2f012d7b` : 23,97 s, 1 170 × 540, 30 i/s, **aucun audio**.
  Artifact `17018278236`, SHA-256
  `ea1279d3ac5f9eb87356498be383c5eb790ebcdcfdf0482594364eade37a71c5`.
  Les neuf PNG sont lisibles ; revue d'ensemble du film à 0,25 i/s et fenêtres à 2 i/s autour
  des trois contacts (3–4,2 s ; 10,8–12 s ; 19–20,2 s). Les gestes et leurs retours restent
  visibles dans la cour. Le cadrage large et les effets ne permettent pas de valider les
  doigts ni de conclure à une qualité artistique finale ; la reprise Blender reste nécessaire.
- Comparatif 2D du même run : 17 PNG relus (avant/après, riposte, parade, vitesse double,
  menus FR/EN). Ancien cadre de focus encore présent pendant les attaques : correctif de
  cycle de vie `7245f418`, 15 tests / 52 assertions, à confirmer sur le nouveau film.
- Les premiers bancs de bandeaux ont été rejetés : clé traduite sur hôte anglais, puis hauteur
  de panneau initiale de 5 139 px. Ces refus sont conservés comme échecs. Lecture brute des
  cas, garde-fous du lanceur et recomposition donnent 183 px dans une vue 1 170 × 540 ;
  régression 3 tests / 64 assertions. Les quatre images finales doivent encore être relues.

Les images de dialogue couvertes par un rideau d'encre dans la deuxième passe ne valent pas
preuve de texte absent du jeu. Le banc laissait le rideau figé pendant la pause ; la vraie
ouverture et la disparition du calque sont maintenant testées, y compris le nœud libéré
(2 tests / 20 assertions). Les images touchées doivent être remplacées dans la référence.

## Revue finale des bandeaux et du focus

Run `49842280619`, code `f0b703cf`, artifact `17021380797` ; SHA-256
`087506faa297f09c71a04e342fafda2588640617c0149317bad3570b741629d6`.
Quatre images relues : consigne FR, consigne EN, consigne FR en largeur 960 et objectif étroit.
Texte complet, retour à la ligne, panneau dans l'écran. `apres_impact.png` ne montre plus
le cadre fantôme ; `menu_manette.png` garde le cadre de navigation, `menu_anglais.png` après
reprise tactile le masque. Q0-13 et le cadre de focus fantôme sont corrigés et confirmés
sur le rendu natif. Le film de référence 2D et ses contrôles passent ; aucune fenêtre locale.

## Suite complète et nouvelle référence 2D

Code jeu `f0b703cf`, suite locale headless/Dummy terminée avec sortie 0 : **2 192 tests,
150 830 assertions, 321 scripts**, 1 336,147 s. Rapport
`build/junit_qualite_complete_f0b703cf.xml`. Les 4 avertissements, 14 usages dépréciés,
147 orphelins et 30 ressources encore utilisées à la fermeture restent consignés ; ils ne
sont pas transformés en validation de mémoire propre.

Run `49841971296`, même code jeu : nouvelle référence 2D prologue réussie (60 PNG,
452,53 s), chapitre 1 réussi (81 PNG, 483,34 s). Les **141 images** ont été relues sur les
12 planches d'ensemble, avec examen en grand des points ambigus. Les dialogues après
combat sont désormais visibles lorsque le rideau doit avoir disparu ; une image prise
pendant une transition d'entrée reste une transition, pas une preuve de texte manquant.

| Artifact | SHA-256 |
|---|---|
| `17020099329`, prologue 2D | `3cc2dec1c0dc2cc8757b82ed0130da5c2bdfd9055cfc430d50797d5e203872d6` |
| `17023250336`, chapitre 1 2D | `0f34b3e0b8a911f8ea1c473b28e470f65253d2418a28253ac57b8008f1f07737` |

Les deux parcours 3D de ce run sont encore en cours au moment de ce point de situation.
Aucun succès natif 3D supplémentaire n'est revendiqué ici.

## Règles de qualification

- Un défaut corrigé doit être identifié par sa preuve et ne reste pas « à corriger » dans
  le résumé courant ; les anciens rapports gardent leur historique daté.
- Une absence d'asset et un problème de placement de l'asset sont deux tâches différentes.
- Un point signalé dans une ancienne capture reste « à revérifier » jusqu'à sa nouvelle revue.
- La note de qualité reste non attribuée avant essai humain. La couverture automatisée,
  les données conformes et un rendu réussi sont des preuves complémentaires.

## Suite du lot

Relire les quatre parcours natifs ; noter scène, capture, gravité et correction proposée.
Prioriser commandes ou attaquants cachés, texte essentiel coupé, silhouettes provisoires et
raccords de scène. Échantillonner ensuite gué, Fourneau et palais. Préparer en parallèle les
propositions de séparation, reconnaissance et dénouement sans changer silencieusement le canon.

## Lancer les échantillons suivants

La CI manuelle conserve `audit_lot=debut` par défaut. Avec `audit_qualite=true`, choisir
`gue` (chapitre 11), `fourneau` (chapitre 7 complet, même parcours dans les deux versions),
ou `palais` (prix fort, couronnement, exil). Les groupes de concurrence distinguent les lots ;
un nouveau lot ne remplace donc pas un autre lot encore actif. Deux rendus simultanés au plus.

Le banc refuse toujours un lancement natif sans Xvfb et conserve Dummy. Les huit tests Python
vérifient notamment l'existence des parcours dans les deux dimensions et la conservation des
arguments de départ. Le chapitre 7 complet ne doit pas être présenté comme la branche précise
« Fourneau éteint » : cette dernière n'a pas encore de parcours 2D dédié. Une capture partielle,
un délai dépassé ou une absence de marqueur de succès restent des échecs du parcours.

### Contrôles de progression du banc étendu

Dix passages locaux headless/Dummy réussis via le nouveau lanceur, sans erreur de script,
sans dépassement et sans image revendiquée. Runtime inchangé depuis `f0b703cf` ; sources des
rapports `7cc93a12` puis `136a7b62` (documentation seule entre les deux).

| Parcours | 2D, secondes réelles | 3D, secondes réelles |
|---|---:|---:|
| Gué, chapitre 11 | 15,94 | 42,95 |
| Chapitre 7 complet, dont Fourneau | 21,88 | 79,84 |
| Palais, prix fort | 8,46 | 18,57 |
| Palais, couronnement | 7,73 | 17,17 |
| Palais, exil | 8,07 | 15,44 |

Ces contrôles valident progression et raccord des arguments ; ils ne valent ni captures
relues de ces séquences, ni essai humain, ni appréciation sonore.

## Audit 3D `49841971296` — résultat incomplet et cadrage confirmé

Les deux audits `f0b703cf` dépassent 1 500 s, sans erreur de script ni marqueur de succès :
24 PNG au prologue, 37 au ch1. Les 61 PNG ont été parcourus sur six planches d'ensemble.
Les journaux continus montrent un bot actif, monde non pausé entre les lectures, progressant
jusqu'au couloir des servantes (40 s de compteur) et à la forêt après l'école (plus de 80 s).
Le moteur annonce Vulkan Forward Mobile sur llvmpipe, niveau haut. Il s'agit d'une progression
native trop lente pour le budget, pas d'un succès ni d'une preuve de blocage humain.

| Artifact | SHA-256 |
|---|---|
| `17024176181`, 3D prologue | `5c887c951761c2853e1c3dadc519addf2a790dc60d1b5e43bdad733adfd2c879` |
| `17022939279`, 3D chapitre 1 | `7ad95b411b79e6a0d6cdc52744d1f217585656dba4f451747fbe5eb79a02e262` |

**Q0-15, confirmé :** `016_dlg_012_sekou.png`, `017_dlg_013_tidiane.png` et répliques suivantes
à la cour d'armes cadrent l'arrière du locuteur. Le partenaire est derrière son orientation
actuelle ; le plan construit uniquement sur la ligne entre les deux visages filme donc le dos.
Régression réelle dans le lieu témoin : quatre assertions échouent sur rapproché, gros plan et
épaule. Correctif : pour un plan serré, si le partenaire est derrière, prendre une direction
virtuelle devant le locuteur ; remplacer l'épaule par un rapproché. Les corps, leurs positions
et leurs orientations restent inchangés. Coupe, lumière et cadrage : **25 tests / 106 assertions
réussis**. Nouvelle preuve native encore requise.

Les répliques de Nalé cadrées sur Kamé dans les cachettes ne sont pas assimilées à ce bug :
le fichier `declencheurs/appartements_aube.json` prévoit explicitement l'absence de sa silhouette
à ce moment, conformément au retour de Kevin. Alma hors de son acteur visible utilise également
le plan d'écoute du héros. Ne pas ajouter de personnage pour corriger cette intention.

Les captures d'entrée peuvent saisir un fondu et un texte en cours de frappe ; seules les
images `dlg` sont destinées à qualifier une réplique stabilisée. Mariam au sol plutôt que sur
les épaules de Bakary reste un besoin d'animation, pas résolu par ce correctif de caméra.

### Essai de cadence du banc, sans changement du jeu

La progression native à 60 images calculées/s coûte trop cher sous llvmpipe au niveau haut.
Le lanceur accepte maintenant `--fps=15|30|60` (défaut 60 conservé), appliqué aussi bien au
contrôle headless qu'à la capture et enregistré dans `cadence_fixe`. La CI expose `audit_fps`.
Ne pas comparer un contrôle 60 à un rendu 15 comme s'ils étaient le même protocole.

La cadence fixe pilote l'horloge de calcul du banc ; elle n'est pas une mesure de fluidité
réelle. Le niveau graphique haut, les matériaux et les données de gameplay ne sont pas
abaissés par cet essai. Neuf tests Python vérifient les garde-fous et la cadence partagée.
Les quatre contrôles prologue/ch1 × 2D/3D à 15 passent (6,63 / 7,10 s en 2D ;
7,04 / 9,76 s en 3D). Essai de travail basé sur `726eddf6`, lanceur de cadence ensuite
commité dans `b6fe0036` ; le gain natif reste à mesurer,
sans augmenter le délai de 1 500 s ni revendiquer une fin de parcours non observée.

Les groupes de concurrence distinguent maintenant aussi l'événement (PR, push, lancement
manuel). Une mise à jour de la PR ne doit pas annuler un contrôle manuel toujours actif.
Cette séparation permet de publier les correctifs suivants en laissant finir les validations
précédentes ; aucune annulation d'ancien run n'est demandée.

## Suite complète après correction caméra

Runtime caméra `1a79e5f3`, banc `726eddf6`, puis changements de documentation et d'outils
Python seulement : **2 194 tests / 150 858 assertions réussis**, 322 scripts, 1 306,607 s,
sortie 0. Rapport `build/junit_qualite_camera_finale.xml`. Les 147 orphelins et 30 ressources
signalées à la fermeture restent ouverts ; ce résultat ne vaut pas absence de fuite.
Cette suite précède l'intégration de la nouvelle livraison Blender `28a6e284`.

## Preuve ciblée de caméra et nouvelle passe 2D à 15

Run `49852376242`, source `1906e530`, artifact `17025494372`, SHA-256
`c5353c8ba93d645ded3cd8f6106bd2abff69f7bb9972e900bcbd03a7edb2d1d5` : six vues de la cour
relues, dont deux gros plans en grand. Sékou et Tidiane sont filmés du côté du visage/profil,
plus de dos ; l'épaule devient bien un rapproché quand le partenaire se trouve derrière.
**Q0-15 confirmé corrigé sur ces cas.** Le rendu des visages paraît encore doux ; comparer
avec/sans flou avant d'attribuer ce défaut à la mise au point ou aux textures. Cette preuve
ne valide ni tous les cadrages de la campagne ni la direction artistique finale.

Run `49852224223`, même source, cadence 15 : prologue 2D réussi (60 PNG, 95,04 s), ch1
réussi (82 PNG, 164,80 s). Les **142 PNG** ont été parcourus sur douze planches. Artifacts
`17024458188` / `17025277450`, SHA-256 respectifs :
`bbcc23c95463b7581980c5763e86d4e3190856f79bc1994fc1b51e1b4e9e9f4f` /
`c4d3af35382f7b73fe9df743608fb5acfcde5fdea676a06257aad934f272c8da`.

**Q0-16, banc 2D :** `026_dlg_022_tidiane.png` relu en grand finit à « ici » sans le point
final ni l'indicateur, alors que la réplique source est complète. La lecture du viewport
2D n'attendait pas la fin du dessin. Ajout de `frame_post_draw`, attente du cliché avant
avancement, sérialisation des appels simultanés et attente du cliché final. Régression des
deux bancs, pause et rideaux : **4 tests / 32 assertions réussis**. Nouvelle preuve native
requise ; ces anciennes images ne sont pas déclarées toutes stabilisées. Aucun correctif
au texte ou au panneau du jeu n'est inféré de ce défaut de capture.

La CI manuelle accepte `audit_dimension=2d|3d|les_deux` (défaut les deux). Les groupes de
concurrence distinguent lot, dimension et cadence : une preuve 2D corrigée peut être
produite sans annuler les deux audits 3D de la passe précédente encore actifs.

## CI et lecture CPU des textures peintes

Run `49852376242`, source `1906e530` : GUT et les autres contrôles réussis, échec du job
« Bot (salle du trône) » pendant son chapitre 7 2D. Le marqueur de progression est réussi,
mais quatre erreurs `Painted2D.top_height` lisent `is_compressed()` sur une image nulle.
Le lanceur rejette correctement le parcours malgré son marqueur : aucun succès global de
cette CI n'est revendiqué.

Régression reproduite avec une `PlaceholderTexture2D` qui possède ses dimensions mais pas
d'image CPU. Repli sur la hauteur logique de la cellule, sans mise en cache d'un faux haut
alpha ; une lecture ultérieure peut donc toujours fournir le vrai dessin. Image lisible :
repère alpha conservé. Tests : **7 / 162 assertions réussis** ; chapitre 7 2D rejoué via le
banc : progression réussie, aucune erreur, 17,58 s (arbre de travail basé sur `568c6cf6`).

La suite locale complète lancée sur `568c6cf6` a été interrompue (sortie 143) avant sa fin,
pour qualifier le roi absent d'un gros plan et appliquer ce nouveau correctif. Son résultat
n'est pas déclaré réussi ; la dernière suite complète verte reste 2 194 / 150 858 avant
la nouvelle livraison Blender. Nouvelle suite requise après les correctifs courants.

## Références 3D à 15 : progression réussie, qualité à qualifier

Les deux jobs 3D du run `49852224223` sont réussis. Prologue : **54 PNG, 975,39 s**, aucun
délai dépassé, aucune erreur ; artifact `17028361033`, SHA-256
`3d715d707fa2ba368a2bf24687031d528a09fd8524288fefe8283aa0bd1bbadf`. Les 54 images ont été
parcourues sur cinq planches. Cela ne couvre pas toutes les répliques ; le bot 3D et le bot
2D ne visitent pas forcément les mêmes dialogues facultatifs.

`016_dlg_014_ndoumbe.png` montre le trône mais pas le visage du roi dans le gros plan ; le
roi est bien présent dans d'autres images. Le calcul du repère est cohérent en scène active
headless (pose de tête et peau), donc le diagnostic reste ouvert entre capture pausée,
traitement des squelettes et cadrage du jeu. Ne pas modifier le modèle ni annoncer une
correction de caméra sur cette seule hypothèse. Comparaison native contrôlée à préparer :
rendu continu, pause avec un dessin, pause avec deux dessins, puis squelettes actifs.

## Revue native après synchronisation 2D et livraison de l'estoc

Run `49858726439`, source `568c6cf6`, Xvfb/Dummy, cadence fixe 15 : prologue
60 PNG / 93,32 s, chapitre 1 82 PNG / 164,14 s, deux parcours réussis. Les **142 PNG**
sont relus sur douze planches ; `026_dlg_022_tidiane.png` contrôlé en pleine taille montre
bien « ici. » et la flèche. **Q0-16 corrigé sur les captures de réplique dédiées.**
Les images `lieu_*` restent des instantanés d'arrivée, parfois pendant l'écriture : elles
ne servent pas de preuve de texte intégral. Les transitions/captures de combat ne sont
pas un inventaire de toutes les poses. Portraits et composition encore à harmoniser.
Artefacts : `audit-2d-prologue` 17028203867, SHA256
`9ad37efeea3f3427af1f8ef59adb9af699d50e40348240c6af326c56c73117a6` ;
`audit-2d-chapitre1` 17027094056, SHA256
`e94f9b3e98fa5fdba722fb1d35d3ebb03f684232df315785697ebc70963504ec`.

Run `49852224223`, source `1906e530`, chapitre 1 3D : **72 PNG**, progression réussie
en 1 418,53 s ; six planches relues. Ajoutées aux 54 du prologue, les 126 images 3D
de ce lot sont désormais relues. Plusieurs gros plans restent trop doux/flous, notamment
Sékou au refuge ; diagnostic à comparer avant réglage de production. Une image de combat
peut couper un combattant au bord du champ : ne pas valider la couverture caméra complète.
Artefact 17029171544, SHA256
`b7bb4c96f1708d7a4bc1cb98211616102f70777f53fd2befcd3c6541dd91c7e2`.

Run `49858728353` réussi : nouvel estoc dans le banc Codex, film muet 22,60 s,
1 170 × 540 / 30 fps. Les neuf PNG des trois attaques sont relus, ainsi que l'aperçu
du film entier à 0,5 image/s et l'estoc de 2,6 à 3,6 s à 5 images/s. La lance et le
porteur restent dans le champ ; le flash de contact masque une partie des mains. Cette
preuve valide le raccord du banc, pas une finition parfaite des doigts/appuis ; conserver
les limites artistiques du retour Claude et les contrôles chiffrés des prises. Artefact
`lance-blender-kame` 17030141776, SHA256
`8c2d84b97671f0498c0746238a3e8193efa12340b5756912dbb7265fde32afbe`.

Source `a5a079b8` : suite complète locale relancée en headless/Dummy ; CI standard
`49863796500` et diagnostic isolé du roi `49863669179` en cours. Aucun résultat anticipé.

### Contrôle d'approche après nouvelle portée

Le contrôle `test_battle_footwork` comparait encore l'approche à la recette procédurale,
alors que l'estoc Blender utilise 1,8112 m mesurés à la pointe. L'attendu prend désormais
le contexte de l'animation originale ; tolérances de position inchangées. Nouveau contrôle
avec droits d'écriture sur la sauvegarde isolée : **27 tests / 711 assertions**, quatre
scripts (appuis, animation originale, sensations, titre 2D), 53,289 s, sortie 0. Les échecs
de persistance de la tentative sans droits ne se reproduisent pas. Deux tentatives de suite
complète ont été interrompues : `a5a079b8` (droits), puis `4a7ba94a` (attendu ancien),
aucune n'est comptée comme réussie. Suite complète à relancer après ce commit.

## Q0-17 — profondeur de champ brouillant les visages

Comparaison native `49865107595`, source `4a7ba94a`, Xvfb/Dummy, haut :
`roi_continu.png` et `roi_continu_sans_flou.png` relus en pleine taille. Même scène, même
caméra, même réplique ; le second protocole retire uniquement les attributs de caméra.
Le visage passe de traits très flous à des yeux, rides, cheveux et barbe détaillés. Les
quatre autres protocoles sont disponibles ; les versions en pause du run initial
`49863669179` avaient déjà le même défaut de douceur. Artefact 17031226715, SHA256
`5ab02305c92128e36eecedc99b34ff7f0b1a208437b5241cd427bb21a46a0bba`.

Correction de configuration : `flou.niveaux=[]`, donc aucun attribut de profondeur de
champ ajouté aux plans de dialogue. Valeurs précédentes conservées pour reprise, aucune
texture ni lumière modifiée. La cause interne du rendu de profondeur n'est pas affirmée.
La netteté de ce témoin est prouvée par A/B ; contrôler les nouvelles captures du code
configuré avant d'étendre la validation aux autres visages. **Roi absent de la capture
du parcours : toujours ouvert**, non reproduit par les quatre protocoles isolés.

La suite locale complète en cours a démarré sur `8282aeee`, avant ce changement de
configuration. Ne pas l'attribuer à un nouveau moteur ou à une validation artistique globale.

## Gué 2D : revue complète et Q0-18, figures nommées non raccordées

Run `49864359872`, source `a5a079b8`, chapitre 11 2D réussi : **64 PNG**, 220,63 s,
Xvfb/Dummy, cadence fixe 15. Les six planches sont relues en entier. Le souvenir dit bien
douze ans ; l'échange « Alma », l'aveu et la réponse précèdent le combat commun. Le texte
est lisible dans les captures dédiées ; plusieurs gestes restent des didascalies plutôt
que des actions visibles. Portraits encadrés de Kamé/Tidiane adultes et grands bustes des
autres personnages : disparité artistique encore ouverte. Les instantanés sombres des
transitions de combat ne servent pas à juger une pose d'attaque.

**Q0-18 confirmé :** `031_combat.png` et `032_combat.png` montrent une silhouette neutre
pour `ndeye_adverse`, malgré les figures 2D/3D de Ndèye présentes. Son profil n'avait
pas de clé `figure`. Même défaut de raccord constaté pour les profils 3D de Ndèye, Tano,
Coumba et les profils d'exercice Ndèye/Tano ; Yandé éclaireuse manque aussi de son alias 2D.
Sept clés de figure ajoutées, sans changer aucune autre valeur des profils.

Régression avant correction : trois tests échouent, dix assertions en défaut, pas d'erreur
de script ; après correction : **3 tests / 17 assertions**, sortie 0. Le test construit
le vrai duel 2D du chapitre 11 et les modèles réimportés des six profils 3D concernés.
Yandé retrouve sa peinture 2D existante ; son modèle 3D n'existe toujours pas, aucune
validation 3D de ce personnage revendiquée. Nouvelle capture du raccord à produire.
Artefact 17031696544, SHA256 annoncé
`2b70edf2e6e7430c474ad9e2a257ebd2b8c5c6e2f3f219bd65749b0fd7db2eb3`.

### Contrat des modèles et alias exclusivement peint

Le contrôle existant `test_every_battle_figure_has_its_model` a signalé le raccord
`figure=yande` : la peinture existe mais pas le modèle 3D. Correction explicite :
`figure_2d=yande`, lu uniquement par `BattleStage2D`, sans déclarer de modèle inexistant.
Le test de régression couvre aussi cette séparation. Raccords + modèles déclarés +
dialogues + fixture du roi : **27 tests / 1 037 assertions**, 10,1 s, sortie 0. Données
(1 857 fichiers) et traductions (4 700 textes) valides.

La suite `8282aeee` exécutée dans le répertoire de travail a vu les données en cours de
modification et a relevé ce défaut de contrat. Elle ne sert pas de validation d'un commit
figé. Les suites complètes suivantes utilisent un worktree de validation détaché et un
dossier de sauvegarde isolé pour poursuivre les corrections sans modifier le code testé.

### Netteté après réglage et cadrage après une vraie séquence

Run `49866491642` réussi, source `1f0501fe` : **six PNG relus en pleine taille**. Les
visages des témoins isolés sont nets avec la configuration courante, en continu et dans
les variantes de pause : Q0-17 confirmé corrigé sur le roi. Artefact 17031582788, SHA256
annoncé `149a2e74454f94265c7168adac8f1b23a8a04dca16fc2e842476d1d418c0fc67`.

La sixième image rejoue les quatre répliques de `prologue_03` avec le vrai directeur :
visage penché, yeux près du bord supérieur du panneau, bas du visage masqué. L'absence
totale du parcours n'est toujours pas reproduite, mais l'historique change bien le rendu.
Le banc ajoute deux témoins avec ce même historique (deux dessins, squelettes actifs),
au lieu d'extrapoler les comparaisons d'une pose isolée. Aucun correctif de cadrage encore
appliqué sur cette seule hypothèse. Mesure headless au signal `skeleton_updated` : visage
final vers y=1,273 m, lecture CPU ordinaire y=1,283 m, repère mémorisé par le plan y=1,314 m ;
cela ne suffit pas à attribuer un grand décalage visible à ce seul écart.

Suite complète lancée dans `/private/tmp/trone-qa-figures-20261216`, commit détaché
`1c535ddb`, sauvegardes `CodexTroneValidation1c535ddb`, headless/Dummy. Les changements
du banc effectués ensuite ne modifient pas ce code testé. Ancienne suite `8282aeee`
arrêtée, sortie 143 : non validée.

## Revue du Fourneau 2D et preuve du raccord au gué

`49866529800`, source `1f0501fe` : chapitre 7 2D réussi, **127 PNG**, 291,71 s,
Xvfb/Dummy, cadence fixe 15. Onze planches relues en entier, de la Piste des Scories au
serment. La branche choisie est **Lame fêlée** ; registre trouvé et brûlé selon le récit,
cache des lames non protégée dans ce parcours : mort de Mbeng annoncée. Ne pas attribuer
cette revue à la variante Fourneau éteint ni à toutes les quêtes optionnelles. Texte des
répliques dédiées lisible, choix long visible, noms/plans de combat identifiables.

Le Colosse de fer reste une **silhouette neutre** dans `112_combat.png` à `116_combat.png` :
absence de peinture déjà signalée dans `docs/qa/qa-2d.md`, confirmée, non corrigée. Son modèle
3D existe ; aucune clé de profil manquante ici. Priorité artistique avant de présenter cette
séquence comme finie. Le gibet est vide dans les images alors que le texte parle du père
d'Abena puis d'une corde tranchée ; la foudre reçue et le Colosse agenouillé restent surtout
racontés. Ce sont des besoins de mise en scène/production, pas une permission de changer le
canon ni de poser un faux personnage. Vérifier séparément le cadrage des interlocuteurs de
Sombe, parfois hors champ malgré leurs figures disponibles.

Les aplats bleu nuit des images de transition `*_combat` ne sont pas classés comme
combattants absents : les captures suivantes montrent l'arène. Distinguer ces instantanés
de passage du rectangle neutre persistant du Colosse. Artefact 17032344887, SHA256 annoncé
`e06b5317bbe5ed4ac94244d542f3804a7fe990a7da04b9749cb3ba7cac2b0f70`.

Gué corrigé `49867380371`, source `07c39fd5` : progression 2D réussie, **64 PNG produits**,
228,97 s. `031_combat.png` et `032_combat.png` relus en pleine taille : **Ndèye peinte remplace
la silhouette**, Q0-18 corrigé sur ce duel. Ces deux relectures ne sont pas une seconde revue
complète des 64 PNG ; la revue intégrale du run précédent reste consignée ci-dessus.
Artefact 17031588629, SHA256 annoncé
`e3c982f6d5a14ae1cb171a6896413a5bd55cd5904e96dd5fe32071b31097dd41`.

### Correction de la distribution du banc du roi

Limite identifiée après la comparaison historique : le drapeau posé pour empêcher
`prologue_03` de démarrer automatiquement cache aussi `essomba_fete`. Les runs isolés
`49863669179`, `49865107595`, `49866491642` et `49868489014` ne reproduisent donc pas
la distribution complète du parcours. Ils conservent leur valeur pour l'A/B de netteté
à distribution identique, mais pas pour conclure sur l'historique exact du dialogue.

Le banc efface ce drapeau après le passage de l'arrivée, puis rafraîchit la distribution.
Régression : Essomba absent avant correction ; ensuite **12 tests / 67 assertions**,
8,327 s, sortie 0 (fixture du roi, six cadrages de la cour, mise en scène). Le contrôle
vérifie aussi qu'aucune scène automatique parasite ne démarre après cette restauration.
Aucun changement des conditions d'acteurs dans le jeu. Nouveau rendu à produire.

## Regard dans la conversation du roi et d'Essomba

Défaut reproduit sur les quatre vraies répliques de `prologue_03` : le choix automatique
d'interlocuteur visait Kamé, pourtant témoin de l'échange entre deux PNJ. Une réplique
peut désormais donner `interlocuteur`. Les quatre répliques désignent leur destinataire
présent (roi ↔ Essomba), sans changer de texte, de temps ni de position. Cible cachée/absente
ou égale au locuteur : repli visible existant, pas de regard vers un corps vide.

Régression avant correction : huit assertions en défaut sur les paires et directions de
regard ; après correction : **14 tests / 59 assertions**, 8,354 s, sortie 0 (interlocuteurs,
mise en scène et fixture). Nouveau rendu natif requis, aucune résolution anticipée du roi
absent du parcours.

## Suivi du visage dans le gros plan

Le repère initial de tête peut être encore celui de repos. Mesure constatée dans le banc :
visage de Ndoumbé vers y=1,633 m avant passage de l'animation, environ 1,314 m après. La
caméra mémorisait le premier point pour toute la réplique. Régression contrôlée : baisse
de tête de 0,32 m après calcul du plan ; le visage passe hors champ bas sans suivi.
Deux tests échouent (quatre assertions), plan large stable déjà correct.

Les plans serrés appliquent maintenant le décalage du visage courant à l'œil et au point
visé, depuis leur référence initiale. La glissée le rejoint progressivement ; deux images
successives ne doublent pas ce décalage. Le personnage reste à sa place et le plan large
garde son contexte. Contrôles complets de ce lot (suivi, interlocuteurs, scènes, découpage,
fixtures) : **29 tests / 132 assertions**, 8,963 s, sortie 0. Nouveau rendu natif requis
avant d'affirmer que l'image problématique du parcours est corrigée.

### Limite d'images du banc à huit protocoles

Run `49868489014` **en échec**, pas une preuve native complète : après ajout de trois
historiques, `--quit-after 600` à 30 Hz coupe au bout de 20 s simulées. Le journal s'arrête
pendant la troisième séquence, avant sa dernière réplique et le marqueur final, sans erreur
de script relevée. Le lanceur refuse correctement cette sortie incomplète. Borne portée
à 1 200 images (40 s simulées) pour les huit protocoles ; aucune durée de parcours du jeu
ni timeout de la suite globale relevé. Un test refuse aussi sept PNG même si un faux moteur
annonce le marqueur des huit. Le run `49871781802` a été lancé avant cet ajustement : ne pas
lui attribuer la nouvelle borne ; ne pas annuler son rendu en cours.


## Suite isolée et revue des parcours longs (16 décembre)

Instantané détaché `1c535ddb`, données et sauvegarde isolées : **325 scripts, 2 204 tests,
150 932 assertions**, 1 317,487 s, sortie 0. Rapport local `build/junit_qualite_1c535ddb.xml` ;
journal `../qualite-suite-isolee-1c535ddb.log`. Les changements ultérieurs de conversation et
suivi du visage ont leurs 29 / 132 ciblés, pas encore une nouvelle suite complète locale.
Fermeture : 147 orphelins GUT, 1 028 objets / 30 ressources et pages d'allocateur signalés ;
le relevé précédent était déjà à 147 / 1 027 / 30. Aucune conclusion de mémoire assainie.

CI `49863796500` sur `a5a` : GUT 2 199 / 2 200 réussis, deux assertions échouées dans le seul
attendu de portée ancien. Correction `8282aeee` déjà vérifiée sans tolérance élargie. Tous
les autres jobs réussis. La nouvelle CI `49872460930` porte sur `d7b8739b` : résultat à suivre.

Les **34 PNG du gué 3D** (`49864359872`, source `a5a`) et les **31 PNG du Fourneau 3D**
(`49866529800`, source `1f05`) ont été relus intégralement sur six planches. Les deux jobs
atteignent 1 500 s (sortie 124, progression incomplète), sans erreur de script relevée.
Le gué ne couvre que les premiers combats des deux rives, pas la réunion. Fourneau s'arrête
aux mines, pas au Colosse. Ne pas transformer ces limites de capture en blocage prouvé du jeu.

Constats visuels : gué très sombre, silhouettes au premier plan partiellement coupées ;
Fourneau plus lisible mais rocher massif masquant une partie de l'action aux images 028 et
030, et répliques de Tidiane encore cadrées sur Kamé (001, 003, 026). À reproduire sur le
code courant avant correction ; ces sources précèdent les derniers interlocuteurs/suivis.
Aucun boss, éclair de révélation ou gibet 3D validé par ces images partielles.

Artefacts 3D : gué `17033291685`, SHA-256
`a5463ad092526689545bef52db5219b202ed0a2013aed7726e6421efdd023fa6` ; Fourneau `17033834472`,
SHA-256 `c8e0cc79538e5ea8965f5c4213502bce8493b7d9e5fa8408f1652953309106a2`.
Images locales hors dépôt : `outputs/gue-3d-a5a/` et `outputs/fourneau-3d-1f05/`.


## Q0-19 — répliques de Tidiane adulte filmant Kamé

Fourneau 3D `1f05`, images 001, 003 et 026 : le nom de Tidiane accompagne un plan sur Kamé.
Reproduit sur le code courant avec les deux répliques réelles de `ch7_01_piste` : quatre
assertions échouées, caméra `qui=kame`, corps narratif de Tidiane introuvable. Son profil
`tidiane_guerrier` et sa figure `tidiane_adulte` ne correspondent pas au `dit: tidiane`.

Profil raccordé par `personnage_recit`, sans rapprochement de noms traduits ni changement
de modèle/âge. Recherche par profil et figure conservée, compagnon caché non ressuscité.
25 / 85 ciblés d'abord ; après extension du banc natif : **27 tests / 108 assertions**,
19,540 s, sortie 0. Contrôle supplémentaire de la liste des interlocuteurs visibles :
**4 / 15**, 2,143 s, sortie 0. Trois tests Python du lanceur réussis. Le banc réclame désormais
neuf vrais PNG, dont trois du compagnon adulte. Validation native encore attendue.
Fermeture de ce lot : quatre objets et une ressource signalés, pas de validation mémoire.


## Roi : confirmation dans le vrai parcours du prologue

`49871792348`, source `47d9ce5f` : prologue réussi, **54 PNG relus intégralement** sur cinq
planches, `016_dlg_014_ndoumbe.png` relu aussi en pleine taille. Ndoumbé net, visage entier
au-dessus du panneau, trône et décor présents ; le défaut de cette image est corrigé.
`026_dlg_021_ndoumbe.png` garde également son visage dans le cadre. Chapitre 1 de ce run
encore distinct, ne pas annoncer sa revue avant réception. Quelques voix hors champ restent
filmées sur le héros ; Nalé au premier jeu de cache-cache est explicitement hors scène dans
les données existantes, ne pas ajouter un acteur contre cette décision de Kevin.

Artefact `17035538920`, SHA-256
`cfc5ce728372d873b439c6e33b4ff0e2ad08f9a4d152588255e01571b1c4e74d`.
Images locales : `outputs/prologue-3d-suivi-47d9/`. Le diagnostic séparé `49871781802` contient
sept images seulement : borne ancienne, échec assumé ; ne pas le compter comme huit protocoles.

## Q0-20 — trajet de caméra derrière un obstacle

La revue des mines montre un rocher devant l'action (028, 030). Un diagnostic physique
supplémentaire des vraies arènes montre aussi des plans `zone` dont le trajet traverse les
bornes du lieu, malgré des extrémités dégagées. Ce dernier cas est reproduit isolément avec
un mur, via l'API publique `BattleCamera.aim` : cinq échantillons de transition sont masqués.

La glissée des plans d'attaque repasse désormais par `clear_of_walls` à chaque échantillon.
Durée, destination, mouvements réduits, retours et plans de tour conservés. Régression puis
**25 tests / 3 325 assertions**, 25,506 s, sortie 0 (trajet, cadrage, mises en scène de combat).
Cela valide le trajet testé, pas encore tous les obstacles des mines : recapture nécessaire.


### Contrôle du plan d'épaule adulte

Le compagnon adulte fait face au héros, contrairement aux deux sujets de la cour : son
plan `epaule` reste valide. La fixture confirme les trois plans demandés : **4 / 18**,
2,141 s, sortie 0. Le contrôleur du manifeste accepte ce plan seulement pour la série
`tidiane_adulte_*`, sans relâcher les six vues existantes ; trois tests de manifeste et
trois tests du lanceur réussis. Le run `49875012650`, parti avant cet ajustement, peut
produire les neuf images mais refuser leur manifeste ; ne pas le présenter comme validé
avant lecture de son résultat. Aucune image recadrée artificiellement pour passer le contrôle.


## Compagnon adulte : preuve native reçue

Run `49875012650`, source `b381f13b` : **neuf PNG relus** sur planche, gros plan de Tidiane
adulte relu aussi en pleine taille. Il est maintenant le sujet de la réplique, et non Kamé ;
les trois plans montrent son modèle adulte, Q0-19 corrigé sur ces cas. Six vues de la cour également relues. La vue en pleine taille précise le cas de Sékou :
poteau **derrière** le visage et tangence visuelle gênante, pas d’occlusion établie. Les
rayons autour du visage ne rencontrent pas ce poteau ; ne pas déplacer le décor sur ce constat.

Le run échoue sur l'ancien contrôleur qui interdisait `epaule` partout. Le contrôleur corrigé
`f9c43793` a été exécuté sur cet artefact : manifeste neuf vues + décodage réel des neuf PNG
réussis. Cela ne transforme pas le run en succès CI. Artefact `17035068763`, SHA-256
`ee815b56e176f965eb86288d4cf417a738a15d3979d1e361c4801ecd204d303b`.
Images : `outputs/dialogues-adulte-b381/`.

Chapitre 1 de `49871792348` : sortie 124 à 1 500 s, **63 PNG produits**, revue encore à faire,
aucune erreur de script relevée. Diagnostic `49874125439` annulé pendant apt, sans image ;
aucune cause d'annulation établie. Nouveau `49877885502` lancé après sa fin, pas d'annulation
active demandée par Codex.


## Q0-21 — événement sauté par un toucher tardif

Nouveau parcours 2D `chapitre7_fourneau`, depuis le départ existant au soir du choix : atteint
la fin mais **échoue** car `combat.assaut_2` manque. Les deux groupes existent ; aucun attendu
retiré. Cause reproduite sur deux événements externes consécutifs : un signal `advanced`
ou un toucher du panneau désormais fermé appelle `_next` malgré `_waiting_event=true`.
La scène avance sans attendre la résolution, puis peut perdre l'événement suivant.

Protection dans `StoryDirector._next` ; `resume` reste le seul chemin qui lève l'attente.
Régression : trois assertions échouées ; après correction, **9 tests / 44 assertions**,
2,257 s, sortie 0 (événements et directeur existant). Parcours en headless/Dummy à 15 Hz :
- Fourneau éteint 2D : **7,59 s**, les deux assauts, le Colosse et le serment attendus présents ;
- même départ 3D après correction : **19,07 s**, réussi ;
- prologue 2D : **5,40 s** ; chapitre 1 2D : **6,29 s**, réussis.

Contrôles exécutés avec modification locale, HEAD alors `4d8bc19c` : le champ `source` du
rapport n'est pas à lui seul une attestation d'arbre propre. Nouveau lot natif `fourneau_soir`
et parcours 2D ajoutés ; ils ne changent ni le chapitre complet ni le départ du joueur.
Ils ciblent la voie éteinte, depuis Sombé après les mines. Neuf tests du lanceur Python
réussis, y compris existence des bots/départs dans les deux dimensions et sortie incomplète.


## CI complète d7b8739b et chapitre 1 partiel relu

`49872460930` terminé **succès** : GUT **327 scripts / 2 210 tests / 150 952 assertions**,
1 789,534 s. Contrôles, bots, APK et rendus standards réussis. Journal relevé :
`../ci-d7-gut-succes.log`. Ce code précède les raccords du compagnon adulte, les glissées
et la protection des événements : aucune assimilation au dernier HEAD de la branche.

Les **63 PNG** du chapitre 1 `49871792348` sont maintenant tous relus sur six planches.
La netteté de Sékou est meilleure, mais sa peau au refuge paraît surexposée sous le feu ;
les herbes couvrent encore les jambes au premier combat forestier. **Q0-22 confirmé** :
`043_dlg_024_tidiane.png`, réplique de `ch1_04_retour`, presque entièrement masquée par du
feuillage au premier plan. Pas une réplique illisible seulement à cause du texte : c'est
l'image du locuteur qui manque. Retour du roi validé séparément, pas toutes les scènes.
Le run reste en échec par limite de temps ; l'épreuve de nuit n'est pas terminée dans ces
images. Artefact `17035617952`, SHA-256
`156742bde63f392b217a08d8f408d793a86a9fc3fcc6d7bdb9560256e464bedf`.
Images : `outputs/ch1-3d-suivi-47d9/`.


## Décor sans collision : protection du plan de dialogue

Un vrai `BoxMesh` sans collider entre Sékou et le plan demandé reproduit le défaut : la
ligne de vue du gros plan coupe le maillage, malgré le rayon physique vide. Contrôle
supplémentaire des triangles statiques, présélection par AABB et cache par lieu ; pas de
modèle déplacé ni de décor masqué. Une seconde régression exclut le volume neutre d'un
locuteur, même sans skin ni couche de personnage.

Avant correction : intersection du maillage confirmée ; puis volume parlant pris à tort
pour un décor, assertion en échec avant son exclusion. Après : **24 tests / 107 assertions**,
10,917 s, sortie 0 (géométrie, cour, cadrages, suivi, partenaires, compagnon, roi). Contrôles
surfaces/visibilités de personnage conservés. Le cache ne simule ni alpha de texture ni
vertex shader. La correction est vérifiée sur les cas testés ; la scène forestière Q0-22
nécessite encore sa nouvelle preuve native.


## Huit protocoles du roi complets et relus

`49877885502`, source `4d8bc19c` : **succès, huit PNG tous relus**. Caméra de dialogue active
et profondeur de champ absente dans les huit manifestes. Le roi reste présent et net ; les
protocoles de pause ne reproduisent pas une disparition du visage. Les trois historiques
restent plus inclinés, bas du visage proche du panneau ; dessiner deux images ou forcer le
squelette ne suffit pas à isoler une cause. Conserver cette limite de pose sans déplacer
arbitrairement l'acteur. La correction de l'ancienne image 016 est prouvée par le vrai
parcours du prologue, distinct de ce banc.

Artefact `17036834678`, SHA-256
`c2b877851d7f7366332ccad77f59018a874d68a4eb10e3572fb36675bcda3f8b`.
Images : `outputs/diagnostic-roi-huit-4d8b/`.

## Voie du Fourneau éteint 2D : revue native depuis le soir

`49878325218`, source `fc766783` : **2D réussie, 49 PNG tous relus**, 183,68 s. Deux assauts,
garnison, cœur, Colosse et serment ; drapeaux attendus conservés et vérifiés. Les fondus
bleus de 004/010/018/023/027/035 sont des instants du rideau, les arènes suivantes sont
visibles ; ne pas en faire des combattants manquants permanents. Le Colosse reste un volume
neutre permanent au combat. Son agenouillement et la corde du gibet restent des paroles.

Les explications initiales de la forge et l'écran du choix manquent à cette capture : le
bot peut consommer des répliques avant le premier raccord du banc. Cette revue valide
les images livrées, pas un écran de décision absent. La 3D du même run est distincte.
Artefact `17037751834`, SHA-256
`d368c647aeca328a54477dc6e2745413e3dc1db54ad8b4bb89e0469ad4768dae`.
Images : `outputs/fourneau-soir-2d-fc76/`.

## Q0-23 — raccord trop tardif du banc au premier dialogue

Reproduit dans les deux lanceurs : une vraie réplique déjà affichée avant `_poll` n'entre
pas dans la file et le bot reste actif (six assertions en échec). Le banc arrête désormais
le bot dès son ajout ou un changement de lieu, se raccorde au récit, puis récupère l'étape
visible une seule fois. Un voyage ne relâche pas le bot avant le prochain raccord.

La première tentative omettait la préparation de `autoplay` avant un combat lancé par cette
première réplique : les bancs sans images se sont arrêtés sans `BOT RÉUSSI`, sorties zéro
non comptées. L'IA est maintenant préparée dès que le lieu est prêt. Défense 3D existante
conservée, parade du bot 2D conservée. Aucun changement dans les scripts joués par une personne.

**7 tests / 50 assertions**, 5,873 s, sortie 0 (première ligne, arrivée, pause et sérialisation).
Le test de pause attend deux images physiques pour inscrire ses sondes avant la mesure :
aucune assertion ni borne assouplie ; échec d'ordre de fixture isolé puis corrigé. Les vrais
bancs 2D et 3D `chapitre7_fourneau --sans-images --dialogues`, headless/Dummy à 15 Hz, atteignent
ensuite **BOT RÉUSSI**. Les deux journaux commencent par le quota, les réponses et le choix.
Ce sont des contrôles du banc sans images, pas des nouvelles preuves artistiques natives.


## Q0-24 — Bakary allié prend le corps d'un capitaine

Source : `bakary_allie.figure=capitaine_essomba` alors que Bakary ennemi, son modèle 3D et sa
figure peinte existent. Peinture inscrite `conforme` dans le registre d'identité 2D.
Régression avant correction : modèle 3D et métadonnée de la peinture rendent tous deux
`capitaine_essomba` (deux assertions échouées). Seul le raccord `figure=bakary` change.

Après : **23 tests / 1 009 assertions**, 12,141 s, sortie 0 (figures nommées, modèles réels et
compagnons). Source de peinture relue : ses couleurs hors silhouettes sont dans des pixels
alpha zéro, pas des bandes visibles à supprimer. Aucun asset modifié. Portrait encore celui
du soldat et absence de planche de combat propre conservés comme besoins artistiques :
ce correctif ne livre ni portrait ni six nouveaux gestes. Rendu natif du profil allié à produire.
# Fondu d'arrivée pendant la pause — 16 décembre

Sur `d4493c68`, audit 2D `49881732595` réussi : 50 PNG relus sur cinq planches et choix
`003_dlg_005_choix.png` à taille native. Les deux options et la dernière phrase sont lisibles.
Le journal contient la première phrase, mais son image est rejetée noire : le tween du
voile est lié à un nœud arrêté par la pause du banc. `Boot` et `Boot2D` passent leur tween
de fondu en `TWEEN_PAUSE_PROCESS` ; aucun dégel des acteurs ou patrouilles.

Régression sur l'ancien code : 4 assertions en échec, monde bien immobile. Avec correctif :
8 tests / 56 assertions réussis (fondu, première réplique, pause et sérialisation).
Le timer du test utilise l'horloge moteur du tween, pas le temps mural du chargement.
La nouvelle capture native de la première phrase reste à produire.

L'artifact 2D conserve la silhouette du Colosse et les gestes seulement racontés ; aucun
gain artistique du boss annoncé. Artifact 17039746513, SHA-256
`c50d8b0cbdf942cf02e0824f85218866ac1124d67308fe1ad142d8f35d87fc8d`.
# Bilan de résistance — 16 décembre

L'épreuve réelle `ch8_bakary` finit gagnée à 25 tours avec Bakary debout/inabattable.
Le bilan disait « VICTOIRE », avant la réplique de Yandé reconnaissant la défaite du duel.
Le rapport ajoute seulement des métadonnées de présentation : objectif tenu et son nom,
si la durée est atteinte, des ennemis restent debout et aucun objectif alternatif ne gagne.
Le panneau partagé affiche « OBJECTIF TENU » / « OBJECTIVE HELD » et l'intitulé de l'épreuve.
Résultat interne `victoire`, récompenses, statistiques et continuation inchangés.

Régression réelle : 5 assertions rouges. Correctif : 12 tests / 42 assertions réussis,
incluant défaite d'entraînement et élimination des ennemis avant la durée ; traductions
complètes, taille conforme. Aucune capture native du nouveau bilan encore relue.
# Suite complète 3d354d72 et attente réelle des cartons

CI `49879814335` : 331 scripts, 2 218 tests, 2 216 réussis, 150 981 / 150 985 assertions,
1 807,435 s. Échecs : `test_place_step_requests_the_travel` et
`test_last_hiding_spot_asks_for_the_courtyard`. Le carton de `prologue_01_lit` dure 2,5 s
plus deux fondus de 0,8 s ; les anciens helpers tapaient 100 images sans attendre son terme.
Depuis la protection des événements, ils ne peuvent plus sauter ce carton avec le panneau.

Les deux helpers attendent `card.done`, avec une borne de six secondes, puis continuent
la lecture. Aucune reprise manuelle du récit ni suppression d'assertion de voyage.
22 tests / 1 765 assertions réussis sur prologue, lieux 2D et garde des événements,
40,157 s. Les avertissements de fermeture restent présents : 18 orphelins GUT,
26 ObjectDB et une ressource ; pas de bilan mémoire déclaré propre. Suite complète à relancer.
# Revue géométrique native et recul minimal du dialogue

Run `49879868319`, source `3d354d72` : prologue réussi, 54 PNG tous relus ; chapitre 1
arrêté à 1 500 s, 63 PNG tous relus, aucune erreur rapportée. Tidiane 043 est maintenant
visible devant les feuillages : **Q0-22 corrigé sur cette réplique**. Roi 016 reste net et
entier au-dessus du panneau. Pas de validation du chapitre 1 complet, du mobile ni de l'art.

| ID | Version | Défaut découvert | État |
|---|---|---|---|
| Q0-23 | 3D | Sékou 030, après le second duel, caméra dans le visage ; l'ancien plan `47d9` était correct | correctif testé, nouvelle preuve native requise |

Un rayon arrêté très près du visage ramenait la caméra trop près, même après le premier
contre-angle. Régression reproduite avec un vrai maillage proche : recul 0,069 m. Le
solveur essaie d'autres angles du plan rapproché, sans masquer le décor ni déplacer le
corps ; minimum 0,60 m, marge 0,15 m et angles 45/65/80° dans les données [D]. Si aucun
axe n'offre de recul sûr, il conserve la pose écrite plutôt que pénétrer le crâne ; cela
ne garantit pas qu'un lieu entièrement fermé devienne visible.

44 tests / 201 assertions réussis sur les neuf fichiers de dialogue/cadrage, 11,411 s.
Le test vérifie aussi le rayon libre après déplacement et le maintien de l'acteur/décor.
La preuve sur Sékou 030 reste à produire : le correctif ne devient pas « validé visuellement »
grâce au seul test synthétique.

Artefacts relus : chapitre 1 `17040228558`, SHA-256
`476744116d6d5c98270827fe95156ee56fd4680592313bf50b5ea26754f3c911` ; prologue `17038574926`,
SHA-256 `e535ab0be897c33bbe2c6b3ef7563d5ec0171e7e4c82a18635e1627a26f99e87`.

Fourneau 3D `49878325218`, source `fc766783` : **44 PNG tous relus**, limite 1 500 s,
code 124, aucune erreur, progression non terminée. Arrêt pendant la garnison, avant le
Colosse. Combat nocturne encore sombre et Abena hors champ sur sa réplique ; aucune
preuve native du boss 3D ni validation complète de ce parcours.
# Première phrase du Fourneau enfin visible

Run `49885716171`, source `d8f082ee`, 2D depuis le soir du choix : réussi en 168,26 s,
60 PNG tous relus sur cinq planches, première phrase `001_dlg_001_tchakounte.png` relue
à taille native. Quota, menace de pendaison et point final entièrement dessinés ; le
choix et les deux vagues d'assaut, le Colosse et le retour sont couverts. Le lieu initial
000 peut montrer le texte encore en cours : il n'est pas la capture de lecture terminée.
Pas de nouveau dessin dans le jeu : boss encore silhouette, corde et agenouillement racontés.
Artefact `17041152603`, SHA-256
`2611b4605dcc91647c354df3c4aa18b024c23a8db08f0d9d058cd2a0dfafd1d1`.

# Souvenir de seconde chance des Collines

Le souvenir disait que Kamé revenait décrocher le gibet ; Abena a déjà tranché la corde
au ch7, y compris si le Doyen a refusé. La vraie scène de seconde chance est à l'enclume.
Le souvenir rappelle désormais le retour après le refus et le nouveau serment. FR/EN,
aucun dialogue ou événement ajouté, chiffres et sauvegarde inchangés.
Régression sur les deux langues puis 30 tests / 619 assertions réussis ; le drapeau du
gibet et sa mémoire du ch7 attribuée à Abena sont préservés. Traductions et données valides.
