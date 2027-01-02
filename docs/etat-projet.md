# État du projet

### 2 janvier — serment d’Étondè corrigé et contrôlé en contexte

`6beec8f0` / `572d081b` introduisent le geste ; leur premier continu est refusé pour occlusion, voile de course et appuis. `6de7bfdd` coupe le voile, `f58b2928` corrige l’axe réel, les tibias, les pieds et la robe, `19274e21` dégage les portraits des deux branches. **8 tests / 2 177 assertions par profil haut et moyen**, contenus testés avant commit et vérifiés identiques à ses 12 415 sources ; **122 / 5 495 par profil** sur le contrôle commun f58b, quatre avertissements numériques GUT connus, aucune erreur moteur ni fuite. C9 continu final propre : **364,864 s / 85 repères**, sources sans dérive, sauvegarde strictement identique aux témoins f58b et 572d, temps compris ; reconstruction Godot **1 / 7**, propre. 2D f58b propre : **57,366 s / 74 lectures**. Geste et portrait revus dans le vrai parcours ; aucun voile sur 162 relevés du serment. [Films, contre-exemples, chiffres et limites](qa/captures/campagne-2026-12-24/reprise18-serment-etonde/REVUE.md). Le chargement de la pagaie d’Ekwalla et le bref retour au village de jour dans le fondu du rêve restent les prochains défauts confirmés. Expressions, drapé et silhouettes enfantines gardent des limites artistiques ; aucun 18/20 automatique. Même branche, aucune fusion, profils isolés et muets.

### 31 décembre — C7 continu corrigé livré et apprenti suivi jusqu’à la forge

Le [C7 natif 234](qa/captures/campagne-2026-12-24/reprise18-continuite-234-ch7/REVUE.md) termine proprement : **483,205 s**, 81 repères / 35 976 images, 12 349 sources sans dérive ; sauvegarde strictement identique au témoin e0e, temps compris, état reconstruit dans Godot. Les raccords Abena / apprenti / Kalla sont revus dans le vrai parcours ; le contact de la gifle de Bilé existe et est conservé. `3bce94b5` rétablit aussi l’apprenti au retour à la forge et distingue sa blessure de son soulagement : **18 tests / 258 assertions**, deux natifs construits 1170/960 de **2 953 images**, journaux finaux propres, cartes de choix réellement utilisées. [Film et limites](qa/captures/campagne-2026-12-24/reprise18-apprenti-continuite/REVUE.md). [Contrôle complet 28ab](qa/captures/campagne-2026-12-24/reprise18-controle-28ab-ch7/REVUE.md) propre : 117,084 s, état conservé hors temps, vrai point de reprise de forge. Gestes de main, lame / soufflet, registre / marteau / corde restent à réaliser ; [brief de la lame de Seydou](art/brief-lame-seydou-sombe.md). Aucun 18/20 automatique. [C6 natif final](qa/captures/campagne-2026-12-24/reprise18-continuite-3bce-c6/REVUE.md) terminé : 427,265 s, 108 repères / 27 845 images, journal propre et sauvegarde strictement identique au témoin 60c, reprise Godot validée. Soin, linge, regards et relais caméra revus en contexte ; limites artistiques consignées.

### 31 décembre — C7 relu, premiers raccords corrigés

Mbanda est livré ; Owona garde maintenant son corps et sa peinture pendant ses trois combats (**6 tests / 35 assertions**, deux natifs construits propres). Le [C6→C7 sans réinitialisation](qa/captures/campagne-2026-12-24/reprise18-continuite-e0e-c6-c7/REVUE.md) réussit, puis le [C7 natif e0e](qa/captures/campagne-2026-12-24/reprise18-continuite-e0e-ch7/REVUE.md) termine : 488,136 s réelles, 81 repères / 35 976 images, journal propre. Revue partielle révèle foyer / apprenti absent / Kalla masqué. `2342311f` les corrige : **17 tests / 253 assertions**, deux natifs construits complets 1170/960 de 1 690 images, vraie physique, contrôle rendu, sources sans dérive. [Film et limites](qa/captures/campagne-2026-12-24/reprise18-abena-raccord/REVUE.md). Visage blessé trop souriant, gestes de lame et de main, forge / registre / serment restent ouverts ; aucun 18/20. Nouveau contrôle et continu sur 234 en cours.

### 31 décembre — soin de Mbanda livré et raccord caméra vérifié

Le dialogue complet et la remise du linge s’achèvent naturellement ; patient couché, contrôle rendu et caméra du combat suivant conservée, dans les deux formats 1170/960. Source `e0e0df08`, 2 259 images par capture, journaux propres et 12 348 sources non documentaires sans dérive. **42 tests / 474 assertions**, 7 scripts, 55,478 s. [Film, critique et limites](qa/captures/campagne-2026-12-24/reprise18-mbanda/REVUE.md). Le témoin continu 60c préserve toutes les conséquences hors temps +11,461667 s, mais révèle les défauts de regard et de caméra corrigés ensuite ; il reste refusé artistiquement. Le nouveau parcours C6→C7 est en cours, sans fenêtre ni son ; aucune note 18 revendiquée.

### 31 décembre — marque du soin ajustée aux deux corps

La marque suit maintenant les surfaces légères et détaillées du patient, avec origine physique conservée et contrôle signé. **34 tests / 441 assertions** caméra / dialogue / soin passent ; l’avertissement d’insert absent est intentionnel dans son test. Les accessoires sont régénérés à empreinte constante. [Contrat](tech/soin-mbanda.md). Revue native finale et raccord au combat à confirmer, aucun 18/20 automatique.

### 31 décembre — relais dialogue / combat corrigé

Le continu C6 a exposé un retour tardif de dialogue qui réactivait la caméra d’exploration en plein combat. L’entrée en combat suspend maintenant ce retour. **2 tests / 9 assertions**, comparaison avant/après propre ; [preuve et limites](qa/captures/campagne-2026-12-24/reprise18-relais-camera/REVUE.md). La marque du soin doit encore être ajustée au modèle détaillé ; validation native finale en cours. Aucun 18/20 déclaré.

### 31 décembre — regards de Mbanda rendus au dialogue

Le continu `60c24efe` montre Ndèye encore tournée vers le malade pendant l’alerte sur Sadio. La remise du linge libère désormais les deux témoins pour leurs répliques ; le patient reste couché. **12 tests / 252 assertions** ciblés, journal propre, y compris vrai achèvement et pose publiée sur huit images. Le cadrage du combat suivant présente un défaut de relais, reproduit séparément ; correction en validation. Aucun 18/20 acquis.

### 31 décembre — soin de Mbanda intégré, preuves finales en cours

Patient couché et persistant, approche contournant la natte, paumes sur le bras, lueur, retrait / relevé puis réception réelle du linge de Bintou. Matière de Bintou apaisée ; textes et effets conservés, anciens lieux / 2D / reprises couverts. **27 tests / 2 519 assertions**, six scripts, journal propre. [Contrat et limites](tech/soin-mbanda.md). Captures définitives à relancer avec manifeste corrigé, puis parcours continu sur commit ; aucune note 18 revendiquée.

### 31 décembre — banc de budget C6 stabilisé

Le témoin reproduit 62 orphelins ; attendre les attaches différées et les destructions supprime le signalement. **7 tests / 1 843 assertions** inchangés, headless / Dummy / profils QA isolés. [Comparaison](qa/captures/campagne-2026-12-24/reprise18-c6-budget-qa/REVUE.md). Aucun changement de runtime. Soin de Mbanda encore en validation visuelle ; aucune note 18 revendiquée.

### 30 décembre — soin de la sœur vérifié en continuité

C4 complet sur `954c766e` : **364,533 s réelles, 91 repères, 19 696 images**, 14 032 fichiers figés sans dérive. Sauvegarde reconstruite, état identique à `a21f0423` hors temps +9,535 s ; sept textures GPU historiques à la fermeture. C4 2D natif : **40 sauvegardes relues**, journal propre. [Revue ciblée](qa/captures/campagne-2026-12-24/reprise18-continuite-954/REVUE.md). Les défauts du tombeau sont confirmés : tissu et départ d’Aya seulement décrits, prochain lot en préparation.


### 30 décembre — sœur de Kossa : soin joué, validation continue en cours

`954c766e`, avec `c896a3f5` (sonde de contacts incluant les blendshapes) et `dd91852a` (contournement depuis les vrais témoins). Tisane, mains, réveil, retrait et récupération ; Tano dégage l’appui si nécessaire. **51 tests / 3 247 assertions**, 14 032 fichiers figés sans dérive. Deux formats natifs de 645 images et une arrivée nord de 667 images. [Film, preuves et critique](qa/captures/campagne-2026-12-24/reprise18-soeur/REVUE.md). Fermeture étroite / nord : ressources encore utilisées, attribution en cours. Parcours continu C4 lancé sur la même source ; aucun 18/20 revendiqué.


### 30 décembre — sœur de Kossa au repos

`28828f8c` : patiente distincte du frère, couchage / coussin, repos avant/après guérison et au rechargement, sans effet de quête ajouté. **11 tests / 194 assertions**, 9,706 s ; 14 015 fichiers figés sans dérive. Appui réel de tête contrôlé à moins de 6 mm, sans traversée du coussin. Deux états natifs minimisés / muets relus. [Preuves et critique](qa/captures/campagne-2026-12-24/reprise18-soeur-repos/REVUE.md). Le soin joué / la tisane restent en prototype ; le repos seul ne vaut pas scène terminée.


### 30 décembre — fils de Kossa incarné, cadrage vérifié dans le vrai parcours

`ed1d15a8` : enfant au repos avant/après le soin et au rechargement, approche contournant la natte, canalisation depuis les paumes, réveil synchronisé et réaction sobre de la mère. **47 tests / 1 052 assertions**, deux formats natifs de 604 images, C4 2D natif / 41 sauvegardes relues. [Preuves](qa/captures/campagne-2026-12-24/reprise18-enfant/REVUE.md).

La première traversée révélait Sika coupée lors de la réplique de la mère. `a21f0423` recentre les plans concernés depuis les vraies arrivées : **51 tests / 1 733 assertions**, deux formats de 638 images. [Comparaison](qa/captures/campagne-2026-12-24/reprise18-cadrage-kossa/REVUE.md). Nouveau C4 continu terminé : **422,088 s réelles, 92 repères, 19 620 images**, 13 980 fichiers figés sans dérive ; état final strictement identique au parcours précédent, temps compris. Sika reste dans le cadre. [Revue et sauvegarde](qa/captures/campagne-2026-12-24/reprise18-continuite-a21/REVUE.md). Sept textures GPU historiques signalées à la fermeture, non corrigées.

Prochain lot en prototype : sœur malade / tisane / mains sur le front. Le tombeau puis les chapitres suivants restent à reprendre. Matières et animations encore génériques par endroits ; aucun 18/20 global revendiqué.


### 30 décembre — soin d’Adjo, contacts et témoins

`7ccec2d7` joue le soin avec mains mesurées, approche adaptée au vrai départ, lueur douce et retrait ; Ndèye / Tano se placent en retrait et la réplique finale garde le bon corps et son regard. Choix, gains, statistiques, textes, 2D, mouvements réduits et reprises conservés. **25 tests / 644 assertions**, haute qualité **4 / 517** (recoupement), verts. Deux formats natifs de 533 images, vidéo silencieuse de 22,208 s relue ; fermeture étroite 4 objets / 1 ressource encore ouverte. [Preuves et critique](qa/captures/campagne-2026-12-24/reprise18-adjo/REVUE.md). C4 continu depuis la vraie fin QA C3 terminé : 321,161 s, 93 repères, 13 863 fichiers sans dérive, état final identique à C6 hors temps +8,5 s ; C4 2D natif 35,603 s / 40 sauvegardes relues, vert. [Parcours et critique](qa/captures/campagne-2026-12-24/reprise18-continuite-7c/REVUE.md). Les pivots / l’idle et le rire demandent encore du travail artistique ; les deux autres malades et le tombeau restent à reprendre.

### 30 décembre — mère de Kossa adulte, contrôle QA plus strict

`c6be6809` remplace le corps enfant agrandi par un adulte compatible, peau / tenue raccordées et regard vers Sika. Comparatif natif relu ; 54 tests / 4 576 assertions verts. C4 complet depuis la vraie fin QA C3 : 84,367 s, 94 repères, sauvegarde reconstruite, aucune dérive. La 2D native minimisée passe sans erreur de matériau ; les 94 erreurs headless se reproduisent aussi avant correction. Le banc refuse désormais ces faux résultats verts. [Preuves et limites](qa/captures/campagne-2026-12-24/reprise18-kossa-mere/REVUE.md). Prochaine priorité : soin d’Adjo incarné ; le fils malade et plusieurs gestes restent absents. Aucune note 18 revendiquée.

### 30 décembre — premier soin vérifié en continuité, raccord de chute corrigé

**1cb6938d** : la chute montrée enchaîne sur l’appel de Tano, avec texte canonique conservé pour l’historique, la 2D, les passages rapides, les mouvements réduits et les anciennes reprises. **61 tests / 1 501 assertions**, capture du vrai panneau et C3 2D (11,16 s) verts. [Preuves](qa/captures/campagne-2026-12-24/reprise18-chute-narration/REVUE.md).

Le parcours natif **1185cb7b** est terminé, C3 → C4 : **613,225 s**, 173 repères, 13 782 fichiers sans dérive ; deux sauvegardes identiques octet pour octet à 34be, clé et équipe conservées. Le raccord narratif suivant est contrôlé séparément en C3 continu headless, **122,537 s**, 78 repères, état identique hors temps. Limites de cadence et post-traitement documentées, aucun rendu prétendu dans ce contrôle. [Revue native](qa/captures/campagne-2026-12-24/reprise18-continuite-1185/REVUE.md).

Prochains défauts C4 confirmés visuellement : mère de Kossa utilisant le corps enfant de Mariam, malades / soins et tissu au tombeau absents. Aucune note 18 automatique ; chute, chevilles et expressions restent à affiner. Fermetures GPU / objets encore suivies dans les preuves.


### 30 décembre — Tano contourne Sika

`1185cb7b` corrige une traversée réelle du corps de l’enfant pendant l’arrivée du témoin : régression rouge (409 arêtes), puis zéro traversée sur le trajet corrigé. **56 tests / 1 469 assertions**, puis main densifiée **4 / 386**, verts ; preuve native figée relue. [Revue](qa/captures/campagne-2026-12-24/reprise18-tano-trajet/REVUE.md). C3 → C4 en continu depuis la vraie fin QA de C2 lancé sur ce commit, non encore terminé. Didascalie de chute et limites artistiques encore ouvertes. `main` revérifié distant : `c1c889a6`, aucun nouvel apport depuis le contrôle précédent.


### 30 décembre — premier Soin, appuis de Ndèye et place de Tano

Correction des vrais appuis du dos équipé et des pieds ; main libre sous la nuque puis au sol pour le relevé ; arrêt du contact droit avec le chien après la morsure. La revue native a aussi révélé le pied de Tano sur cette main : nouveau placement rapproché, raccordé à la fuite et aux deux retours. Contrôles de contact livrés séparément dans `8c056175`, poses/appuis dans `1de4c75c`. **55 tests / 1 420 assertions** verts ; basses et hautes qualités **4 / 370** chacune, journaux propres. Deux captures natives figées, relues, arrêts QA volontaires. Choix, gains, texte et identités préservés. [Preuves et validation](qa/captures/campagne-2026-12-24/reprise18-ndeye-appuis/REVUE.md). La chute reste raide par moments ; [brief d’animation](art/brief-ndeye-chute-recuperation.md). Aucune note 18 acquise. Continuité de campagne sur le commit du lot encore à vérifier.


### 30 décembre — Aya et la demi-clé

La rencontre au Bassin est jouée : Sika rejoint Aya, le cordon et une seule moitié de clé suivent les vrais os, l’avertissement garde l’objet visible au-dessus du panneau, puis son premier mot reçoit un contrechamp. Retrait hors champ, pas de simulation de tissu annoncée. Textes, effets, âge de Sika et règles préservés. Anciens points de reprise / mouvements réduits / 2D couverts. 10 tests / 255 assertions verts, haut 4 / 193 (recoupement) ; deux formats natifs figés, relus ; C3/C4 3D et C3 2D complets verts. Fermeture GUT haut : 8 instances / 2 ressources, non attribuées. [Preuves et critique](qa/captures/campagne-2026-12-24/reprise18-aya-cle/REVUE.md). Le parcours natif continu sur `34be896b` est terminé : retour au contrôle puis arrivée chez Ahou confirmés, C3 → C4 verts, 13 730 fichiers figés sans dérive, demi-clé et équipe de Sika conservées ; fin C3 identique à la référence hors temps +11,155 s. [Continuité](qa/captures/campagne-2026-12-24/reprise18-continuite-34be/REVUE.md). Fermeture native 7 textures, non corrigée.

### 30 décembre — continuité de la Source et raccord des gestes

La continuité C3 → C4 sur `93ea335f` est terminée : 13 670 fichiers figés sans dérive, deux parcours verts, 179 repères, 634,265 s réelles ; deux sauvegardes reconstruites, l’équipe de Sika conservée lors du retour à Kamé. Fermeture native : 7 textures, non corrigée. Revue ciblée, sans note 18 acquise : Kossa et le tombeau gardent des actions seulement décrites ; les appuis couchés de Ndèye restent à isoler et corriger. [Preuves](qa/captures/campagne-2026-12-24/reprise18-continuite-93ea/REVUE.md).

`6e6c393c` corrige l’enchaînement de deux gestes du héros depuis le signal de fin : régression rouge sur le moteur antérieur, puis 4 tests / 31 assertions verts en 2,754 s avec profil effectivement créé. Le premier lancement dont le répertoire QA était refusé par le sandbox est conservé comme historique et remplacé par cette reprise autorisée. [Preuves](qa/captures/campagne-2026-12-24/reprise18-raccord-prises/REVUE.md).

_Mis à jour le 2026-12-30._


## Opération 18/20 — accueil à la Source

Buste de Ndèye orienté vers Sika, portraits plus doux ; vues de jour, soir et nuit contrôlées. Cible **24 tests / 12 924 assertions**, haut **1 / 22**, verts ; C3/C4 3D **45,10 / 54,95 s**, C3 2D **8,56 s** verts. Preuves `reprise18-source-accueil/`. Le réveil et la prise du cordon par Aya restent à incarner : environ 4,6 m entre les corps, aucun contact réel. Aucun 18/20 acquis.

Continuité **1fae3b37** depuis le point QA de fin C1 : C2 → C3 verts, **13 634 fichiers sans dérive**, 163 repères, **549,605 s réelles** ; fin C2 identique hors temps +0,141667 s. Deux sauvegardes reconstruites, clés intactes, Sika niveau 3 puis 7. Preuves `reprise18-continuite-1fae/`.

## Opération 18/20 — confidences de Tidiane

Les trois corps de dialogue regardent maintenant Kamé ; celui de veille conserve le même point / orientation après la dernière confidence. Portraits des questions et du doute, souvenirs de Nalé / Alma et indices conservés. Cible **25 tests / 414 assertions**, haut **2 / 168** verts ; sauvegardes et mouvements réduits dans deux formats. C2 3D **41,24 s**, 2D **12,06 s** verts. Film construit de 710 images revu, continuité figée encore requise. Preuves `reprise18-tidiane-veille/`. Forge : essais non retenus, contact existant conservé. Aucun 18/20 attribué.

## Opération 18/20 — continuité et refuge

Premier réglage local du refuge : blancs de Sékou atténués, ambiance chaude conservée ; C1 complet **20,07 s**, vert, trois vues natives relues avec le panneau réel. Peau encore orange et bol / couverture seulement décrits : scène non terminée. Preuves `reprise18-refuge-lumiere/`. Second contrôle `1548593a` clos : **23/24**, C10 seul rouge. Marge d’approche du secret corrigée dans **8123b471** ; confirmation figée C10 **108,30 s**, 13 609 fichiers sans dérive, vert avec secret et trois feux. Aucune exigence retirée. Trois sauvegardes continues reconstruites, clés et progression intactes.

## Opération 18/20 — premier lot du prologue

Aya a maintenant son vrai corps 3D à sa première prise de parole, après l’appel de Fatou ; deux visages au-dessus du panneau, sans changer l’héroïne ni la 2D. Mains de Nalé / Alma : base stable, doigts préparés, approche et retrait dégagés ; 66 poses mesurées, zéro traversée d’arête détectée dans les deux sens. Le raccord de la clé cadre Nalé, avec toute sa tête dans le 16:9. Durées, positions finales, textes, choix et effets conservés.

Cible **68 tests / 856 assertions**, haut **7 / 471**, verts ; prologue 2D complet **7,85 s**. Films construits des deux mains et d’Aya revus ; continuité `1548593a` prologue → C1 → C2 exécutée : trois phases vertes, 206 repères et 13 578 fichiers sans dérive ; revue artistique encore partielle. Preuves `reprise18-prologue-famille/`. Limites : expressions / doigts stylisés, faiblesse de Nalé et épuisement de Fatou à reprendre en contexte ; ouverture / arrivée d’Aya non animées, blancs forts aux Portes, sept textures à la fermeture. Aucun 18/20 acquis.

Toute la campagne : premier contrôle **23/24 parcours verts sur 5d6cbaac**, sources inchangées ; seul échec, conducteur C12 revenant dans la pierre après le geste. Correction **e1dba4fb**, 19 tests / 74 assertions, puis C12 complet sur **13 549 fichiers figés sans dérive**, **23,58 s**, vert. Rapport initial rouge conservé. Programme `docs/tech/operation-18-campagne.md`, preuves `reprise18-etat-initial/` et `reprise18-conducteur-tombeau/`. Même branche / PR #431, sans fusion ; headless / Dummy, natifs minimisés / muets, WIP tiers préservés.

## Antichambre / Ngono — finition de la prise et des appuis

Intervention en course, lame sous l’épaule, pas tardif de Kamé, recul animé d’Ebongué ; raccord d’Essomba conservé. Châle dédié ajusté, vrais pieds / crâne / main libre près du tapis, main droite tenue sans traversées aux instants contrôlés. Approche au-dessus puis descente, visage au-dessus du vrai panneau aux deux formats et immobilité des corps après leur mort. Histoire et gains conservés.

Cible **22 tests / 455 assertions**, normale et haute, verte ; film construit v11 de **902 images / 37,583 s** revu. Données / taille / droits / modèles / traduction et 11 tests Python contrôlés. Limites : chute / visages stylisés, sept textures à la fermeture native ; haut : 4 ObjectDB / une ressource à la fermeture. Continuité palais **5d6cbaac**, 13 528 fichiers sans dérive, bot 1 295,59 s / 98,89 s réelles, deux sauvegardes reconstruites ; état final identique hors temps −0,083333 s. Film continu de 2 796 images revu aux moments critiques et jusqu’au dialogue suivant. Régressions finales **89 scripts / 516 tests / 14 283 assertions verts**, quatre processus (test original de fin de combat isolé ; intermittence monolithique non résolue), 4 avertissements / 4 dépréciations GUT, 14 ObjectDB à la fermeture du second lot. Preuves `reference-ngono-surfaces/`, fabrication `art/animation/ngono_chale/`. Même branche / PR #431, aucune fusion ; profils isolés, Dummy, captures minimisées ; WIP tiers inchangés.

## Premier soin de Sika — appuis et témoin corrigés

La pose enfant reste celle de ses 12 ans. Jambes / tissu hors terrain, crâne de Ndèye abaissé (environ 107 → 27 mm), relevé protégé et paumes de Tano sur cuisse / flanc, sans traversée d’arêtes ; libération avant le pivot de fuite. Le vrai dialogue suivant garde les trois visages au-dessus du panneau, aux deux formats. Histoire, durées et gains conservés.

Régression sur données a36 : **0/2 tests, 127/148 assertions** ; candidat **36 tests / 1 125 assertions verts**, surfaces haute qualité **166 assertions vertes**. Capture native finale 653 images relue jusqu’au premier choix, minimisée dès création, Dummy ; fermeture encore 4 ObjectDB / une ressource sur la dernière prise. Source, mesures, captures et limites : `reference-premier-soin-surfaces/`. Continuité C3 confirmée sur **1a716b24** : 13 490 fichiers figés, zéro dérive, 112,57 s réelles, sauvegarde finale identique octet pour octet à 843 et deux reconstructions valides. Sept textures à la fermeture native. Antichambre / Ngono : lot plus récent en tête de ce dossier. Même branche / PR #431, aucune fusion ; WIP tiers préservés.

## Tamo / Essomba — versions livrées et parcours continus vérifiés

Soin de Tamo : préparation aux mains basses, contact sur la blessure, appuis et robe corrigés jusqu’au relevé, récupération puis retour au dialogue. Essomba : vraie anatomie gauche d’Akissi, deux pulpes sur les paupières, approche dégagée puis fermeture, retrait avant relâchement des doigts et recueillement commun avec Kamé. Source Essomba **415ff467**, Tamo **38d7c5ec / e3d9e29c** ; fabrication et limites dans les dossiers artistiques.

Validation **86 scripts / 499 tests / 13 949 assertions verts par processus séparés**, couverture exacte. Réserve : blocage intermittent du test de fin de combat dans la reprise monolithique ; trois reprises isolées du fichier original vertes. Cause non démontrée, pas de correction revendiquée. Quatre avertissements / quatre dépréciations GUT, 15 ObjectDB à la fermeture d’un lot ; sept textures à la fermeture de capture du palais. 11 tests Python i18n, données / taille / droits / modèles / traduction contrôlés.

Deux parcours sur les mêmes **13 448 fichiers / assets figés de 415ff467**, aucune dérive : C10 **5 227,68 s bot / 251,73 s réelles**, sauvegarde finale identique octet pour octet à e3d9 ; palais **1 295,67 / 102,49 s**, tous champs identiques à 2b0 hors temps +0,783333 s (geste allongé de 0,8 s moins un pas de simulation). Quatre enveloppes / reconstructions valides. Films revus aux fenêtres critiques et jusqu’aux dialogues suivants ; preuves `reference-tamo-robe/continuite-415f.json` et `reference-essomba-doigts/`. Visages / peaux et coude d’Akissi restent stylisés : aucune note 18/20 automatique et aucune validation mobile ou sonore.

Même branche / PR #431, aucune fusion. Tests headless / Dummy, natifs minimisés dès création et muets ; profils QA isolés, sauvegarde personnelle et volume système préservés, WIP des autres intervenants intact. Les entrées suivantes gardent l’historique des états provisoires, remplacés par ce bilan.

## Essomba — deux pulpes, retrait dégagé et appuis réels

Dérivé de main gauche d’Akissi à 43 os / 21 024 triangles, corps et texture conservés, poignet fermé contrôlé indépendamment. Index / majeur mesurés sur les vrais triangles ; animation de repos figée pendant le contact pour supprimer le flottement du mode joué. Approche / pose / fermeture différées, retrait de 6 cm avant libération, appuis opt-in de 16 points de chaussure. Prise +0,8 s ; textes, choix et conséquences préservés. Régression ancienne main 137/157 assertions ; cible exhaustive 157/157, puis geste + arbre QA exact 520/520 ; trajectoire indépendante **81 instants / 877 assertions**, verte.

Film cible de 472 images / 19,667 s relu entièrement à 0,5 s et aux contacts : geste sans texte, maintien, retrait et recueillement commun visibles. Coude anguleux, visages et peaux restent des limites ; sept textures GPU à la fermeture de capture, non déclarées corrigées. Suite complète et continuité figée du nouveau lot encore en validation. Preuves `reference-essomba-doigts/`, fabrication `art/animation/akissi_mains/LIVRAISON.md`. Aucun 18/20 automatique. Même branche / PR #431, aucune fusion ; headless / Dummy et natifs minimisés / muets.

## Tamo — soin et récupération vérifiés en parcours continu

Dérivé de Sika avec 15 correctifs géométriques de tissu, deux formes actives au plus ; corps au repos / UV / os / quatre animations / textures conservés. Appuis de surface et préparation aux mains basses livrés séparément. Suite **84 scripts / 495 tests / 12 657 assertions**, 293,373 s, verte ; cible finale **41 tests / 894 assertions**, 11 tests Python i18n verts. Relevé indépendant de 47 instants : −1,14 mm au pire.

Continuité **e3d9e29c** depuis fin exacte C9 : **13 416 fichiers / assets figés**, zéro dérive après ; **5 227,68 s bot / 252,30 s réelles**, session valide, aucune erreur / alerte détectée. Enveloppe finale strictement identique à 6cf, temps de jeu et checksum compris ; deux reconstructions valides. Film de **971 images / 40,458 s** relu sur le soin, le relevé, les répliques, le retour avec Tamo visible et le dialogue suivant. Preuves `reference-tamo-robe/continuite-e3d9.json`. Matières et visages génériques restent perfectibles ; aucune note 18/20 automatique. Main d’Akissi : lot plus récent en tête de ce dossier. Même branche / PR #431, aucune fusion ; profils QA / Dummy, natifs minimisés et muets.

## Tamo — appuis de surface et mains différées

Chevilles recalibrées, enveloppe opt-in de 52 vrais sommets pour garder les pieds hors du terrain durant les transitions ; pose de préparation aux mains basses, puis contact sur la blessure. Même durée, règles et textes. Régression **261/314**, candidat **314/314** ; suite **9 scripts / 28 tests / 673 assertions**, 51,490 s, verte. Film construit de 529 images relu sur toute la séquence ; ce n’est pas encore une nouvelle continuité figée par commit. Preuves `reference-tamo-appuis/`. Robe et main d’Akissi encore en finition, aucune note de qualité déduite des tests. Headless / Dummy, natif minimisé et muet, aucune fusion.

## Références Tamo / Essomba — recueillement visible, finition artistique en cours

Le retrait d’Akissi se termine par un redressement retenu ; Kamé relâche les bras. Un plan commun conserve les deux têtes et le visage d’Essomba, corps / paupières / immobilité inchangés. Prise de 3,2 s au lieu de 2,2 s : une seconde de silence ajoutée ; aucun texte, choix, gain ou état narratif changé. Régression **66/84**, candidat **84/84, 2,502 s**. Film construit de 453 images relu sur le retrait et le tableau final ; 8 593 fichiers de runtime / données / assets de la copie comparés sans dérive. Preuves `reference-recueillement/`.

Première suite de **82 scripts / 484 tests : 483 verts**, un échec de texture 2D sous Dummy ; trois reprises isolées vertes puis second passage intégral **484/484 tests, 12 145 assertions, 280,687 s**, vert. Intermittence initiale non déclarée corrigée. Continuité **2b0cb57b** terminée : 13 374 fichiers / assets figés sans dérive ; palais **1 294,89 s bot / 102,02 s réelles**, session valide, deux reconstructions valides. État final identique hors temps de jeu **+1 s**, attendu. Film de 522 images relu jusqu’au dialogue d’aube ; sept textures GPU à la fermeture. Branche `codex/kelenga-arrivee-tribut`, PR #431, aucune fusion ; headless/Dummy, natifs minimisés / muets.

Le lot émotionnel précédent reste validé : soulagement retenu de Tamo après le contact, concentration puis douceur de Sika, mort d’Essomba sans respiration perpétuelle ; **81 scripts / 482 tests / 12 061 assertions**, verts. Continuités 6cf de C10 et du palais sans dérive, états finaux strictement identiques aux références et quatre reconstructions valides (`reference-emotions/`).

Les scènes ne sont pas déclarées abouties. Le rig cinq doigts séparés d’Akissi, testé dans une copie indépendante, réduit les écarts aux paupières mais garde une pose trop crispée : non intégré. Modèle partagé inchangé. Pour Sika, relevé réel : 165 sommets de tissu sous le sol, jusqu’à 9,5 cm ; correction de robe en préparation, sans déplacer mains ni appuis. Pas de note 18/20 déduite des tests.

## Akissi — vraie peau plutôt que repère de poignet

Contrôle UV / triangles : ancien écart aux paupières 63/68 mm et pénétration locale 33 mm ; candidat 26,3/14,7 mm, paume 5,4 mm, pénétration échantillonnée 2 mm. Index / pouce existants ouverts, deux prises recalibrées ; aucun GLB modifié. Régression finale 57be **89/105**, candidat **5 tests / 105 assertions**, quatre modes. Prises natives normales / sans texte relues, doigts encore trop massifs : scène non déclarée aboutie. Anciennes assertions de hauteur remplacées par les yeux réels. Suite élargie relancée après défaut de profil QA ; continuité finale à produire. Preuves `reference-akissi-peau/`, demande artistique actualisée.

## Essomba — coiffure et visage dans le cadre d’ouverture

Caméra relevée et champ 54°, axe horizontal conservé. Régression sur 57be **40/48**, candidat **48/48**, deux formats paysage et quatre instants sur la tête déformée. Natif 16:9 relu ; preuve `reference-essomba-cadrage/`. Ce lot valide le cadrage d’ouverture, pas le contact encore expérimental de la main ni une nouvelle continuité complète.

## Paupières — libération des prises dans n’importe quel ordre

Les prises superposées ne rétablissent plus chacune un ancien instant : un propriétaire actif conserve sa fermeture, le dernier rend la vraie valeur d’origine. Tableaux et répliques de Ngono partagent cette règle ; tweens, reprises et mode réduit conservés. Le nettoyage Akissi revient à 0 au lieu de 0,2. Ciblé **3 scripts / 26 tests / 698 assertions, 8,950 s**, vert ; premier lancement incomplet après erreur d’indentation rejeté. Preuves `reference-paupieres-prises/`. Le contact de main reste un défaut distinct en cours de correction ; aucun nouveau verdict global vert avant sa validation.

## Contrôle ciblé du palais — mesure corrigée, nettoyage à reprendre

Une sélection différente du palais a exposé deux résultats rouges malgré la suite élargie précédente : contact mesuré depuis la tête avant déformation, et paupières restant à 0,2 après nettoyage de prises superposées. La mesure utilise désormais le repère réellement publié, avec la même tolérance de 4 cm ; le défaut de mesure ne doit pas être présenté comme une main ayant reculé. Le nettoyage des paupières est un défaut distinct en cours de correction ; aucun nouveau verdict global vert n’est avancé avant cette reprise.

## Essomba — témoins attentifs dès le dernier souffle

Akissi et les vrais compagnons visibles regardent le roi dès les derniers instants, avec réaction sobre, sans équipe imposée. Le geste suivant reprend la position, l’orientation et la posture ; inclinaison réelle du visage également contrôlée au raccord. Mode réduit instantané conservé. Régression finale sur 76b3 **68/88**, candidat ciblé **4 tests / 94 assertions** ; suite **76 scripts / 468 tests / 11 869 assertions, 253,027 s**, verte, quatre avertissements GUT / quatre dépréciations / 14 ObjectDB connus. Films construits de 429 images avant / après ; fermeture du conducteur final propre. Preuves `reference-essomba-attention/`. Main d’Akissi, cadrage initial, expressions et lumière restent ouverts ; continuité du nouveau lot au palais encore requise.

## Lueur de soin — mouvements réduits, passage rapide et reprise

L’effet était construit avant la pose finale et flottait environ **51 cm** au-dessus de sa cible. Il suit maintenant le squelette après déformation et regarde la caméra depuis ce point ; effet / connexion détruits avec la scène. Régression sur 1404 **3/9**, candidat : trois écarts mesurés nuls, orientation / destruction contrôlées. Comparaison native contrôlée de 12 images avant / après ; caméra diagnostique explicitement distinguée du mode joué. Film normal complet de 529 images relu sur le contact et le retrait, fermeture propre.

Suite finale **76 scripts / 467 tests / 11 829 assertions, 274,297 s**, verte ; quatre avertissements GUT, quatre dépréciations et 14 ObjectDB connus. Données / taille / droits contrôlés, WIP protégé inchangé. Preuves `reference-soin-ancrage/`. Continuité **76b3cd11** confirmée : deux copies de 13 303 fichiers figés, zéro dérive, C10 **5 227,68 s bot / 314,53 s réelles**, C3 **1 795,18 / 203,13 s**. Sessions valides, contenus finaux strictement identiques aux références, quatre reconstructions valides. Films continus relus aux fenêtres critiques ; aucun avertissement de ressources à la fermeture. Peau très chaude, vêtements et figures restent perfectibles. Les réactions d’Essomba préparées ensuite sont exclues de cette validation.

## Ressource artistique à produire — robe de Sika

Demande précise préparée dans `art/animation/sika_agenouillement/DEMANDE-ARTISTIQUE.md`, avec commit, modèle et empreinte source. Le tissu entre les genoux et aux chevilles reste trop rigide pendant la descente et le relevé. Livrable dérivé limité, poids / topologie à contrôler, vraies prises Godot, budgets et contacts existants à préserver ; aucun GLB partagé modifié. Ce document est une demande de ressource, pas une amélioration visuelle déjà intégrée. Les demandes de main d’Akissi et châle de Ngono restent ouvertes.

## Soin de Tamo — intention et silhouettes

Sika suit la plaie avec une inclinaison de tête limitée à 12° ; buste plus droit de 6°, épaules préparées pour conserver les contacts. Essai trop penché rejeté visuellement ; correction isolée du buste rejetée après régression de paume. Échantillon du haut des têtes : **3,3 / 5,0 cm** de séparation normal / réduit contre environ 1,2 cm avant ; mesure bornée, pas une preuve exhaustive de collision. Les paumes restent à **0,2–3,6 mm**. Régression finale sur 1404 **11/17**, candidat ciblé **31 tests / 648 assertions, 47,001 s**, vert. Film natif final de 529 images relu sur le geste et le raccord. Preuves `reference-tamo-attention/`. L’ancrage de lueur en mouvements réduits est un défaut distinct à corriger ; vêtements, accessoires, lumière et expressions restent ouverts.

## Regard — repère de tête joué

Les iris lisaient une pose antérieure à la retouche de dialogue. Ils utilisent désormais le repère publié après déformation, sur les visages HD et projetés ; cibles et rotations de tête conservées. Régression sur 1404 : deux tests rouges, 8/10 assertions ; candidat 10/10. Dans le soin réel construit, 508 échantillons : écart médian de regard **0,13074 → 0,00456** en coordonnées shader, orientation de tête inchangée. Film natif de 529 images relu sur l’écoute, gain fin et cheveux encore masquants ; expressions non déclarées abouties.

Suite finale **74 scripts / 465 tests / 11 797 assertions, 236,382 s**, verte ; quatre avertissements GUT, quatre dépréciations, 14 ObjectDB connus. Données / taille contrôlées ; WIP protégé inchangé. Preuves `reference-regard-pose/`. Continuité **e2b7cee6** confirmée : 13 277 fichiers figés, zéro dérive, C10 **5 227,68 s bot / 300,03 s réelles**, session valide, contenu final strictement identique à 1404 et deux reconstructions valides. Film continu de 971 images relu sur l’écoute 10–14 s ; aucun avertissement de ressources à la fermeture. Les parcours 1404 ci-dessous ne contiennent pas ce correctif.

## Soin de Tamo — vraie géométrie des mains et relevé lisible

Les paumes passent d’environ **5 cm d’air à 0,2–3,6 mm** du vêtement, lecture automatique / mouvements réduits, pouce et doigts contrôlés. Repères du vrai modèle, normales des côtes, épaules préparées, direction des doigts explicite, pouce autour d’un axe mesuré ; aucun GLB, os ou identité changé. Outil de calibration reproductible. Retrait / appui plus droits : séparation des têtes au relevé **34,3 cm sur 9a4 → 31,8 cm dans notre prototype rejeté → 40,1 cm** corrigés. Durées, choix, gains et règles conservés.

Première calibration globale rejetée après deux régressions serment / couronnement ; limitée aux contacts de surface concernés. Appoint de soin derrière la plaie reproduit puis corrigé ; premier essai visible trop fort à 0,35 rejeté, réglé à **0,10**. Macro sans effet avant/après, même caméra diagnostique ; film construit final relu jusqu’au dialogue et au contrôle. Preuves `reference-tamo-peau/`.

Régressions finales sur 9a4 : **153/163 assertions, deux tests rouges sur douze**. Candidat : **33 tests / 535 assertions**, puis **70 scripts / 443 tests / 11 387 assertions, 194,897 s**, tous réussis à cadence libre. Quatre avertissements GUT, quatre dépréciations et 14 ObjectDB connus. Aucun avertissement de ressources à la fermeture du film final ; les macros en ont encore. Données / taille / droits contrôlés ; WIP cheveux et 11 imports audio préservé ; main distant toujours c1c889a6.

**La référence complète n’est pas déclarée achevée** : bandeau d’objectif, déformations de vêtements, accessoires, écoute de Sika après le relevé, expressions et lumière générale restent à reprendre. Continuité 1404 maintenant vérifiée : C10 **5 227,68 s bot / 211,33 s réelles**, palais **1 293,89 / 84,30 s** ; 13 264 fichiers figés, zéro dérive, sauvegardes finales strictement identiques aux références, quatre reconstructions valides. Films de soin, serment / Ngono et Essomba relus aux fenêtres critiques ; châle, mains d’Akissi et expressions restent ouverts. Le bandeau du banc construit ne domine pas le soin continu du soir. Détail `reference-tamo-peau/continuite-1404.json` ; aucune note de 18/20 automatique.

## Confirmation de continuité Tamo — commit 9a4c8d67

Suite complète à cadence libre : **69 scripts / 440 tests / 11 337 assertions, 187,61 s**, tous réussis ; quatre avertissements GUT, quatre dépréciations, 14 ObjectDB connus. Le conducteur borné termine l’enchaînement qui avait dépassé les premiers délais. Aucun échec initial effacé.

Parcours C10 depuis la vraie fin C9 : **5 227,68 s bot / 206,88 s réelles**, session valide, aucune erreur du bot. **13 238 fichiers** correspondant aux blobs Git avant exécution et zéro dérive après. Par rapport à 00ff655a, seul `play_time` varie de **+0,06 s** ; enveloppes et reconstruction GameState valides sans écart. Film continu de 971 images relu sur le soin, le relevé, les paroles et le raccord Bilong ; fermeture native : **34 ObjectDB / douze ressources**. `reference-tamo-base/continuite-9a4.json` conserve les preuves. Contact réel des paumes toujours ouvert ; prototype de calibration dans une copie séparée, non livré.

## Soin de Tamo — base stable pendant le geste et le tableau

Le nouveau test lit réellement la prise puis maintient le tableau : ancien code **6b4a7e1d, 109/113 assertions**, rouge (jusqu’à **18,2 cm** à droite), candidat vert. Base de repos tenue sur les seules prises Tamo, arbre de locomotion conservé et vitesse rendue à la libération ; appui rapproché de 2 cm et buste moins penché. Les premières postures qui rapprochaient trop les fronts sont rejetées. Respiration, durée, identité, histoire et gains conservés.

Validation déterministe headless / Dummy : **69 scripts / 440 tests / 11 337 assertions, 86,59 s**, tous réussis ; quatre avertissements GUT, quatre dépréciations, 18 ObjectDB à la fermeture. Première suite à cadence libre interrompue au délai de **300 s**, pas comptée comme réussie ; sortie de combat isolée verte. Après attente QA bornée sur les images physiques, enchaînement soin → sorties de combat à cadence libre : **14 tests / 163 assertions, 17,362 s**, tous réussis. Relecture native de 529 images / 22,04 s, scène terminée, caméra / panneau réels, fenêtre minimisée et MP4 sans son ; fermeture : 24 ObjectDB / six ressources. Preuves `reference-tamo-base/`.

**Le soin n’est pas terminé visuellement.** Mesure indépendante finale sur la même image des deux corps : paumes à **51,5 / 51,4 mm** du vêtement ; repères à **77,4 / 78,4 mm**. L’impression de mains flottantes est donc un défaut visible confirmé, malgré les tests IK verts. Calibration des vraies paumes et de la surface à poursuivre ; vêtements au relevé, bandeau d’objectif, expressions et éclairage restent ouverts. Le prochain parcours continu devra identifier le commit livré.

## Main d’appui de Ndèye — surface réellement posée

Repère mesuré sur le GLB existant et ouverture douce du pouce pendant l’appui. Mains, doigts et os ne sont pas remplacés ; le buste n’est pas abaissé. Trois phases (chute, soin, reprise) partagent la nouvelle hauteur d’appui. Repères chargés une fois, ouverture pondérée par le contact, autres corps inchangés par défaut.

Même régression finale sur **8439758c : 19/24 assertions**, rouge ; candidat **24/24**, soin / relevé / mouvements réduits / libération. Un premier contrôle à 8 mm était trop permissif ; resserré à **2 mm**, puis pouce revu à 35 degrés. Peau à 7,5 s : minimum **−48,4 mm → +0,55 mm**. Propositions qui laissaient le pouce ou les doigts sous le sol écartées. Macro de diagnostic avant/après distincte de la vraie caméra ; vrai film 7,5–11 s relu chaque 0,5 s. Preuves et calibration reproductible `reference-gorge-main/`.

Suite finale **67 scripts / 424 tests / 11 281 assertions, 189,058 s**, tous réussis ; quatre avertissements GUT, quatre dépréciations et 14 ObjectDB connus. Banc construit : 653 images, arrêt au premier choix ; quatre ObjectDB et une ressource à la fermeture. Continuité **6b4a7e1d** terminée depuis la vraie fin C2 : **1 795,18 s bot / 117,62 s réelles**, 13 227 fichiers figés sans dérive ; sauvegarde finale strictement identique à 8439758c, play_time inclus, reconstruction sans écart. Film continu relu de 7,5 à 10,5 s ; sept textures GPU à la fermeture. Tête, talons, mains de Tano en suspension, rigidité du vêtement et ressources artistiques restent ouverts. Main d’Akissi non déclarée parfaite. Main distant revérifié : toujours **c1c889a6** ; WIP cheveux / 11 imports audio préservé.

## Validation des références et prochain défaut mesuré

Sur **8439758c**, **66 scripts / 423 tests / 11 257 assertions, 178,552 s**, tous réussis ; quatre avertissements GUT, quatre dépréciations, 14 ObjectDB connus. Deux parcours C3 depuis la même vraie sauvegarde QA de fin C2 : référence **432b2bd3**, **1 801,53 s bot / 115,70 s réelles** ; corrigé **8439758c**, **1 795,18 / 115,82 s**. Deux sessions valides, bot sans problème ; seules **6,3567 s de play_time** diffèrent après retrait de la description répétée. Tous les autres champs sont identiques, enveloppes et reconstructions GameState sans écart. Copies figées 13 192 / 13 213 fichiers, zéro dérive ; sept textures GPU à chaque fermeture. Preuve `reference-gorge-cadre/continuite-843-432.json`. Film continu à relire.

La mesure des vraies surfaces de Ndèye révèle une limite des anciens tests sur les os : des doigts de la main d’appui descendent à **−4,84 cm** malgré un contact de paume valide. Reconstruction de skinning contrôlée au repos, erreur maximale **0,095 mm**, aucune liaison manquante. Nouveau test de surface **6/8 assertions**, rouge sur les doigts ; calibration du repère de paume en cours, sans abaisser tout le corps. Pas de nouvelle ressource artistique ni de modification d’identité.

## Premier Soin de Sika — visage et contact dans le même cadre

Deux plans et l’insert du Soin recadrés : le visage de Sika n’est plus coupé pendant le contact, Tano ne domine plus le premier plan. Premier essai rejeté car trop distant malgré le test vert ; second resserré après comparaison native. Poses, trajectoires, contacts et durées inchangés.

Régression à deux formats : **53/62 assertions avant, 62/62 après, 2,480 s**, contacts réels toujours <2,5 cm. La fixture de clôture a été corrigée séparément pour éviter une erreur de runner nul et un faux jingle. Film 4,5–8 s relu chaque 0,5 s, natifs 120 / 180, `reference-gorge-cadre/`. **2 127 données et 1 829 fichiers de code ≤400 lignes** vérifiés. Suite élargie et parcours C3 depuis C2 à lancer sur le commit livré ; matières, maillage et précision des appuis restent à contrôler. Pas de note automatique de 18/20.

## Premier Soin de Sika — geste avant réaction, sans répétition

Le Soin vu en entier enchaîne maintenant sur la découverte des mains ; la didascalie ne raconte plus la plaie après sa fermeture. Texte canonique, historique, 2D, passage rapide et mouvements réduits conservés. Une option existante de mise en scène, aucun dialogue réécrit ni gain changé. Régression **3/4 tests, 9/12 assertions avant ; 4/4, 12 après**. Suite élargie **65 scripts / 422 tests / 11 195 assertions, 177,442 s**, verte ; quatre avertissements GUT, quatre dépréciations et 14 ObjectDB connus. Banc 744 → 653 images, arrêt volontaire au premier choix ; 4 ObjectDB / 1 ressource à sa fermeture. Revue du raccord 6–14 s toutes les 2 s ; `reference-gorge-narration/`. Cadrage du visage au contact encore rouge, lot suivant.

La continuité Tamo de **00ff655a** est terminée : **5 227,62 s bot / 206,89 s réelles**, 13 199 fichiers figés, zéro dérive, payload exactement identique à 432b2bd3. Enveloppe valide et reconstruction GameState sans écart ; natifs 24 / 72 / 936 relus. Palais sur **432b2bd3** également validé, sauvegarde reconstruite sans écart. Preuve `reference-tamo-preparation/continuite-00ff-432.json`. Les ressources artistiques des mains et du châle restent nécessaires ; ces validations ne valent pas une note de 18/20.

## Soin de Tamo — arrêt d’appui avant la descente

Le banc révélait environ 18 cm d’avance pendant l’agenouillement et un début de contact prématuré. Approche jusqu’à 0,65 s, descente arrêtée jusqu’à 1,5 s, puis contact complet à 2 s ; durée totale 4,4 s conservée. Flexion du buste et de la tête allégée dans le soin et sa reprise pour séparer les fronts sans casser le contact. Positions finales, récit, gains et règles inchangés.

Régression avant : **7/8 tests, 102/106 assertions**. Après correction et ajout du contrôle des têtes : **8/8, 107 assertions**. Suite élargie **64 scripts / 418 tests / 11 183 assertions, 207,855 s**, verte ; quatre avertissements GUT, quatre dépréciations, 15 ObjectDB à la fermeture. Le nouveau test termine ensuite explicitement sa prise avant destruction ; contrôle ciblé refait, sans revendiquer une correction globale de fuite. Sonde du mouvement des têtes : minimum **29,4 cm** entre repères de visage ; mesure de diagnostic, pas un test vert. Natifs et film de préparation relus, `reference-tamo-preparation/`.

Continuités de **432b2bd3**, 13 192 fichiers Git figés par copie, zéro dérive : C10 depuis fin C9, **5 227,62 s bot / 306,67 s réelles** ; palais depuis vraie sortie du siège, **1 293,89 / 94,83 s**. Deux sessions valides, bot sans problème ; payloads strictement identiques aux références précédentes. Films des mains / du serment / du retrait relus par fenêtres ; châle de Ngono rigide et main d’Akissi restent ouverts. La nouvelle préparation n’est pas incluse dans ces deux anciennes continuités : nouvelle continuité à lancer après commit.

## Soin de Tamo — continuité de caméra corrigée

Les coupes inversaient Sika / Tamo et un repère de visage sortait du cadre utile. Même axe conservé du soin aux premières paroles, cadre d’approche relevé et élargi, mains dégagées ; figurants distrayants écartés par composition. Positions, contacts, durées et récit inchangés. Premier candidat rejeté après capture : Sika cachait les mains malgré un test vert.

Régression réelle à deux formats : **89/100 avant, 100/100 après**. Suite élargie **64 scripts / 417 tests / 11 176 assertions, 206,998 s**, tous réussis ; quatre avertissements GUT, quatre dépréciations et 14 ObjectDB connus. Données / taille / droits : **2 127 / 1 827 ≤400 lignes / 2 922 assets couverts par 391 motifs**, réussis. Captures construites Tamo avec / sans texte : **529 images chacune** ; mouvement 0–9,5 s revu toutes les 0,5 s, panneau réel. Preuves `reference-tamo-axe/`. Pas de conclusion de fluidité humaine.

Essomba sans texte : **429 images**, fin atteinte ; fenêtre 12–17 s relue chaque seconde. Le conducteur v1 accédait au panneau avant `add_child` : arrêté puis corrigé, défaut de conducteur, pas du jeu. V2 conserve les sept textures GPU à la fermeture. La main d’Akissi reste raide ; le brief artistique demeure requis. Peau de Tamo et blancs ne sont pas déclarés finis. Continuités figées sur le nouveau commit à lancer avant clôture.

## Reprise de la mission complète — priorité Tamo / Essomba

Main revérifié : toujours **c1c889a6**, aucune nouvelle correction de Claude depuis le dernier contrôle ; les GLB déjà portés ne sont pas remplacés. Relecture critique : les scènes de référence ne sont pas déclarées abouties. Captures actuelles : blanc de Sika encore trop lumineux, peau de Tamo trop orangée, arrière-plan de soin distrayant ; main d’Akissi encore fermée malgré le contact.

Défaut commun reproduit puis corrigé : l’appoint de `ScenePerformance` n’était pas reconnu par la charte, qui ajoutait une seconde lampe. Natifs 24 / 72 : **0,70 avant / 0,45 après** ; dialogue 216 inchangé à 0,25 et contour à 0,60. Un nom de nœud suffit, aucun réglage de lieu, texture, heure ou météo changé. **1 test / 7 assertions** vert après quatre assertions rouges ; **63 scripts / 416 tests / 11 076 assertions, 183,182 s**, tous réussis, quatre avertissements GUT, quatre dépréciations et 14 ObjectDB connus. Tamo 529 images avant / après ; Essomba 429, contact 360 revu, sept textures GPU à la fermeture du palais. Preuves `reference-appoint-unique/`.

Réduction d’appoint seule et essai d’étalonnage temporaire écartés. Masque réel de Tamo vérifié : mains entièrement reconnues comme peau, avant-bras partiels (bracelets / vêtement inclus), cible cacao inchangée. Aucun repeint arbitraire. Le test de composition révèle aussi un changement d’axe entre soin, retrait et premières paroles ; reprise du cadre et contrôle texte masqué en cours. Continuités sur commit livré à refaire avant de clore le lot.

## Lot actuel — doigts, lueur et terrasse du couronnement

- **9196b78e** : flexion légère des vraies phalanges dans les cinq prises des jumeaux, contact et relâchement conservés. Premier sens de flexion rejeté après mesure. Maillage du pouce non refait.
- **ecec0013** : deux filaments effilés or / Source, lumière réduite ; extinction au-delà de 2 cm de séparation. Défaut à 5 cm reproduit puis corrigé, lumière comprise.
- **c877c08a** : galerie à glyphes, jardinières et mosaïque du palais aplanie (449 triangles). Ancien sol visible 16–17 cm trop haut remplacé visuellement pendant la cérémonie puis restauré ; terrain et collisions inchangés. Candidats au sol masqué / sans motifs / matériau différent rejetés.

**Validation locale : 62 scripts / 415 tests / 11 069 assertions, 168,567 s**, tous réussis. Première suite : 414/415, ancienne teinte attendue par un test ; référence artistique actualisée. Quatre avertissements GUT, quatre dépréciations et 14 ObjectDB connus demeurent. Droits / données / taille / traductions : **2 922 assets / 2 127 données / 1 825 fichiers ≤400 lignes / 5 035 textes anglais**, contrôles réussis.

Deux copies figées de **13 166 fichiers Git**, assets / caches indépendants, zéro dérive. Palais depuis vraie sortie QA du siège : **1 293,89 s jouées / 79,19 s réelles**, payload identique à 76567ee9. Profil QA couronnement existant adapté spatialement à la région (**pas** une sortie réelle du siège) : **1 298,24 / 97,01 s**, payload identique à sa continuité v3 précédente. Sessions, enveloppes et reconstructions GameState valides. Sept textures GPU à chaque fermeture.

Bancs natifs serment / couronnement et fenêtres des parcours continus relus, vrai panneau ; fenêtres minimisées, Dummy, MP4 sans audio. Couronnement continu : **2 217 images / 92,375 s**, arrêt au début du générique avant les 48 images de queue ; JPEG complets, métadonnées reconstituées après fermeture. Générique intégral non validé. Panorama, finesse des mains et Mariam portée restent ouverts. Ni essai téléphone, ni fluidité humaine, ni 18/20 automatique revendiqués.

Preuves : `reference-doigts-lueur/validation-finale.json`, `reference-doigts-lueur/continuite-c877c08a.json`, `reference-terrasse-couronnement/continuite-c877c08a.json`. Films locaux : `build/qa-campagne/reference-terrasse-couronnement/{serment,couronnement,couronnement-continu}.mp4`.

## Reprise Codex — scène de référence Tamo

Contacts de Sika auparavant rangés parmi les figurants : aucune contrainte sur l’héroïne. Correction puis contrôle des vraies paumes sur les côtes animées ; orientation vers le corps, retrait avant le relevé, bras de Tamo sobres, cadre de réponse dégagé et lumière locale réduite. La lueur s’éteint en fin de geste et ne reste plus sur les jambes. **98 tests / 5 426 assertions (14 scripts)** réussis ; prise native muette de **620 images / 25,833 s** relue, profils isolés. Textes, recrutement et récompenses inchangés. Chapitre 10 2D réussi en 35,23 s (97 sauvegardes relues). Parcours continu **06c3e3b6** réussi depuis la fin QA du chapitre 9 : **5 278,55 s jouées**, Tamo recruté, enveloppe valide et équipe inactive de Kamé identique ; extrait natif de **1 030 images / 42,917 s** relu. Peau de Tamo et éclairage extérieur encore à améliorer ; **18/20 non validé**. Prochaine scène : mort d’Essomba.

## Référence Essomba — contacts et mise en scène

Crâne relevé hors du tapis, bras couchés sobres, Kamé rapproché et toujours agenouillé ; Akissi ferme les yeux avec la paume, tient le contact sous la narration puis retire sa main avant disparition du corps. Le test d’attente reproduit puis corrige un décrochage de 6,9 cm. Caméra du contact dégagée du genou de Kamé. Capture construite V9 : **520 images / 21,667 s**, muette et minimisée, preuves dans `docs/qa/captures/campagne-2026-12-24/essomba-reference-*`. Textes, choix et conséquences préservés. **100 tests / 5 446 assertions, 14 scripts** réussis ; Prix fort 3D / 2D réussis en **16,9 / 6,17 s** ; continuité **c9ddbad5** terminée depuis la sortie exacte du siège : **1 340,067 s jouées**, Prix fort atteint, enveloppe valide ; raccord natif de **794 images / 33,083 s** relu jusqu’à la réplique de l’aube. Dominante orange, peaux et témoins restent à travailler : aucune note de 18/20 validée.

## Lumière du palais — variante de siège

Feux moins saturés et moins spéculaires, remplissage plus neutre après comparaison native V9/V10/V11. Nuit du prologue et deuil préservés, aucune géométrie déplacée. **107 tests / 5 492 assertions (15 scripts)** réussis ; prologue 3D et Prix fort 3D/2D passent. Peaux et jeu des témoins encore perfectibles. La continuité de la scène est validée sur `c9ddbad5` ; la reprise `7c5924b6` a révélé que les portes effaçaient cette variante. Raccord corrigé sur les deux vraies entrées ; continuité **a04564ab** réussie, `siege` confirmé pendant le dernier souffle, enveloppe valide et raccord natif relu (**794 images / 33,083 s**). Prochain chantier : premier Soin, maintien du contact sous le texte et appuis de Ndèye.

## Première meute — continuité dramatique

Célébration et bilan interactif retirés avant le dernier chien ; pas de fanfare sur les conclusions écrites. Récompenses, expérience, sac et équipe comparés à la présentation ordinaire : identiques. Cinq tests de conclusion verts dans la sélection de **114 tests / 5 599 assertions**. Son testé uniquement en Dummy, sans écoute. Le premier Soin est en cours de finition ; preuve continue depuis le chapitre 2 encore à produire.

## Reprise après la pause — chapitres 2 et 3

Reprise autorisée par Kevin, même branche et PR **#431 en brouillon**, sans fusion. Main intégré : **143ef044**. Dernière CI générale verte : **9fa96598**, **3 052 tests / 249 237 assertions dans 488 scripts** (run `51779989261`), antérieure aux derniers lots ; CI sur `d03b3479` vérifiée verte (contrôles, tests, bots et APK) ; les derniers lots sont poussés, leur CI reste à confirmer. Orphelins et avertissements de fermeture restent suivis.

**CI / couverture** : le contrôle `check_core_tests.py` du run `51804257097` exigeait une référence directe à `StoryCheckpoint`, jusque-là couverte via `StoryRunner`. Cas ajouté : deux répliques identiques restent distinctes après insertion / changement de cadrage. **99 tests / 1 672 assertions (10 scripts)** réussis ; seuil des 175 classes et ses quatre tests Python, personnages, droits, version et traductions vérifiés. Nouvelle CI à confirmer.

**Reprises de récit** : correction du décalage d’index après insertion d’une prise ; repères canoniques FR communs aux deux langues et correspondances des anciens points main / QA. Cas reproduit : bonus Ndèye 4 → 8 ; les deux anciennes fixtures gardent maintenant 4. **391 tests / 9 893 assertions (53 scripts)** et **16 parcours 3D / 2D** réussis, sources stables, import sans erreur. Les anciennes reprises ambiguës non versionnées gardent leur index ; détails et régénération dans [reprises-récit](tech/reprises-recit.md). Mise en scène d’Owona gardée à part pendant cette correction.

**Autel / Owona** : cachette de Sika, novices présents, deux sorties jouées selon le choix ; contournement de la stèle et des bornes, Vision côté Sika, portrait d’Owona dégagé. Bonus / combats conservés, reprise des glyphes sans empilement. **400 tests / 12 453 assertions (54 scripts)** et chapitre 3 **43,88 / 8,03 s en 3D / 2D**, sources stables. Deux prises natives muettes relues (**1 126 / 1 130 images**), avant les duels ; route du bot raccordée après le déplacement joué. Film continu **08bca0cb** validé : **14 521 images / 1 815,125 s**, 82 repères, enveloppe valide et équipe de Kamé conservée ; extraits Ahou / autel / Soin relus. Priorité : corps des novices dans la Gorge et découverte du Soin, encore racontée / mauvais raccord vers Tano resté dans la cour ; puis Owona blessé / Aya et contraste des glyphes en plein jour. **18/20 non validé**.

**Gorge / novices** : les corps de Ndèye et Tano sont replacés aux deux étapes, cadrés vers Sika et restaurés aussi pour les anciennes reprises sans tableau. Placement latéral après collision repérée dans la descente ; contrôle du chemin libre ajouté. **409 tests / 12 555 assertions (55 scripts)** réussis, deux prises natives muettes de **260 images / 10,833 s** relues. Chapitre 3 **37,25 / 7,53 s en 3D / 2D**, prologue **7,36 / 7,23 s**, chapitre 5 régional **67,66 s**, sources stables ; Justice / Pardon 2D **16,83 / 17,96 s**, palais **14,41 / 6,13 s en 3D / 2D** : **neuf parcours valides**, sources stables. Pas de suivi continu des novices, ni de protection / guérison animée dans ce lot ; film continu à produire. [Preuves et limites](tech/qa-campagne-3d.md#gorge--présence-physique-des-novices-aux-deux-étapes).

**Chapitre 2** : lettre tenue / dépliée par Sékou, démonstration de Ramata, feu régional et remise de la masse raccordés, main de Kamé au feu, approche des apprentis, arrivée de l’alerte et corps adulte de Tidiane après l’ellipse. Dernière validation sur `bbb807ee` : **258 tests / 7 775 assertions (36 scripts)** et **14 parcours 3D / 2D réussis**. Film continu depuis la sortie exacte du chapitre 1 : **19 319 images / 2 414,875 s**, 83 repères, session et sauvegarde valides ; alerte relue dans cette partie. Les lots précédents gardent leurs propres films et captures dans le [dossier QA](tech/qa-campagne-3d.md).

**Chapitre 3, jarre de Sika** : prise à deux mains avec flexion des jambes, port dans la locomotion et après reprise, dépôt devant le porteur. Objet existant à son échelle actuelle ; textes, 30 Cauris et règles de quête inchangés. **290 tests / 8 280 assertions (41 scripts)** sur le dernier réglage, import sans erreur. Natif muet de **623 images / 25,958 s**, relu ; changement de lieu construit après lecture de l’enveloppe. Chapitre 3 rejoué avec succès en **39,98 / 8,49 s en 3D / 2D**, sources stables ; film continu **d03b3479** terminé depuis la sortie exacte du chapitre 2 : **14 300 images / 1 787,5 s**, 82 repères, session et sauvegarde valides, quête finie et équipe de Kamé conservée. Prise / port / dépôt relus dans ce parcours. Contacts procéduraux encore perfectibles, sept RIDs de texture retenus sur cette capture. **18/20 non validé.**

**Leçon d’Ahou** : déclenchement rapproché, regroupement des quatre corps et plans lisibles ; répliques et trois duels conservés, générateur raccordé. **296 tests / 8 393 assertions (42 scripts)** ; chapitre 3 réussi en **42,09 / 8,72 s en 3D / 2D**, natif construit de **294 images / 12,25 s** relu avant le premier duel. Seul l’UID du nouveau test a été généré pendant l’import ; code / données / scripts de test stables. Film continu de ce lot à produire.

**Vision à l’autel** : glyphes turquoise / or révélés après le fragment et le déblocage existant, insert sur la stèle, reprise et mouvements réduits ; aucun pouvoir ni choix modifié. **302 tests / 8 434 assertions (43 scripts)**, sources stables ; chapitre 3 réussi en **40,17 / 8,25 s en 3D / 2D**. Prise native construite de **452 images / 18,833 s**, relue jusqu’à la réplique des glyphes. Film continu **a751c2cc** terminé : **14 374 images / 1 796,75 s**, 82 repères, session et sauvegarde valides. Approche et glyphes relus dans cette partie ; regard de Ndèye après le duel à libérer, correctif en contrôle.

**Dialogue après les prises** : corps d’Ahou / novices relâchés après l’approche ; remplacement d’une pose du même acteur sans empilement ni libération de la suivante. **305 tests / 8 456 assertions (44 scripts)** et **16 parcours 3D / 2D réussis**, sources stables. Natif construit de **294 images / 12,25 s**, relu avant le premier duel ; réponse de Ndèye après duel à revoir dans le prochain film continu.

**Gorge / premier Soin** (reprise après Codex, 26/12) : huit prises jouent la cueillette avec un vrai panier, l’alerte de Tano, le dernier chien, Ndèye qui s’interpose et tombe, les mains de Sika sur la plaie avec une lueur turquoise / or fine, le redressement, la fuite dans les fougères, les deux retours et le panier porté par Tano. Répliques, choix, combats, +3 / 0 et déblocage inchangés ; 2D et ancien lieu intacts. **8 tests / 256 assertions** dédiés ; suite locale **3 138 / 3 140** sous charge de capture, les deux écarts relancés verts (**80 tests / 3 520 assertions**) ; chapitre 3 rejoué en 3D et 2D. Deux films natifs muets par le vrai récit, combats compris : **5 587 et 5 543 images** (233 s / 231 s), relus. Reste approximatif : pose couchée en croix, pas de plaie dessinée, chien sans morsure tenue, notification du Soin tardive. [Preuves et limites](tech/qa-campagne-3d.md#gorge--le-premier-soin-se-joue-dans-les-corps). **18/20 non validé.**

**Autel / après le duel** (26/12) : Owona recule courbé, une main au flanc, et garde cette posture pendant les répliques ; Mère Aya marche réellement depuis la porte et s’arrête à trois mètres de lui avant son portrait ; chaque glyphe de la Vision repose sur un sillon sombre qui le rend lisible en plein jour, sans lumière ajoutée. Choix, duels, +4 / 0 et déblocage inchangés. **6 nouveaux tests**, 21 tests de l’autel et 135 tests voisins verts ; chapitre 3 rejoué en 3D et 2D. Deux films natifs muets de jour par le vrai récit : **4 163 et 3 695 images**. Restent : soldats absents, recul sans animation dédiée, disparition sèche des personnages en fin de scène. [Preuves et limites](tech/qa-campagne-3d.md#autel--owona-recule-blessé-aya-vient-de-la-porte-glyphes-lisibles-de-jour). **18/20 non validé.**

**Chapitre 3 continu** (26/12) : filmé en rendu natif muet depuis la copie exacte de la sauvegarde du chapitre 2, sans départ de débogage : 15 004 images, 1 875 s, parcours fini, sauvegarde de sortie vérifiée (chapitre fini, trois quêtes finies, équipe de Kamé identique, +3 de Ndèye compté une fois). Trois défauts du jeu corrigés et confirmés par un film de contrôle au commit `bd2fb944` : la caméra d'exploration ne se loge plus dans les branches (ramures déclarées, arbres semés compris), les coiffes blanches de Mère Aya et Sœur Néné ne sont plus tachées de rose ni fendues, la peur et les pleurs de Sika sont cadrés sur son visage dans la Maison des Soins. Défauts ouverts et limites : `docs/tech/qa-campagne-3d.md`, section « Chapitre 3 continu après les lots Soin et autel ». L'équipe artistique a refusé au premier tour le Soin (9/20) et l'autel (10 à 13/20) ; critiques dans le dossier partagé `equipe-agents/chapitre3/`.

**Gorge / premier Soin, second tour** (26/12) : morsure tenue de profil sur l'avant-bras, trace sombre sur la manchette refermée par le Soin, chute sur le flanc, deux paumes sur la plaie avec la lueur centrée, assise un pied à plat, plan de Sika seule devant ses mains, fuite accroupie dans la touffe, retrouvailles lisibles, rocher flottant retiré, deux répliques de récit recadrées. Deux films natifs (5 640 et 5 625 images, 0 erreur), neuf planches image par image, 17 tests de la Gorge verts. Non repris : visages de Ndèye et Tano, peau de Sika, décor large, panier. [Détail](tech/qa-campagne-3d.md#gorge--premier-soin-second-tour-après-la-critique-de-léquipe-artistique). **18/20 non validé.**

**Autel / après le duel, second tour** (26/12) : Owona se lit blessé dans les deux branches (buste enroulé, paume ouverte au flanc gauche, sans miroir), ses deux hommes viennent se regrouper derrière lui, Mère Aya entre en marchant et s'arrête mains jointes, les trois répliques gardent un cadre écrit (main au flanc visible, Aya par-dessus l'épaule d'Owona, aveu en plan serré vers Sika), sillon des glyphes élargi et décalé. Deux films natifs (4 163 et 3 695 images), neuf planches dont le recul toutes les 2 images et les glyphes légendés, 13 tests de l'autel verts. Non repris : clip de blessure dédié, peaux d'Aya et d'Owona, lumière du lieu. [Détail](tech/qa-campagne-3d.md#autel--après-le-duel-second-tour-après-la-critique-de-léquipe-artistique). **18/20 non validé.**

**Chapitre 4 continu** (26/12) : filmé en rendu natif muet depuis la sortie réelle du chapitre 3 : 20 098 images, 2 512 s, parcours fini, sauvegarde de sortie identique avant et après corrections. Trois défauts corrigés et vus au film de contrôle `11325f01` : le capitaine Ewané, ses deux soldats et deux hommes de Kossa jouent enfin sa scène (arrivée, à genoux, départ ou remise selon le choix) ; au rempart de Kossa, Sika se place bras ouverts devant l'enfant, tient après le fragment de mémoire, et les soldats fuient à l'image ; Mère Aya fait face à Sika au Bassin. 7 tests neufs, robot 3D `chapitre4_region` réussi, robot 2D `chapitre4` réussi (270 s, 40 sauvegardes relues). Ouverts : compagnons absents du rempart dans le film du robot, main sur la clé non montrée, Néné sans corps, combats longs, `test_linked_contact` sensible à la charge de la machine. Détail dans `docs/tech/qa-campagne-3d.md`.

**Chapitre 3, troisième passe (26/12, `21bc96b2` autel, `27832f03` Soin)** — réponse au second tour de l'équipe artistique (Soin 11–12/20, autel 11–14/20, aucun troisième tour complet prévu).
- Autel : main au flanc visible dans les deux branches (poing sur les côtes, plus à la ceinture) ; branche cachée refilmée de trois quarts face du côté touché, hommes derrière Owona ; grenier réduit dans le recul de la branche montrée. Sika reste visible en branche cachée : Owona vient de la trouver et de la combattre, l'équipe a retiré ce bloquant.
- Soin : le chien arrive en courant et attaque à hauteur de l'avant-bras levé, arrêt de quatre images, coupe juste après le contact, marque au contact ; quatre répliques passent de la caméra automatique à un cadre de groupe (appel de Tano, « Tes mains… », « Te voilà », « Ils reviennent »).
- Preuves : `docs/qa/captures/campagne-2026-12-24/autel3-*.jpg`, `soin3-*.jpg` ; films de scène réelle, deux branches chacun. Tests `altar` 13/13, `gorge` 20/20.

**Reportés (acceptés par l'équipe, à condition d'être écrits ici)**
- Gueule du chien : le modèle n'a pas d'os de mâchoire, elle reste fermée. À reprendre avec le modèle.
- Peau de Sika, décor large de la Gorge, panier, boule jaune, alerte de Tano, cueillette.
- Visages de Ndèye et Tano (orbites sombres) : lot visage ; d'ici là aucun cadre plus serré que la taille sur eux.
- Rocher de la Gorge à refaire par le générateur avant fusion.
- Autel : coup sans cause visible, aveu sans Sika, personnages qui disparaissent en fin de scène.
- Chapitre 4 : Néné sans corps, combats longs.
- Pour Kevin : place de la phrase « Un dernier chien bondit… », pose de victoire avant les répliques graves, âge apparent de Ndèye et Tano, glyphes restant allumés.

**Chapitre 4, réponse au premier tour (26/12, `870e15a6`)** — les cinq bloquants sont corrigés et confirmés par un film continu (20 114 images, 2 514 s, terminé, 0 erreur) : le soldat tient une lance du registre et l'abaisse vers l'enfant ; Ndèye et Tano ont un corps au rempart et sont cadrés quand Ndèye parle ; Sika contourne la cheffe ; le genou d'Ewané se lit en plan large sous sa réplique ; les hommes de Kossa sont au centre sous « Donne-le-nous ». Visage serré, regard baissé pour la clé. Planche `ch4-tour2.jpg`. Restent ouverts : enfant debout au lieu de couchée, insert mains et eau au Bassin, lumière de Kossa trop rose, fuite marchée, relevé d'Ewané en quatre images, casque déjà porté, pose de victoire.

**Chapitre 5 en continuité (26/12, `a7c089f9`)** : film continu depuis la fin du chapitre 4, 31 162 images, 3 895 s, terminé, 0 erreur (`build/qa-campagne/film-ch5-b08a2a95/`). Le chapitre tient déjà bien ; trois défauts de cadre corrigés : le soldat des Falaises du Vent a un corps avant son combat (sa réplique se jouait sur le visage de Kamé), les réponses de Koffi après le choix du conseil ne passent plus par-dessus la coiffe d'Assiatou, la dernière réplique de Nafi au serment est cadrée sur elle. Sauvegarde de sortie : `chapitre5.fini`, choix `justice`, Massamba épargné, Issa à la capitale, Savanes jurées, Nafi dans l'équipe. Robots 3D et 2D (Justice, Pardon) réussis. Planche `docs/qa/captures/campagne-2026-12-24/ch5-interlocuteurs.jpg`.

Encore ouverts au chapitre 5 : branches Pardon, jugement de la mère, Issa délivré et variantes puits et vent non filmées en 3D ; intérieur du Grenier très sombre ; arrivée de Nafi sans jeu d'acteur. Les 0 cauri et le sac vide de l'équipe de Kamé en fin de film sont une limite du conducteur, pas une récompense perdue : les combats ne donnent pas de cauris, ils viennent des trouvailles du monde (quinze dans `savanes_region`, 470 cauris et six objets) et des quêtes annexes, que le conducteur du chemin principal ne ramasse pas ; les trois baumes de départ sont consommés en combat.

**Chapitre 6 en continuité (26/12)** : film continu depuis la fin du chapitre 5, 28 992 images, 3 624 s, terminé, 0 erreur (`build/qa-campagne/film-ch6-6d905b97/`). Chapitre nettement moins mis en scène que le 5 : beaucoup d'actions sont racontées entre parenthèses sur le visage de Sika. Trois défauts corrigés : Ndèye, qui parlait une douzaine de fois sans corps, marche maintenant avec Sika aux Lacs (clé `compagnons` de `data/recit/declencheurs/lacs_region.json`, compagnon de route hors équipe) et elle est cadrée quand elle parle ; la chute d'Owona est jouée (prises `owona_genoux` et `owona_bascule`) ; Ébéné rejoint Nanga qui le serre contre lui (`nanga_ebene`). Sauvegarde de sortie : `chapitre6.fini`, Coumba dans l'équipe, 140 cauris. Robots 3D (Brume et Jour) et 2D réussis. Planche `docs/qa/captures/campagne-2026-12-24/ch6-corps.jpg`.

Encore ouverts au chapitre 6 : le sommet du Grand Puits est un replat d'herbe, Owona bascule hors champ et non dans l'eau ; réveil dans la pirogue joué debout sur la berge ; Sadio absent du sauvetage de Coumba ; héron, torche du grenier, lampes du ponton, tunique et brume des puits seulement racontés ; « Un riziculteur » joué par un corps de femme ; branches Jour, Owona noyé et serment refusé non filmées.

**Dernière passe sur les chapitres 3, 4 et 5 (26/12, `f3be1d3e` à `09e6d0e1`)** — réponse à l'équipe artistique, détail dans le [dossier QA](tech/qa-campagne-3d.md).
- Soin : le chien prend son élan, bondit et reste accroché à l'avant-bras, coupe sur le contact ; Ndèye repose au sol (bassin, épaule, tête, jambes), ombre attachée.
- Autel : main d'Owona sous les côtes, coude collé, éclairée ; branche cachée de trois quarts face.
- Chapitre 4 : villageois près d'Ewané, genou lisible, lance abaissée vers l'enfant, course et arrêt de Sika filmés.
- Chapitre 5 : Nafi sur la place face à Koffi, corps de jeune femme, braseros sous les feux du conseil, coupe franche au serment, gorge de Nafi nettoyée.
- Les générateurs de région reproduisent les données ; l'image blanche du serment venait de l'outil de capture, corrigé.
- Vérifications : suite complète 3 170/3 172 (286 742 assertions, 509 scripts, 2 196 s) ; les deux rouges passent seuls (17/17) et dépendent de l'ordre : marge de 2 mm entre le visage de Sika et la lueur du Soin, nœud de coiffure HD de Tidiane (non touché par cette passe) — à stabiliser ; robots 3D des chapitres 3, 4, 5 et 6 réussis ; robots 2D `chapitre5_justice` (455 s, 54 sauvegardes), `chapitre5_pardon` (497 s, 64) et `chapitre6` (454 s, 55) réussis ; taille 1 733 fichiers ≤ 400 lignes, 2 113 données valides, 5 034 textes traduits, budget d'assets respecté.
- Limites ouvertes : mâchoire des bêtes (équipe), gueule au poignet plutôt qu'à mi-avant-bras, chute d'un seul mouvement sans animation dédiée, un seul geste de parole, regards et plan de situation du conseil, branches du chapitre 5 non filmées, Grenier sombre, films continus 3 à 5 non refaits. Aucun 18/20 validé.

**Chapitre 7 en continuité (26/12)** : film continu depuis la fin du chapitre 6, 37 876 images, 4 734 s, terminé (`build/qa-campagne/film-ch7-b10675ed/`) ; sauvegarde de sortie relue (serment juré, Abena dans l'équipe). Trois défauts corrigés par les données : l'intendant Bilé, qui apparaissait en gélule bleue, porte le corps de son combat ; Bilé et le Colosse sont à l'image dans la chambre de foudre ; Abena fait face à Kamé sur la crête. Vérifications : nouveau `tests/unit/test_ch7_cast.gd` 3/3 ; 265 tests de récit, de distribution, de région et de scène de combat verts ; robot 3D `chapitre7_region` réussi ; robot 2D `chapitre7` réussi (446 s, 49 sauvegardes relues) ; 1 735 fichiers ≤ 400 lignes, 2 113 données valides, traductions complètes (« The Iron Colossus » repris de la fiche de combat).

Encore ouverts au chapitre 7 : Colosse qui ne s'agenouille pas, gestes racontés (coup à l'apprenti, registre au feu, marteau, corde du gibet), Bilé sans modèle propre, intérieurs en volumes neutres très sombres, film continu non refait après retouches.

**Chapitre 8 en continuité (26/12)** : film continu depuis la fin du chapitre 7, 27 414 images, 3 427 s, terminé (`build/qa-campagne/film-ch8-9457c768/`). Trois défauts corrigés par les générateurs : Zoa et Bakary ont un corps au sommet dans les deux branches, Kassoum fait face à l'entrée de son camp, plus de grande feuille devant l'arrivée à Ekok. Vérifications : nouveau `tests/unit/test_ch8_cast.gd` 3/3 ; 273 tests de récit, de distribution et de région verts ; robots 3D `chapitre8_region` et `chapitre8_region_paix` réussis ; robot 2D `chapitre8_bois` réussi (539 s, 57 sauvegardes relues ; le parcours 2D `chapitre8` n'existe pas) ; 1 736 fichiers ≤ 400 lignes, 2 113 données valides, traductions complètes, budget d'assets respecté.

Encore ouverts au chapitre 8 : branche clairière non filmée, Sika à genoux et Bakary à cheval seulement racontés, modèle de Bakary très jeune, lisière brûlée sombre à l'ouverture, film continu non refait après retouches.

**Chapitre 6, second tour (26/12)** : les trois bloquants de la critique artistique sont corrigés. Sika et Ndèye ouvrent le chapitre dans une pirogue sur l'eau, Owona bascule du bord du plateau jusque dans le lac, il dit « C'était toi » à genoux et le repêchage est joué. Tests, robot 3D et robot 2D verts. Restent la pirogue immobile, la peau de Ndèye, l'étreinte de Nanga et la lumière (détail dans `docs/tech/qa-campagne-3d.md`).

**Chapitre 3, autel (26/12)** : la main droite d'Owona croise le buste et tient la blessure sous les côtes, du côté de la caméra, dans les deux branches ; test ajouté. Reste l'ombre du dortoir sur la branche cachée.

**Chapitre 3, Soin (26/12)** : les genoux de Ndèye cèdent avant le sol, sa tête et son épaule reposent, et elle se redresse à vue depuis le dos au lieu de sauter de couchée à assise. Le raccord flanc-dos reste une coupe.

**Chapitre 4, rempart (26/12)** : l'enfant est couchée sur une natte dans toutes les prises, comme le dit le texte ; Sika arrive en courant, freine à vue et la caméra ne la cache plus derrière le soldat. Tests et robot 3D verts.

**Chapitre 5, conseil et serment (26/12)** : plan de situation puis un cadre écrit par réplique, corps et regards tournés vers l'interlocuteur, Tidiane placé hors des champs, carton de nuit opaque et réveil de nuit après le rêve. Tests, robots 3D et 2D verts. Le réveil de nuit reste à voir dans un film continu.

**Chapitre 9, premier tour (26/12)** : Modou a un corps à l'embuscade et sur la tour (il saute dans le fleuve), le sacrifice de Pa Eboa se joue sur la berge devant une pirogue à flot, le festin d'Itôndo cadre Étondè, le villageois et Sahko. Détail et limites dans `docs/tech/qa-campagne-3d.md`.

**Chapitres 5 et 6, troisième tour (26/12)** : le carton de nuit du serment tient son noir jusqu'au rêve ; Owona dit « C'était toi » sur les deux genoux, bascule depuis les genoux et l'eau jaillit (objet de prise `gerbe`). Restent ouverts au chapitre 6 : pagaie, personnages posés sur l'eau, sauvetage sans contact.

**Chapitres 7 et 8, second tour (26/12)** : coup de Bilé, génuflexion du Colosse, Bilé tenu, arrestation de Zoa, regard de Bakary, Kassoum cadré. Ndèye rejoint enfin l'équipe en partie continue (`rejoint` au départ du chapitre 4). Une prise peut diriger les compagnons qui suivent le héros et deux figurants du même rôle. Restent : combat du Colosse sombre, modèle du Doyen, interface du combat du bois.

**Chapitre 10, premier tour (26/12)** : film continu complet sans blocage ; le tribut (coups à l'image), le soin de Tamo, la Pierre du serment (paume, glyphes, Grand Aigle) et le Feu-signal (fuite de Ngambi, demi-clé, flamme turquoise) sont mis en scène. Nouvel objet de prise `flamme`. Restent : feux non persistants dans la région, pas de vache ni de cheval, autres actions racontées.

**Relecture artistique, chapitres 7, 8 et 10 (26/12)** : les points refusés sont repris. Ch. 7 : Abena est à l'image devant le Colosse agenouillé (corps posé dans la chambre), l'armé de Bilé se tient avant le coup. Ch. 8 : Bakary paraît à la lisière, donne son ordre, puis entre (prises `*_seuil`) ; Yandé répond à Kassoum dans son propre cadre, sans passant ; le visage de Kassoum reçoit la lueur de sa lanterne (nouvel objet de prise `lueur`). Ch. 10 : les compagnons ont leur place pendant le soin de Tamo, le collecteur est filmé côté lumière, Ndèye et Sika ont leur cadre, le fort et la Pierre répondent en longue focale. Restent : combat du Colosse sombre, modèle du Doyen, visage de Ndèye pâle au tribut.

**Relecture artistique, chapitre 9 (26/12)** : Modou est cadré sans la nuque de Kamé ; Pa Eboa pousse la pirogue de profil, reçoit le coup de lance et tombe étendu dans un second plan serré ; le saut de Modou se suit jusqu'à la gerbe ; Yao abaisse un levier (`tour_levier`) et la chaîne s'enfonce à l'image avant le départ (`tour_chaine`, après la pose de l'étape). Embuscade rejouée de nuit. Reste : Mère Étondè partage le corps armé de Yandé (bras dorés), à reprendre côté modèle.

**Chapitre 12, premier tour (26/12).** Film continu relu (`build/qa-campagne/film-ch12-9ab2d7d6/`, 84 répliques, 1 282 s, 0 erreur). Trois défauts corrigés : (1) la novice, le geôlier, Bakary, le garde des faubourgs et Tidiane parlaient sur le visage de Kamé ou hors champ : ils ont un corps posé (`pendant`) et un cadre ; (2) les gestes écrits ne se jouaient pas : Aya tend le ciseau, Alma grave à genoux, Kamé verse l'eau et la pierre s'allume, Bakary arrive seul, le messager arrive en courant et se redresse, Mariam se redresse contre le mur ; (3) la chambre d'Aya et les geôles laissaient les visages dans l'ombre : lueurs d'appoint. 19 prises nouvelles, 9 scènes cadrées, `tests/unit/test_ch12_staging.gd` 4/4. Limites : le corps de Mariam est celui d'une enfant (1,15 m), à refaire par l'équipe artistique sans lui inventer d'âge ; Alma reste à contre-jour dans la chambre ; le ciseau et la carte n'ont pas d'objet ; quêtes de peur, de seconde et d'attaques liées non reprises. Détail : `docs/tech/qa-campagne-3d.md`. Suite : chapitre 13.

**Chapitre 13, premier tour (26/12).** Film continu relu (`build/qa-campagne/film-ch13-45e246e9/`, 55 répliques, 1 482 s, 0 erreur). Trois défauts corrigés : (1) la fille de la sage-femme était une gélule bleue : elle a un corps, tend la feuille, Alma la déplie ; le serment se joue (main tendue, fil noué) ; (2) le garde du couloir parlait sur le visage de Kamé : il sort avec sa lampe, et Kamé est replacé après le combat ; (3) la chambre scellée restait noire et rien ne s'y passait : la clé se joint, six lueurs turquoise et or montent, une table de pierre porte le testament qu'Alma déplie, Kamé prend l'arme du roi. 13 prises, 4 scènes, `tests/unit/test_ch13_staging.gd` 4/4. Limites : le serment se joue à Mbanda de jour, sans feu visible ni soir ; table en volume neutre ; l'arme du roi est une lance du jeu ; les répliques d'Awa gardent le cadrage par défaut. Robots 3D et 2D réussis. Détail : `docs/tech/qa-campagne-3d.md`. Suite : chapitre 14.

**Chapitre 14, le siège, premier tour (26/12).** Film continu relu (`build/qa-campagne/film-ch14-33242cbe/`, 35 répliques, 0 erreur) : tout le siège était dit en gros plans, sans un geste. Corrigé : la lance du père se plante devant la tente et Ahou a un corps au conseil ; Kamé lève la lance (ou Alma la main) puis Bakary son bouclier sur la plaine ; Étondè montre la herse et tombe ; à la jonction, l'être cher de la partie court se jeter devant les flèches, tombe, et se relève s'il n'est que blessé (acteur désigné par drapeau, `performance_dynamic_cast.gd`). Limites : pas de flèches visibles, chute à genoux plutôt qu'étendue, brèche, Kouassi et palais non repris. Détail : `docs/tech/qa-campagne-3d.md`.

**Chapitre 11, bloquants de la relecture artistique (26/12).** Gué brûlé à blanc : c'était une tache de lumière du soir trop forte sur le gué, atténuée, et le reflet rasant de l'eau est plafonné ; les mains des jumeaux se rejoignent ; la braise de vie n'est plus filmée à travers le feu ; cadres de Kamé et d'Alma corrigés. Détail : `docs/tech/qa-campagne-3d.md`.

**Chapitre 14, le palais et les trois fins, premier tour (26/12).** Film continu de la cour à la fin du prix fort relu (`build/qa-campagne/film-ch14p-e6f17b51/`, 42 répliques, 0 erreur). Trois défauts : (1) dans l'antichambre, Ebongué et Ngono n'avaient aucun corps (deux volumes gris) et rien n'était joué ; ils reçoivent un corps fait de ressources existantes (`modeles.json` : corps de Sékou et tenue `mvondo` pour Ebongué, corps d'Ahou et tenue `kadi` pour Ngono, aucun fichier neuf) et sept prises `antichambre_*` jouent le poignard (arme `couteau` du registre), Ngono qui se jette et tombe, Essomba à genoux près d'elle, le coup rendu, Akissi qui s'avance puis se range ; (2) les dernières répliques d'Essomba se lisaient sur un gros plan de son torse vu du dessus : cadres `essomba_sol`, `kame_genou`, `veille` ; (3) les fins : à l'exil, Essomba restait debout devant le trône, il s'y assoit, la lettre à la main (`exil_trone`, `exil_colonne`, nouvelle clé de prise `hauteurs` car le sol du lieu ignore l'estrade) ; au couronnement, la fête est montrée de face et les jumeaux se prennent la main (`couronnement_fete`, `couronnement_mains`). Test `test_ch14_palais_staging.gd` (6). Limites : chutes en pose à genoux repliée, pas de corps étendu ; pas de couronne sur Kamé ni de Mariam sur les épaules de Bakary ; lettre peu lisible ; corps d'Ebongué et de Ngono empruntés, à remplacer par des modèles propres ; les corps disparaissent à la fin de la scène de l'antichambre ; vu au banc seulement, film continu à refaire. Prochaine priorité : bloquants des relectures des chapitres 13 puis 12.

**Chapitre 13, bloquants de la relecture artistique (26/12).** (1) Le serment du fil se jouait à Mbanda en plein jour blanc après le carton « Le soir, au feu de camp » : une étape `lieu` ne change le moment qu'en fin de scène, donc la scène est coupée en deux. `ch13_01_preuve` s'arrête à l'aveu (`ch13.etape=serment`) et rallume Mbanda de nuit ; la nouvelle scène `ch13_01_serment` (déclencheur d'arrivée dans `mbanda.ch13.json`) joue les braises et le fil, pose `ch13.etape=porte` et part aux jardins. Traductions déplacées avec leurs répliques. (2) La révélation « Essomba est le fils de notre père » était dite de dos : cadre `kame` refait, de face. (3) Le fil : les jumeaux se rapprochent à 0,8 m, poignets joints dans le cadre `mains`. Tests `test_ch13_staging.gd` (5), robots 3D `chapitre13_region` et 2D `chapitre13` réussis. Restent ouverts : feuille qui se déplie seule, objets de la chambre scellée (moitiés de clé, arme, lueur), visage de Kamé brûlé par la lueur de l'arme, Awa cadrée sur un mur. Prochaine priorité : bloquants du siège (ch. 14), en commençant par la mort de l'être cher.

**Chapitre 14, le siège, bloquants de la relecture artistique (26/12).** (1) Mort de l'être cher : nouvelle prise `jonction_interpose` (il court, se place devant Alma, bras écartés) jouée avant le texte de la volée ; `jonction_fleches` joue l'impact, puis le clip `chute` tenu sur sa dernière image (corps étendu au sol, plus de pose à genoux), Kamé et Alma viennent s'agenouiller et la main de Kamé se pose sur lui (`contacts_heros`). (2) Blessé : `jonction_releve` dure 5 s, la main d'Alma touche le torse, lueur au sol, il passe par un genou avant de se lever, vu de face. `performance_dynamic_cast.gd` résout aussi l'acteur `@drapeau` visé par un contact, et retire le contact si personne n'est désigné. (3) Bakary tient un bouclier (arme `bouclier`). (4) Lueur d'Alma sur la plaine abaissée au sol. (5) Mère Étondè : bras levé sur le côté, visage dégagé, puis chute étendue ralentie dans un cadre large. (6) Lance du père : Kamé s'avance jusqu'à la lance avant de la planter. Tests `test_ch14_staging.gd`. Restent ouverts : Modou après le combat, herse jamais montrée, hommes de Bakary, parapet et dalles sans matière, lueur de la plaine non revue au banc (variante `ch14.ouvre=alma`), pas de flèches visibles. Prochaine priorité : bloquants du palais (mains et couronne du couronnement, antichambre, mort d'Essomba, exil).

**Chapitre 14, le palais et les fins, bloquants de la relecture artistique (26/12).** (1) Couronnement : Kamé porte une couronne (`assets/decor/recit/couronne.tscn`, bandeau d'or, sept pointes et perle turquoise, écrite à la main pour ce jeu, aucune source externe), cadrée sur sa réplique ; à la dernière image les mains des jumeaux se rejoignent (contacts vers un même point), plan serré puis plan taille. (2) Antichambre : Ebongué lève le poignard au-dessus de la tête puis l'abat, Ngono encaisse et tombe étendue (clip `chute`), Essomba s'agenouille et lui tend la main (contact), puis frappe Ebongué sabre en main ; Ebongué tombe étendu. (3) Mort d'Essomba : cadres au sol refaits (plus de gros plan renversé), Kamé reste à genoux pendant qu'Akissi ferme les yeux, cadre large sur son genou à terre. (4) Exil : les jumeaux ne sont plus dans le champ de la salle dite vide ; lettre agrandie, main levée. Tests `test_ch14_palais_staging.gd`. Restent ouverts : lettre de l'exil encore peu lisible, visage de Ngono non montré de face au sol, pâleur d'Essomba sous la verrière, exil qui finit sur un carton, caméra dans le dos au retour en jeu (cause commune avec les chapitres 7 et 8 à chercher), Mariam sur les épaules de Bakary. Prochaine priorité : contrôle automatique des visages cachés par le panneau, puis chapitres 12, 9, 7, 8, 10.

**Contrôle automatique des visages sous le panneau de dialogue (26/12).** Le défaut revenait aux chapitres 11 et 14 : une réplique dite sur un insert dont le cadre laisse la bouche sous le panneau. `DialogueLens.panel_drop` calcule, pour chaque insert de prise réellement joué, si le menton de celui qui parle (position réelle de son visage, pose comprise) passe sous le haut du panneau, et avertit dans le journal : « Visage sous le panneau : prise X insert Y baisser Z » (Z en mètres sur la hauteur du point visé). Un visage hors cadre ou à plus de 5 m n'est pas signalé. Les robots 3D des chapitres 4 à 14 ont signalé 40 cadres, tous corrigés dans `interpretation_3d.json` ; au second passage, aucun signalement et 14 robots réussis. La réserve du chapitre 11 (« … Alma. ») est levée au banc, ainsi que les cadres de la nuit. Test `test_dialogue_face_panel.gd`. Limites : le contrôle ne voit que les inserts de prise (pas les plans automatiques), ne juge pas les mèches sur les yeux ni un visage de dos ; les chapitres 1 à 3 et le prologue n'ont pas été passés. Usage : chercher « Visage sous le panneau » dans le journal d'un robot ou d'un film.

**Seconds tours des chapitres 13 et 14 (27/12).** La relecture a refusé les trois blocs. Cause commune des chutes « sautées » : `clip_fin` place le clip sur sa dernière image ; une chute se joue donc avec une image de clip sans `clip_fin` (elle avance avec le temps) suivie d'une image tenue avec `clip_fin`. Appliqué à l'être cher, à Mère Étondè (cadre rapproché), à Ngono et à Ebongué. Blessé du siège : pose assise entre le sol et le genou, prise de 6 s. Kamé s'agenouille plus près du corps, main à 2 cm du torse, cadre abaissé pour sortir le corps du panneau. Antichambre : Essomba part debout, frappe à 1,1 m d'Ebongué (plus planté dans son corps). Mort d'Essomba : Kamé a un genou au sol (pose reprise de l'antichambre), le corps est cadré en entier. Couronnement : la couronne devient un bandeau d'or posé sur le front (`couronne.tscn` refait). Exil : la lettre pliée ne s'attachait pas au corps d'Essomba (pas d'os de doigts) ; une feuille simple (`assets/decor/recit/lettre.tscn`, originale) est tenue en main gauche, cadre resserré sur le roi assis. Chapitre 13 : le geste du serment est filmé plus large, visages entiers. Restent ouverts : visage d'Essomba à l'envers dans le plan au sol, bras clairs d'Essomba, mains des jumeaux doigts ouverts, Ngono vue de dessus, foyer absent au serment, preuve en aplat blanc.

**Chapitre 12, bloquants de la relecture (27/12).** Le tombeau sans nom n'est plus un bloc bleu nuit : la bâtisse `rocher` est remplacée par la pierre modelée `rocher_blender_1.glb` déjà utilisée dans le lieu. Alma grave avec un burin en main ; Kamé contourne Alma par le nord au lieu de la traverser, puis verse l'eau d'une calebasse (`acc_calebasse.glb`), bras levés et buste penché. Dans la chambre, Alma s'avance à portée de bras et sa main rejoint celle de Mère Aya, qui tient le ciseau. Mariam grandit après le prologue par le mécanisme d'âge existant (`ages.json`, figure `mariam_grande`, 1,40 m provisoire, aucun âge écrit) ; son gros plan des geôles suit. Caméra au retour au jeu : `FollowCamera.set_dialogue(false)` cherche désormais un angle dégagé, et `open_turn` sonde trois rayons (0,5 m de part et d'autre) pour qu'un poteau mince ne passe plus entre ; cause commune probable des trois cas signalés (ch. 7, 8 et mort d'Essomba), à confirmer en film. Non traités, car ce sont des modèles : la torchère du camp (cône bleu, flamme en losange) et les toiles floues de l'étendoir des teinturiers. À confirmer en jeu : Awa cadrée quand elle parle. Échec déjà présent avant ce lot : `test_figures_painted_2d` (colosse, garde_lance, novice sans planche 2D).

**Chapitre 9, bloquants de la relecture (27/12).** Le saut de Modou est découpé : `tour_bord` (il recule jusqu'au bord), la réplique, puis `tour_saut` (regard à Kamé en gros plan, course, saut en cloche filmé de profil, gerbe dans le fleuve). Le texte précède donc le geste. Pa Eboa tombe avec le clip `chute` joué en entier et reste étendu ; il pousse la pirogue au contact de la coque. Restent ouverts : torches des gardes peu lisibles, eau de nuit bleu électrique, estoc de Modou qui pivote. Les robots 3D et 2D du chapitre ont tourné avant le dernier réglage du point de chute (données de mise en scène seulement).

**Chapitres 7, 8 et 10, relecture (27/12).** Chapitre 7 : Bilé arme son bras à la fin de `sombe_menace` et frappe dès le début de `sombe_coup` (armé tenu 0,45 s), l'apprenti garde les mains basses pour que le coup porte au visage. Chapitres 7 et 8 : la caméra de jeu qui finissait dans le sol ou dans un objet venait d'un héros laissé contre un poteau ; `FollowCamera.open_turn` balaie maintenant la même sphère que le bras à ressort, et le retour au jeu choisit un angle dégagé. Chapitre 10 : Sika s'agenouille à 0,7 m de Tamo, ses mains touchent ses côtes. Test 2D `test_figures_painted_2d` : les trois acteurs ajoutés pour la 3D (colosse, garde_lance, novice) sont masqués en 2D (`masquees` de `figures.json`), comme avant leur ajout ; aucune planche n'est déclarée conforme sans comparaison. Restent ouverts : peau trop claire de Ndèye (modèle, signalé à l'équipe artistique), feux des crêtes, saut d'axe du chapitre 10, regards du chapitre 8.

**Troisième tour, palais, fins, siège, chapitres 13 et 12 (27/12).** Palais : les armes ne flottent plus (clé de pose `_poing_Right`/`_poing_Left` de `PerformancePose` : la main se ferme autour de l'axe propre des doigts ; le modèle d'Essomba n'a presque pas de doigts articulés, il garde donc le sabre en garde, lame dressée, sans armé au-dessus du crâne) ; Ebongué recule avant de tomber, à plus de 2 m d'Essomba ; derniers mots d'Essomba filmés du côté des pieds, visage à l'endroit ; couronne en anneau fermé posée sur l'os de la tête au repos (clé d'objet `repos`), elle suit la tête ; l'insert sur les mains des jumeaux est retiré, la dernière image est un plan moyen des deux côte à côte (les mains ne se rejoignent pas encore de façon lisible, limite ouverte). Siège : plan de deuil élargi (visage de Kamé, corps, Alma), soin (`jonction_releve`) puis relevé (`jonction_leve`) après la réplique, avec une coupe sur Alma pendant que le blessé s'assoit. Chapitre 13 : plan du serment reculé, têtes entières ; un foyer de pierre est posé mais reste hors cadre. Chapitre 12 : signe gravé sur la pierre (`gravure.tscn`, apparaît à la fin de la gravure, clé `temps` d'un accessoire), montré sur « Maintenant il est écrit » ; la réplique d'Awa la filme bien quand elle est dans l'équipe (le banc la jouait sans elle). Restent ouverts : bras clairs d'Essomba (modèle), Ngono vue de dessus, Modou intact, herse, preuve en aplat blanc, ciseau lu comme une dague, taille de Mariam.

**Raccord des modèles repris (27/12).** Depuis main (PR 439 et 440), sans fusion de branche : dossiers `assets/personnages/` etonde, tchakounte, sekou, kame, boue, ramata, tidiane_adulte, variantes yande, ngambi, ngando ; `data/personnages/` peau.json et modeles.json (fusion à trois voies, entrées de la branche gardées), mimiques, coiffures, corps_etonde, greffes_tete, reprises, reprises_tenue, boucles ; `data/deux_d/identite.json` ; les `.glb` de `assets/decor/` et leurs images ; `tools/check_budget.py`, `tools/assets/textures_externes.py`, `game/characters/secondary_motion.gd`, `tests/integration/test_hair_mask.gd`. Ajout à peau.json de ngono, mariam_grande et ebongue (absents de la charte). Budget 3D : 365,0 Mo. Non repris : la porte de l'École (sentier_brumes, battants, hinged_leaves, place.gd), qui dépend du chantier des Monts de main. Limite : dans la suite complète seulement, `test_hair_hd` échoue sur « tidiane : nœud Coiffure » (vert lancé seul) ; une fusion complète de main donne 20 conflits, à traiter avant toute fusion de la PR.

**Quatrième tour (27/12).** Cause du cadre qui partait sur le paysage pendant la réplique du serment (ch. 13) : une prise qui finit alors qu'une réplique tient déjà la caméra rendait l'image à la caméra d'exploration ; `ScenePerformance.settle` ne la rend plus que si la caméra de la prise était encore à l'image (test dans `test_forge_hand_gesture`). Palais : derniers mots d'Essomba filmés de haut, du côté des pieds, tête à l'endroit en haut du cadre ; agonie de Ngono en caméra basse de trois quarts, son fils derrière elle ; la réplique « il lève son arme » ne joue plus le geste paumes ouvertes. Siège : Kamé décalé au relevé. Tombeau : signe abaissé sur la pierre. Limites : le visage de Ngono reste caché par sa coiffe (modèle), le visage d'Essomba est petit et ses bras clairs (modèle, équipe artistique), Essomba n'a pas d'arme en main avant le duel, mains des jumeaux non jointes, Kamé encore proche de Tidiane.

**Chapitres 7, 8 et 10, seconde relecture (27/12).** Ch. 7 : le coup de Bilé part du repos à la fermeture de la réplique, l'épaule recule sur huit images, Bilé est rapproché (0,6 m), la main traverse (pose `traverse`) au lieu de rester tendue. Ch. 8 : lueur d'appoint devant le visage de Kassoum et caméra à hauteur d'yeux, Yandé filmée dans l'axe de Kassoum. Ch. 10 : l'insert de Tamo reste du même côté de la ligne Sika-Tamo que la prise, les mains de Sika vont aux côtes. Non traités : retour en jeu au camp du ch. 8 (les feuilles n'ont pas de collision, la caméra d'exploration ne peut pas les éviter ; à reprendre par le décor ou une marque de fin de scène), feux de crête, ciel brûlé et peau de Tamo au ch. 10.

**Cinquième tour, palais (27/12).** Cause du « cône blanc » de Ngono : `pieds_au_sol` recalait son corps couché sur ses pieds et lui enfonçait la tête dans le tapis ; elle n'est plus recalée une fois tombée (test dans `test_ch14_palais_staging`). Positions des corps mesurées os par os, puis caméras au sol : Ngono filmée côté visage avec son fils penché sur elle (pose `aupres` plus courbée), Essomba mourant de profil au sol avec Akissi agenouillée derrière lui. Sabre d'Essomba à la ceinture dès son entrée dans l'antichambre. Limites : les deux visages sont couchés, donc de profil ou renversés, pas « menton en bas » (la colonne et le buste bouchent l'axe des pieds) ; le visage du fils n'entre pas dans le plan serré de Ngono ; « il lève son arme » reste sans arme (le corps d'Essomba est placé par la mise en scène de dialogue, pas par une prise).

**Retouches du 27/12 (ch. 12, 8, 10, 7).** Tombeau : Alma pose le burin sur le pavé à la fin de la gravure, il ne reste plus en l'air pendant l'eau versée. Camp du ch. 8 : appoint chaud baissé sur Kassoum (1,7 à 1,2, lueur de visage 1,3 à 0,55), Kassoum regarde Yandé, Yandé filmée de trois quarts. Ch. 10 : cadre serré remonté, les mains de Sika restent au-dessus du panneau. Ch. 7 : la tête de l'apprenti part plus tôt sous la main. Restent : retour en jeu au camp du ch. 8 (le héros reste au déclencheur, près de `lampe_place_8` ; feuillage au premier plan non identifié, ni les fougères du semis ni l'abri `abri_2` ne sont à moins de 4 m), bras orange du Doyen (le film utilise bien le modèle de main, identique octet pour octet : à voir côté modèle ou lumière de Sombé).

**Marque de fin de scène (27/12).** `retours` de `interpretation_3d.json` donne, par scène, le point que la caméra d'exploration regarde au retour en jeu (`SceneReturn`, appelé par `StoryDirector._end` avant le retour au jeu ; test `test_scene_return`). Première marque : `ch8_05_camp`, la caméra repart du côté du camp, Sika sous les deux lanternes, chemin éclairé et gardes au fond, plus de feuille floue sous le joystick. Le feuillage en cause était la paroi de l'abri de feuilles voisin, laissé en place : le défaut peut revenir si le joueur tourne la caméra vers lui.

**Palais accepté à 14/20, retouches (27/12).** Ngono mourante filmée à hauteur de sa tête (0,3 m), perpendiculairement au corps, du côté opposé à son fils : profil couché, fils en profondeur. Essomba mourant : caméra avancée de 0,5 m vers le crâne et tournée vers Akissi. Restent : « il lève son arme » à cadrer à la ceinture avec le sabre (après le raccord de la prise de main), burin d'Alma posé sous le panneau.

**Chapitre 11, premier tour (26/12)** : au gué, on joue enfin Kamé sur sa rive (l'ancien corps était Sika, avec son double en face) ; Kamé reste à l'image pour la clé, le nom d'Alma et la main tendue (à genoux tous les deux, nouvel objet de prise `cle_aube`) ; Kouassi entre par l'est et recule blessé ; la nuit se passe assis autour du feu, les mains d'Alma sur le bras de Kamé (lueur du Soin, braise qui monte). Restent : lance de Kamé absente des prises, chant sans musique propre, lanciers de Kouassi raides.

Suite : chapitre 12 depuis `build/qa-campagne/film-ch11-d2fddedd/chapitre11_region-save.json`. Aucun âge de Mariam inventé. Aucun 18/20 validé.

## Dernière passe vérifiée — 25/12

Branche à jour sur main **143ef044**, PR **#431 en brouillon**, sans fusion. Ralliements du couronnement conservés et corps raccordés aux deux espaces. Dernier lot **01bef3da** : geste du Cercle des Rois, contact de la main, dalle et halo alignés, redressement. **171 tests / 4 390 assertions**, chapitres 1 et 2 réussis en 3D et 2D. Séquence native de 331 images relue ; film complet de 1 009 s depuis la sortie exacte du prologue terminé et revu autour du geste. Trois fins rejouées avec succès en 3D et 2D sur ce dernier lot. Dernière CI générale verte : **82f9fd96** ; CI sur **661ec0ff** en cours, ne couvre pas ce dernier geste. Détails et limites : [dossier QA](tech/qa-campagne-3d.md). **18/20 artistique non validé.** Portrait adulte du menu corrigé et captures FR/EN relues. Pause demandée à 04 h 00, heure de Paris : [point de reprise](tech/pause-qa-campagne-2026-12-25.md). Les sections suivantes conservent l’historique.

## QA de campagne 3D — `codex/kelenga-arrivee-tribut`, sans fusion (24/12)

Reprise de main `143ef044` (base initiale `535814e8`). Liste priorisée et lots par chapitre : [dossier QA de campagne](tech/qa-campagne-3d.md).
Contrôles des 16 segments principaux et 8 variantes ; reprises ciblées de la Source, scènes et objectifs traduits.
Raccords normaux vers les régions, ellipse adulte, retour aux quêtes tardives et trois repos de transition corrigés.
Les retours tardifs en province conservent leurs anciens lieux tant que leurs quêtes ne sont pas adaptées aux régions.
Continuité prologue → palais vérifiée : 16 segments, trois reprises de sauvegardes identiques, fin « prix fort », sortie 0.
Quêtes des Collines, vraie ouverture du conseil, objectifs et attentes selon les choix de la partie vérifiés.
Légendes visuelles sans doublons ; fromager du fleuve et torche dégagés, comparaison native finale revue.
Dernière régression ciblée : 44 tests / 238 assertions. Suite GUT locale incomplète à 600 s ; CI générale à confirmer ; avertissements de ressources à la fermeture ouverts.
Chapitre 1 : film de 16 min 26 s revu par échantillonnage et fenêtres ciblées ; première leçon bornée à huit tours.
Budgets Monts/Savanes et passage du Grand Grenier corrigés : 35 tests / 28 334 assertions.
Films muets distants : seize rendus relancés sur `b087516f` à cadence diagnostique 8, après rejeux complets réussis des chapitres 2 et 3. Contraste des plaques 3D renforcé, comparaison native en attente. **Revue artistique globale non terminée ; 18/20 non validé.**
Trois tests rouges corrigés (27 tests / 290 assertions avec la régression du Fleuve). Deux voies du chapitre 9 rejouées à cadence 8 avec succès ; nouveau film distant et CI en cours.
Chapitre 2 : borne et deux pins retirés du cadrage du défilé ; collisions déplacées aussi, bot intégral réussi, comparatif natif avant/après relu et versionné dans `docs/qa/captures/campagne-2026-12-24/`.
Chapitre 3 : échange Aya–Sika dégagé des enfants figurants. Chapitre 4 : figurants écartés de l’arène et soldats de dialogue liés à leur combat, captures natives relues ; chapitres 3 et 4 rejoués entièrement avec succès. Lot population : 10 tests / 1 668 assertions. Chapitre 5 : premier survol du film effectué, lisibilité nocturne du Grenier à examiner.
Fenêtre et son autorisés si nécessaires par Kevin lors de cette reprise ; rendus locaux brefs réalisés sans son. Aucune validation téléphone incluse dans cette passe.

Suite du 25/12 : pardon d’Aya et Alma cadré face à face, double suiveur supprimé immédiatement ; orientations des interlocuteurs et espacement du pêcheur/Nafi corrigés. Les poses limitées à un récit sont maintenant respectées aussi en 2D ; parcours 2D 4/9/12 réussis. Six combats adultes de la nef orientés dans sa longueur ; comparaisons natives relues, nouveaux films complets et rejeux des fins en production. Régression élargie 45 tests / 268 assertions avant les deux derniers correctifs, puis placement 2 tests / 33 assertions et lieu 2D 9 tests / 29 assertions réussis. Détails et limites dans le dossier QA. Objectif artistique 18/20 toujours ouvert.

Retour de Sékou, Éla et Boué au chapitre 13 : corps présents dès leurs répliques et plans dédiés. Sékou cadré aussi dans les deux couronnements, sans l’ajouter à l’exil. Régression commune 63 tests / 518 assertions réussis ; chapitre 13 et trois fins rejoués avec succès. Nouveau film complet du 12 revu par douze vues, celui du 13 en revue. Passe artistique des geôles en cours (matières et lumière), non encore validée.

Geôles : textures minérales, cages et braseros existants, lumière recuite et allégée ; 21 tests / 68 assertions réussis et comparaison en mouvement revue. Akissi déplacée hors de la formation d’Alma, introduction de la nef vide respectée ; 10 assertions réussies, comparatif natif relu. Chapitres 12/13 rejoués avec succès en 2D et 3D. La CI `51680745198` compte un test rouge sur des acteurs placés dans les murs des peintures 2D ; correction `d12d59cd`, suite locale 6 tests / 2 142 assertions réussie, nouvelle CI à lancer.

## Hautes Savanes en région continue — branche `claude/kelenga-vitrine` (23/12, PR 419, brouillon)

Plan en six lots (vers 19/20) enchaînés sans crédit à la demande de Kevin ; méthode et fichiers dans `docs/tech/region.md`.
**Fait** : 1 sols, herbe, mil, nature ; 2 lumière ; 3 vie (habitants à l'ouvrage, troupeaux, grand oiseau, sons placés) ;
4 **chapitre 5 entier dans la région**, est et ouest dans l'ordre voulu, trois entrées au Grand Grenier, village presque éteint
par le Tribut puis rallumé par une vague la nuit du serment, 15 trouvailles, 14 répliques de route ; 5 huit personnages par
retouche et accessoires ; 6 couches musicales, foulées selon le sol, vibrations. Bots `chapitre5_region` et
`chapitre5_region_vent` réussis (CI : « Bot (région des Savanes) »).
**Passe « de 12 à 19 » (23/12, sans crédit)** : quatre sortes de maisons, arbre à palabres et son banc, atelier, mobilier ; terre
calmée, village foulé ; tables rocheuses modelées ; village 541 → 428 appels de dessin au haut ; déserteurs et lanciers
tous différents ; ouvertures filmées (Tribut, feu, camp, épreuve, conseil, toit, serment), émotions des répliques ; toit
de la tour modelé, Massamba a sa silhouette, sa musique et une attaque en cinq temps (`vent_vole`, mêmes dégâts que
`taillade` ; vaut aussi pour le jeu normal et la 2D). **S24 mesuré le 23/12** (haut, robot, sonde `PERF_TRANCHE` toutes les 2 s : lieu, scène, ce qui limite) : 57 à 59 images/s partout,
sauf les 30 m avant la porte du village (**52 à 55**, processeur et carte graphique au bord). L'écran rend une image toutes les 17,04 ms :
c'est son rythme, pas une surcharge. Changement d'heure : terrain, montagnes et gestes repris d'une construction à l'autre
([BuiltMeshes], [CombatClips]), gel de 2,5 s → moins de 1 s. Ensuite allégé, à remesurer : habitants animés selon leur distance
([CrowdPace]), herbes sans matrice inverse et touffes fines au loin. Chauffe : 38,4 → 41,6 °C en 3 min 20, alerte 2 (modérée).
**Suite sans téléphone (23/12 après-midi)** : placement des plaques d'ennemis 28 fois plus rapide (il coûtait la moitié d'un combat au
processeur), Kamé et équipe cachés endormis pendant un combat, pièces au vent endormies au loin : image de combat 2,3 → 1,15 ms
sur ordinateur. **Bêtes, dans tout le jeu 3D** : douze squelettes refaits dans le bon sens (elles attaquaient à reculons), vrai
bond d'attaque, recul du coup et chute sur le flanc ([BeastReaction]) au lieu du tremblement et de l'aplatissement. **Visages vivants**
([FaceLife], 14 visages HD) : clignements, bouche qui suit les mots, sourcils et lèvres selon l'humeur. Point noir au milieu des
fronts corrigé (matériau des peaux). Zéro crédit. À juger sur S24. **Suite (23/12, 15 h)** : le regard suit
l'interlocuteur ; visages vivants étendus à 27 corps sans visage HD (17 complets, 10 à la bouche seule dont la peinture des yeux est à
refaire, `docs/tech/visage.md`) ; bonnet du berger, barbes et sourcils bleus corrigés ; coiffes ajustées
aux crânes (`tools/region/ajuste_coiffes.py` : turban et bandeaux couvraient les yeux) ; cheveux de Kamé éclairés (découpe des
mèches par `discard` : ALPHA_SCISSOR perdait le soleil près d'une lampe) ; **carte graphique** : le sol de la région ne lit que les matières visibles, image entière -25 à -31 % en rendu logiciel,
même image, à mesurer sur S24. Question à Kevin : mode « économie » à 30 images/s ? prochaine région ?
**Vitrine fusionnée dans `main`** (PR 419, 23/12). **Chapitre 8, Forêt des Racines** (branche `claude/region-foret`, PR 420) : région habillée,
éclairée, habitée, chapitre joué en entier par deux bots (`--depart=chapitre8_region`) ; détail et budget dans `docs/tech/region.md`. À juger par
Kevin : la sève basse tant que la source est barrée, les Racines-chemins en raccourcis (deux idées faciles à retirer), l'image. Reste : ouvertures
filmées, ennemis variés, mesure sur S24, sons écoutés. Dos des feuilles de la cour noir en plein soleil : corrigé ; bannières vérifiées.
**Chapitre 7, Collines de fer** (branche `claude/region-collines`, 24/12) : même niveau, `--depart=chapitre7_region` ; fosse en spirale, crête aux six
paratonnerres, Grand Fourneau, coulée de fonte, deux bots jusqu'au serment. Demande de Kevin du 24/12 : enchaîner une région après l'autre jusqu'à son arrêt.
**Chapitre 9, Grand Fleuve** (branche `claude/region-fleuve`, 24/12) : Itôndo sur ses terrasses de rondins, mangrove, gué, salines, péage et sa chaîne ;
`--depart=chapitre9_region`, deux bots. Neuf personnages du chapitre sans corps jusque-là ont leur tenue (Ekwalla, Pa Eboa, Étondè, Akwa, Ndjock…). À mesurer sur S24 : le lac couvre
toute la région, son eau est calculée à chaque pixel.
**Chapitre 10, Hautes Terres** (branche `claude/region-hautes-terres`, 24/12) : `--depart=chapitre10_region`, deux bots ; Grande Enceinte, vallée, falaises, Pierre du serment,
pont de laine, crêtes enneigées, fort. Mvondo, Ayissi, Tamo, Bilong, Ngambi, Eyenga et la veuve ont un corps, d'après leurs figures peintes de la version 2D.
**Chapitre 6, Lacs de brume** (branche `claude/region-lacs`, 24/12) : `--depart=chapitre6_region`, deux bots (Brume, Jour) ; cases-obus, puits de brume, rizières, camp, Grand Puits.
Bintou, Owona, Sadio, le batelier, la riziculteuse, le passeur et la vieille des remèdes ont un corps. Deux passages discrets dans un même lieu.
**Chapitres 1 et 2, Monts Voilés** (branche `claude/region-monts`, 24/12) : `--depart=chapitre1_region` et `chapitre2_region`, deux bots ; un archipel de crêtes sur une mer
de nuages, l'École, le Cercle des Rois, les ponts, la Forge, la Forêt, la Passe, d'après les images cibles. Balayer le Cercle réveille les stèles de tout le pays (idée [D]).
**Chapitres 3 et 4, la Source** (branche `claude/region-source`, 24/12) : `--depart=chapitre3_region` et `chapitre4_region`, deux bots ; sanctuaire ivoire et indigo, Bassin
et sa cascade, terrasses aux ruches, gorge, Chemin des pèlerins, Kossa sur pilotis, marais, digue et lac. Mère Aya, Sœur Néné, les Veilleuses, la cheffe et le messager ont un
corps. **Bug corrigé dans cinq régions** : un habitant posé à côté d'un déclencheur « parler » apparaissait deux fois (deux Bintou) ; test `test_region_doubles.gd`.
**Chapitres 11 et 12, Gué des Deux Rives et camp de l'Aube** (branche `claude/region-gue`, 24/12) : `--depart=chapitre11_region` et `chapitre12_region`, deux bots. Un anneau royal
brisé, une moitié sur chaque rive ; quand la clé est entière, un arc de lumière le referme au-dessus du gué (idée [D], à juger par Kevin). Les bannières du camp se lèvent comme avant.
**Chapitres 12 à 14, Ekondo la capitale** (branche `claude/region-capitale`, 24/12) : `--depart=capitale_region`, `chapitre12_capitale`, `chapitre13_region`, `chapitre14_region`,
`chapitre14_palais_region`, cinq bots. D'après l'image cible `DA_CAPITALE` (**proposition pas encore validée : à juger par Kevin**) : rempart de latérite, marché, roues d'eau, grand
escalier, palais sous l'anneau des rois. La science des rois dort sous Essomba et se rallume à l'aube, après le duel [D]. Le prologue et les intérieurs du palais ne changent pas.
**Toutes les régions du royaume ont maintenant leur version continue**, chacune derrière son drapeau.
**Tomber sans retour** : [RegionRescue] ramène au dernier chemin ; valait déjà pour la gorge des Hautes Terres, où l'on restait bloqué.
Modèles quantifiés : 38,8 Mo libérés.
Godot figé à la fermeture des tests (vu une fois, cause inconnue) : `tools/test.sh` l'arrête après 90 s, le bilan fait foi.
**Note historique du lot régional initial** (avant la passe QA du 24/12) : les régions ne remplaçaient les petits lieux que si la partie porte `region.savanes`
ou `region.foret` (`--depart=chapitre5_region`, `chapitre8_region`). La branche QA active désormais les régions aux raccords des nouvelles étapes ; elle ne migre pas silencieusement une partie déjà engagée au chargement. **Pas vérifié** : fluidité et chauffe sur S24 et S21, sons et
vibrations (rien écouté), geste de la corde jusqu'à la lucarne joué par une personne. [D] : toutes les places, distances,
niveaux de lumière et de son, textes de route, nuit au foyer après Pa Tiémoko, retour des cristaux de nuit.

## Bande-annonce Play Store — branche `claude/boutique-bande-annonce` (21/12, fin du point 49)

Vidéos FR et EN (~40 s, 1920×1080, -16 LUFS) tirées du vrai jeu 2D et montées en CI : détail et [D] dans `docs/boutique.md`. Musique et niveau non écoutés. Défaut trouvé au tournage et corrigé : le carton du chapitre 12 affichait les identifiants bruts `gue_des_deux_rives` et `camp_de_l_aube` sur la carte animée (`Journey.region_name` ne connaissait pas les repères ; noms ajoutés à `carte.json`, FR + EN, `test_journey.gd`). La carte statique du menu reste hors de la bande-annonce (panneau sobre). À juger par Kevin : choix des plans et de la musique.

## Défauts des captures boutique — branche `claude/defauts-captures` (21/12)

Bouton « HISTORIQUE » du dialogue traduit (`I18n.t` littéral + table anglaise ; « PASSER » l'était déjà) ; `tools/i18n.py` refuse désormais un libellé `UiStyle.button/label` ou `.text =` en dur et un `I18n.t(<expression>)` hors liste (balayage des écrans pause, reprise, sous-titres sonores, réglages son : rien d'autre trouvé) ; marge minimale des étiquettes de la carte contre le cadre : 12 px [D]. Tests : `test_i18n_texte_en_dur.py`, `test_i18n.gd`, `test_journey.gd`. CI seulement (Godot absent).

## Ducking, volumes par catégorie, pause, arrière-plan — branche `claude/son-ducking-bus` (21/12)

Bus `Ambiances` (eaux, feux, faune, climat) ; curseurs Général / Musique / Effets / Ambiances / Voix / Interface ; musique et ambiances baissent sous les répliques et sous les sons importants (`data/audio/ducking.json`, [D]) ; menu de pause : musique atténuée, effets et ambiances en pause puis repris ; arrière-plan de l'appli : tout se coupe, reprise au retour. Détail et points à écouter : `docs/tech/son_2d.md` (fin). Tests `test_audio_duck.gd`, CI seulement (Godot absent), **rien écouté**.

## Tension de discrétion et sous-titres des sons — branche `claude/son-tension-soustitres` (20/12)

**Fait** (détail et [D] dans `docs/tech/son_2d.md`) : couche de tension synthétisée (0 crédit) qui monte par-dessus la
musique du lieu quand des gardes approchent ou cherchent Kamé (`TensionMix`, `TensionLayer2D`,
`data/audio/tension.json`), pas des gardes en ronde entendus ; sous-titres des sons importants (cloche, pas de garde,
porte, sceau, pont-levis, bannière : `data/audio/legendes.json`, FR + EN, `SoundCaptionBar`, réglage « Sous-titres »).
Tests GUT sans son réel ; validé par la CI seulement (Godot absent), **rien écouté** : à juger sur S24 (montée,
retombée, volume de la couche, lisibilité des mentions). **Barre de sous-titres 3D et tension 3D (21/12, `claude/son-3d-legendes`)** : `SoundCaptionBar` au boot 3D (survit aux voyages, réglage respecté), `TensionLayer3D` sur le passage discret du couloir des servantes (même `TensionMix`), cloche à la capture si la donnée la prévoit ; le reste (portes, sceau, pont-levis, bannière, musiques) passe déjà par le récit partagé. Tableau « à écouter sur S24 » dans `docs/tech/son_2d.md`. CI seulement.

## Chaîne des chapitres (20/12, branche `claude/chaine-chapitres`)

`tools/check_data_chaine.py` (dans `check_data.py`, test en CI) : les départs directs des bots forment une histoire continue (dès le chapitre 7, tous les `chapitreK.fini` précédents ; jamais le `.fini` de son propre chapitre ; chaque `chapitreN.fini` est posé par `chapitres.json` ; chaque bot 2D part d'un départ qui existe). **Bot d'un seul tenant (20/12)** : `Bot2D` sait enchaîner des parcours (`chaine`, `reste`) dans la même partie, sans départ de debug entre deux ; `histoire_debut.json` (prologue, chapitres 1 et 2) et `histoire.json` (tout) ; `BOT_TIMEOUT=1500 tools/bot2d.sh histoire_debut`. **Joué sur le Mac par tranches** (prologue à 2, 6 à 9 et 10 à 14 réussis) ; **trou de jeu trouvé et corrigé** : arrivées manquantes `cour_novices` dans `gorge_echos` (le joueur sautait le combat de la meute `chiens_retour`) et `col_des_vents` (Sika posé loin du départ du chapitre 5). ~~Jamais joué~~ (Godot absent ici) : à éprouver sur le Mac par tranches avant la CI ; risque connu : l'équipe garde son niveau réel (les départs de debug la montaient). **Bustes manquants** (610 répliques sur 1 469 : Yandé, Mère Aya, Tamo, Bakary, Ekwalla, Tchakounté, Assiatou…) : en attente de l'accord de Kevin pour la dépense Kling (Higgsfield : 0,34 crédit).

## Aides contextuelles 2D — branche `claude/2d-aides-contextuelles` (20/12, point 40)

Neuf aides d'après le prologue dans `data/tutoriel/aides.json` (carte, partir, bannières, voile, conseil, bataille,
bestiaire, chroniques, photo) : détail et [D] dans `docs/tech/premieres_minutes.md`. Une fois chacune, mémorisée dans
`aide.<id>` (pas de champ de sauvegarde neuf), FR + EN, `test_coach_mecaniques.gd`. Plafond de liseré du treuil
rendu au défaut 2 % (mesuré 1,7 % et 1,5 %). Validation par la CI seulement (Godot absent) ; à juger sur S24 : délais
et lisibilité.

## Finition du son 2D (chapitres 12 à 14) — branche `claude/2d-son-finition`

Détail : `docs/tech/son_2d.md`. Audit automatisé des lieux 2D (`tools/audit_son_2d.py`, CI) ; six lieux à eau
sans boucle d'eau corrigés ; ambiance, feux et eaux du lieu quitté s'éteignent sous le voile du voyage
(ils se coupaient net) ; `tools/check_droits.py` (CI) refuse un fichier de `assets/` sans ligne au registre
(2 018 couverts) ; `docs/boutique.md` (FR/EN) ; **captures boutique 2D** (8 × FR/EN, `docs/boutique/captures/`, `tools/capture_boutique_2d.sh`, CI manuelle `boutique_captures`). **Sons (20/12, accord de Kevin)** : 7 bruitages générés (Higgsfield, 3,5 crédits ; il en reste 0,85) et
posés dans `audio.json` (famille de mixage `objets` ; portes, cloche, sceau, masse, lance) et **branchés par la
donnée** (`data/audio/declencheurs.json`, `SoundCues`, branche `claude/2d-sons-branches` : portes au voyage, cloche des
gardes et du siège, sceau de la chambre scellée, masse et lance en combat ; `test_sound_cues.gd`), validés par la CI seulement, pas écoutés. **Musiques des chapitres 12 à 14 (20/12, KH Music Pro, 0 crédit)** : siège jour/nuit, infiltration, duel d'Essomba (3 phases), boss du siège, trois fins, jingle de chapitre ; projets `art/audio/khm/chapitres/`, rendus sans écran, mesurés (`check_audio` vert), pas écoutés. Branchés par `audio.json` : siège (plaine = jour, brèche et porte du fleuve = nuit [D]) et infiltration (couloir, chambre, geôles). **Câblés (21/12, `MusicCues`, `declencheurs.json` → « musique », `test_music_cues.gd`, pas écoutés)** : duel d'Essomba en 3 phases (change aux PV d'Essomba, seuils 66 % et 33 % [D] modifiables dans la donnée, jamais de retour en arrière), boss du siège (Modou, Bakary, Kouassi [D]), les trois fins (étape de récit `musique`, une fois au début de l'épilogue), jingle de fin de chapitre (sauf le 14, qui a sa fin) ; la musique du lieu revient après le combat. **Les 15 derniers sons (20/12, synthèse maison, 0 crédit — branche `claude/sons-synthetises`)** : pas sur eau, pierre, métal, boue et sable (4 variantes chacun), pont-levis, bannière plantée, choc de bouclier, flèche qui passe, sceau, et cinq ambiances en boucle sans couture (foule de bataille, cachot, nuit du palais, bourdonnement ancien, treuil et chaîne) : `tools/audio/synthese_manquants.py` (+ `synth_*.py`), contrôlés par l'analyse (`test_synth_manquants.py`, en CI : spectre, enveloppe, silence, bouclage), mesurés (`check_audio` vert), au registre des droits, `a_generer.json` vide. Branchés par la donnée : sols par lieu (`data/deux_d/sons.json` ; `porte_fleuve` en pas d'eau [D]), ambiances posées au centre du lieu (`points`, portée = tout le lieu [D]), pont-levis (duel de Modou), bannière (Kamé au camp), sceau (glyphes de la chambre scellée), flèche et bouclier (techniques du siège, `mises_en_scene.json`). **Rien n'a été écouté** ; pas de technique « voie du sceau » dans les données : `sort_glace_ou_sceau` est joué par la scène des glyphes seulement. CI seulement (Godot absent).
**Voyage 3D (20/12, `claude/son-voyage-3d`)** : ambiance, eaux et feux du lieu quitté s'éteignent sous le voile (`Place.fade_out_sounds`, `SoundFade`, `test_sound_fade.gd`), durée contrôlée en CI (`audit_son_2d.py`) ; `tools/check_sons_utilises.py` refuse un son du catalogue déclenché nulle part (aucun orphelin aujourd'hui, exceptions : liste vide). CI seulement, pas écouté.
Reporté : fiches de référence `fiches_2d/` sans ligne de droits.


## Perf, taille et rapports de bots 2D — branche `claude/2d-perf-ci` (19/12)

Points 28 à 33 et 36 de la liste de Kevin. **Fait** : `test_perf_lieux_2d.gd` construit chaque lieu 2D
(jour et nuit) au niveau moyen et juge nœuds, mémoire vidéo estimée des textures et temps de
construction contre `data/perf/budget.json` › `deux_d` (détail par lieu dans `build/perf_2d.json`,
artefact `tests-junit`), puis enchaîne 60 changements de lieu et juge la fuite (nœuds, objets,
orphelins) ; `tools/check_unused_2d.py` (image jamais nommée, `.import` orphelin : aucune trouvée, 95 Mo de
webp déjà compressés, 12 sans perte seulement) ; `tools/check_core_tests.py` (seuil bloquant : chaque classe de
`core/` nommée par un test, liste `tools/core_sans_test.txt` qui ne fait que raccourcir ; GUT n'a pas de
couverture de lignes) ; `tools/ci/bot_journal.sh` : chaque bot garde son journal dans `build/bot-logs/` et
écrit `RAPPORT.md` (cause, plantage du moteur, erreurs, fin du journal) publié en artefact si un job bot échoue ;
`check_data.py` coupé (climat → `check_data_climat.py`), `test_combat_2d.gd` coupé (armes → `_armes`),
`check_size.py --proches` liste les fichiers à moins de 15 lignes de la limite.
**Plafonds `deux_d` resserrés [D]** sur la CI (186 lieux/moments, annotations `perf_2d` du job Tests GUT via
`tools/ci/annoter_perf_2d.py`) : pire lieu 319 nœuds (salines), 130,7 Mo (grande_cour), 337 ms (kelenga) ; fuite 0 nœud / 7 objets / 0 orphelin →
plafonds 500 nœuds, 200 Mo, 1000 ms, fuite 20 / 50. **Reste** : fichiers de plus de 389 lignes tous découpés (lots 1 à 3 : `StoryEventRouter`, `DialogueLens`, `KameTree`, `GlideWind`, `BattleFxShapes`, `BattleStrikes`, `BattleHudLayout`, `BattleRoster`, `BattleArena`, `BattleEventView`) ;
le temps d'image réel se mesure toujours sur téléphone (`tools/mesure_2d.sh`).

## Robustesse de la sauvegarde 2D — branche `claude/2d-sauvegarde-robustesse` (19/12)

Points 25-27 et 35 de la liste de Kevin. (25) le bot 2D relit le disque après **chaque** sauvegarde de
tous les chapitres (`SaveCheck`, « n sauvegardes relues » dans `BOT RÉUSSI`). (26) `test_save_migration_chain.gd` :
chaque témoin v1-v8 monte, se réécrit, se relit à l'identique ; contenu mal typé, clés inconnues, somme fausse.
(27) `test_reprise_2d.gd` : arrière-plan puis retour, ou appli tuée pendant l'absence, au milieu d'un dialogue
et d'un combat. (35) deux trous corrigés : « Continuer » sur un lieu sans carte 2D donnait un écran noir (désormais
retour au titre avec message, partie intacte) ; une rencontre absente des données lançait un combat vide
(désormais message, exploration continue). Rien n'a pu être joué en local (pas de Godot) : validé par la CI.

## Confort de l'interface 2D — branche `claude/2d-interface-confort` (20/12, points 34 et 37 à 44)

Audit : menus, manette, tailles de cible et réglages existaient déjà. Trouvés et corrigés : la **vitesse et la taille
du texte étaient gardées mais jamais lues** par le dialogue (maintenant appliquées, `UiTokens.reading_size`, poids
par jeton [D]) ; pas de mode daltonien (palettes Okabe-Ito `rouge_vert` / `bleu_jaune`, contraste renforcé, sous-titres
coupables : Réglages → Accessibilité) ; **aucun menu de pause en combat, dialogue ou cinématique** (Start, Échap ou
retour du téléphone ouvrent `PauseOverlay` ; refusé pendant une fenêtre de frappe ou de défense, dont le chronomètre est
réel ; les minuteries de combat respectent désormais la pause) ; historique du dialogue sans bouton (appui long
seulement) : boutons HISTORIQUE et PASSER (scène déjà vue : saute les répliques jusqu'au prochain choix ou événement),
historique de 20 répliques qui défile ; carte « Où en êtes-vous ? » à la reprise (Continuer, après une minute de jeu).
[D] : pas de bouton de pause à l'écran (bible : un seul bouton permanent), recap 7 s, tailles de texte des menus et des
choix inchangées. Non fait : aides contextuelles des mécaniques d'après le prologue (le coach ne couvre que les premières
minutes) ; contrôle de lisibilité à 130 % sur appareil. Validation par la CI seulement (Godot absent du poste).

## Campagne QA des bots 2D — 19/12

Tous les parcours de `data/deux_d/bot/` tournent en CI sur main (dernier run complet vert, 08e11e81) ;
seuls `chapitre7_fourneau` et `chapitre14_palais` n'y étaient pas : ajoutés au job « Bot 2D (chapitres 12 à 14) »
(délai 60 min). Aucun échec trouvé sur main, donc aucun correctif. Pas rejoué en local (Godot : import
de plus de 20 min sur ce poste). La PR #284 (chapitres 12 et 13, ancienne) est fermée : tout est déjà sur main.

## Premières minutes de la 2D — branche `claude/2d-premieres-minutes` (18/12, PR sans fusion)

Demande de Kevin : rendre exploration, rencontre, dialogue, premier combat et retour plus
immersifs et cohérents. Rendus natifs muets sous Xvfb (`tools/capture_premieres_minutes_2d.sh`,
lancé par `workflow_dispatch` avec `premieres_minutes=true`), jamais de fenêtre locale ni de téléphone.
Fait : regard des gardes en éventail fondu (`VisionFan2D`, plus d'aplat opaque) ; temps d'alerte
« ! » avant le rideau du combat (`AlertMark2D`, `GuardPosts2D.alert`) ; gardes battus qui s'effacent ;
Kamé vu en discrétion repart sous le rideau d'encre au lieu d'un saut sec ; texte des dialogues
avec pauses de ponctuation (`Typewriter.reveal_times`) ; couloir des servantes : rideaux qui
respirent et brasero animé. Combat, règles et équilibres non touchés.
Reste : gardes d'exploration encore issus du rendu 3D (à repeindre comme leurs poses de combat),
décors des autres lieux, écoute et mesures sur appareil.

## Plan vers 16/20 (2D et 3D) — lancé le 17/12

Kevin : « lance le plan en entier, commence par la 2D, sans t'arrêter jusqu'à la fin ».
Plan : https://claude.ai/artifact/RLEM5mH5tRz81F6bxLBfNk. Copie de travail `~/dev/trone-plan16`.
**Vague 1, 2D (faite)** : la secousse remettait la caméra à zéro et le menu couvrait le capitaine
(`BattleStage.rest_offset`) ; bandeau d'entraînement réduit à 170 px ; liste des techniques défilante
et descriptions sur deux lignes ; plaques à nom long non coupées ; « Raté » affiché une seule fois ;
la zone animée des torches ne repeint plus la brume.
**Vague 2, 2D (faite)** : chambre fermée sur les côtés, arêtes des bustes fondues
(`tools/art/fondre_bords_bustes.py`), lieu centré pendant les bustes, cachettes qui s'allument après
20 s [D], charge et cible du Porte-conduit visibles et annonce entière, poids du contact par
technique [D], souffle et report du poids au repos [D], jetons de l'ordre des tours plus grands [D].
**Vague 1, 3D (faite, PR 342)** : plafond solide, recul de caméra à l'arrivée [D], poussière ronde.
**Vague 3, 3D (commencée)** : le combat sur place se jouait vu de la caméra d'exploration (la
préparation des shaders lui reprenait la main) ; les gardes attendent que Kamé soit libre.
**Reste** : couloir repeint et posture des gardes (images à générer) ; vague 3 (flammes, armes,
cour avec la PR 340, gestes du duel, murs des appartements) ; vague 4 (récit à décider avec Kevin,
écoute du son, mesures sur l'A17, testeurs).

## Programme combat et beauté — 90 points, lancé le 18/12

Kevin autorise la poursuite jusqu’à demande d’arrêt. Même branche `codex/cour-ekondo-3d`,
commits distincts, sans fusion ; tests sans fenêtre ni son, pas de validation téléphone.
Point 06, préparations [D] (20/12) : planches `art/animation/preparations_20_12/` extraites des films CI. Masse : trois silhouettes distinctes (épaule / au-dessus de la tête / basse) ; sabre : lame levée lisible, plan large trop petit au début. Aucun code modifié.
Sabre, essais du 20/12 non retenus (aucun ne dégage la lame au coup 1) : axe de lame plus latéral (rejeté par le test de portée, 0,32–0,37 m
pour 0,25 m max), main libre avancée au coup 2 (même moignon à l'épaule, run 50550755995), main du coup 1 relevée à 1,25 m
(run 50594937059 : seul le pommeau se voit, la lame reste derrière l'avant-bras du garde). Piste restante : changer la caméra
`sabre_croise` du coup 1 (plus de profil) ou l'angle du garde, et inspecter le bras gauche dans Godot avec fenêtre. Branches d'essai
`claude/sabre-lame-bras` et `claude/sabre-main-haute`, non fusionnées.
Sabre, caméra `sabre_croise` de profil [D] (recul 0,9 / côté 3,2, run 50671287126) : lame bien visible au coup 2, figures plus grandes ; coup 1 encore un éclat court ; bras gauche toujours tronqué malgré la main libre déplacée (run 50672526527, essai annulé). Archive `duel_sabre/camera_profil/`.
Point 17, regards [D] (21/12, depuis le cloud) : `BattleGaze` (correcteur « RegardCombat », distinct de celui des dialogues) tourne tête et cou des corps humains vers l'acteur pendant une action, vers la menace la plus proche entre deux actions ; l'acteur garde son clip ; personne ne fixe un corps à terre. Règles pures `BattleGazeRules`, réglages `presentation.json` → « regards » (45° / 15°, 4/s). Tests `test_battle_gaze_rules`, `test_battle_gaze` ; pas encore relu en film.
Point 30, cadrage de groupe [D] (21/12, depuis le cloud) : une action sur 2 cibles ou plus quitte les plans serrés « cible » / « epaule » pour « zone » (`mises_en_scene.json` → « groupe », `BattleStaging.group_camera`) ; profils des duels et contre-plongée gardés. Test `test_group_actions_leave_close_shots_for_the_group_shot`. Pas encore relu en film.
Point 19, bêtes touchées [D] (21/12, depuis le cloud) : `BeastHitReaction` fait reculer une bête 3D dans le sens du coup (0,12 / 0,24 m pour 1,6 m de taille, moins si plus grande), tassée puis revenue en 0,22 s ; structures immobiles ; mouvements réduits : moitié, sans tassement ; 2D inchangé. Test `test_beast_hit_reaction`. Pas encore relu en film.
Points 37-38, traces au sol [D] (21/12, depuis le cloud) : `FxResidue` pose sous un impact lourd (éclat lourd, ondes : poussière ; foudre, flammes : brûlure) un disque qui tient puis s'éteint (0,8 + 2,2 s / 1,4 + 3 s), 6 au plus, matériau préparé au début du combat ; rien en 2D ni au niveau bas. Réglages `presentation.json` → « residus ». Test `test_fx_residue`. Pas encore relu en film.
Point 78, apparition de l'interface [D] (21/12, depuis le cloud) : `BattleHudReveal` fait venir ordre des tours, plaques puis fiches en fondu (0,3 s, décalage 0,12 s, `presentation.json` → « interface_entree ») ; rien avec les mouvements réduits ; une réaction de défense termine l'apparition. Test `test_battle_hud_reveal`. Pas encore relu en film.
Point 82, plan de fin [D] (21/12, depuis le cloud) : `BattleOutcomeShot` vise, à la victoire, les vainqueurs debout de profil à hauteur d'homme (plan « victoire »), à la défaite la plongée « chute » sur l'équipe ; rien en 2D. Tests `test_victory_shot_is_a_low_profile_on_the_winners`, `test_battle_outcome_shot`. Pas encore relu en film.
Points 23-24, contre-plongée et plongée [D] (21/12, depuis le cloud) : plan « ciel » (caméra à 0,6 m, regard à 2,1 m, `vise` nouveau dans les plans) pour la famille foudre ; test `test_sky_powers_are_framed_from_below`. Plan « chute » (caméra à 3,8 m, regard au sol) sur le dernier ennemi qui tombe, pendant le ralenti décisif ; tests `test_sky_powers_are_framed_from_below`, `test_decisive_fall_is_framed_from_above`. Pas encore relu en film.
Budget du combat, fuite des effets (21/12, depuis le cloud) : `test_battle_fx_fuite` joue deux salves de tous les effets de combat connus et vérifie que la scène revient à son nombre de nœuds de départ (aucun effet oublié qui s'accumulerait au fil d'un long combat).
Points 29 et 41, menace au sol [D] (21/12, depuis le cloud) : pendant l'élan lisible d'un ennemi, `BattleThreatRing` allume un anneau rouge au sol sous chaque allié visé (pulsation douce, éteint juste après le coup ; immobile en mouvement réduit ; absent en 2D, gardé à tous les niveaux de graphismes). Réglages `presentation.json` → « menace_au_sol ». Test `test_battle_threat_ring` ; pas encore relu en film.
Point 43, défenses distinctes [D] (21/12, depuis le cloud) : `DefenseSignature` ajoute au mot, au son et au geste une trace propre à chaque défense réussie : étincelles dorées pour une parade, étincelles et onde au sol pour la parfaite, poussière claire au pied pour une esquive ou un saut (le coup reçu garde l'éclat de la technique). Absent en 2D. Réglages `presentation.json` → « signature_defense ». Test `test_defense_signature` ; pas encore relu en film.
Point 73, chiffres sans accumulation [D] (21/12, depuis le cloud) : `BattleFloatCap` efface vite les plus anciens chiffres et mots flottants au-delà de 3 par combattant et 8 à l'écran ; un chiffre retiré ne pousse plus les suivants vers le haut. Réglages `presentation.json` → « chiffres_flottants ». Test `test_battle_float_cap` ; pas encore relu en film.
Point 71, acteur actif sur la scène [D] (21/12, depuis le cloud) : `BattleActorMarker` allume un anneau doré qui respire au sol sous le héros dont le joueur choisit l'action, éteint dès que l'action part (distinct des anneaux de cible et de menace) ; absent en 2D, immobile en mouvement réduit. Réglages `presentation.json` → « marqueur_tour ». Test `test_battle_actor_marker` ; pas encore relu en film.
Point 79, mise en garde [D] (21/12, depuis le cloud) : avant le premier tour, `BattleOpeningGuard` fait partir chaque combattant d'un pas en retrait (0,3 m, à l'opposé du camp adverse) et avancer à sa place avec ses appuis, l'un après l'autre (0,45 s, décalage 0,08 s) ; objets plantés immobiles, rien en 2D ni en mouvement réduit. Réglages `presentation.json` → « mise_en_garde ». Test `test_battle_opening_guard` ; pas encore relu en film.
Point 44, réactions de groupe [D] (21/12, depuis le cloud) : un coup sur plusieurs cibles les fait réagir en vague, du plus proche de l'attaquant au plus loin (0,04 s l'une après l'autre, 0,16 s au plus ; `BattleHitStagger`) ; qui tombe réagit tout de suite ; tous ensemble en mouvement réduit. Réglages `presentation.json` → « reactions_groupe ». Test `test_battle_hit_stagger` ; pas encore relu en film.
Point 48, alliés présents [D] (21/12, depuis le cloud) : quand un allié encaisse un coup, ses voisins à moins de 3,5 m reculent d'un petit pas (0,07 m, loin de l'attaquant) puis reviennent (`BattleAllyBrace`) ; ni en 2D, ni en mouvement réduit, ni pour qui est à terre. Réglages `presentation.json` → « allies_presents ». Test `test_battle_ally_brace` ; pas encore relu en film.
Point 72, explications contextuelles [D] (21/12, depuis le cloud) : la première fois dans la partie qu'une faiblesse est touchée ou qu'un coup est esquivé, paré ou paré parfaitement, une phrase courte s'affiche en bas de l'écran 3,6 s puis s'efface (`BattleTips`, `data/battle/astuces.json`, drapeaux `aide.combat.*` dans la sauvegarde) ; combats du récit seulement. Textes en français et en anglais. Test `test_battle_tips` ; pas encore relu en film.
Points 69 et 75, interface selon la phase [D] (21/12, depuis le cloud) : pendant qu'une action se joue, fiches de l'équipe et ordre des tours passent à 60 % d'opacité (fondu 0,2 s), puis reviennent en entier quand le joueur choisit (`BattleHudPhase`) ; plaques ennemies inchangées. Réglages `presentation.json` → « interface_phases ». Test `test_battle_hud_phase` ; pas encore relu en film.
Point 40, bandes de cinéma [D] (21/12, depuis le cloud) : une attaque liée (cinématique à deux) s'ouvre sur deux bandes noires (10 % de l'écran chacune) qui glissent en 0,25 s et repartent à la fin (`BattleLetterbox`) ; les techniques courantes n'en ont pas ; sous l'interface, fondu en mouvement réduit, absent en 2D. Réglages `presentation.json` → « bandes_cinema ». Test `test_battle_letterbox` ; pas encore relu en film.

**Reprise du 19/12 (branche `claude/project-thread-i363ms-2`, source `08e11e81`)** : films natifs muets refaits en CI
(sabre run 50541924772, masse run 50540421130). Sabre/Frapper : le masquage du torse du garde est **corrigé** aux deux
contacts (angle trois quarts) ; réserves : lame presque invisible au coup 1, bras gauche de Kamé tronqué au coup 2.
Masse sans particules : garde non masqué aux trois contacts, mais **poids visuel insuffisant** (tête petite et pâle, manche fin,
contacts Frapper/Fracas très voisins) : à reprendre avant les effets. Six PNG relus pour la masse, trois pour le sabre ; films entiers non relus.
Archives `art/animation/duel_sabre/native_trois_quarts/` et `duel_masse/native_sans_particules/`.
Masse, reprise [D] (`9ad547f0`, run 50545219921) : tête en fer forgé sombre (`fer_noir`), trois bagues de laiton : lisible comme
une pièce forgée, mais encore clair sous la lumière de la cour ; Frapper/Fracas toujours voisins. Archive `duel_masse/native_fer_sombre/`.
Masse, Frapper/Fracas [D] (run 50553975137) : contact de Frapper en balayage latéral (main 0,2/1,2/0,5 m, axe 0,4/-0,1/0,9), Fracas vertical : distincts au cadre ; Frapper raide, tête à moitié masquée. Archive `duel_masse/native_frapper_lateral/`. Points 01/03 : test de cohérence `tests/unit/test_presentation_distances.gd` (bonds toujours au contact, deux exceptions documentées), 3 tests/235 assertions. Sabre : bras gauche (coup 2) et lame (coup 1) non résolus, branche `claude/sabre-lame-bras` non fusionnée.
[Programme et suivi](design/programme-combat-90.md), [preuves et limites](qa/duel-adulte-journee-3d.md).
Suite commune source`888d8cf5` :**226tests /17 552assertions**,44scripts,317,86s.
94tests Python de preuves passent au dernier lot ;1319fichiers≤400lignes,1874données valides,
assets conformes. 197ObjectDB/26ressources restent retenus à la fermeture de la suite globale ;
les deux fichiers masse/sabre isolés n’en retiennent plus. UneAPI GUT dépréciée dans un ancien test.
Quatre parcours 3D headless avec sauvegarde/rechargement passent :prologue,ch1,ch7,palaisch14.
Le premier essai prologue, privé d’écriture dans le profil isolé, avait échoué au contrôle de
sauvegarde ; la relance avec l’accès autorisé au seul profil de test réussit, sans code modifié.
Pas de revue graphique ni campagne entière revendiquée par ces parcours.

Revue native source`bd831c97` :UI du sabre acceptée par racine et agent ; chorégraphie encore
à reprendre, Kamé masque le torse du garde. Garde source`6d902584` :front désormais régulier
et couverture réelle validée, mais trait trop ténu pour une validation artistique complète.
Témoins et provenance dans`ui_combat/sabre_v2/` et`garde_lointaine/front_regulier/`.

Sabre, correction du cadrage [D] :contre-test de masquage échoue sur l’ancien plan
(2,5–3,5% de largeur entre torses), passe avec angle trois quarts (9,2–11,3%).
Deux formats paysage, deux contacts, pieds/têtes conservés :1test/52assertions.
Nouvelle preuve native encore nécessaire avant acceptation visuelle de cet angle.

Garde lointaine, arrivée [D] :front ivoire/turquoise un peu plus large, encore présent au
contact puis extinction0,14s indépendante de la résolution. Six tests/226assertions,
prise conservée, aucun décalage de coût/dégâts/initiative ; contrôle headless3,62s/énergie60.
Preuve native`b2dc1ff9` relue (6PNG,aperçu entier3images/s,contact6images à10/s) :
front régulier, distinct et présent au choc accepté pour ce pilote de base ; archive
`garde_lointaine/native_v1/`, sans validation de toute arène/ennemi/niveau supérieur.

Tests masse/sabre :observateurs de contact maintenant déconnectés après résolution
(sans masquer un éventuel second contact). Élimine le cycle de références créé par
les callbacks de test capturant leur directeur ; contrôles métier inchangés.
Suite ciblée11tests/1731assertions,32,53s :aucun avertissement ObjectDB/ressources
retenues à la fermeture de ces deux fichiers (contre104/24 sabre et256/24 masse séparément).
Cela ne déclare pas les autres suites ni le jeu entier exempts de rétention.

Soutiens de texte offensifs/défensifs 3D affinés : fumée chaude #201b18cc [D], chute
arrondie/progressive ; bonus et compléments passent à une ombre de glyphes, sans
cartouches empilés. Rectangles, anneaux, textes/positions, inputs/horloges et 2D inchangés.
27 tests /2 549 assertions ciblés réussis (contraste FR/EN étendu à l’attaque, bords fondus,
géométrie/gaucher/deux inputs, défense et 2D), taille/traductions vérifiées. Rendu natif
encore nécessaire avant toute acceptation artistique ; aucune preuve déclenchée ici.

Garde adverse adulte [D] :attente redressée à deux mains, appuis40cm, tête147cm,
pointe limitée à27cm vers Kamé au lieu de traverser le duel rapproché. Son attaque est
maintenant entièrement récupérée avant le retrait ; retour à cette garde, chute prioritaire.
Le duel enfant, les groupes et la2D gardent leur chemin. Quatre nouveaux tests/29assertions
(prises120Hz, deux formats, lance entière dans le plan du sabre), régressions combinées
lance/sabre/masse/défense :30tests/1980assertions,76,99s. 66ObjectDB/23ressources retenus
à la fermeture de cette suite ; aucune nouvelle acceptation visuelle sans film.

- UI 3D : flottants d’états/mots secondaires en Barlow 32 px ivoire chaud [D], dégâts
  conservés en Marcellus 44 px (critique et dégâts de faiblesse prioritaires). Police fixée
  avant mesure : ancrage cible et évitement utilisent les rectangles complets réels. Aucun
  texte/événement/coût supprimé, chemin 2D inchangé. Vrai Fracas adulte testé FR/EN en
  1920/2340, coexistence dégâts/état et plaques/cadre ; suite 8 tests/5 018 assertions,
  puis contrôle explicite 2D/faiblesse 5 tests/371 assertions, headless/Dummy. Limite :
  hiérarchie artistique à confirmer par la prochaine preuve native, non déclenchée ici.

Cache des effets :les maillages d’arcs/anneaux distinguent maintenant leur nombre de
segments. Avant, un niveau bas pouvait reprendre le maillage haut déjà en cache.
Régression sur les vrais sommets et réutilisation :suite7tests/85assertions réussie.

Masse, matières de contact [D] :Frapper donne cinq petits traits de laiton, Fracas sept
fragments facettés d’armure, Tambour trois traits et deux impulsions elliptiques fines au
buste. Origine mesurée au centre de la vraie tête de l’arme ; aucun tirage du RNG de combat,
aucun coup/coût supplémentaire. Niveau bas réduit les formes, mouvements réduits sans
lumière et alpha borné. Tous les maillages restent identiques pendant l’animation et
s’effacent après0,24–0,36s. Banc sans particules préservé ; nouveau mode FX explicite.
Suite21tests/5820assertions,27,74s, sans rétention signalée à la fermeture ; banc headless
14,33s, trois contacts avec effets uniques et écart d’origine nul. Vidéo encore nécessaire.

Masse, reprises de silhouettes et de caméras [D] :Frapper arme latéralement à l’épaule,
Fracas réellement au-dessus de la tête, Tambour en pendule bas. Trois caméras trois quarts
séparent les vrais torses au contact (12,5–17% de largeur selon format/geste) ; impacts
rehaussés pour le buste réel du garde. Prises120Hz <1,71mm, six vraies actions×1/×2,
coûts0/30/30 conservés. Le banc mesure désormais Spine2, deux torses projetés et l’identité
de la garde adverse. Lot combiné :17tests/7325assertions,48,69s ;95tests Python verts,
1321fichiers≤400lignes,1875données valides. QuatreObjectDB/une ressource retenus à la fermeture
de cette suite ; aucune validation artistique de ces reprises sans nouvelles vidéos.

Masse, première intégration`fb2b3065` (supplantée par les reprises ci-dessus) :garde à deux mains et trois gestes distincts (Frapper, Fracas,
Coup de tambour) maintenant branchés au strict duel adulte contre garde. Quatre tests/92assertions
passent, avec six vraies actions AttackTurn (×1/×2), six timings parfaits, coûts0/30/30,
un contact/un lot de dégâts par action, bond d’approche/retrait, récupération entièrement attendue,
retours aux racines et profils de réaction partagés intacts. Prises120Hz : écart maximal3,96mm ;
les contacts statiques sont à16,2/15,5/6,4cm du torse ; mesure réelle au marqueur <25cm.
Cadrages :1test/1515assertions supplémentaires sur21poses et deux formats paysage.
Banc headless14,36s/15poses, prises réelles <12mm, trois tests Python de contrat avec défauts
injectés. Preuve native`61ab8ec4` reçue :15PNG/aperçu entier1image/s relus ; masque du garde et
similitude des préparations rejetés artistiquement, corrections ci-dessus à refilmer.

Inventaire enrichi :les dix surcharges adultes lance/sabre/masse/projections exposent
leurs conditions réelles, sources, caméras, durées et marqueurs. Le générateur charge ses
résolveurs après les autoloads, sans erreurs de compilation ; aucune animation de catalogue
n’est déclarée validée par ces seules métadonnées.

Inventaire :223techniques jouables,230cas technique/arme (117contacts,44projections,
54sur place,15liées). [Catalogue](design/inventaire-attaques.md) et12fiches artistiques prioritaires.
Leur identité n’est pas déclarée validée par l’inventaire seul.

Duel adulte/lance : garde vivante redressée (pieds55cm contre97cm, bassin+19cm),
deux mains/doigts conservés ; cuisson60Hz pour les prises, sans revendication FPS.
Frapper/Percée/Balayage distincts, bond court et retrait après récupération entière.
Réactions torsion/recul16cm/diagonal11,7cm ; chute prioritaire. Vraie défense et victoire
six actions22,68s. Cercle sur Head réel+12cm, pieds cadrés jusqu’à la fin de récupération.
Avant/après quatre actions relus30,13→16,23s, mêmes dégâts79/58/110/68.

Banc de cour étendu : captures des vrais sous-menus Techniques/Objets FR/EN, après leur
fondu ; contrôle des listes dans la moitié droite. Aucun choix ou texte injecté.
Géométrie headless paysage conforme (3techniques/4objets, deux langues),88tests Python
réussis ; source0dcb5268 relue sur six vues du jeu par racine et agent.
Archive `ui_combat/listes_adulte_v2/`, âge et vrai modèle adulte contrôlés.

Revue UI f0de413d : commandes principales/plaque acceptées, listes FR/EN rejetées pour
leurs cadres intérieurs trop lourds ; témoin `ui_combat/essai_listes_palais/`.
Lignes/Retour affinés dans7c0034da,13tests /480assertions ciblés racine réussis ;
Nouvelle sourceee9a4801 rejetée par le contrôle âge/modèle : Place.create écrasait
les drapeaux et construisait encore l’enfant. Six vues UI relues, témoins
`ui_combat/essai_age_reinitialise/`. Âge désormais choisi après création du décor,
test de construction réelle adulte/enfant :3tests /22assertions verts. Relance0dcb5268 relue : six vues acceptées pour ce lot UI.

Contraste local : soutien diffus sous les mots, séparation finale des dégâts/plaques
24px contour compris, vérifiée pendant montée/fondu. Réussite défensive par arc fin,
centres/rayons et jugement conservés ;2D intacte. Cache du dégradé classé sans texte.
Correction suivante : cœur sombre concentré sous toutes les lettres défensives, ascension/descente
réelles, franges courtes ; plaques/dégâts inchangés. Agent :30tests /2233assertions ;
racine :1test /292assertions. Contraste composite≥4,5 sur blanc/feuillage/sol clair ;
preuve native f32061db relue :4PNG par l’agent et12,4–14,4s à3images/s par la racine.
Contraste accepté pour ce lot ; petits cartouches encore assez rectilignes, sans grand panneau.
Nouveau correctif flottants : ancrage sur Spine2/Spine1 réel, côté libre du torse,
reprojection pendant montée/fondu et protection des bustes/HUD/plaques. Agent :13tests
/2546assertions, vraie frappe adulte et groupes4alliés FR/EN deux largeurs ;2D conservée.
Preuve native de ce placement encore à produire ; repli sans squelette humain non relu.
Listes/Retour3D désormais plats : titres32px réguliers, descriptions24px sur2lignes,
coûts28px avec colonne/marges ;13tests /480assertions ciblés racine réussis.
L’aperçu adulte0dcb5268 valide ces listes en pixels ; pas de validation globale
des groupes ou du portrait adulte par cette preuve.
Portrait adulte en intégration : buste2D existant320px recopié bit pour bit dans UI19Ko
(source/copie SHA d8d7c343…), AtlasTexture192×192, UV du masque normalisés. Rail et fiche3D
changent pour Kamé allié après chapitre1 ; prologue/2D/autres héros conservés. Comparaison
CPU72/84px relue ;24tests /604assertions agent verts, droits/export/budget vérifiés.
Nouvelle preuve native requise pour le cadrage atlas et le résultat dans le vrai HUD.

UI : menu à droite, rail des tours à gauche, centre libre, portraits recadrés, filets et
fonds affinés. Deux vues natives source6e0d19b4 relues et archivées ; portrait adulte absent.
Consignes défensives courtes et plaques ennemies allégées intégrées au lot1c6ca4bd.
Lecture de préparation sur la vraie arme, textures du corps préservées, jugement inchangé.
Film complet1c6ca4bd relu :29PNG, aperçu entier et30images13,7–14,7s ;
preuve `art/animation/duel_adulte/complet/`, victoire22,68s,28échantillons défensifs
au contrat, ymax0,787. Ce film précède les caméras différenciées71d5ceab.

Trait du père : véritable projection depuis le fer, racine fixe et coût35 conservés.
Six PNG et film4,27s source1c6ca4bd relus ; trajet2,1–2,7s à15images/s examiné.
Preuve `art/animation/projection_lance/native_v2/` : garde/menu/émission acceptés,
préparation encore discrète. Nouveau lot : filaments concentrés autour du fer, calés sur
le geste sans attente supplémentaire, disparition au marqueur ou à l’interruption.
21tests /3467assertions ciblés réussis ; contrôle headless conforme.
Concentration source55770087 relue sur sixPNG et1,6–2,25s à10images/s, témoin
`projection_lance/concentration_validee/` ; le contact personnalisé suivant reste à relire.

Contact de Trait du père en cours : fragments turquoise/ivoire autour du point d’impact,
centre du buste dégagé et lumière locale brève selon niveau ; le garde absorbe par un pas
arrière12cm distinct du choc physique de Percée. Coût/résolution inchangés ;16tests /400assertions ciblés réussis.
Premier film de contact e1812367 relu en préparation : fragments vus sur la tranche,
donc trop discrets. Témoin `projection_lance/essai_fragments_tranche/`. Orientation vers
la vraie caméra corrigée ;5tests /240assertions ciblés réussis, nouveau
rendu f0de413d relu :6PNG, film entier3images/s et contact10images/s.
Témoin `projection_lance/native_v3/` accepté pour ce pilote : fragments visibles de face,
prise et silhouettes dégagées, absorption/retour. Ce n’est pas une ultime spectaculaire.

Contacts physiques du pilote affinés : petites étincelles de contact remplacent les grandes
gerbes génériques ; Percée conserve son trait axial, Balayage son arc mais l’onde magique
au sol devient de la poussière d’appui. Périmètre adulte/duel strict, autres présentations
conservées ;31tests /3848assertions ciblés réussis (contacts, récupération, catalogue et
i18n). Film f0de413d relu :29PNG, aperçu entier et défense10images/s ;
témoins `duel_adulte/contacts_fins/`. Contacts acceptés, contraste défensif encore à renforcer.

Caméras de contact : Frapper court, Percée plus basse/oblique, Balayage plus haut/ouvert.
Périmètre adulte/duel strict ; mouvements réduits et défense préservés.
22tests /4071assertions réussis ; sixPNG et deux passages6images/s source71d5ceab relus : cadrages acceptés,
preuve `duel_adulte/cameras_distinctes/`. Gerbes génériques trop larges repérées pour la suite.

Serment : prototype isolé, sans attribution canonique. Couronne/éclairs/réception du filmv5
relus. Nouveau raccord entrée/sortie vers la vraie garde et écart des mains progressif :
13tests /1380assertions ciblés réussis, contrôle headless11,23s ; film1c6ca4bd relu (13PNG, aperçu entier, entrée/sortie6images/s),
archivé dans `art/animation/serment_du_ciel/native_v6/`. Raccord accepté sur ce prototype.
Trois essais de caméra écartés conservés ; témoin corrigé b1332c0e accepté sur29PNG,
aperçu entier et30images13,7–14,7s. Garde encore ancienne dans ce témoin.

Cercle de lance adulte implémenté, premier pilote natif relu : geste vertical/coupe en éventail1,85s,
croissants peints vers les vraies cibles,40Énergie et catalogue conservés ; garde vivante
réutilisée en groupe.53tests /5086assertions ciblés réussis (Cercle, Trait, prises, réactions,
ancien duel et i18n), prise maximale1,54mm échantillonnée120Hz. Quatre cibles réelles,
×1/×2, un seul bilan ; retours d’appui et disparition des effets contrôlés. Le mouvement
préparatoire a été corrigé pour éviter un passage instable des bras ; aucune tolérance relâchée.
Banc groupe headless4,57s conforme, sans dérive et énergie60 ;85tests Python réussis.
Vraie fenêtre offensive du groupe : parfait jugé une fois à ×1/×2, quatre dégâts,
une seule action ; test ciblé14assertions réussi.
Banc natif automatisé pour quatre gardes, siximages et MP4 sans audio ; contrôle des
quatre trajets, réactions et retours ajouté. Film à produire, aucune acceptation artistique
du pouvoir annoncée.
L’aperçu de cour sélectionne désormais explicitement l’adulte et note son modèle ; l’ancien témoin
UI f0de413d montrait l’enfant, dont pose/tunique restent à traiter séparément.

Les90cases restent ouvertes à l’échelle du jeu : les preuves ci-dessus concernent le pilote,
pas les autres armes, groupes, âges, arènes ni la campagne. Prochain : accepter les films
consolidés, puis particulariser impacts et autres signatures. PR#340 fermée sans fusion ;
aucune réouverture ni fusion effectuée.

Premier pilote sabre adulte contre garde en préparation : deux coupes opposées,
garde vivante à une main, liaison depuis la vraie pose précédente et bond court.
Le revers ne poursuit plus les8cm de recul de réaction du garde ; pause locale0,14s.
35tests /1788assertions de régression réussis avant cette dernière correction ;
5tests /70assertions finaux sur garde préchauffée/liaison, deux timings réels×1/×2, positions
et vraie lame au torse (18,9/22,8cm maximum au centre de référence).
Règles inchangées : deux dégâts, une résolution, gain15Énergie ; pas Danse des lames.
Preuve native sans particules encore à produire, aucune acceptation artistique déclarée.

Premier Sabreae82c799 relu sur9PNG : reçu natif correct mais rejet artistique.
Les timings parfaits blanchissent le corps ; verdict central et deux côtés de dégâts trop
présents. Témoin `duel_sabre/essai_corps_blanc/`. Réussite3D désormais limitée à l’arme,
sans repeindre peau/tenue ; mains nues humaines : motes discrètes,2D/bêtes inchangées.
10tests /111assertions ciblés verts ; la vraie séquence Sabre surveille les matériaux sur
chaque image. Le banc annonce désormais « sans particules », pas « sans effets » puisqu’il
garde le vrai feedback de timing. UI offensive intégrée en préparation : verdict/bonus et aide courte près du cercle à droite,
surfaces légères ; centre libre. Géométrie, jugement, deux inputs, manette/gaucher et2D
conservés. Agent8tests /152assertions +9/149contacts réussis ; preuve native requise.
Zone commune intégrée en préparation : côté hérité entre nombres d’une même cible,
recherche bornée de ce côté, changement de côté conjoint si nécessaire, timing offensif
protégé. Agent9tests /11202assertions sur vraies actions Sabre, FR/EN et4alliés/deux
largeurs. Racine2tests /7326assertions verts : cas strict1allié/1garde vérifié avec
AdultSabreDuel3D.matches, puis4alliés, vrais tours et deux inputs Parfait par action.
Le mode testé est la valeur canonique « normale ». Nouvelle relecture native requise.

Garde lointaine en fabrication : hampe transverse/poussée1,70s, front unique partagé par
les cibles réelles, absorption24cm puis retour. Règle conservée : retard0,6 dans la file,
40Énergie/puissance60 ; pas changement de rang physique.4tests /155assertions réussis :
prise120Hz (écart max0,775mm), un front/4cibles, coût/initiative/retours, vraie fenêtre
offensive×1/×2, cadrage deux aspects et mode bas/réduit. Contrôle headless3,61s conforme ;
premier rendu92ae2d40 relu sur6PNG et film entier3images/s : corps/poussée acceptés,
front rejeté pour angles entre les rangs. Témoins `garde_lointaine/essai_front_anguleux/`.
Courbe peinte/à bords fondus maintenant testée (5tests /182assertions), géométrie réutilisée
entre les images. Source49e2adb9 relue sur6PNG : l’accordéon subsiste malgré les tangentes
lisses. Témoin `garde_lointaine/essai_front_ondule/`. Nouveau front en secteur régulier,
borné par angles/distances des vraies cibles, bords encadrant les deux rangs ; couverture
3D contrôlée dans le reçu.5tests /216assertions et contrôle headless3,63s conformes.
Nouvelle preuve requise avant acceptation visuelle.

Preuve Cercle9b1abe5b :6PNG, film4,63s à3images/s, contact10images/s relus.
`cercle_lance/native_v1/` accepté pour ce pilote (quatre cibles réelles), pas validation globale.

## Cour d’Ekondo 3D — duel en mouvement, PR #340

Même branche, sans fusion. Bonds rasants avec poussée/réception et vrais appuis pour
l’approche et le retrait, avant/après le clip original intact. Garde à deux mains du soldat,
pointe vers Kamé, retrouvée après sa riposte ; groupes, cibles basses, immobiles et 2D
conservent leurs replis. Le bond reste sélectionné après une posture, ×1/×2 contrôlés.
**86 tests GUT /21 778 assertions et 14 tests Python réussis**, budgets aux trois niveaux
conformes. Banc haut explicite : contrôle headless 22,04 s contre 36,28 s avant ; Frapper
contacte en 1,37 s contre 4,13 s, dégâts 79 /58 /82 et victoire conservés.
Référence native complète relue, run `50194468271`. Premier après écarté pour la lance
verticale du garde ; pose et preuve du vrai retrait corrigées. Film final réussi et relu,
run `50197002975`, source `0b120ee0` : **22,37 s contre 36,60 s**, 30 PNG et film muet.
Gain de rythme accepté, pointage de la lance et retours en garde plus lisibles ; appuis
procéduraux, clip du garde et détails des prises encore perfectibles. Pas de qualité
équivalente à Expedition 33 ni de FPS, nuit, téléphone ou campagne complète annoncés validés.
[Bilan et limites](qa/cour-ekondo-duel-en-action.md).

### Pilote Percée imprégnée de foudre — livré et relu

Périmètre final demandé : préparation reconnaissable, exécution spectaculaire, contact
puissant, récupération crédible, puis arrêt. Aucun enchaînement automatique vers les autres
armes. Charge sur la vraie lance, bond rasant, décharge au contact, réaction renforcée et
retour en garde après le vrai clip. Coût 25 et règles inchangés ; aucune attribution au
prologue. Lance d’orage reste liée à Kamé–Sika. **101 tests GUT /21 970 assertions et 21 tests
Python réussis**, contrôle headless enfant/adulte ×1/×2 conforme, un seul contact et retour
exact. Avertissements de ressources retenues à la fermeture conservés, pas de diagnostic
de fuite résolu annoncé. Banc natif automatisé ajouté : 25 PNG, film muet, modèle réel enfant/adulte, comparaison
Frapper/Percée, validation des contacts et phases. Premier film natif écarté : trace adulte figée en triangle et textes
superposés. Durée/longueur de trace et espacement corrigés avec régressions (15 tests
/192 assertions réussis). Second film réussi et relu, source
`3b4b60f8`, run `50204109789` : 21,77 s, 25 PNG et MP4 sans audio. Quatre phases acceptées
sur le pilote ; prises/raccords adultes encore perfectibles. Preuves `art/animation/percee_foudre/`.
**Arrêt après livraison demandé par Kevin ; pas de suite automatique.**
[Cadrage](design/attaques-signatures.md), [validation](qa/percee-foudre-3d.md).

### Serment du ciel — prototype livré et filmé

Prototype isolé demandé par Kevin : Kamé adulte, charge, résistance, ascension et couronne
brisée, convergence, plongée de foudre, réception et retour en garde. Aucun déblocage ou coût
canonique ; le banc résout une Percée existante au seul choc. **111 tests GUT /22 251
assertions et 31 tests Python réussis**. Trois essais rejetés (contact, cadrage, pose figée) ;
horloge du vrai squelette synchronisée, caméra/éclairage/HUD restaurés. Film final réussi et
relu, source `0db27fdb`, run `50279733381` : attaque 8,73 s, film muet 11,27 s, 13 PNG.
Livré comme prototype de mise en scène : couronne/éclairs géométriques et gestes procéduraux
encore à affiner. Même branche, PR #340 en brouillon, sans fusion ; aucune fenêtre locale ni
son. Preuves `art/animation/serment_du_ciel/native_v4/`. [Bilan](qa/serment-du-ciel-prototype.md).

### Arbres proches et pieds des murs

Même branche, sans fusion. Écorce et rameau originaux ImageGen intégré, sources et prompts
archivés ; troncs et branches courbes à normales lissées, racines, feuillage texturé à
alpha découpé. Le massif lointain validé dans `native_v8` est conservé.
Bande de terre à bord fondu, éclats de pierre et petites pousses au pied des murs, hors du
duel et de la porte, sans collision ni ombre. 60 tests /25 062 assertions et 12 tests Python réussis ; budgets aux trois niveaux conformes.
Salle seule : 62 appels /219 270 triangles. Quatre PNG natifs relus, run `50191029096`,
source `4c24bde4`, preuves `native_v9`. Feuillage moins géométrique, écorce lisible,
contact périphérique discret et lumière du duel préservée. Banc complet : 155 appels
/262 783 triangles /une lumière à ombre ; pas une mesure FPS. Fourches encore régulières,
nuit et parcours de caméra non validés. [Bilan](qa/cour-ekondo-arbres-contact.md).
Méthode réutilisable conservée dans [Décors en profondeur](tech/decors-en-profondeur.md).

### Passe matières précédente (référence avant les volumes)

Même branche `codex/cour-ekondo-3d`, [PR #340](https://github.com/YANKAMKEVIN/trone-vacant/pull/340)
en brouillon, sans fusion, rebasée sur main `050ae85c` (vague 2D de Claude conservée).
Trois matières dédiées enduit/grès/bronze avec normales et rugosités ; ferrures, gravures,
verrou modelé, tentures tissées, lanternes, poteries et feuillage PBR du prologue.
Reflet local au haut ; capture corrigée en haut explicite/1080p. Premières vues trop
sombres retirées : ambiance de sonde, brume et ancien feuillage corrigés, régressions ajoutées.
**34 tests ciblés /5 647 assertions et 11 tests Python réussis**, données, taille,
budget, traduction et version vérifiés. Budgets aux trois niveaux : dans les limites.
Deux PNG bruts relus, run `50132580862`, code `cb12151e`, vrais corps/HUD/caméra.
[Bilan, comparaison et sources](qa/cour-ekondo-matieres.md). Volumes et végétation
restent plus simples que le concept. Tests headless/Dummy, rendu Xvfb distant/Dummy,
aucune fenêtre locale ni son, pas de téléphone. CI complète à attendre avant fusion.
Le Porte-conduit reste un chantier distinct à finaliser.

## Plan qualité — état courant

Plan `docs/design/plan-qualite-16-20.md` lancé. PR #329 fermée ; travail de combat repris
dans la PR #338, fusionnée par un autre intervenant. Le duel Kamé–garde et les cinq chantiers 2D ont ensuite été fusionnés dans la PR #339.
Le lot courant est la cour 3D décrite ci-dessus.
Les dossiers narratifs restent sur l'ancienne branche ; aucune scène ajoutée à ce chantier.
Tests locaux headless/Dummy ; images natives sur Xvfb distant et films sans piste audio.
Pas de téléphone. Canon conservé : jumeaux de 12 ans au prologue, 19 après sept ans.
Aucun 16/20 ni essai humain de campagne annoncé comme acquis.

## Cinq chantiers — lot livré, validation humaine ouverte

Lot précédent fusionné par Kevin dans la PR #339 (`a9978cd5`), CI complète réussie
(run `50095179610`). Contacts du garde compacts et inclinés
vers le buste ; portée et hauteur contrôlées, éclats Frapper/Percée/Balayage distincts.
Terrain 2D peint et caméra fixe ; liste défilante accessible à la manette.
Exercice « Trois usages de la lance » : deux gardes et un capitaine résistant, rangés sans empiéter sur Kamé, sans
modifier les techniques réelles. Réglages [D] : capitaine 420 PV, vitesse 18, quatre baumes.
Porte-conduit d’entraînement 2D : huit peintures, cible annoncée, charge persistante,
interruption, purge et action alliée garantie avant frappe/reprise. Aucun PV, objet ou
progrès de campagne consommé. Modèle 3D, portrait propre et insertion dans le récit restent ouverts.

**98 tests GUT / 1 880 assertions et 57 tests Python réussis**, données, traduction, taille,
budget (2D 92,6 Mo), version et mixage vérifiés. Bot du prologue 2D réussi jusqu’à
`recit.prologue_09`, sauvegarde relue. Suite globale intermédiaire : 2 302 / 2 303 tests ;
seul échec de registre corrigé et retesté (4 tests / 366 assertions), inclus dans les 98 finaux.
La CI complète de cette livraison a réussi ; lot fusionné dans main.
Rendus natifs 50090079011 (`4033175d`) et 50093644315 (`a0d981d9`) réussis :
**213 PNG relus, films de 52,13 s et 12,30 s sans piste audio**. Tests sans fenêtre locale ni son.
[Bilan, preuves et limites](qa/cinq-chantiers-duel-2d.md) ;
[session de référence et fiches](qa/reference-jouable/README.md).
La découverte humaine de 20–30 minutes n’est pas encore mesurée ; aucun 18/20 annoncé acquis.

## Socle du duel peint 2D — lots précédents

Historique du lot fusionné : `codex/kame-garde-approche`, PR #339.
Frapper, Percée et Balayage gardent leurs préparations, contacts et intermédiaires propres.
Le garde reçoit chacun avec une silhouette distincte puis un dessin de récupération ;
le coup fatal conserve sa réaction pendant la disparition, sans retour intempestif.

Le garde utilise ses deux techniques existantes : Coup de lance horizontal (0,60 s),
Taillade haute avec descente dessinée et contact diagonal (0,95 s [D]), toujours en deux
temps défendables. L'annonce reste ancrée au pied porteur, au lieu de reculer de 35 cm ;
prédiction et geste partagent leur marqueur. Dégâts, coûts, statuts, IA, fenêtres de défense,
partitions et 3D préservés. Menu à droite, ombres et noms raccordés, peintures intactes.

Lot précédent du garde : six nouveaux dessins, deux planches 2040 × 1280, sources/prompts/calibrage
et droits archivés dans `art/deux_d/garde_lance/suite/`. Assets 2D : **89,0 Mo**, dans le budget.
**59 tests GUT / 1 085 assertions et 20 tests Python réussis**, données, budget, taille,
traductions et version vérifiés. Banc headless : 20 actions sans refus ; coups reçus dans
les cas avant/après, parades en ×2 et de nuit, deux contacts par Taillade et victoire.
[Rendu natif 50067305237](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/50067305237)
réussi sur `aad8056b` : **124 PNG relus et film muet 43,27 s**, survolé puis inspecté
sur Taillade, récupération de Percée et Balayage ×2. Preuves dans le dossier artistique.
Réception de Kamé livrée sur la même branche : trois nouveaux dessins (absorption, reprise,
rassemblement), planche complémentaire 1734 × 840 et deux semelles relevées par pose.
Racine fixe, retour en garde sans pose aérienne ; parade, nouvelle attaque, second impact
et chute invalident les rappels. **66 tests GUT / 1 226 assertions et 35 tests Python réussis** ;
assets 2D à **89,5 Mo**, données, budget, taille, traductions et version vérifiés.
[Rendu natif 50076394072](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/50076394072)
réussi sur `99c5bced` : **187 PNG relus et film muet de 52,13 s**, survolé puis inspecté
sur les trois étapes à ×1 et ×2 ; nuit, parades et victoire vérifiées. Sources, prompts,
calibrage et preuves dans `art/deux_d/kame_lance_duel/reception/`.
[Bilan courant](qa/duel-2d-reception-kame.md).
Finition suivante : recouvrement des silhouettes au contact de lance, encore visible
dans le témoin ; la portée et la chorégraphie offensive n'ont pas été refaites dans ce lot.

Preuves précédentes : [réactions](qa/duel-2d-reactions-garde.md),
[intermédiaires de Kamé](qa/duel-2d-intermediaires.md), [premier duel](qa/duel-kame-garde-2d.md).
L'animation reste dessinée par poses enrichies ; ces contrôles ne donnent pas une note
à toute la campagne et ne mesurent pas la fluidité sur appareil.

## Kamé face au garde — approche armée

L'avance utilisait encore la marche/course d'exploration : les bras abandonnaient la prise.
Une base de garde propre à la technique reste maintenant sous les frappes et réactions.
L'approche et le retrait utilisent des pas chassés : le pied du côté du déplacement part,
l'autre rassemble sans croiser ; pied porteur fixe dans le monde. À portée, aucun trajet
ajouté. Contact, portée mesurée, récupération complète et repli pour cibles basses conservés.

Réglages [D] `appuis.garde` : pas de 0,70 m à 1,70 m de taille (adapté au personnage),
levée de 0,035 m, cadence maximale de 4,5 appuis/s à vitesse ×1, y compris au sommet
de l'accélération. Les clips Blender eux-mêmes ne sont pas réexportés.
Tests du lot final : **25 / 752 réussis** (prise, appuis, cadence, raccord, vitesse des
clips, récupération, vraie attaque et banc). Le raccord Frapper → Percée immédiat sur le
même corps reproduisait un écart de prise de 0,1418 m : annuler l'ancienne garde puis évaluer
la nouvelle pose à temps nul dans la même image le ramène à 0,000013 m. La récupération
offensive est entièrement attendue avant cette préparation. Ce contrôle concerne l'axe du
manche, pas le modelé des doigts. Les pieds réels restent à moins de 25 mm des cibles IK ;
cadence mesurée sur trois appuis : 12,86 → 4,50 appuis/s.

[Preuve native finale — run 49925256641](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/49925256641),
code `b1fe765f`, Xvfb/Dummy : **24 PNG relus et film muet de 27,23 s échantillonné**.
Les techniques s'enchaînent sur un seul corps (identifiant vérifié dans le manifeste), sans
pause ajoutée entre les actions. Une image de premier raccord, deux d'avance, trois autour
du contact et deux de retrait sont exigées pour chaque technique.
[Planche](../art/animation/kame_lance/approche_garde_native.jpg) et bilan dans
`art/animation/kame_lance/retours_codex.md`. Le banc est compilé avec les autoloads avant rendu.

CI du code `d14c6212` réussie : **2 253 tests / 151 164 assertions**, 19 contrôles verts.
Les 147 orphelins et 30 ressources signalés à la fermeture du banc étaient aussi présents
sur main. Contrôles de la version publiée et état courant dans la
[PR #339](https://github.com/YANKAMKEVIN/trone-vacant/pull/339), sans fusion.

Verdict : avance/retrait en garde plus lisibles, prise conservée dès le changement de
technique, fin de frappe attendue. La garde de Frapper respire désormais (lot A ci-dessous) ; cela reste
une base procédurale d'appuis et ne finalise pas les poignets, les doigts ou le pagne.

## Suite artistique préparée — garde vivante et cohérence 2D

[Brief Blender pour Claude](design/kame-garde-vivante.md) prêt : un premier cycle de garde
de Frapper, puis deux autres gardes et les transferts d'avance/retrait. Contrat de prise,
rig, export, mesures et pilotage Godot précisé. Premier candidat de Claude intégré depuis
`claude/kame-garde-vivante` (`7a5f44ae`) : Frapper, 3,20 s, lot A ; B/C restent attendus.
Les deux chemins qui figeaient la garde préservent maintenant ses clés et sa boucle.
Retrait sans respiration accélérée ; source et maillage actif séparés. Raccord d'entrée
corrigé : le fondu supplémentaire ouvrait la prise (7,3 mm), entrée originale avec son
anticipation conservée. Raccord de sortie également synchronisé à la pose commune :
1,04 mm maximum à ×1 /0,39 mm à ×2 (seuil 5 mm), respiration reprise à vitesse normale.
Douze tests /679 assertions initiaux réussis, puis un test /10 assertions aux deux vitesses,
mesure des prises des trois attaques à 60 Hz sur toute leur longueur. Détails et limites
artistiques dans [la réception du lot A](qa/kame-garde-vivante-lot-a.md).
Présentation du duel : plan de base à deux combattants plus latéral et plus bas,
pieds inclus dans le calcul du cadre ; plan d'estoc distinct et huit petits éclats dorés
au contact, sans grand trait blanc superposé à la lance. Groupes, cibles basses, autres
techniques et mouvements réduits conservent leurs chemins. Le banc complet isole
Kamé et un garde dans la vraie cour : huit secondes de garde, deux estocs encadrant
une riposte, récupération et retrait complets, même corps et HUD du jeu.
Validation finale consolidée : **44 tests /1 099 assertions** et sept tests Python
du banc réussis ; prises, pieds réels, cibles basses et traduction inclus. Réglages de raccord
et couleur du contact dans les données. Le banc doit appliquer les vrais dégâts,
montrer les réactions via BattleScene et finir en victoire ; une action refusée est rejetée.
Revue native : premier cadrage rejeté (poteau sans collision devant le garde).
Choix d'un angle dégagé depuis les boîtes des vrais accessoires, avec la même hiérarchie
que le jeu ; aucun objet déplacé/caché. Régression du poteau reproduite, puis contrôle
complet : 1 096 images /0 masquée. Textures conservées aux impacts humains 3D ; petits
contacts doré/acier pour les deux coups du duel. Trois tests /28 et six /69 réussis.
Format du film corrigé : même cadre 1280 ×720 que les PNG, précontrôle natif avant
le long calcul, ancien format recadré rejeté. Aucun réglage de fenêtre du jeu sur disque.
[Preuve native finale](qa/duel-kame-garde-3d.md), code `3942dc60`,
[run 49959887135](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/49959887135) réussi :
**30 PNG relus et film muet de 36,60 s échantillonné**, entier en 1280 ×720.
Garde, appuis, contacts, riposte, récupération et chute visibles ; aucune coupe du film.
Respiration discrète au plan large et bref échauffement visuel au démarrage du banc.
Ce lot est terminé ; qualité artistique finale du modèle et transferts B/C non annoncés acquis.
Arrêt demandé par Kevin après publication de ce lot ; aucun chantier suivant lancé.

[Diagnostic des peintures 2D](qa/coherence-gardes-2d.md) : différence confirmée entre Kamé
combat, plus dessiné, et garde, plus doux et modelé ; définition utile déclarée environ
2,5 fois moindre pour le garde. Recommandation : une pose harmonisée à haute définition
avant les six poses. Candidate validée par Kevin, puis cinq autres poses demandées.
Planche de combat du garde repeinte et intégrée : 2040 ×2048, trois colonnes,
deux lignes par orientation, adulte de 1,75 m conservé. Définition utile debout
≈450 px contre 202 avant ; appuis et repères de lance recalés. Sources et recette
reproductible dans `art/deux_d/garde_lance/`. Exploration inchangée, autre lot à prévoir.
Appui d'estoc corrigé sur le pied arrière ; rangement du groupe ajusté sans couper
les alliés pour conserver la portée commune main–pointe (marge [D] 2 cm).
Tests ciblés : **29 /126**, contours et poches : **4 /300**, quatre tests Python réussis.
Bord clair : **0,752 %**, plafond de 2 % conservé ; budget d'assets respecté.
Assemblage vérifié sous Pillow 11.3 et 13 avec contrôle de l'anticrénelage interversions.
[Preuve native finale](qa/garde-lance-2d.md), code `ff12b7fe`, run `49947268400` :
**47 PNG relus**, sept cas réussis, film muet de 21,97 s échantillonné. Douze poses
par moment, lance entière dans le cadre ; duel, parade, vitesse double, nuit et groupe.
Dérive de racine 0 m dans les cas de référence ; écart au marqueur ≤33,3 ms.
CI complète et état courant dans la PR #339 ; aucune fusion.

## Menu de combat — direction corrigée le 17/12

Kevin demande le menu **à droite** et autorise une forme adaptée. L'ancien choix 2D
cherchait l'intervalle libre le plus proche du centre, d'où les captures au milieu ou
à gauche. Ancrage désormais fixe à droite ; cadrage initial ajusté sur la peinture
visible, armes comprises, pour réserver la colonne sans déplacer les racines pendant
les attaques. Frapper reste prioritaire ; Défendre rejoint les trois autres secondaires
dans une grille 2 ×2, supprimant une rangée et conservant les cibles minimales.
Tests ciblés : **50 /824 réussis**, FR/EN, manette, géométrie du duel et du groupe.
[Nouvelle preuve native du menu](qa/menu-combat-droite.md), code `a13bc1ec`, run `49950539037` :
sept cas réussis, **23 vues de combat/menus relues**, aucune peinture sous la colonne.
Catalogue de 24 poses dans le cadre. Import CI également forcé sur audio Dummy.
CI `6e880a6d` : 2 254 /2 255 tests réussis, seul échec sur le classement du nouveau cache
technique de bornes de peinture. `_bounds` déclaré sans texte dans I18n ; régression
existante de classement réussie : 11 tests /193 assertions avant la nouvelle publication.

## Corrections et preuves acquises

**Fondu d'arrivée et captures.** Les deux fondus continuent pendant la pause de lecture,
sans relancer le monde. Régression reproduite dans les deux versions (4 assertions), puis
8 tests / 56 assertions réussis, horloge moteur commune au tween et au test. Le parcours
2D natif corrigé `49885716171` réussi : **60 images toutes relues**, première phrase
du quota entière et choix lisible. Preuve obtenue sur `d8f082ee`, pas sur la dernière HEAD.

| Lot | État vérifié |
|---|---|
| Menu de combat | Frapper prioritaire, icônes selon l'arme, commandes secondaires séparées ; FR/EN/manette : 65 tests / 828 assertions |
| Focus et consignes | Cible supprimée/cachée/remplacée : 15 / 52 ; bandeaux à la ligne et marges : 3 / 64 ; quatre vues natives relues |
| Caméra de dialogue | Plans serrés devant le visage si le partenaire est derrière ; aucune rotation forcée de l'acteur. 25 / 106 ; six vues natives de Sékou/Tidiane relues, Q0-15 corrigé sur ces cas |
| Capture de texte 2D | Lecture après `frame_post_draw`, sérialisation ; 4 / 32. Deux parcours natifs réussis, **142 PNG relus**, point final et flèche de Tidiane présents : Q0-16 corrigé |
| Texture 2D | Image CPU absente : repli à la hauteur logique, sans le mettre en cache ; régression reproduite, 7 / 162 et parcours ch7 2D réussi |
| Prise et nouvel estoc | Livraison Claude `28a6e284` intégrée : estoc 1,55 s/contact 0,60 s, prise poing dédiée. 12 / 652 ; neuf PNG et film Codex muet de 22,60 s relus |
| Portée et appuis | Portée mesurée à la pointe : 1,8112 / 1,6658 / 1,3223 m ; attendu d'approche adapté sans élargir les tolérances. Appuis/originaux/sensations/titre 2D : 27 / 711 |
| Netteté 3D | A/B natif `49865107595` relu : visage flou avec profondeur de champ, net sans. `flou.niveaux=[]` retire cet effet ; preuve native de la configuration `49866491642` relue, visage net |
| Figures nommées | Q0-18 : Ndèye silhouette au gué malgré son art livré. Sept raccords de profils, dont `figure_2d` pour Yandé sans modèle 3D ; vrai duel 2D, modèles et dialogues : régression rouge puis 27 / 1 037. Gué 2D recapturé : Ndèye visible, Q0-18 corrigé sur ce duel |

**Limites artistiques de la lance.** Les clés de Percée/Balayage sont inchangées. Le poignet
reste très fléchi, les doigts peu mobiles et le pagne anguleux ; pas de validation « parfait ».
Le maillage actif reste celui du jeu : les nouveaux poids du GLB d'animation ne le remplacent
pas. Détails : `art/animation/kame_lance/retours_codex.md`.

## Suivi du visage dans les gros plans

Une tête peut descendre après l’évaluation de son animation alors que le plan a mémorisé
la pose de repos. Régression à −0,32 m reproduite ; caméra recadrée sur le visage courant,
sans déplacer l’acteur ni accumuler le décalage. Glissée suivie, plan large stable. Lot complet
de cadrage/interlocuteurs/fixtures : 29 / 132 réussis. Parcours prologue natif `49871792348` :
54 images relues, roi net et visage entier au-dessus du panneau sur 016 ; défaut confirmé corrigé sur ce cas.

## Identité de Bakary allié

Profil allié encore raccordé à `capitaine_essomba` malgré modèle et figure `bakary` livrés
(et peinture déjà classée conforme). Raccord à Bakary, aucun coût/statistique/arme/règle
modifié. Régression rouge sur les deux versions puis 23 tests / 1 009 assertions réussis.
Le portrait générique reste à produire et la figure 2D n'a pas encore ses poses de combat
spécifiques ; identité raccordée ne signifie pas animation finalisée. Preuve native à produire.

## Premières répliques du banc de capture

Le banc peut se raccorder après le début du dialogue. Il met maintenant le bot en attente
dès son ajout ou un voyage, récupère la réplique déjà affichée sans doublon et prépare
l'IA du combat avant qu'elle puisse commencer. 7 tests / 50 assertions réussis ; vrais bancs
2D et 3D rejoués sans images jusqu'au succès, explication du quota et choix présents dans
les deux journaux. Les premiers essais sans préparation du combat n'ont pas réussi et ne
comptent pas comme validations. Nouvelle preuve native du début à produire.

## Décor sans collider dans les plans de dialogue

Occlusion reproduite avec un vrai maillage sans collision ; contrôle des triangles statiques
ajouté au rayon physique, boîtes et cache par lieu. Personnages et volumes parlants exclus,
ni décor caché ni acteur déplacé. 24 tests / 107 assertions réussis, deux régressions :
maillage opaque devant le visage, volume parlant qui ne doit pas compter comme décor.
Run `49879868319` : 54 PNG du prologue et 63 du chapitre 1 tous relus. Q0-22 corrigé sur
`043_dlg_024_tidiane.png`, visage visible. Chapitre 1 encore incomplet (limite 1 500 s).
Régression découverte sur Sékou 030 : recul ramené dans le visage par un objet proche.
Le dégagement cherche maintenant d'autres angles au lieu de finir sous 0,60 m ; minimum,
marge et angles dans les données [D]. Régression à 0,069 m, puis 44 tests / 201 assertions
réussis. Nouvelle preuve native de Sékou requise, aucune clôture globale du rendu.

## Événements protégés et seconde voie du Fourneau

Un toucher tardif pouvait avancer le récit pendant un événement en cours et sauter la
seconde vague d'assaut 2D. Régression reproduite, `_next` respecte maintenant l'attente de
l'événement : 9 tests / 44 assertions réussis. Parcours Fourneau éteint 2D et 3D réussis,
prologue/ch1 2D réussis, tous headless/Dummy. Aucun drapeau attendu retiré pour faire passer.
Nouveau lot natif `fourneau_soir` utilise le départ existant à Sombé après les mines :
il couvre cette voie à partir du choix, pas le chapitre complet. 49 PNG natifs de cette voie 2D relus : parcours réussi depuis le soir du choix ;
les premières explications/choix ne sont pas dans cette ancienne capture. Colosse encore
neutre, agenouillement et corde racontés. 3D de ce lot à terminer.

## Glissées de combat et obstacles

Deux plans dégagés peuvent traverser un obstacle entre leurs extrémités. Régression physique
reproduite (cinq images cachées), protection appliquée pendant la glissée des plans d'attaque,
sans changer leurs destinations ni durées. 25 tests / 3 325 assertions réussis. Plans du tour
et retours conservés ; obstacle des mines pas encore validé par une nouvelle image.

## Compagnon adulte dans les dialogues

Tidiane était déclaré hors champ : le récit demande `tidiane`, le profil est
`tidiane_guerrier` et sa figure `tidiane_adulte`. Raccord de données `personnage_recit`,
recherches par profil/figure conservées, corps cachés respectés. Régression reproduite sur
les deux vraies répliques de la piste ; 27 / 108 ciblés réussis, puis 4 / 15 avec contrôle
d'identité visible supplémentaire. Banc étendu à neuf vues, dont trois du compagnon adulte ;
6 tests Python réussis. Plan d’épaule adulte légitime vérifié (4 / 18 GUT), contrôle du
banc adapté sans relâcher les six vues de la cour. Neuf PNG de `49875012650` relus :
Tidiane adulte correctement filmé, Q0-19 corrigé sur ces trois plans. Run en échec avec
ancien contrôleur, manifeste et images passent le contrôleur corrigé. Revue en pleine taille de Sékou : poteau derrière le visage, tangence gênante mais
pas d’occlusion établie. Dans le parcours ch1, un dialogue de Tidiane est réellement masqué
par le feuillage (043), à corriger.

## Interlocuteurs du prologue

Le roi et Essomba se regardent mutuellement via `interlocuteur`, au lieu de parler vers
Kamé caché. Texte, chronologie et positions conservés. Régression rouge puis 14 / 59 ;
répliques sans cible valide gardent le repli existant. Preuve native à reprendre.

## Parcours natifs et tests — validation en cours

Preuves détaillées et SHA d'artefacts : `docs/qa/qualite-lot0.md`.

CI `49879814335` sur `3d354d72` : 2 216 / 2 218 tests réussis, deux simulations de voyage
du prologue terminaient leurs 100 itérations avant la fin du carton désormais protégé.
Elles attendent son vrai signal `done` (borne 6 s), sans retirer les assertions de voyage.
Reprise ciblée : 22 tests / 1 765 assertions réussis, dont protection des événements.

- Prologue/ch1 2D `49858726439` : succès, 60 + 82 PNG relus.
- Prologue/ch1 3D `49852224223` : succès à cadence fixe 15, 54 + 72 PNG relus.
  Cette cadence ne prouve pas une fluidité mobile. Gros plan du roi absent dans une image :
  corrigé sur la recapture complète `49871792348` (source `47d9ce5f`), 54 PNG relus.
- Gué `49864359872` : 2D réussie, **64 PNG relus**, chronologie douze ans visible ;
  3D : limite de 1 500 s atteinte, 34 images partielles relues, réunion non couverte. Gué corrigé `49867380371` : succès, deux images ciblées relues.
  Fourneau `49866529800` : 2D réussie, **127 PNG relus**, branche Lame fêlée uniquement ;
  Colosse encore neutre, gestes de foudre/gibet surtout racontés. 3D : limite de 1 500 s
  atteinte, 31 images partielles relues, parcours arrêté dans les mines avant le boss.
- Diagnostic du roi `49866491642` réussi : six images relues, visages nets. La vraie scène
  `prologue_03` produit un visage incliné et partiellement sous le panneau. Limite du banc
  trouvée : drapeau de départ cachant Essomba, restauré après arrivée avec rafraîchissement
  du casting ; régression rouge puis 12 / 67. Anciennes comparaisons historiques requalifiées,
  A/B de netteté conservé. Deux variantes de pause restent à comparer avec la distribution
  correcte ; aucun réglage de position arbitraire. Run `49868489014` incomplet : borne
  de 600 images insuffisante pour trois historiques, portée à 1 200 (40 s simulées),
  sans modifier les timeouts des parcours ni ceux de la suite.
- Suite complète isolée `1c535ddb` réussie : **2 204 tests / 150 932 assertions**,
  325 scripts, 1 317,487 s, sortie 0. Inclut estoc, netteté et raccords de figures ; les
  interlocuteurs et le suivi de tête ultérieurs ont leurs 29 / 132 ciblés. Fermeture encore
  signalée : 1 028 objets / 30 ressources et pages d'allocateur (précédente suite : 1 027
  objets / 30 ressources). Ce n'est pas une validation mémoire.
- Suite lancée dans le répertoire mutable `8282aeee` interrompue ; jamais utilisée comme
  validation d'un commit. Tentatives `a5a`/`4a7` interrompues également, puis remplacées par
  le worktree isolé avec sauvegarde séparée.
- CI standard `49863796500` terminée en échec : seul l'ancien attendu de portée échoue,
  corrigé depuis ; autres jobs réussis. CI `49872460930` sur `d7b8739b` **verte** : **2 210 tests / 150 952 assertions**,
  327 scripts, 1 789,534 s ; APK et autres jobs réussis. Les changements ultérieurs ont leurs
  contrôles ciblés et nécessitent une nouvelle CI complète.
- Prologue 3D `49871792348` réussi, 54 images relues ; chapitre 1 de ce même run : limite
  1 500 s atteinte, 63 PNG partiels tous relus. Aucun SCRIPT ERROR relevé.
- Diagnostic `49871781802` incomplet (ancienne borne), `49874125439` annulé côté CI pendant
  l'installation des paquets, sans nouvelle image ; cause d'annulation non établie.
  `49877885502` **réussi**, huit PNG relus : roi net partout, pose historique inclinée
  encore proche du panneau ; disparition du visage non reproduite. Aucun arbitrage de
  position inventé. Contrôles prologue/ch1 headless réussis ; aucune fusion.

Le lanceur couvre aussi ch7, ch11 et les trois fins dans les deux versions : dix contrôles
headless réussis ; les lots natifs restent distincts des tests humains. Audit cadence
15/30/60 explicite, journal continu, monde figé pendant les captures de réplique ;
concurrence séparée par événement/lot pour préserver les audits manuels.

## Récit, stratégie et art — suite du plan

Âges et notifications du gué corrigés FR/EN ; formulations de deuil/blessure compatibles
avec les compagnons. Scènes pilotes, chronologie, motivations, révélations et conséquences
dans `docs/design/recit-pilotes-propositions.md` et
`docs/design/recit-continuite-et-consequences.md`. Lecture complémentaire des Lacs :
préserver la lampe de Nanga/Ébéné ; challenger le bénéfice du passage, le retour du choix
d'Owona et le coût visible de la récolte. Fourneau : retours de Mbeng, dette, clé et
initiative d'Abena challengés ; incohérence du gibet dans les Chroniques de seconde chance
relevée. Portes des Veilleuses : avatar Kamé sous le carton Alma/Sika, réalisation à clarifier
sans ouvrir prématurément l'équipe de Sika. Aucun changement de responsabilité de Kamé,
de pouvoir d'Alma, de sélection de l'être cher ou de fin politique appliqué silencieusement.

Matrice de 225 techniques reliée aux coûts, descriptions, mécaniques et profils de gestes ;
routage statique recalculé après raccord : 213 porteurs réels, 12 bancs (ancien relevé 202/23).
ce n'est pas 225 animations artistiques distinctes. Protocole d'essais humains prêt dans
`docs/qa/essai-reference-2d-3d.md`, aucune session ni recrutement revendiqué. Figures 2D
réellement manquantes et volumes 3D sans modèle restent des travaux artistiques ; Yandé
retrouve son alias 2D mais n'a toujours pas de modèle 3D. Ne pas masquer ces absences.

Brief du prochain lot garde prêt dans `docs/tech/qualite_animations_3d.md` : source vérifiée
(52 articulations), estoc/Taillade/parade/impact, repères existants, mains/pieds et livrables.
Non envoyé à Claude, aucune animation du garde annoncée comme produite.

## Récit du chapitre 8

Relecture du chapitre 8 ajoutée au dossier de continuité : protection par Sika, eau et
peur de Mâ Ekobo, contrainte de Bakary. Son épreuve demande de tenir 25 tours face à un
ennemi inabattable : réussir l'objectif ne signifie pas gagner le duel. Le bilan partagé
2D/3D dit maintenant « OBJECTIF TENU » et rappelle l'objectif lorsqu'un adversaire reste
debout après la durée demandée. Régression réelle rouge puis 12 tests / 42 assertions
réussis, FR/EN et maintien de victoire ordinaire/entraînement. Preuve native à produire.
Aucune réécriture de Yandé, de promesse ou de conséquence appliquée. Correction factuelle
du souvenir de seconde chance des Collines : le retour rappelle le nouveau serment, sans
réattribuer à Kamé le gibet déjà décroché par Abena au ch7. FR/EN, 30 tests / 619 assertions.

## Revue du Grand Fleuve terminée — propositions seulement

31 scènes principales et six scènes de quête lues, trajets du péage et actes vérifiés.
Le dossier de continuité distingue le deuil de Pa Eboa, la responsabilité d'Étondè,
la promesse « personne ne meurt », le levier de la chaîne et les rendus réels des gardes.
Aucun sort de personnage, résultat de choix, gouvernance ou dialogue du ch9 modifié.
Kevin demande de terminer le lot en cours puis de faire une pause pour analyser le travail.

## Préparation artistique du Colosse 2D

Référence officielle face/profil/dos et tête rendue en arrière-plan, sans fenêtre ni son ;
aucun asset modifié. Cadrage de l'outil corrigé pour ne plus couper les bras des corps larges,
3 tests Python réussis et six vues relues. Brief et planche dans
`art/figures/colosse_fer/` : identité, six gestes du contrat actuel, signatures poing/plaques/
foudre et agenouillement à produire séparément. Six essais peints conservés dans `candidats/`
(dont un contact rejeté pour mauvais bras), prompts exacts et provenance inclus. Outil
imagegen intégré, aucun appel d'API/CLI ni crédit Higgsfield ; aucune entrée dans `assets/`,
aucun raccord au boss, aucune approbation artistique finale. La silhouette reste ouverte.

## Historique des lots précédents

## Combat 2D de référence (16 décembre, branche Codex)

Kamé enfant à la lance et le garde : portée réglée sur les armes peintes, stance campée,
pied porteur recalé par pose et ombre liée à ce repère ; frappe, réarmement puis garde,
contact sur le segment de lance. Parade et réaction sans secousse de la racine pour le duo.
Les rappels périmés des poses ne coupent plus un geste récent ou une chute (toutes les poses
2D). Dessins conservés, réglages [D] dans `deux_d/lance_reference.json` ; autres armes et 3D
conservées. 45 tests ciblés / 530 assertions et cinq cas silencieux passent. Comparatif natif muet relu :
commandes dégagées, lance visible et réarmement au blocage confirmé. Suite complète : 2 097 tests / 149 818 assertions ; dernier raccord de
parade couvert aussi par les 45 tests ciblés. Sans fenêtre ni téléphone. Les repères des peintures restent dans la présentation 2D. La CI ajoute un banc avant/après,
riposte, parade et vitesse double, avec la cour animée et vérification du MP4 sans audio.
Commandes hors des silhouettes et des cartes ; impacts peints plus sobres. Lanceur corrigé
pour une copie neuve sans dossier de film, avec régression sans moteur. Captures en français,
commandes visibles en garde ; film rendu exclusivement sous Xvfb et audio Dummy. Parade :
le lancier réarme au blocage, avec un petit éclat doré sur les armes (raccord testé).
Après intégration de `main` du 16 décembre : 53 tests ciblés / 588 assertions passent,
y compris la lisibilité et les plaques de main. Détail : `docs/tech/combat_reference_2d.md`.

## Lumière latérale de dialogue 3D (16 décembre, étude d'Expedition 33)

Les plans serrés (rapproché, gros plan) reçoivent un projecteur latéral sans ombre portée (`DialogueKey`, `DialogueKeyLight`, section `lumiere` de `mise_en_scene.json`, valeurs [D] : 68°, 1,7 m, énergie 2,2 et 3,0, fondu 0,35 s), aux niveaux haut et moyen. Tests : `test_dialogue_key`, `test_dialogue_staging`. À juger sur le S24 : intensité et ombre sur le visage. Reporté : fond assombri pendant le plan.

## Caméra de passage (16 décembre, étude d'Expedition 33)

Pendant SAUTER, DESCENDRE et PLANER, la caméra plonge et recule (0,35 s), puis tient un plan large à l'arrivée (0,7 s) avant de rendre le cadrage au joueur (`PassageShot`, section `passage` de `camera.json`, valeurs [D] ; détail dans `exploration.md`). Sans effet en dialogue ou avec « mouvements réduits ». Tests : `test_passage_shot`, `test_gestures`. À juger sur le S24 : amplitude de la plongée. 

## Accroche de type grappin (16 décembre, étude d'Expedition 33)

Geste `accrocher` : signal lumineux sur le héros (0,5 s), corde vers un anneau d'ancrage, balancier ; effets `GrappleFx`, valeurs [D] dans `gestes.json`. Prêt et testé sur le banc d'essai (`banc_gestes`), posé sur un premier vrai lieu, **choix par défaut [D]** (Kevin pourra le déplacer) : la Forge du sommet, raccourci de la cour de la forge à la pointe du belvédère (sens unique, `forge_sommet.json`, section `passages`). Les lieux actuels sont en volumes neutres ou sans vrai fossé : les prochains grappins (Collines de fer, toits d'Ekondo) demandent un vrai relief, voie C. Tests : `test_gestures`, `test_passage_shot`. À juger sur le S24 : lisibilité du signal et de la corde.

## Plans d'insert sur objet (16 décembre, étude d'Expedition 33)

Une réplique `"plan": "insert", "objet": "<props du lieu>"` filme l'objet en gros plan, coupe sèche à l'entrée et à la sortie (`DialogueInsert`, `plans.insert` de `mise_en_scene.json` [D]). Six répliques en posent, proposition par défaut [D] à relire par Kevin (liste dans `mise_en_scene.md`) : trône sous la lune (ch13), couronne sur le trône (ch14), coffre d'Aya (ch4), autel (ch3), coffre aux lettres de Mvondo (ch10), coffret de cuivre d'Ngono (ch12). Tests : `test_dialogue_insert`, `test_dialogue_staging`.

## Lance de Kamé enfant animée dans Blender (16 décembre, branche claude/kame-lance-animations)

Trois gestes originaux cuits sur les os de `kame.glb` : `kame_lance_estoc` (frapper_lance, 1,55 s,
contact 0,60 s), `kame_lance_percee` (percee, 1,55 s, contact 0,60 s), `kame_lance_balayage`
(balayage, 1,40 s, contact 0,67 s). Livrés dans `assets/personnages/kame/kame_lance.glb`, avec
`.blend`, manifeste, vidéo sans son et poses clés dans `art/animation/kame_lance/` ; chaîne
`tools/animation/kame_lance/fabriquer.sh`. Intégration Godot par Codex. **Question ouverte** :
prise de la lance dans le creux de la main (`rotation_deg` [0, -90, 90], `position`
[0.018, 0.052, 0]) au lieu de l'attache actuelle qui traverse le poignet ; à trancher par Kevin.
Pas de fusion (demande de Kevin).

## Chapitres 12, 13 et fin du 14 jouables en 2D (16 décembre, PR de ce fil)

Les bots 2D **ont été joués pour de vrai** (Godot local, captures relues) : `chapitre12` (112 s), `chapitre13` (110 s), `chapitre14` complet du conseil à la fin du prix fort (293 s : camp de l'Aube, plaine, brèche, porte du fleuve, jonction, antichambre, duel en trois combats, aube, épilogue) et les trois fins du palais (`chapitre14_palais`, `_couronnement`, `_exil`, ≈ 90 s chacun). Tous en CI (job « Bot 2D (chapitres 12 à 14) »). Bug trouvé en jouant : la carte du camp (chapitre 12) reprenait la scène au lieu d'attendre le choix du joueur. **Ebongué, Ngono, Issa, la fille de la sage-femme et 13 acteurs des chapitres 3 à 6 (Assiatou, Bilé, cheffe de Kossa, enfant de Kélenga, femme du puits, Kadi, Lamine, Massamba, Néné, Owona, pèlerin, Tiémoko, Veilleuse) sont peints** (planches de marche 5×3 faites avec Kling `gemini-3-pro-image` en image-à-image sur le gabarit de Nafi, 20 crédits l'image ; recettes `tools/assets/planches_2d/`, yeux de clignement relevés ; `masquees` de `figures.json` reste en garde-fou, vide, test `test_ch12_to_ch14_actors_are_painted_or_masked`). Aspect à valider par Kevin [D] ; toujours pas de grands bustes de dialogue pour eux. Reste visible : disque noir sur la fronde de Nafi en combat (QA M13), pas de visage de dialogue pour ces rôles.
**QA 2D, défauts visibles (16 décembre)** : consigne longue à la ligne (`StoryBanner`) ; choix 2D plus grands (1100 px, 48/36 px [D]) ; marchand triste (`tools/art/expressions_marchand.gd`, 0 crédit) ; vide bleu du Cœur du Fourneau : faux défaut (rideau de combat). À juger sur le S24.

**Sombe et camp de l'Aube (16 décembre)** : à Sombe `taille_figures` 1,19 → 1,0 [D] pour que les héros restent sous les portes des cases ; les carrés pâles du camp venaient des zones de souffle du décor, dont les bords couvraient la zone voisine (bords désormais transparents, lueurs posées après). Captures `docs/qa/captures/`.

**QA 2D, échelle des personnages (M14)** : `taille_figures` relevé dans 68 lieux pour que le héros fasse au moins 100 px par mètre à l'écran (plafond 1,8) [D] ; test `test_echelle_personnages_2d.gd`. À juger sur téléphone : un lieu peut paraître trop grand pour ses portes, on baisse alors sa valeur.
## QA 2D, lot décors et cohérence (16 décembre)

Corrigé : rizières assombries la nuit, Sentier plus clair au matin, pas de neige dans la Tour de Mvondo (`"interieur": true` sur la carte 2D), Pénombre (ch8) et crue (ch9) visibles en exploration et sur le fond de combat (`TerrainMark2D`), didascalies sans nom ni buste (`StageDirection`), voile sous le nom du lieu, bannière translucide sur un personnage. Valeurs [D] : `data/deux_d/terrains.json` (Pénombre : centre 0,18, bords 0,72, combat 0,3 ; crue : eau `63785f` à 0,68, gué y 620-1350, îles basses y 1330-1590), `lumiere.json` (matin du Sentier 1,68 / 1,38 / 1,18), bannière 0,4. Sans correctif : sauniers de jour (le récit pose le matin après l'embuscade, `ch9_08`), bouton PRENDRE pâle (capture prise pendant son fondu). Figurants coupés au bord : non reproduit. **À juger sur téléphone.**
## QA 2D lot 0, observation (16 décembre)

Rapport : `docs/qa/qa-2d-lot0.md`. À corriger d'abord : carte du premier combat hors écran ; taches
noires des décors (`plis` 4 à 6 dans 15 ambiances) ; gélules et rectangles à la place du Colosse, des
treuils, d'Ebongué et de Ngono ; plaque de nom du mauvais côté. Aucun correctif dans ce lot.

## Décisions de Kevin du 16 décembre (appliquées)

- Le « Tambour Noir » est l'armée d'Essomba : le marchand du ch1 le dit (`ch1_05_marchand`).
- Sékou reconnaît Kamé au foyer (`ch1_02_foyer`) ; la réplique est [D], à relire.
- Bataille du ch14 : objectif et temps restant affichés (temps réel : un temps, pas des tours ; [D]).
  Les pourcentages des jauges sont retirés : le joueur ne voit pas les chiffres du terrain (dossier 11).

## QA 2D chapitres 2 à 14 (16 décembre)

Rapport : `docs/qa/qa-2d.md` (rapport unique, prologue et chapitres 1 à 14). **Cause trouvée de « parade et esquive jamais réussies »** : `DefenseWindow` restait à 0 × 0 et ne recevait aucun toucher (corrigé, PR 305). Le rang d'ennemis de droite ne passe plus sous PARADE (`BattleStage2D.UI_RIGHT_SHARE`). Outils : `tools/qa/` (parcours capturé, combat joué au toucher réel). Restent, en décision de Kevin : visages de dialogue de Sika et d'une vingtaine de rôles, silhouettes bleues, chapitres 12 à 14 (fin) absents en 2D.

## Lisibilité des combats 2D (lot 1, 16 décembre)

Plaques posées sur la tête peinte, resserrées sur deux lignes au lieu de monter en escalier (`PlateDock`, `Painted2D`) ; rang trop serré sur deux profondeurs (`RankSpacing2D.rows`) ; pierre de fronde, flèche et harpon sans lumière (le « disque noir ») ; gerbes 2D à 55 % ; bandeau, verdict et annonces contrastés ; aide « COMMENT SE BATTRE » recentrée (« COMPRIS » sortait de l'écran). Valeurs [D]. Captures : `tools/qa/qa_lisibilite.gd`. Non reproduit : « pointes noires au sol » (ch11). À juger sur le S24.

## QA 3D, premier passage (16 décembre)

Rapport : `docs/qa/qa-3d.md`. Parade et esquive au **toucher réel** vérifiées en 3D (PR 305 suffit). Réplique en marchant et objectif ne restent plus collés sur le combat 3D (corrigé, test). Outils : `tools/qa/qa3d_*.gd`. Brouillard allégé en combat sur place (Lacs de Brume illisibles). **Dix salles à ambiance propre arrivaient presque noires** (climat de plein air appliqué à des intérieurs : chambre de foudre, geôles, chambre scellée, cœur du Fourneau, salle du péage, tour de Mvondo, antichambre, appartements de Ngono, mine profonde) : déclarées intérieures (`regions.json`, test `test_a_room_with_its_own_ambient_is_indoors`). Second lot : alliés du fond de combat plus éclairés (fin des silhouettes noires). Troisième lot : nuits à ciel ouvert étalonnées pour quatre lieux [D] (toit de la tour, toits d'Ekondo, grand fourneau, vannes), libellé de défense qui s'éteint après le verdict. Plan complet vers 18/20 : document « Plan pour faire du Trône vacant 3D un 18/20 ». Caméra d'arrivée non reproduite. Reste : lieux à ciel ouvert de nuit (toit de la tour, grand fourneau, tour de la chaîne, vannes, péage, toits d'Ekondo), lieux des chapitres 5 à 14 en volumes neutres (B2), plans d'arrivée trop bas (M2), colonnes et braseros devant la caméra de combat, silhouettes noires à contre-jour.

## 2D : retours de jeu de Kevin (15 décembre, PR #304)

Corrigé après ses essais sur S24 : intro (un toucher termine la ligne, le suivant passe à l'image), bustes jamais coupés, « maman », regards (gauche/droite selon la scène, interlocuteur = l'autre voix), nom du lieu gardé pendant la scène d'arrivée, PNJ debout sans pieds de marche (planches à 5 colonnes), Essomba qui marche (événement `marche`), cartons de transition du prologue, marche 1,5 m/s, SE CACHER visible (teinte + bandeau), **premier combat expliqué** (`CombatPrimer`, drapeau `aide.combat`, verdict en grand 0,7 s), **pouce droit = regarder plus loin** (`peek`, gain 1,6 [D]). Incohérences du récit à trancher : [Claude Doc](https://claude.ai/artifact/4zjFu1y9MmQKz6uKabdFoT). Reste : buste et planche de Nalé repeints (Higgsfield dans le navigateur), bustes manquants, Ngono.

## Réactions aux impacts 3D (15 décembre, nouvelle branche Codex)

Humains : choc additif dirigé loin de l’attaquant, absorption du buste et de la tête, reprise
amortie ; racine et jambes stables, clip et arme conservés même pendant une contre-attaque.
Rafales raccordées depuis la pose courante, chute prioritaire, angles réduits en accessibilité.
Réglages [D] dans `ressenti.json` ; source explicite sur les dégâts, sans changer leurs règles.
Bêtes, objets et 2D gardent leur réaction. Tests silencieux et film natif prévu sous Xvfb en CI,
sans téléphone. 2 024 tests / 143 394 assertions passent (33 ciblés / 4 856 assertions),
ainsi que huit cas silencieux ; nouvelle PR en brouillon, films natifs en cours de revue. Banc dédié : huit cas enfant/adulte,
face/dos/côtés, critique, mouvements réduits, rafale et chute ; film muet ajouté à la CI. Détail : `docs/tech/reactions_impacts.md`.

## Haut de gamme non bridé par le S21 (15 décembre)

Décision de Kevin : produire en haute qualité, puis dégrader pour le S21. Personnages en deux
versions : `<id>_haut.glb` (jusqu'à 60 000 triangles et textures 4096 pour un héros) chargé au
niveau haut (S23 à S25, ordinateur), `<id>.glb` allégé au S21 ; sans version haute, l'allégée.
Ombre de la lune du haut 4096, budget de scène du haut 800 appels et 1,2 M de triangles [D].
Détail et budgets : `docs/tech/budget-s21.md` (« Haut de gamme non bridé »). **À mesurer sur S24** ;
les `_haut` partent dans l'APK de tous (Play Asset Delivery à prévoir avant la vente).

## Six personnages 3D ajoutés, premiers `_haut` (15 décembre)

Coumba, Nanga, Tchakounté, Kalla, Ndèye et Tano (adultes) ont leur modèle : allégé (12 000
triangles, texture 1024) et `_haut` (40 000, 2048), repos, marche, course, masque de peau, fiche
trois vues dans `docs/design/reference/fiches_2d/`. Chaîne gratuite (Higgsfield illimité, TRELLIS
sur Kaggle avec `SIMPLIFY=0.5 TEXTURE_SOURCE=2048`, Mixamo). Looks de Nanga, Tchakounté, Kalla et
Tano [D] (`docs/design/looks-provisoires.md`). Kalla sans os des doigts (Mixamo). Reste ~56
personnages parlants sans modèle, et Ndèye et Tano enfants. À juger sur téléphone.
Les six planches 2D sont comparées à leur modèle (`identite.json`, conformes). Nanga (homme, dans
le récit, taille 1,70) et Tano (rajeuni, 19 ans) : modèles 3D refaits d'après les planches 2D, sans
le sceptre de Nanga [D].
CI : `tools/ci/reimport.txt` fait réimporter à neuf ces six dossiers malgré le cache d'import
(UID changés en cours de PR) ; à vider quand le cache de main est reconstruit.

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
Suite locale : 1 877 tests / 138 532 assertions. Six parcours complets passent ; cinq budgets
globaux sont recalés sur les durées mesurées (+ environ 25 %), sans relâcher les contrôles
de blocage, les étapes ni les drapeaux attendus. Films natifs enfant/adulte relus, muets.
Test des contacts sur l’horloge moteur, pour exclure les pauses système ; les anciennes
prévisions de Regard et Esprit font toujours échouer la régression (tolérance 0,06 s).
Le retrait ramène la caméra au plan large dès son départ (défaut de cadrage repéré sur
les films natifs), testé avant la fin de l’action.
Intégré sur main `eb299b39` ; résultats complets : PR #219, `docs/tech/appuis_combat.md` ; coût S21 non mesuré.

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

## Combat 3D : gestes, armes portées, défi de formation (branche Codex, PR #202)

225 fiches de techniques branchées sur 32 profils corporels (variantes des clips Mixamo cuites
à la demande, cache borné par modèle, préchauffage avant l'horloge de l'action) ; 19 armes
construites dans le code et portées par les mains, corde d'arc, boucliers en main gauche.
Contacts synchronisés aux trois vitesses. 23 fiches sur banc de squelette faute de figure.
Défi de formation dans l'arène (gardien, tireur, meneur ; valeurs [D] dans
`data/battle/formation.json`), sans effet sur la campagne ni la sauvegarde. Nouveau travail CI
« Animations 3D » (catalogue et film muets). **À mesurer sur S21** : coût de la cuisson des
clips au début d'un combat. Détails : `docs/tech/formation_tactique.md`,
`docs/tech/qualite_animations_3d.md`, `docs/tech/animations_armes_techniques.md`.

## Le Trône vacant 2D (lancé par Kevin le 12 décembre)

Chapitres 8 et 9 en 2D (fusionné) : 21 lieux peints, fonds de combat, bots. Chapitres 10 et 11 en 2D (PR 283) : 13 lieux peints, fonds de combat, bots `chapitre10` et `chapitre11` en CI ; personnages de marche peints (Tamo, Ayissi, Mvondo, Bilong, veuve, frère de Tamo, collecteur, Ngambi) ; capitaine, messager, réfugié, geôlier ; Nanga, Tchakounté, Kalla, Tano, porte-brandon ; restent les corps de combat des bêtes (voir `docs/tech/deux_d.md`).

Chapitre 14 en 2D (15/12) : plaine du siège, brèche, porte du fleuve et antichambre peintes et cartées, fonds de combat de la plaine, de la brèche, de la porte et de la salle du trône (duel), conseil et bataille de la plaine jouables en 2D (`ArmyLayer` sur `Place2D`). Bots 2D `chapitre14_plaine` (départ après le conseil) et `chapitre14_breche` en CI ; reste le conseil au camp de l’Aube (lieu des chapitres 12 et 13) pour un bot `chapitre14` complet, planches de Ebongué, Ngono et du capitaine d'Essomba (Bakary rallié), grande cour et salle du trône aux éclairages du siège ; détail dans `deux_d.md`.

Prochaines étapes, chapitre par chapitre : [feuille-de-route-2d.md](feuille-de-route-2d.md).

Seconde appli dans ce dépôt, en parallèle de la 3D, style **peint HD** (choix de Kevin). Elle
reprend le récit, la mise en scène, la sauvegarde et le combat sans rien copier (le récit passe
par [StoryHost]). Lot 1 : socle (cartes peintes, héros, bot 2D en CI, appli Android séparée
`dev.kevin.tronevacant2d`) et les appartements de l'Aube peints. Lot 2 (prologue, en cours) :
Kamé et Alma peints, les huit lieux du prologue peints et jouables : le bot 2D joue tout le
prologue, sans être vu (fusionné, PR 181). Lot 3 : combat en 2D (corps peints devant le lieu,
logique et interface du 3D), ennemis visibles avec le guet du 3D, personnages du prologue
peints (fusionné, PR 183). Lot 4 : le chapitre 1 jouable de bout en bout en 2D (six lieux
peints, bot jusqu'au saut, fusionné PR 186). Lot 5 (retours de Kevin du 12/12, en cours) :
marche sans glisse (pas calés sur le sol, Kamé de profil repeint : pose debout hors du cycle,
jambes qui alternent, pieds entiers), taille des corps par lieu (`taille_figures` [D] 1,2 à 1,5),
combat sous la lumière du lieu avec ombre portée, fond de combat peint des jardins (choix de
Kevin, rendu B), gestes de combat peints arme en main (`CombatPoses2D` ; Kamé à la lance, Fatou au couteau et les soldats à la lance faits,
`tools/assets/planche_combat.py`), ennemi vaincu qui s'efface, chiffres au-dessus des plaques, plaque gênée qui monte plutôt que de descendre sur la tête (`PlateLayout`, [D] descente 3 fois plus chère, écart de 16 px, place juste à côté d'une voisine), fond de plaque sur le contenu seul, ennemis plus écartés de côté ([D] 0,6 par mètre de profondeur).
Refusé deux fois par le contrôle du Mac (taches blanches, cape du mauvais côté, halo de la
lance, marche gauche qui glissait, cadres vides des plaques, trous de Fatou) : corrigé (Kamé vers la gauche = sa marche de droite retouchée cape sur l'épaule, test anti-glissement), à recontrôler.
Pointe de lance de Kamé en parade recollée ; poteau d'exercice et mannequin de paille peints (fini le bloc bleu de l'entraînement) ; ombre portée couchée en biais, plus tournée : les deux pieds gardent leur ombre ; fond de combat peint de la cour d'armes ; poteau et mannequin plantés pour frapper (`immobile` du profil), moins orange, avec portrait ; écran titre 2D (`data/deux_d/titre.json` [D] : salle du trône peinte qui avance lentement ; continuer, nouvelle partie avec l'intro peinte, réglages) et menu du royaume en 2D, qui ramène au titre ; fond de combat peint de la forêt des brumes ; Tidiane peint (marche et lance courte) ; le soldat touché garde sa lance ; titre : peinture plein écran, nom du lieu en toutes lettres, avertissement d'effacement lisible en entier, icône de nouvelle partie distincte. loups gris et léopard des brumes peints (six gestes chacun). Tidiane repeint de face et de dos (vrais pas alternés, pose debout, bouclier mat ; `tools/assets/face_dos.py`). Liseré clair retiré (Tidiane, loups, léopard) ; Tidiane pare campé sur deux pieds, lance devant ; poteau d'exercice élancé (2,1 m [D], un objet `immobile` prend la taille de sa peinture en 2D) ; nom de l'arme traduit sur la carte d'équipe. Contours blancs (retour de Kevin du 14/12) : toutes les planches passées à `nettoyer_planche.py` (garde_lance 36 % → 0,8 %) et test `test_planches_contours.gd` qui bloque un liseré clair (2 % du bord, plafond propre aux matières claires) ; règle : vérifié avant chaque livraison, planche et combat de nuit relus. Ndoumbe garde sa planche d'origine (le nettoyage mangeait ses cheveux blancs au-dessus de la couronne : repéré par le contrôle avant livraison) ; Koffi garde une minuscule trace claire entre les jambes de face (reportée). Kamé à la torche peint (six gestes, torche et flamme dans la planche : plus de flamme flottante ; contre les loups et le léopard) ; Tidiane de dos sans trou dans le bandage. Décors vivants (essai, retour de Kevin du 14/12) : `Ambience2D` + `data/deux_d/ambiances/<lieu>.json` (positions en px de la peinture) : eau qui ondule et scintille (shader sur le polygone de l'eau), lueur et braises des flammes ; posé aux jardins du fleuve (bassin, fleuve, torches) et à la grande cour (six braseros) [D], règle posée par Kevin (« à chaque fois que c'est possible on doit rendre l'environnement vivant ») : étendue aux treize lieux peints et aux trois fonds de combat : brumes, nuées, tissus, feuillages, lucioles, feux (`docs/tech/deux_d.md`), fluidité à mesurer sur le S24. Son des lieux 2D branché (musique de région, ambiance, feux, eaux, pas sur quatre sols ; la musique du titre jouait partout) et limiteur sur la sortie [D], à juger à l'oreille. Le décor 2D répond aux personnages (poussière, herbe, brume, lumière des torches) [D]. Compagnons qui suivent Kamé et petits animaux en 2D [D]. À reprendre en 3D : Tidiane reste planté à l'entrée de la forêt des brumes (champ `suit` de l'acteur). Murs 2D retracés sur la peinture dans six lieux (on marchait sur un rocher de la forêt, la porte du refuge était murée) : `test_acces_2d.gd`. Le fond de combat répond aux coups (`BattleEcho2D`) [D] ; le second ennemi n'est plus coupé au bord de l'écran. Aides du prologue et sceau de sauvegarde en 2D (`CoachLayer2D`). Météo du récit en 2D (`Weather2D`). Foyer, récolte et trouvailles en 2D (`CampLayer2D`, `Pickups2D`) : SE REPOSER ne faisait rien. Fond de combat qui ne glisse plus quand le pouce reste sur le joystick (héros et caméra figés pendant le combat) ; lieux étroits : zoom qui remplit l'écran (`cover_zoom`) et `cadre` du lieu (appartements de l'Aube sans bords noirs). Reste du lot : tête de dos de trois quarts (image 1), clé dentée au cou (le générateur peint un
Personnages peints (fil 2D, 14/12) : Sékou 1,7 m, Kamé adulte 1,8 m, Nalé 1,6, Seydou 1,75, Akissi, Mariam 1,6, Modou, Bakary, berger, marchand, Ramata 1,75 et sanglier noir [D] : plus aucun bloc bleu (`test_figures_painted_2d.gd`) ; poches de blanc retirées (`--trous`, `test_planches_poches.gd`) ; portraits des dialogues : mécanique posée (`PortraitData2D`, `DialoguePortrait`, `data/deux_d/portraits.json`), peintures d'humeur à générer ; le combat prend la figure adulte (`CharacterAge`, corrigé le 14/12 : le profil du combattant gardait Kamé enfant) ; Tidiane adulte, Éla et Boué peints (marche et six gestes, méthode dans `docs/tech/deux_d.md`) ; colonne d'actions de combat entre les combattants.
Chapitre 2 en combat (fil 2D, 14/12) : Kamé adulte (lance, sabre, masse), Ramata, Tidiane, Éla, Boué, l'élève, Tchami et les trois chasseurs ont leurs six gestes ; fonds de combat de l'École, du Cercle et du Sentier. Reste : aigle des crêtes (bloc bleu), bouclier du porteur.
**Lumière 2D (remarque de Kevin du 15/12 « personnages et décor hyper sombres »)** : chaque lieu et chaque fond de combat ont leur luminosité mesurée (`data/deux_d/luminance.json`, `tools/assets/mesure_luminance.py`, à relancer pour une peinture neuve ; un test le vérifie) ; une scène plus sombre que la cible (0,36 [D]) reçoit une courbe de gamma après le rendu, sous le récit et l'interface (`Exposure2D`, relève ≤ 1,9 [D]) : prologue 52→77/255, combat de nuit 55→84. À juger sur le S24.

**Identité 2D (remarque de Kevin du 14/12 « ce n'est pas Kamé »)** : chaque planche est comparée à son modèle 3D (`data/deux_d/identite.json`, `test_figures_identite_2d.gd`). Repeints d'après le modèle : Kamé adulte (marche, trois armes), Kamé enfant (marche, lance, torche), Sékou, Nalé, Seydou, Akissi, Mariam, Modou, Bakary, marchand, berger. Plus aucun à repeindre ; Nalé de profil droit (drapé en miroir). Aigle des crêtes peint d'après son modèle (combat et carte, taille 0,8 m [D]) ; Nafi, Abena et Sika adulte (modèle alma_adulte, chapitres 4 et suivants) peintes : elles n'avaient pas de planche ; sa robe blanche a un plafond de liseré propre (16 %, halo réel 0,44 %) ; Sika adulte a ses six gestes au bâton. Chien sauvage (0,7 m) et singe de la cascade (0,6 m) peints, combat et carte. Sœur Ahou peinte (marche et six gestes au bâton ferré, filmée au siège du ch. 4). Capitaine Essomba peint au sabre (sert aussi à Ewané, Owona, Massamba, Zoa, Ngambi, le geôlier ; filmé contre Ewané). Varan des marais peint (0,45 m, petit à l'écran comme en 3D : à juger sur téléphone). Hyène, chacal, lycaon, bélier, aigle noir, crocodile et hippopotame peints ; deux bêtes larges d'un même rang s'écartent selon leur largeur (`RankSpacing2D`, chevauchement gardé 15 % [D]) ; le dernier du rang reste entier dans l'écran, et le varan est agrandi ×1,6 au combat 2D (`echelle_combat` [D], la taille des combattants sert aussi la 3D) (bouches ouvertes rebouchées en sombre) (filmés au col des Vents ; les lieux des ch. 10 et 11 ne sont pas encore peints sur cette branche). Silure (agrandi ×2,2), chauve-souris (vole 0,35 m au-dessus de son ombre, `vol_m` [D]), grand calao et couleuvre (la Grande Couleuvre, gardienne d'épreuve, agrandie ×2,6) peints d'après leur modèle et filmés ; plafonds de liseré pour les rémiges blanches du calao et le ventre du silure (halo réel ≤ 0,4 %). Anguille de vase (×4,5), serpent des racines (×8, vraie taille 5 cm) et héron de brume peints d'après leur modèle et filmés (plafond de liseré du héron blanc : bord clair du corps, pas de halo). Restent sans peinture en combat : grand aigle, colosse de fer, treuil (autre fil) et les dernières bêtes des ch. 6 à 11 ; Ndèye, Tano, Coumba, Yandé, Tamo, Ekwalla, Pa Eboa, Néné sans modèle : restent en silhouette jusqu'à leur modèle 3D (décision de Kevin du 15/12), puis peints d'après lui. Bêtes d'un même groupe qui se chevauchent en combat (aigles, chiens) : placement à revoir. Griot, Mère Aya, Ngando : sans modèle 3D.
médaillon), jambe arrière plus sombre de profil (image 1).
Combats 2D (14/12, contrôle du Mac) : une seule flamme sur la torche, projectile et poussière peints (`BattleFx2D`), textes qui ne se recouvrent plus, sous-titre et objectif rangés pendant le combat ; fontaine des portes des Veilleuses animée. Fluidité à mesurer sur le S24.
Lot 6 (chapitre 2, fil 14/12) : **Crêtes, Forge du sommet et Passe basse peintes** (Higgsfield illimité, 0 crédit), avec murs, déclencheurs, postes et ambiances vivantes (nuées, brumes, oriflammes, herbes) ; le bot 2D `chapitre2` joue tout le chapitre (en CI, `BOT_TIMEOUT=600`). Murs tracés par `tools/art/carte_murs.py` depuis des zones praticables (`tools/art/cartes/<lieu>.json`), accès vérifiable sans Godot par `tools/art/verifie_carte.py`. Plans [D] 65 × 33 px/m (zoom 2,1) pour les cartes en hauteur, 130 × 35 (zoom 1,3) pour la Forge. Reste du chapitre : cinématique « Lance d'orage », sabre et masse de Kamé, portraits.
Fonds de combat peints (`tools/art/pose_combat.py`) : Crêtes, Forge, Passe basse, Gorge, Chemin des pèlerins. Lot 7 (chapitre 3, même fil) : **Gorge aux échos, Chemin des pèlerins et Terrasses de la Source peints** (mêmes outils ; trouvailles replacées en px dans `trouvailles`). **Chapitre 3 en 2D terminé** : Cour des novices (peinture, carte, fond de combat, ambiance), Bassin et Maison des soins (autre fil), planches de marche de Ngando, du griot et de Mère Aya, bot 2D `chapitre3` en CI. Reste : les visages de dialogue de ces trois personnages (fil des portraits).
Chapitres 4 et 5 en 2D (14/12) : tous les lieux peints et jouables, un fond de combat par lieu à combats, bots 2D chapitre 4 et chapitre 5 (justice, pardon) en CI ; détail dans `deux_d.md`. Reste (hors fil) : pas de fond de combat à Kélenga, Chambre d'Aya, Portes, Bassin, Maison des soins (aucun combat).
Chapitres 4 et 5 en 2D (fil parallèle, 14/12) : Kossa, digue, chambre d'Aya, col des Vents, Kélenga, piste des Termitières et camp des déserteurs peints et jouables (murs : `tools/art/carte_marche.py`, accès : `tools/art/verifie_acces.py`) ; restent falaises, Grand Grenier, toit, cour des novices, Bassin, maison des soins, fonds de combat, bots ; détail dans `deux_d.md`.
Chapitres 6 et 7 en 2D (fil parallèle, 15/12) : les quinze lieux sont peints et cartés (sept par Higgsfield, huit par Codex sur le Mac) ; murs `tools/art/marche/<lieu>.json`, accès `tools/art/verifie_acces.py`, déclencheurs et arrivées `tools/art/pose_histoire.py`. Les treize fonds de combat (Codex, `tools/art/fond_combat.py`) sont posés. Bots 2D `chapitre6` et `chapitre7` verts en CI (Voile à l'îlot et au grand puits, `discretion` posée par carte). Planches de marche (Codex, `tools/art/brut_figures/`, recettes `tools/assets/planches_2d/`) faites : abena, nafi, mère des galeries, Coumba, Bintou ; reste Nanga, fille de la sage-femme, pêcheur, Tchakounté, Kalla (aspect [D] pour Nanga, Bintou, fille, pêcheur, Tchakounté, Kalla). Détail dans `deux_d.md`.
Chapitres 12 et 13 en 2D (fil parallèle, 15/12) : sept lieux peints et cartés, six fonds de combat, ambiances, voyage par la carte en 2D (`JourneyLayer2D`), bots 2D `chapitre12` et `chapitre13` en CI (premier jet, à ajuster selon la CI). Reste : figures d'issa et de la fille de la sage-femme, bannières du camp fixes. Détail dans `deux_d.md`.

Chapitres 6 et 7 en 2D (fil parallèle, 15/12) : les quinze lieux sont peints et cartés (sept par Higgsfield, huit par Codex sur le Mac) ; murs `tools/art/marche/<lieu>.json`, accès `tools/art/verifie_acces.py`, déclencheurs et arrivées `tools/art/pose_histoire.py`. Les treize fonds de combat (Codex, `tools/art/fond_combat.py`) sont posés. Bots 2D `chapitre6` et `chapitre7` écrits (premier jet, `data/deux_d/bot/`, en CI ; à ajuster selon ce que dit la CI). Reste : personnages manquants (fiches rendues dans Blender par un autre fil). Détail dans `deux_d.md`.
Détail : `docs/tech/deux_d.md`.

### Chantiers 2D demandés par Kevin (14 décembre)

- [x] Personnages à l'arrêt : souffle, clignement (`BodyLife2D`, yeux relevés dans `yeux.json`), souffle en combat (`BattleBreath2D`).
- [x] Visage de celui qui parle dans chaque dialogue 2D (26 bustes). Restent à peindre : griot, Mère Aya, Ngando.
- [~] **Dialogues 2D refaits d'après les maquettes 1 et 3 de Codex (15/12, `docs/design/reference/dialogues_codex/`)** : « roman visuel » = celui qui parle et celui qui l'écoute en grand de chaque côté (Kamé à gauche, l'auditeur est la voix précédente, Kamé par défaut [D], un peu assombri), boîte bleu nuit large à liserés or et turquoise, texte Marcellus en 56 px, cartouche hexagonal du nom à cheval sur la boîte avec l'humeur accolée (« Résolu », accordée au féminin, `MoodLabels2D`, anglais dans `_code.json`) ; « cinéma » (humeur `solennel` ou `cinema: true`) = bandes noires, grand cadre doré carré à gemme turquoise (`DialogueRim`), silhouette noire de l'auditeur en face, texte centré sur la bande du bas, cartouche nom + humeur au pied du cadre. Code : `DialogueBust`, `DialoguePortrait`, `DialoguePanel.scene_look`, `DialogueNameplate`, `Conversation2D`. Sans buste, le visage carré reste (cartouche posé après lui). Bustes faits : Kamé, Alma et Tidiane **repeints d'après les portraits de Codex** (`dialogues_codex/sources/`, choix de Kevin du 15/12 ; regard dans `bustes.regard`) ; Fatou, Essomba, Ndoumbé, Sékou, Nalé, Ramata, Seydou, Mariam, Akissi encore peints depuis les fiches 3D : à repeindre dans la même main si Kevin valide les trois premiers. À faire : bustes de Kamé adulte, griot, Mère Aya, Ngando ; silhouette en pied de l'auditeur au cinéma (aujourd'hui son buste en noir) [D] ; la boîte masque parfois un personnage de la scène. Capture : `tools/capture/capture_dialogue_2d.tscn` (`--avant=<voix précédente>`).
- [ ] Fluidité à mesurer sur S24 et S21 (`tools/mesure_2d.sh`, téléphone libre). Faits : réglages de rendu 2D, 60 images/s tenues sur le Mac, accrocs cachés sous les transitions, effets lourds coupés au niveau bas.
- [x] Sons par lieu et bruits de pas selon le sol.
- [x] Poussière sous les pas, herbe qui s'écarte ; éclaboussures : aucun lieu 2D où l'on entre dans l'eau pour l'instant.
- [x] Lumière selon le moment (`PlaceLight2D`, `data/deux_d/lumiere.json`) : teinte, côté du soleil, ombres de nuages ; le jour entre par la porte du refuge [D].
- [x] Transitions et caméras de scène : rideau d'encre des combats (`Curtain2D`), lieu dessiné sous le noir, cadrage de ceux qui se parlent (`SceneCamera2D`) [D].

## Personnages 3D vivants (14-15 décembre, fil de nuit)

Lot 1 : repos vivant des humains (souffle, tête qui flotte, appui), `IdleLife`, [D] dans `data/personnages/repos_vivant.json`, détail dans `docs/tech/personnages.md`. À juger sur téléphone ; coût S21 non mesuré. Kamé couvert aussi (force pilotée par le poids de repos de son arbre d'animation).

## Relever le rendu 3D (14-15 décembre)

Kevin trouvait les rendus « mid » ; étude de la chaîne Stefan 3D AI : l'écart est dans la
**fabrication des objets** (pièces séparées, forme, cuisson haute → basse, matières par zone),
pas dans la lumière, déjà au niveau. Plan classé en sept techniques (plan écrit dans le fil, résumé
dans `docs/tech/decor_modele.md`). Lot 1 fait : bâtisses modelées (maisons aux arêtes arrondies et
chaume en croupe, murets en pierres appareillées, rochers à facettes) avec occlusion cuite dans
les sommets, 0 crédit, collisions inchangées ; sous une lumière cuite, les boîtes d'origine
restent cachées à leur rang (la carte cuite les retrouve par leur chemin). **À mesurer sur le S21**
(Kelenga, Ekok) et **à recuire** par lieu quand on voudra la lumière cuite sur les formes.
Eau vive : reflet du ciel selon l'angle, fines rides proches, lueurs sur le fond clair (`running_water.gdshader`, [D] `sheen` 0,35, `caustics` 0,18 ; planche `docs/tech/captures/eau_avant_apres.jpg`), à mesurer sur le S21. Suite : métal / cuir / bois des personnages (technique 2) ; héros par pièces = payant, à décider
par Kevin.
Lot 2 (PR en cours) : l'or et le cuir des personnages rendent en métal et en cuir (`peaux.md`, avant/après `matieres_avant_apres.jpg`). Lot 3 (PR en cours) : l'herbe des routes ondule au vent (`grass_sway.gdshader`) et la végétation posée (fougères, herbes, fleurs, buissons : `data/monde/vent.json`, `wind_sway.gd`) penche doucement ( rendu identique à l'arrêt, mouvement non vu à l'œil, coût S21 à mesurer). Lot 4 (PR en cours) : étalonnage des couleurs par région et moment (`etalonnage.json`, `climat.md`) ; poussière sous les pas et éclaboussures de la nage (`foot_dust.gd`, `data/player/poussiere.json`, `eclaboussures.json`, coupées au niveau bas, rendu non vu à l'œil). Lot 5 (PR en cours) : pied des bâtisses (ombre de contact et cailloux, `footing_detail.gd`, `data/monde/pied_batisses.json`, décor dense masqué au niveau bas, rendu non vu à l'œil). Planche « image cible contre rendu » (`planche_cibles.py`, prologue) : écarts à reprendre, couloir des servantes assombri par la teinte des surfaces (l'exposition reste à 1,3 : la baisser noie la peau de Kamé dans la planche des peaux, ambiance Drame) puis recuit en bleu (section ci-dessous), falaise des Portes veilleuses : cascade, fleurs et buissons ajoutés, roche encore trop lisse et claire. Règle de Kevin : environnement vivant partout, brumes et nuées comprises ; brumes 3D à suivre.

## Chapitres 1 à 4 contre leurs images cibles (14 décembre)

Chapitre 5 : huit lieux ajoutés à la planche, cible = fond peint 2D (`assets/deux_d/lieux/<lieu>/fond.webp`) ; écarts relevés : kelenga, piste des termitières et falaises du vent trop clairs et délavés (luminosité +0,23 à +0,29, saturation −0,15) ; camp des déserteurs et grand grenier trop saturés ou sombres. Falaises du vent reprises : teintes des surfaces plus profondes (saturation alignée, écart −0,03) et dix parois de roche Blender sur les bords (`paroi_nord_*`, `paroi_sud_*`) ; lumière du matin et du jour des Hautes Savanes assombrie et réchauffée (`regions.json`, [D]) : écart de luminosité +0,23 → +0,16 à +0,18, saturation alignée (kelenga −0,04, piste −0,07, falaises +0,08) ; acacias et touffes d'herbe sèche modélisés dans Blender (`tools/blender/savane.py`, 303 et 138 faces) posés aux falaises du vent, qui bougent au vent (`vent.json`) ; posés aussi à Kelenga (4 acacias, 8 touffes) et à la piste des termitières (6 acacias, 10 touffes) ; le sol plat de Kelenga reste à habiller d'herbe sèche. Environnement vivant : fumées des toits (`place_smoke.gd`, `data/monde/fumees.json`, liste `fumees` du lieu, 14 particules par panache, décor dense masqué au niveau bas) à Kelenga et dans 12 autres lieux (villages d'Ekok, Sombe, faubourg des teinturiers, Mbehla, brèche sud ; foyers de bergeries, camps, Kossa, vallée, cour des novices, lisière brûlée : 26 panaches au total, au plus 8 par lieu [D]), mouvement non vu à l'œil. Chapitres 6 et 7 : quinze lieux ajoutés à la planche (cible = fond 2D). Écarts : chapitre 6 beaucoup trop clair et délavé (luminosité +0,27 à +0,44, saturation −0,26 à −0,40 : rizières, grand puits, chenal, Mbanda) mais plusieurs cibles sont des nuits alors que la capture est de jour : caler le moment avant de corriger ; chapitre 7 : fourneaux trop sombres (−0,29, −0,29, −0,24) et la mine profonde trop saturée (+0,63). Les 24 lieux à image cible du prologue et des chapitres 1 à 4 sont dans `correspondance.json` et la planche `planche_cibles.py`
(captures sur le GPU du Mac, rendu mobile ; avant/après : `docs/tech/captures/cibles_ch1a4_*.jpg`).
Corrigé : voile blanc au ras du sol des lieux à brume, lointains presque blancs (couleurs lues
en linéaire, **change aussi les chapitres 5 à 14**, non relus), panorama de jour sur la nuit,
lucioles dans la chambre d'Aya (passée en intérieur), couloir des servantes bleuté et recuit,
rayons de fenêtre aux intérieurs, ciels et exposition des Monts et de la Source, pluie montrée
sur la digue. Réglages [D] : champs `exposition`, `ciel_energie`, `brume_basse`,
`meteo_visuelle` d'une lumière de moment (`climat.md`). Cuisson : bouton reconnu dans un éditeur
en français, `timeout` facultatif sur Mac (numpy requis pour alléger).
**Intérieurs modelés** (Blender, `tools/blender/interieurs.py`, `decor_modele.md`) : maison des
soins, chambre d'Aya et refuge (charpente, marmite, fumée) meublés et recuits ; Kossa (cases sur pilotis dans l'eau, pontons, filets) et la digue
(clayonnage, arbres à mousse, roseaux) refaites ; Source (parois, terrasses, bassin), passe et cour d'armes refaites ; gradins à ruches et rizières en cuvette aux terrasses ; Gorge (parois, cascade, grotte, lianes), École des Monts (grande salle, pics) ;
reste l'école.
**Reste, hors réglages** : reliefs et décors des images absents (forteresse de l'École, charpentes et objets des intérieurs restants), mur du
couloir trop chargé, nuits des Monts encore moins brumeuses que les cibles. **À mesurer sur le
S21** : rayons et pluie ajoutés (couloir : 3 projecteurs sans ombre).

## Essai MPFB (14 décembre)

Essai gratuit d'un Kamé adulte MPFB sous 25 000 triangles (23 760), rig Mixamo : anatomie propre mais visage générique, moins bon que le Kamé actuel ; **rien remplacé**. Détail et planche : `docs/tech/essai_mpfb.md`. Reste à voir si on garde MPFB comme base de corps.

## Mode histoire (14 décembre, PR en cours)

Réglages → Jeu → Combat → Difficulté : **Histoire / Normal** (Normal par défaut [D]), gardé
dans les réglages du joueur et pas dans la partie, changeable à tout moment (vaut au combat
suivant). En Histoire [D] : coups ennemis ×0,6, fenêtres de parade, d'esquive et de saut ×1,5
(en plus de Large / Très large), coups ennemis annoncés 1,5 fois plus tôt ; après une défaite,
pas de retour à la sauvegarde : la main revient sur place comme après une fuite, un combat du
récit se relance, l'équipe garde ses PV (50 % au moins). Chiffres dans
`data/battle/difficulte.json`. Bot de combat en Histoire en CI. **À valider sur le S24** : la
sensation des fenêtres et de l'annonce, et la reprise après une défaite. Sauvegarde non touchée.
Détail : `docs/tech/combat.md` (« Difficulté »).

## Manette (14 décembre, PR en cours)

Reconnue sur Android dès qu'on la touche, jamais exigée : stick gauche marcher et courir, stick
droit caméra, A action, B retour, Start menu du royaume ; combat actif (A à l'impact, RB parade,
X esquive, Y saut), menus, dialogues, choix, écran titre et mode photo parcourus au focus (cadre
turquoise), aides et icônes de bouton qui suivent l'appareil utilisé en dernier (Xbox,
PlayStation, Nintendo), FR/EN. Disposition [D] dans `data/input/manette.json`. Bots à la manette
en CI (salle du trône, combat). **À valider sur le S24 avec une manette Bluetooth.** Pas de
sauvegarde touchée. Détail : `docs/tech/manette.md`.

## Mixage mesuré (14 décembre)

Passe de mixage sans oreille : chaque son est mesuré (LUFS, crête réelle, `tools/audio/mesure_niveaux.py`)
et ses `volume_db` réglés sur des cibles par famille [D] (`data/audio/mixage.json`) ; aucun
fichier audio retouché. Musique −18 LUFS (−16 aurait saturé), coups enfin au-dessus de la
musique de combat, ambiances, pas et faune remontés de 8 à 9 dB. La CI refuse un son hors plage
ou qui sature (`tools/check_audio.py`). Suite : les 13 sons bridés par leur crête (coups, parade
parfaite, saut, élan, Hautes Savanes de jour…) passent au limiteur doux (`tools/audio/limiteur.py`,
15 fichiers retouchés, 6 dB de crête au plus [D]) et montent à leur niveau visé (parade parfaite
encore 5 LU dessous) ; plus d'exception. **À écouter sur le S24** (coups, parade parfaite, saut,
élan). Détail : `docs/tech/mixage.md`.

## Voix de la faune (14 décembre, PR en cours)

Lot F3 de la faune : les bêtes visibles donnent de la voix en 3D depuis leur corps, avec les
seuls sons déjà dans le jeu (aigle et milan qui crient en planant, héron, singes, grognements
et ploufs des hippopotames, crocodile qui plonge, chant et envol des petits vols, poisson qui
retombe). Deux voix au plus à la fois ; un cri d'ambiance porté par une bête visible ne vient
plus de nulle part. Muets faute de son : bélier, sanglier, varan, calao, chauve-souris. Valeurs
[D] dans `data/monde/faune_voix.json`. **À écouter sur le S24** avec le prochain lot joué. Le
lot F2 (modèles TRELLIS) attend le Mac. Détail : `docs/tech/faune.md`.

## Bestiaire (14 décembre, PR en cours)

Septième médaillon du menu du royaume (ouvert après le prologue) : 72 ennemis en trois onglets
(Bêtes, Hommes d'armes, Redoutables) et 11 bêtes de la faune, portrait et modèle 3D qui tourne,
régions, faiblesses révélées, puis lore (1 victoire) et chiffres (3 victoires) [D]. Les
faiblesses connues sont montrées d'emblée aux combats suivants ; une bête de la faune aperçue à
25 m s'inscrit. **Sauvegarde v8** (bestiaire repris des combats déjà gagnés) : **à valider seule
sur le S24**. **Les 83 lignes de lore sont [D], à valider par Kevin**, comme les personnages
exclus (ceux qui ont leur visage dans les Chroniques). Détail : `docs/tech/bestiaire.md`.

## Lexique d'Ekondo (14 décembre, PR en cours)

Quatrième onglet des Chroniques : 35 mots du monde (lieux, peuples, choses, nature, coutumes) qui
s'ouvrent et grandissent avec le récit, comme les Visages, par ordre alphabétique. **Les mots et
leurs textes FR/EN sont [D], à valider par Kevin.** Pas de sauvegarde touchée. Détail :
`docs/tech/lexique.md`.

## Mode photo (14 décembre, PR en cours)

Huitième médaillon du menu du royaume, en 3D seulement : monde figé, interface cachée, caméra
libre autour de Kamé (rayon 4 m, jamais à travers un mur), zoom, inclinaison de l'horizon, flou
de profondeur au niveau haut, six filtres doux (Naturel, Aube, Brume, Terre, Nuit, Laiton),
compagnons cachés ou montrés ; image dans la galerie Android (« Le Trône vacant », repli
`user://photos`). Valeurs [D] dans `data/ui/photo.json`. **À valider sur le S24** avec le
prochain lot : surtout que l'image arrive bien dans la galerie. Détail : `docs/tech/photo.md`.

## Premières minutes (12 décembre)

Le prologue apprend les commandes hors combat sans mur de texte : sept aides d'une phrase posées
sur la commande avec le geste dessiné (marcher, regarder, bouton d'action, sauvegarde, courir,
menu, se cacher), **seulement si le joueur n'a pas déjà fait le geste** après un délai, effacées
dès qu'il le fait (acquis gardé dans la partie, `aide.<id>`). Sceau d'or sous le bouton du menu à
chaque sauvegarde réussie. Réglages → Accessibilité → Aides à l'écran. Données
`data/tutoriel/aides.json`, logique pure [TutorialCoach], valeurs [D] (fusionné, PR 196).
Lot 2 (PR en cours) : récolte, foyer, forge à la première offre du bouton ; Allégeance quand les
Serments s'ouvrent (chapitre 5). Mode histoire et manette : faits le 14 décembre.
Détail : `docs/tech/premieres_minutes.md`. **À valider sur le S24** avec le prochain lot joué.

## Mise en scène des dialogues (12 décembre, PR en cours)

Chaque réplique a son plan dans les lieux 3D : plan large à la première, champ-contrechamp coupé
par-dessus l'épaule de celui qui écoute (règle des 180°), rapprochement en glissant quand le même
personnage continue, gros plan sur les humeurs fortes, plan large pour respirer, contrechamp sur
le héros au moment d'un choix, retour en glissant à la caméra d'exploration ; visage cadré
au-dessus du panneau, flou d'arrière-plan au niveau haut. Les personnages se regardent et prennent
la posture de l'humeur (tête, cou, buste, épaules), hochement et animation « parler ». Humeur et
plan facultatifs sur chaque réplique (`humeur`, `plan`) ; posées à la main dans le prologue,
devinées par la ponctuation ailleurs. Sans les voix (reportées par Kevin). Valeurs [D] dans
`data/recit/mise_en_scene.json`. Reportés : expressions du visage (formes de bouche et paupières
à créer), gestes des bras (clips Mixamo). Détail : `docs/tech/mise_en_scene.md`. **À valider sur
le S24** avec le prochain lot joué : lisible, rien ne masque les visages, rythme des coupes.

## Ressenti du combat et entraînement (travail de Codex, repris le 12 décembre)

Chaque frappe joue son contact (son, effets, réaction du corps) à l'impact réel ; le cercle se
recale aux transitions et se pose au contact. Arène d'entraînement séparée de la partie (Jeu →
S'entraîner) : attaque, parade, esquive, saut, adversaires rapide / lourd / à distance, défi du
capitaine ; conseils précis, ACQUIS après cinq réussites [D], rien de sauvegardé. Réglages en
quatre onglets. **Déséquilibre et appui des compagnons loyaux livrés coupés** (choix de Kevin
du 12 décembre : `"actif": false` dans `data/battle/elan.json`) jusqu'à son essai. Détails et
[D] : `docs/tech/ressenti_combat.md`, `docs/tech/entrainement_combat.md`.

## Audit et combat actif (travail de Codex, repris et fusionné le 11 décembre)

Six corrections de l'audit du 11 décembre (branche Codex, reprise par Claude et fusionnée avec
l'accord de Kevin). Destination et fin de scène sont sauvegardées avant tout fondu ; les voyages
rapides suivants sont mis en attente. Une défaite réelle ne reprend pas le récit. Le drapeau
`recit.reprise` garde scène, étape et état cinématique (format v7 inchangé, anciennes parties
compatibles), pour ne pas refaire un choix ou répéter une récompense après interruption.
Les PV sont repris à l'entrée et conservés au bilan ; les entraînements restent sans
conséquence sur la santé de la partie. Les réglages tiennent dans leur cadre en FR/EN aux
largeurs 1920 et 2340. Un import/export Android en échec ne remplace jamais le dernier APK.

**Combat actif demandé par Kevin** : timing offensif au toucher/clavier, séquences de coups,
liées, bonus déterministes et journal rejouable ; annonce des enchaînements défensifs et des
sauts, caméra adaptée à l'attaquant/défenseur. Large / Très large / Auto et gaucher conservés.
Chiffres [D] et architecture : `docs/tech/combat_actif.md`. Aucun asset payant généré.
Planches des 53 attaques de Kamé et Alma adultes, sur place dans la salle du trône, vrai rendu
(élan, coup, suite) : `tools/planche_attaques.sh` (environ une heure en rendu logiciel).

Validation : régressions GUT (sauvegarde, récit, PV, disposition, timings, défense, bots),
3 tests Python d'export ; contrôles taille/données/budget/personnages/traductions/version.
Les bots utilisent leurs vrais soins du sac (seulement sous la moitié des PV, et jamais quand un
repos au foyer est prévu [D]) et les parades hors entraînement ; le bot vérifie de nouveau que
la sauvegarde dit où se tient le héros. Simulations d'équilibrage toujours sans défense ni timing par défaut.
APK de débogage construit ; captures `tools/capture/capture_combat_actif.gd` et menus relues.
**À valider seule sur téléphone : reprise/sauvegarde et PV ; puis sensation, confort des
réactions et performance du combat actif.**

## Intro et cinématiques en motion design (11 décembre)

« Nouvelle partie » joue d'abord **la légende d'Ekondo** (environ 80 s, PASSER à tout moment) :
huit tableaux peints (génération illimitée Higgsfield, 0 crédit) animés dans le moteur, caméra
lente, fondus, poussière dorée, texte écrit mot à mot en français et en anglais, titre gravé,
sur le thème du trône ; puis le prologue. Texte tiré de la bible, sans dévoiler la rumeur ni
le testament : **validé par Kevin le 11 décembre**, fusionnée (PR 158) ; reste le rendu sur le S24.
**Cartons de chapitre, carte du voyage et générique (PR en cours)** : chaque chapitre s'ouvre à
l'arrivée sur la carte du royaume où le trajet du héros se trace (Kamé et Sika ensemble au
chapitre 11), puis « Chapitre N » et son titre gravés ; le générique (mentions de licence
obligatoires comprises) suit « Fin. » dans les trois fins. Textes du générique validés par Kevin le 12 décembre.
Seize tableaux peints (un par chapitre, l'aube du générique et la carte du royaume) sur le site Higgsfield en
illimité (0 crédit ; l'illimité est fermé au connecteur, ouvert sur le site, 2 images à la fois
pour tout le compte). Détail : `docs/tech/cinematiques.md`.

## Où on en est

**Phase 1, jalon A — socle technique : fusionné le 9 décembre (PR 1), CI verte, APK de 27 Mo.** Dépôt, CI bloquante (contrôles, tests GUT,
bot, APK), sauvegarde v1, trois niveaux de graphismes, budget de perf, bot squelette dans une
salle du trône en volumes neutres, registre des droits. Détail : `docs/tech/socle.md`.
**Sauvegarde validée par Kevin sur le S24 le 9 décembre** (porte de la phase 1) : on relance et on
retrouve sa position, et la partie reste quand on installe un APK par-dessus. Le joystick, qui ne
réagissait pas sur téléphone, a été corrigé au passage (PR 6).

En parallèle, **jalon B — conception** (autre fil) : `docs/design/vision.md` v1 et bible UI/UX v0
validées (jetons dans `data/ui/tokens.json`, skill `ui-theme-trone`) ; dossier des systèmes v0
validé le 9 décembre (https://claude.ai/artifact/MyLVCaz9Eqa1BHaJfzjfG6) : sa section « Données
et tests » guide la phase 2, ses chiffres [D] iront dans `data/`.

**Phase 2, tranche verticale — lot 1 « Kamé animé » : fusionné (PR 5).** Kamé remplace la capsule :
modèle Runway rigué par Mixamo (`assets/personnages/kame/kame.glb`, 1,35 m), repos, marche et
course mélangés selon la vitesse réelle, phase de pas commune réglée sur la distance parcourue
(pieds posés immobiles, vérifié par `test_kame_model`), inclinaison dans les virages, caméra et
lumière de personnage en données (`data/player/locomotion.json`, `camera.json`).
**Pieds droits (11 décembre, fusionné PR 112, jalon « le corps du héros en exploration ») :** Kevin
voyait Kamé courir « en canard, les pieds comme des palmes ». Mesuré : les clips Mixamo ouvrent la
pointe du pied de 13 à 29° et, en course, le pied lancé derrière se tend dans l'axe du tibia
(18° au lieu de ~65°), semelle offerte à la caméra. [FootAligner] (deux os par image) redresse
la pointe à 6° au plus et relève le pied à 45° au moins, en marche et en course seulement, pour
Kamé, Sika et les personnages Mixamo (pas les bêtes). **Lot 2 (fusionné, PR 113)** : les compagnons
qui ont un modèle 3D suivent le héros dans ses pas (deux au plus ; aujourd'hui Sika aux
chapitres 12 à 14) et s'écartent quand il revient sur eux ; le corps penche au départ et se reçoit
à l'arrêt. **Lot 3 (fusionné, PR 115)** : gestes au bouton d'action (SAUTER, GRIMPER/DESCENDRE,
ENJAMBER, SE GLISSER) sur les `passages` d'un lieu, banc `--depart=banc_gestes`, mouvement de
remplacement en attendant les clips Mixamo (séance commune avec le fil du combat). **Lot 5 (fusionné, PR 119)** : PLANER depuis un rebord, souffle d'Alma (choix de Kevin), offert
si Alma ou Sika est dans l'équipe, voile de vent. **Lot 6 (fusionné, PR 123)** : les onze clips Mixamo
d'exploration reciblés sur Kamé et Sika ; les gestes jouent leur clip, arrêt et demi-tour joués
en course. **Lot 7 (fusionné, PR 139)** : nage libre dans des eaux posées (choix de Kevin) : ravins
`nage` et `trace.nages` ouverts, nage au joystick, sortie par la berge ou un quai (geste
« sortir »), compagnons qui nagent, banc `--depart=banc_nage`, valeurs [D] dans
`data/player/nage.json`. **Bassins du Grand Fleuve (PR en cours)** : deux par lieu dans sept
lieux du chapitre 9, sans raccourci à la nage (testé) ; eau de la mangrove et du péage recalée.
Reporté (DA) : signaler où l'on nage. Détail : `docs/tech/exploration.md`.

**Kamé et Alma adultes (11 décembre) : livrés.** Deux Kamé et deux Alma : enfants de 12 ans
(prologue, chapitre 1, chapitre 3), adultes de 19 ans après le saut de chacun (`chapitre1.fini`,
`chapitre3.fini` ; Sika et Alma = une figure). Figure choisie par l'âge en données
(`data/personnages/ages.json`, [CharacterAge]) pour le joueur, le combat, les compagnons et les
scènes ; modèles `kame_adulte` (1,78 m) et `alma_adulte` (1,68 m) avec coiffure en pièce à part
(`tools/assets/coiffure_a_part.py`) ; caméra réglée sur la taille du héros. À valider sur le S24
avec le prochain lot joué (chapitres 2 et 4). Détail : `docs/tech/personnages.md`, « Âges ».

**Lot 2 « salle du trône » : objets (PR 8), textures (PR 9) et bannières (PR 10) fusionnés ;
fenêtres et tentures Kling en PR.** Six objets peints générés avec Runway d'après
`DA_TRONE_ROYAL` (trône à têtes de lions, lions couchés, braseros, colonnes gravées, sphères au
cristal, vases ; 300 crédits validés par Kevin), allégés pour le mobile
(`tools/assets/objets_salle.sh`, 6 000 à 26 000 triangles, textures 1 024 px), posés depuis
`data/lieux/salle_du_trone.json` (`props`, [PropPlacer]) ; braseros allumés (particules, lumière
qui vacille), tapis, estrade à liserés dorés. Sol et marches en marbre rouge veiné d'or, murs et plafond en briques
gravées turquoise et or, tapis royal violet à losanges : trois textures peintes avec Runway
(`assets/decor/salle_du_trone/textures/`, 12 crédits), projetées dans le monde ([SurfaceMaterial],
section `surfaces` du lieu), compressées pour le GPU du téléphone. Huit bannières royales violettes à tête de lion (Runway, 4 crédits)
aux murs, en tissu qui ondule ([WallHangings], section `hangings`). Kling (28 crédits) : deux fenêtres
en arc où brille la lune (seul le ciel s'allume), vitrail rond au lion au-dessus de l'entrée,
tapisserie du lion sur les îles derrière le trône, bannières turquoise et pourpre. Rayons de lune
des fenêtres ([LightShafts] : volume doux, tache froide au sol, poussière qui flotte). Shaders préparés
au chargement derrière un voile ([ShaderWarmup]) : sur S24, 140 compilations figeaient l'image
(jusqu'à 2 s) à la première apparition de chaque matériau. Ombres des braseros en deux passes.

**Lumière et matières (11 décembre)** : réalisme stylisé, pistes 1 et 2 de
`docs/tech/budget-s21.md`. Lots 1 à 3 (PR 135, 143, 152) : les **20 intérieurs** ont leur
lumière indirecte cuite (LightmapGI ; `tools/cuire_lumiere.sh`, [BakedLight]) avec un remplissage
cuit de l'ambiance réelle du lieu (ciel du climat pour les pièces couvertes, [D] force 1,5) ;
relief et rugosité tirés des peintures (`tools/assets/relief.py`, sans crédit) sur 21 textures.
Lot 4 (PR 167) : les **7 villages** (Kelenga, Kossa, Sombe, Ekok, Itondo, Mbanda, Mbehla) ont une
carte par moment du jour (ciel du moment converti en linéaire, rebond du soleil ; terrain tracé
avec UV2) [D] qualité moyenne, 2 rebonds, densité 0,8. Torches et soleil gardés vivants (choix de
Kevin : 30 images/s sur le S21 au niveau moyen, visuels gardés). **Cartes allégées** (12 décembre) :
texels jamais lus (objets peints) mis à zéro, tranches inutiles ôtées, EXR en ZIP : 118 → 9 Mo pour
les 50 cartes, rien ne change à l'écran. Détail : `docs/tech/lumiere.md`.
**Reflets locaux** (piste 3, PR 161) : une sonde rendue une fois par intérieur cuit ([RoomReflections],
clé `reflets`), **au haut seulement** : sur le S21 elle coûte 4,6 ms de carte graphique et fait passer
sous 30 images/s à chaud. Marge mesurée le 12 décembre (`docs/tech/budget-s21.md`) : résolution
bloquée à 0,75, rayons de lune sans surcoût mesurable (à confirmer 10 min avant de les activer au
moyen), plein air à 13 ms (marge pour la densité).
**À valider sur le S21 au niveau moyen** (30 images/s à chaud) et sur le S24 (rendu). Ensuite :
lumière cuite des lieux en plein air, densité 0,5 [D], par lots de région : **Hautes Terres
(8 lieux, 1,6 Mo, PR 176)** fusionné, **Grand Fleuve (9 lieux, 5,9 Mo, PR 178)** fusionné,
**Forêt des Racines (9 lieux, 2,1 Mo, PR 182)** fusionné, **Lacs de Brume et gué (10 lieux,
5,7 Mo, PR 184)** fusionné, **Hautes Savanes et Collines de fer (10 lieux, 2,2 Mo, PR 185)** fusionné,
**Monts voilés et Source (14 lieux, 4,1 Mo, PR 188)** fusionné, **Capitale (5 lieux, 1,2 Mo)** en
PR : les 65 lieux en plein air avec climat sont cuits (≈ 23 Mo). **À mesurer sur le S21** au niveau
moyen (une lecture de texture de plus par pixel du terrain, aucun calcul de lumière). CI : textures importées en cache. La nuit, sol à découvert un peu plus sombre loin des feux : à juger sur téléphone.

**Jalon C « combat d'équipe », lots 1 et 2 fusionnés (PR 11, 14) ; habillage « palais » en PR.** Logique pure
(`core/battle/`) : file des tours à la FFX, dégâts, Énergie, neuf effets, armes, postures,
imprégnations, voies d'Alma, attaque liée, rangs, remplaçants, fuite, bestiaire, combat rejoué à
l'identique ; données `data/battle/` ; écran de combat (`game/battle/`, bible UI/UX : file en
haut, cartes à gauche, plaques, quatre actions et DÉFENDRE, choix de la cible avec aperçu) dans
une arène d'essai ; `--combat=essai_gardes` ; simulation d'équilibrage et bot de combat en CI.
Lot 2 : combat **sur place** dans la salle du trône (gardes visibles avec un guet, Avantage /
Embuscade, entrée en ralenti, `--depart=salle_du_trone_combat`, joué par le bot en CI), sensation
des coups (arrêt, secousse, ralenti décisif), vitesse ×1 / ×1,5 / ×2, bilan de fin, défaite →
dernière sauvegarde. Habillage « palais » (maquette 3 choisie par Kevin le 10 décembre, avec
l'anneau turquoise et le cadre gravé de la 1) : pièces peintes par Kling et découpées
(`assets/ui/palais/`, `tools/art/decoupe_palais.py`), posées en neuf parts depuis
`data/ui/skins.json` (UiPalace) : longs boutons à médaillon gravé, fiches, médaillons, rail, grand
cadre d'écran à reflet ; actions en une colonne, DÉFENDRE au-dessus [D]. Les menus reprennent ces
pièces par UiStyle. Détail et interprétations [D] : `docs/tech/combat.md`.
**Esquive et parade (fusionné, PR 102)** : pendant le tour ennemi, toucher PARADE ou ESQUIVE
quand le coup arrive (cercle d'or qui se resserre) ; parade parfaite → contre-attaque ; Réglages
→ Combat : Au toucher, Large, Très large, Auto. Bots de combat qui parent et esquivent en CI.
**Ennemis durcis de 20 %** (choix de Kevin du 11 décembre), moins là où il le faut pour que
chaque combat reste gagnable sans parer (`degats_ennemis`, `tools/sim/calibre_durete.gd`). Détail : `docs/tech/combat.md`.

**Rendu des attaques (11 décembre, PR en cours).** Chaque technique a sa mise en scène en données
(`data/battle/mises_en_scene.json`, [BattleStaging] → [BattleDirector]) : geste, plan de caméra,
effets légers (particules CPU, formes construites, deux shaders préparés au chargement), son et
vibration ; 203 techniques en 24 familles, les quinze attaques liées en cinématique de 2 s au plus (une liée nouvelle joue le modèle) ;
15 bruitages synthétisés. Accroche `impact_ahead` / `impact_gate` pour l'esquive et la parade (fil
voisin). Détail et [D] : `docs/tech/combat_rendu.md`. **À valider sur le S24** avec le lot :
lisibilité des effets, plans de caméra, fluidité (et sur le S21 au niveau moyen).

**Le jeu en anglais (11 décembre, PR en cours).** Tout le jeu existe en français et en anglais
(*The Empty Throne*) : 3 738 textes (récit, interface, combat, monde), traduction littéraire qui
garde les noms africains. Chaque texte est identifié par son fichier et son texte français ;
tables `data/i18n/en/`, appliquées au chargement ([I18n] via [DataFile]) ; textes du code par
`I18n.t()`. Langue : Réglages → Texte → Langue ; premier lancement dans la langue du téléphone [D],
changer de langue sauvegarde et revient au titre [D]. **La CI refuse un texte sans traduction**
(`tools/i18n.py`) et joue le prologue et les menus en anglais. Règle pour tous les fils : CLAUDE.md
(règle 14). Détail et glossaire [D] : `docs/tech/traduction.md`. **À valider sur le S24** : lecture
d'une scène et des menus en anglais, textes qui tiennent dans leurs cadres.

**Combat vu de près (voie A de l'étude « face à Expedition 33 »)** : lot A1 « cadrage » fusionné
(PR 110 : caméra basse derrière le héros, interface 18 % de l'écran du S24). **Lot A2 « gestes »
(fusionné, PR 122)** : 11 gestes Mixamo (frappes par arme, incantation, tir, parade, esquive, coup reçu,
chute, victoire) reciblés sur chaque humain ; la frappe montre son élan dans le plan du tour puis
touche à l'impact du clip (impacts [D] : `clips_combat.json`) ; le cercle de la fenêtre de
défense tient compte de cet élan (correctif). Détail : `docs/tech/combat.md`.
**Lot A3 « tour ennemi »** : partitions de coups (plusieurs frappes, feintes, coups au sol à
sauter, bouton SAUTER), focale avant l'impact, ralenti après une défense réussie, mots PARÉ /
PARFAIT ! ; caméra derrière le défenseur. [D] : `data/battle/partitions.json`, saut 0,16 s.
**Lot A4 « effets et sons »** : 13 effets peints (flammes, éclairs, éclats, brume, dôme tissé, sceau…)
et 26 vrais bruitages (Higgsfield, ≈ 39 crédits sur 70 validés), musique qui s'efface sous les coups
en combat. Détail : `docs/tech/combat_rendu.md`. Les sons n'ont pas encore été écoutés.
**Lot A5 « tissus »** : le pagne de Kamé et la robe d'Alma ont des os de ressort qui traînent dans la
course et les coups, avec des capsules autour des jambes (coupé au niveau bas). [D] :
`data/personnages/secondaire.json`. Pas de cordon ni de cheveux mobiles (peints ou noués sur les modèles).
**Lot A6 « lisibilité »** : plus d'ennemi caché derrière un autre (rang arrière dans les trous), plaques
de noms écartées, Modou, Kouassi et Bakary avec leur propre modèle.
**Lot A7 « bestiaire »** : dix bêtes en 3D avec portrait (hyène, lycaon, singe, chien sauvage, varan,
crocodile, sanglier, chacal, bélier, hippopotame) sur 19 ennemis, variantes agrandies ; 320 crédits
Higgsfield. Corrigé : les bêtes (loup et léopard compris) tournaient le dos à leur cible.
**Lot A8 « serpents, poissons, objets »** : anguille, Grande Couleuvre, serpent des racines, silure
(3D TRELLIS gratuite), treuil, mannequin et poteau ; squelette en chaîne maison.
**Lot A9 « ailés »** : sept oiseaux et chauves-souris en vol (images et 3D gratuites, os d'ailes maison),
Mère des galeries en chauve-souris géante [D] ; Awa, Koffi, Yao alliés avec leur modèle.
**Lot A10 « humains et Colosse »** : archer, poseur de pièges, élève (et élève aîné [D]), frère de Tamo et
Colosse de fer riggés par Mixamo (TRELLIS gratuit, clips « Mutant » pour le Colosse [D]), 0 crédit.
**Lot A11** : collecteur (sans cape) et porteur de bouclier riggés de même, en vraie pose T (Mixamo
refuse désormais la pose A) ; bouclier à ajouter comme objet tenu [D].
**Lot A12 « nuées »** : moustiques et fourmis rouges en essaims animés dans le moteur (des centaines
d'insectes en une seule passe, `data/battle/nuees.json` [D]).
**Lot A13 « humains nommés »** : Tidiane adulte, Éla, Boué, Ramata, Tchami, Nafi, Abena et Sœur Ahou
riggés par Mixamo, looks provisoires [D] (`docs/design/looks-provisoires.md`, à valider par Kevin).
Restent en capsule : Coumba, Ekwalla, Pa Eboa, Tamo, Yandé, Ndèye et Tano (enfants et adultes), Néné.
**Lot A14 « visages des humains nommés »** (retour de Kevin : visages ratés) : teinte de peau mesurée
sur le visage quand les mains tombent dans les trous noirs TRELLIS (14 modèles, `correction` 0,9 [D]),
points noirs rebouchés, portraits des huit, visage HD repeint sous trois angles (Higgsfield illimité),
calé sur les repères du visage (MediaPipe, outil seulement) et masque tiré du visage repeint ;
classe `nomme` (corps de soldat + visage HD, 30 000 triangles [D]). [D] : `CLARTE_MIN` 13, `TROU` 12,
`MAINS_SOMBRES` 1,6, `EPAULES` 1,25, seuils du masque et du recalage (docs/tech/visage.md).
Reporté (rendu) : tache rouge au cou de Nafi, bords pâles des tenues (texture du corps TRELLIS),
tempes rasées de Ramata restées claires (hors de la repeinture). Planche : `docs/tech/captures/visage_a14.jpg`.
Le lot 2 des humains nommés attend la validation de ces visages.
**À valider sur le S24 (A1 à A7 ensemble ; cible de perf : S21 au moins)** : lisibilité, cibles, aucun plan dans un mur, gestes
naturels, feintes lisibles, saut faisable au doigt, sons justes à l'oreille, tissus sans à-coups. Reporté (rendu) :
envers de la robe d'Alma visible quand la jambe lancée soulève l'ourlet ; nom de technique coupé sous la
frise (non reproduit en capture le 11 décembre).

**Faune ambiante, lot F1 (12 décembre, PR en cours).** Les lieux en plein air ont des bêtes
visibles qui réagissent à Kamé, sans collision ni effet sur le jeu : béliers, sangliers, singes,
varan, crocodile et hippopotames du bestiaire qui pâturent puis fuient (ou plongent), rapaces,
calaos, hérons et chauves-souris en vol, petits oiseaux posés qui s'envolent, papillons,
libellules, lucioles et poissons. Choix par région, milieu, moment (chauves-souris et lucioles
la nuit) et météo (`data/monde/faune.json`) ; une bête déjà postée en ennemi n'est pas reprise.
Petits corps en volumes provisoires ; modèles TRELLIS (antilopes, zébus, chèvres, pintades…) au
lot F2. Espèces par région et chiffres [D]. Détail : `docs/tech/faune.md`. **À valider sur le
S24** avec le prochain lot joué : vivant, crédible, jamais confondu avec un ennemi, 30 i/s au
moyen sur le S21.

**Ciel peint (12 décembre, PR en cours).** Kevin : « on n'a pas vraiment de ciel ». Le dégradé du
moteur devient une peinture à la gouache par région et par moment (40 images Higgsfield en
illimité, 0 crédit, plus une lune peinte), accordée aux couleurs du ciel de `regions.json` (donc à
la lumière cuite), nuages en deux couches qui dérivent, halo du soleil et lune peinte à la place
de la lumière. Détail et [D] (accord 60 %, un tour de ciel en 40 min, bande de 62 %, voile du
brouillard ×0,3 sur la peinture ; une région sans peinture emprunte celle d'une voisine,
recolorée) : `docs/tech/ciel.md`. Les dix régions ont leurs quatre ciels peints, et la lune
est peinte (40 + 1 images, 0 crédit). **À valider sur le S24** : lisible et beau
à chaque moment, 30 images/s au moyen sur le S21.

**Exploration (voie C de l'étude) : lots C1 « le lointain », C2 « bords naturels », C3 « arrivées
et seuils » et panorama peint fusionnés (PR 114, 118, 121), lot C4 « rencontres de route » (PR en
cours).** Autour des lieux en
plein air du chapitre 1 : anneaux de pins et de crêtes voilés, mer de nuages, relief commun à la
région, repère des Monts (Forge du sommet, choix de Kevin), l'École vue de loin, panorama peint à
360° (pics enneigés, images Higgsfield en illimité) ; chaque lieu posé sur une crête ; plan de
découverte à la première venue dans un lieu et regard vers le lieu suivant avant chaque voyage
(un toucher le passe). Détail et [D] : `docs/tech/lointain.md`. **À valider sur le S24** : l'École,
les crêtes et la vallée depuis le Sentier, aucun bord vide, plans lisibles et pas trop longs,
60 images/s. C4 : sur le Sentier, la Forêt et la Passe, deux moments de route au moins (stèle,
berger, offrande, marchand, borne : un soin à la clé) et des répliques dites en marchant, en
sous-titre ; **contenu [D] à valider par Kevin**. Ensuite C5 (carte jouée) seulement s'il la garde.

**Personnages 3D (autre fil) : Alma, Nalé, Fatou, Ndoumbé, Essomba, le garde, le porte-brandon, le
capitaine d'Essomba, les neuf frères et sœurs de la grande cour (Kouassi, Seydou, Modou, Akissi,
Bakary, Mariam, Awa, Yao, Koffi) et ceux du chapitre 1 (Sékou, Tidiane, le berger, le marchand, le
loup gris et le léopard des brumes) modelés et animés.** Les bêtes ont un squelette maison
(`tools/assets/quadrupede_rig.py`, repos, marche, course, attaque jouée à chaque coup).
Planches Codex (rendu de `DA_KAME`, pose A) → Higgsfield (Meshy, ULTRA pris par Kevin le
9 décembre) → Mixamo → GLB (`tools/assets/mixamo_glb.gd`, `glb_alleger.py`, puis `gltf-transform simplify`
au budget). Repos, marche et parler pour tous ; course pour Alma et les trois soldats. En combat,
Alma, Fatou, Tidiane, les soldats, le loup et le léopard remplacent leurs volumes gris (portraits dans la file des tours ; seul le poteau d'exercice reste un volume) (`figure` de `combattants.json`,
`CharacterModel`) ; Ndoumbé et Essomba sont prêts pour le prologue. Budgets par classe et contrôle `tools/check_characters.py` en CI.
Détail : `docs/tech/personnages.md`.

**Charte des peaux (11 décembre, PR en cours).** Identité du jeu : les peaux noires rendues
justes. Matériau de personnage (brillance douce, diffusion, contour chaud, rebond, brouillard
plafonné, teinte ramenée vers la palette d'Ekondo sans jamais pâlir) sur les 22 humains, masque
de peau calculé depuis les mains et le visage (`tools/assets/masque_peau.py`), lumière de contour
qui suit la caméra active (exploration et combat). Planche des six héros dans les quatre
ambiances (fête, drame, aube, jour) rendue et mesurée en CI (job « Planche des peaux »). [D] dans
`data/personnages/peau.json`. Détail : `docs/tech/peaux.md`. **À valider sur le S24** : visages
bruns et vivants au soleil, contour lisible, cheveux mats au reflet velours. Les cheveux ont leur
matière (canal vert du masque) ; coiffures modélisées à part : pièce séparée de chaque héros refait
en B3 (décision de Kevin du 11 décembre).

**Jalon « prologue jouable », lot 1 « récit » (fusionné, PR 16), lot 2 « mécanique du prologue » (PR en cours).** Le plan place le
système de récit avant le prologue (dossier 00). Scènes en données (`data/recit/`) et logique pure
(`core/story/`) : répliques, choix (2–3 cartes, double toucher pour un serment), drapeaux,
sauts conditionnels, objectif gardé dans la partie, journal des 10 dernières répliques ; écrans
de la bible (panneau de dialogue, choix, bandes de cinéma, bannières, historique, bouton
contextuel PARLER/EXAMINER) et plan sur l'épaule ; `--recit=<scène>` ; le bot lit les scènes.
Deux scènes d'essai dans la salle (EXAMINER le trône, PARLER à la colonne de gauche), textes du
dossier 00. Lot 2 : les neuf scènes du dossier 00 jouables de bout en bout en volumes neutres
(`--depart=prologue`) : sept lieux, voyages avec fondu et éclairage fête/nuit/aube, nom du lieu à
l'arrivée, cache-cache en trois cachettes, frères et sœurs à qui parler, couloir et forêt à
traverser sans être vu (rondes, cachettes), choix de la main, titre final ; le bot finit le
prologue en CI (72 s). Combat des jardins branché : Kamé (lance, Garde) et Fatou (couteau, onguent d'herbes)
contre deux soldats de la Lance, imperdable, éclair involontaire d'Alma au tour 2 (elle découvre un pouvoir, décision de Kevin du 16 décembre ; la foudre volontaire s'ouvre au chapitre 11) avec sa réplique.
**Lot 3 (PR en cours)** : personnages 3D posés selon la scène (PR 29, roi et Essomba compris) et
**six lieux peints** d'après leurs images cibles : 18 objets Higgsfield (Meshy 7, 684 crédits :
lits, coffre, commode, chevets, tambours, estrade du griot, grande porte, piliers aux glyphes,
jarres, torches, manguiers, arche du fleuve, bornes, fromagers, fougères, palmiers, poteaux à
bannière, vasques de feu), images de référence et 20 textures Kling (78 crédits), allégés
(`tools/assets/objets_prologue.sh`, `textures_prologue.py`, 21 Mo). Lieux à ciel ouvert
(`ciel`, `brume`, `murs` ; le climat prend la main s'il est posé), zones de sol (tapis, herbe,
sentier, bassin : [GroundPatches]), bannières détourées, teinte d'objet. Captures :
`tools/capture/capture_lieux.gd`. Détail : `docs/tech/recit.md`.

**Chapitre 1 jouable, lot 1 « mécanique » (fusionné, PR 44) ; lot 2 « lieux peints » (PR 46, 47), validé par Kevin sur le S24 le 10 décembre.** Le chapitre 1 du dossier 01 (Monts
Voilés, validé le 9 décembre) se joue de bout en bout (`--depart=chapitre1`, et
le prologue y mène) : six lieux sous le climat des Monts, sept étapes, 22 scènes, huit combats
(poteau, deux duels d'entraînement contre Tidiane, éclaireurs de la Lance, loups, le léopard des
brumes tenu jusqu'à l'aube à la torche). Systèmes de combat ouverts par l'histoire (DÉFENDRE,
objets, lance, Assaut ; `data/recit/deblocages.json`), foyer (repos), Allégeance silencieuse de
Tidiane (+10 à +18), traces aveu / miséricorde, premier secret du roi, carton « Sept ans plus
tard. ». Le bot traverse le chapitre en CI. Détail et [D] : `docs/tech/chapitre1.md`. Images cibles
des six lieux (`docs/design/reference/CH1_*.webp`, Kling, 36 crédits), choisies par Kevin le 10 décembre.
Lot 2 : six lieux peints d'après elles. Onze pièces uniques modelées par Higgsfield (418 crédits) ;
le décor courant (maisons, abris, murets, rochers) bâti dans le moteur ([KitBuildings], section
`batisses`), gratuit, selon la règle de Kevin du 10 décembre ; 16 textures Kling (66 crédits avec
les images des objets) ; nattes et cercle gravé posés au sol (`decal`). Budget tenu aux trois niveaux,
places de combat dégagées (tests). Captures : `tools/capture/capture_chapitre1.gd`. L'APK n'a plus
de plafond (décision de Kevin du 10 décembre : tout en pleine qualité).

**Partie gratuite peinte (voie B de l'étude « face à Expedition 33 »).** Lot B1 « Chapitre 2 »
fusionné (PR 120) : Crêtes, Forge du sommet, Passe basse peintes, `docs/tech/chapitre2.md`.
**Lot B2 « la Source et Kossa » (fusionné, PR 151)** : neuf lieux des chapitres 3 et 4 avec sols et murs
peints (dalles moussues, terre ocre, herbe, roche moussue, mur ivoire, boue, rizière, roseaux ;
images de l'illimité Higgsfield, 0 crédit), quinze pièces TRELLIS sur Kaggle (gratuit, MIT :
bassin sacré, pierres à glyphes, autels, frangipaniers, ruches, cases sur pilotis, tour de guet,
pont emporté, pirogue, filets, étagère de remèdes, lampe, coffre indigo, jarres, passerelle) et
lumière étalonnée par lieu (`climat.etalonnage`). Test `test_chapitres3_4_decor`. Détail :
`docs/tech/chapitre3.md`. **À valider sur le S21 ou plus** : les neuf lieux se lisent, rien ne gêne
le passage ni les combats. **Relief, densité, lumière** : le Bassin en témoin (PR 154 : falaise, cascade, semis de fougères,
rayons dorés ; `semis`, `cascades`), puis la recette étendue à la cour, aux terrasses, à la
gorge (cascade), au chemin, à Kossa et à la digue (roseaux). **Eau vive, relief et fleurs (PR en
cours)** : nouvelle brique `ruisseaux` / `nappes` ([RunningWater], courant, écume, ronds de pluie
selon la météo, un appel de dessin par ligne, sans texture) : torrent au fond de la ravine de la
gorge (élargie à 5 m) et rivière de sa vallée, torrent boueux sous le pont emporté du chemin,
ruisseau bordé de pierre au pied de la falaise de la cour, rigole qui descend les terrasses,
filet de la vasque au bassin sacré, rizières noyées et plaine inondée autour de Kossa, marais de
part et d'autre de la digue (le talus y descend sous l'eau) et fleuve en crue au pied de la brèche.
Murets d'enceinte de la cour et de soutènement des terrasses ; buissons fleuris, fleurs, herbe
verte, pousses de riz et roseaux en semis (Quaternius CC0, lot 4). **À valider sur le S21** avec le
lot B2 : lisible, rien ne gêne, 30 images/s. Ensuite B3 (héros de près).
**Lot B3 « héros de près » (PR en cours)** : Kamé et Alma adultes, Essomba, Ndoumbé, Sékou et
Tidiane ont un visage HD en pièce à part (nœud `Visage` : tête et cou découpés, subdivisés ×16,
carte UV et texture 2 048 × 1 024 à eux, repeints de face par Kling puis recollés ; 120 crédits
Kling sur les 300 accordés). [D] : Phong 0,6, deux niveaux, vues 0/±40°, cosinus³, fondu sur trois
anneaux, col gardé sous le menton (écart 0,12), budget visage 24 000 triangles / 2 048 px.
`docs/tech/visage.md`, planche `docs/tech/captures/visage_hd_b3.jpg`. **À valider sur le S24** : un
gros plan de dialogue tient la comparaison avec les images cibles.
**Coiffures HD (suite de B3, 0 crédit)** : Kamé adulte, Tidiane, Alma et Sékou ont une coiffure
en mèches modélisées par le calcul (`tools/assets/coiffure/`, `docs/tech/coiffure.md`). Après
les essais par le calcul refusés, Kamé porte la coiffure choisie par Kevin (proposition 1 :
dégradé, locks sur le front), peinte en quatre vues (Higgsfield illimité) puis modélisée par
Meshy (30 crédits accordés) et posée sur son crâne (`bloc.py`, 17 000 triangles), crâne refermé
en peau après la remarque de Kevin sur la nuque (`crane.py`,
`docs/tech/captures/coiffure_kame_bloc.jpg`, à valider ; reste de légères facettes de dos). Alma : locks longues aux épaules avec
bagues dorées, si Kamé est validé (même chaîne) ;
Tidiane : vanilles plus rondes. Kevin : les coiffures du Trône s'inspirent de Black Panther
(types de coiffures seulement, personnages originaux).
**Tenues (bustes HD, 120 crédits Kling accordés par Kevin)** : le haut du corps des six héros
(cols, broderies, armure, châle) est repeint en 2048 px et recollé (`tools/assets/visage/buste_hd.py`,
planche `docs/tech/captures/bustes_hd.jpg`). **À valider sur le S24** avec les visages. Reporté :
trait vertical sur le menton de Tidiane (couture du visage HD).
**Chapitre 2 « le guerrier des Monts », lot 1 « mécanique » (ce fil, PR en cours).** Dossier 01 :
le chapitre se joue de bout en bout en volumes neutres (`--depart=chapitre2`, le chapitre 1 y mène,
bot en CI) : neuf étapes, trois lieux neufs tracés (Crêtes, Forge du sommet, Passe basse), 19
rencontres (bêtes, Ramata, feu de la Forge, exercice du Cercle, chasseurs et Tchami), sabre, masse,
feu, commandement et CHANGER ouverts par l'histoire, Éla, Boué et Tidiane rejoignent l'équipe,
choix apprentis à l'abri ou engagés, Tchami épargné ou abattu, serment de Tidiane (Allégeance
≥ 20) ; Kamé passe du niveau 7 au 12. Chroniques du chapitre. **Maîtrise (PR en cours,
sauvegarde v7)** : branches de Kamé (lance, sabre, masse, feu, foudre) et des compagnons
(Tidiane, Éla, Boué), crans dans l'ordre, douze techniques nouvelles, écran depuis la fiche
Équipe, RÉPARTIR au foyer ; **à valider seule par Kevin** (APK par-dessus une partie v6).
Reste : lot peint (autre fil). Détail et [D] : `docs/tech/chapitre2.md`.

**Progression, niveaux 3 à 7 (fusionnée, PR 51, sauvegarde v4).** Règles du dossier des systèmes :
courbe `data/progression/progression.json` ([Progression]), Expérience des combats gagnés (`xp` de
chaque ennemi) partagée par toute l'équipe, réserve comprise, rattrapage ×2 sous le niveau visé du
chapitre, statistiques qui croissent par profil (`croissance`), un point de maîtrise tous les deux
niveaux. Le bilan montre l'Expérience et la montée (gains de statistiques, point de maîtrise) ;
l'écran Équipe et le menu du royaume montrent le niveau. Kamé arrive au léopard au niveau 6 et finit
le chapitre au niveau 7 (test). Sauvegarde **v4** : `xp` par membre ; v3 → v4 pose l'Expérience du
niveau du profil (témoin `tests/fixtures/save/v4.json`). **À valider seule par Kevin sur
téléphone** : installer l'APK par-dessus une partie, la retrouver intacte, niveaux compris.

**Chroniques (PR en cours).** Le menu du royaume ouvre les Chroniques après la nuit du palais
(`prologue.fini`) : onglets Le récit (un chapitre par ligne, le plus récent d'abord ; l'objectif en
cours, puis un récit qui grandit avec les drapeaux et garde les choix du joueur : aveu ou mensonge,
Tidiane sauvé ou blessé, miséricorde), Secrets (inscription, lieu, compte vers la technique des
trois secrets) et Visages (17 personnages rencontrés, portrait ou initiale, texte qui grandit).
Données `data/chroniques/chroniques.json` et `data/recit/chapitres.json` ([Chapters]), qui corrige
au passage le menu, resté sur « Prologue » pendant le chapitre 1. Jamais « Sika » (vision : chapitre 11).

**Climat et milieux (lot 1, ce fil).** Document de référence « Climats et milieux » v1,
validé par Kevin le 9 décembre (https://claude.ai/artifact/S8tsZVZQJewVazMvqmH3oH) : dix
régions, quatre moments, onze états de terrain. Lot 1 : données `data/climat/`, logique
`core/climate/` (moments et « Attendre », conditions d'un lieu, déplacement et guet, état de
terrain dans le combat), `--terrain=` dans la simulation. Fusionnés ensuite : ciel, soleil ou
lune, brouillard et météo des lieux en plein air, réduits par niveau sans perdre la brume, banc
d'essai `--climat=<région>:<moment>` et planches des dix régions (lot 2, PR 30) ; zones de sol
qui changent la vitesse et la course, guet réglé par le milieu et la météo (lot 3, PR 35) ;
ambiances sonores en quatre couches par région et par moment, 24 sons Higgsfield (lot 4, PR 37),
à écouter par Kevin. **Lot 5 (PR en cours) : sauvegarde v3**, le moment de la journée est
gardé dans la partie (vide = celui du lieu), une étape « lieu » du récit peut le changer
(`"moment"`), les drapeaux du climat (digue réparée, puits rallumés…) restent dans les drapeaux ;
témoin `tests/fixtures/save/v3.json`. **À valider seule.**
Détail : `docs/tech/climat.md`.

**Récolte, foyer et forge (PR en cours, sauvegarde v5).** Points PRENDRE dans quatre lieux
du chapitre 1 (herbes d'altitude, résine de pin ; scintillement, bannière), qui reviennent après un
repos. Le foyer du Refuge ouvre un écran « palais » : SE REPOSER, ATTENDRE (moment suivant),
FABRIQUER (baume, remède, torche de résine). Forge : cinq rangs par arme, +8 % par rang, rang 1 à
la forge des Monts (banc d'essai `--depart=banc_foyer` en attendant la Forge du chapitre 2). Le
combat puise maintenant dans le sac (objets fabriqués compris) et lit les rangs. Sauvegarde **v5** :
récolte prise et rangs ; témoin `v5.json`. **À valider seule par Kevin** (APK par-dessus une partie
v4). Bot `banc_foyer` en CI. Détail et [D] : `docs/tech/artisanat.md`.

**Musique et sons.** Thème de la salle du trône, musique de combat,
jingles de victoire et de défaite, interface et coups composés dans **KH Music Pro**
(`art/audio/khm/`) ; feu des braseros et pas sur le marbre faits avec Higgsfield (Mirelo SFX), élans d'arme synthétisés maison.
Autoload `Audio`, données `data/audio/audio.json`. **Musiques de région (PR en cours)** : une
boucle de jour et une de nuit pour chacune des dix régions (KH Music Pro 0.38 : balafon, kalimba,
mbira, saxophone ténor avec l'orchestre ; 20 boucles de 31 à 57 s, 13 Mo), choisies par région et
moment du climat, qui continuent d'un lieu à l'autre et reviennent après un combat ; le prologue
suit la capitale selon son éclairage [D]. **À écouter par Kevin.** Détail et chaîne de fabrication : `docs/tech/audio.md`.

**Carte du royaume (validée le 10 décembre).** `docs/design/carte-royaume.md` et
`data/monde/carte.json` : le Grand Fleuve coupe Ekondo du nord au sud, rive ouest pour Sika
(Source, Lacs, Racines, Hautes Terres au nord), rive est pour Kamé (Monts, Savanes, Fer, Grand
Fleuve au sud) ; les jumeaux se retrouvent au Gué des Deux Rives. Chaque lieu jouable est rattaché
à sa région (`tools/check_data_monde.py`) ; les sorties des lieux suivront ces directions.

**Routes variées (fusionné, PR 58).** Demande de Kevin du 10 décembre : plus de lignes droites.
Méthode réutilisable `docs/tech/traces.md` : une section `trace` par lieu en plein air (voies
courbes avec leur hauteur, clairières-paliers, ravins, talus herbe et roche, bords invisibles qui
suivent le chemin, hautes herbes qui cachent du guet, bordure semée, trouvailles au bout des
détours). Sentier des brumes : lacets qui montent de 6 m jusqu'au parvis de l'École, pont de corde
au-dessus d'une ravine vers un éperon, fausse route de l'éboulis, belvédère sur la vallée. Forêt
des brumes : descente de 3 m en serpentant, postes des éclaireurs et des loups dans des trouées,
passage sous les pins par les hautes herbes pour prendre le second poste à revers, souche creuse,
belvédère vers l'École, clairière du léopard et gorge. Forêt du fleuve (prologue) : le sentier
serpente et fourche vers les racines, sans relief, passage discret inchangé. Outils
`tools/traces/` (vérifier, semer, chemin du bot), captures `tools/capture/capture_traces.gd`. Les
points de récolte du Sentier et de la Forêt sont reposés au bord du nouveau chemin, à la hauteur du sol.

**Chapitre 3 « l'enfant de la Source » (ce fil, en cours).** Dossier 02 (Sika, validé le 9 décembre).
Lot 1 : Sika jouable (drapeau `heros`, **sauvegarde v6** : une équipe par héros ; **à valider
seule par Kevin**, APK par-dessus une partie v5). Lot 2 : six lieux de la Source en volumes
neutres. Lot 3 : **le chapitre se joue de bout en bout** (`--depart=chapitre3`, bot en CI) :
rêve, clé, exercice, Gorge et premier Soin, veille avec Néné, fouille en discrétion, autel et
Vision, Owona, saut de sept ans (Sika niveau 7) ; Chroniques du chapitre. La fin du chapitre 2 y mène (Sika au réveil, bot du chapitre 2). Reste : le lot
peint (autre fil). Détail et [D] : `docs/tech/chapitre3.md`.

**Chapitre 4 (Sika à 19 ans) : fusionné (PR 62, 64).** Le chapitre se joue de bout en bout en
volumes du moteur, à la suite du chapitre 3 (la Gorge, la Maîtrise, Kossa, la digue, le Rempart, le
coffre d'Aya, le siège du Chemin, Ewané, le départ avec Ndèye). Bot `chapitre4` en CI. Parts de
déclencheurs et d'ennemis par chapitre (`<lieu>.ch4.json`). Détail et [D] : `docs/tech/chapitre4.md`.

**Chapitre 6 (les Lacs de Brume), jouable de bout en bout.** Sept lieux en volumes du moteur, douze
étapes de Mbanda au serment, Coumba, le Voile (combat et exploration), l'Appel du Héron, le choix
Brume ou Jour, Owona, la province des Lacs ; raccord depuis la fin du chapitre 5 (SE REPOSER au foyer de Kelenga).
Bot en CI par la Brume (juré, avec les quatre quêtes) et par le Jour (refus). `--depart=chapitre6`. Détail et [D] : `docs/tech/chapitre6.md`.

**Chapitre 5 « les Hautes Savanes » (ce fil).** Dossier 05 (Kamé à 19 ans, validé). **Le
chapitre se joue de bout en bout** (`--depart=chapitre5`, ou à la suite du chapitre 4 : raccord
vers Kamé au col), en volumes neutres. Lots 1 à 3 fusionnés (PR 68, 70, 74) : huit lieux tracés,
Allégeance à deux camps et écran des Serments, dix combats équilibrés (reddition, renforts,
harmattan, Nafi, imprégnation Vent). Lot 4 (PR en cours) : les douze étapes, les quatre quêtes
(tour de guet, potière, puits muet, la Borgne), la peur cachée (trois indices, promesse, Issa),
le choix qui divise (justice, pardon, jugement de la mère), Massamba épargné ou remis, serment,
Chroniques ; deux bots en CI (`chapitre5_justice`, `chapitre5_pardon`, équipe au niveau 20 : le déroulé ; l équilibrage reste à la simulation). Rêve partagé jouable vers
le chapitre 6 : un carton pour l'instant, à reprendre avec le fil du chapitre 6. Détail et [D] :
`docs/tech/chapitre5.md`.

**Chapitre 8 « la Forêt des Racines » (ce fil, en cours).** Dossier 08 (Sika, validé). Lots 1 à 3
fusionnés (PR 80, 81, 83) : dix lieux en volumes neutres, Pénombre sous la canopée, province de
Mâ Ekobo, seize combats, Yandé, Étreinte, Bakary « Tenir ». Lot 4 (PR en cours) : **le chapitre se
joue de bout en bout** (à la suite du chapitre 7 : SE REPOSER au foyer de Sombé), douze étapes,
choix Bois sacré ou Paix des armes, quatre quêtes, la source, le secret du roi, la promesse de
Bakary, Chroniques ; bots `chapitre8_bois` et `chapitre8_paix` en CI. Montée de niveau réelle
vérifiée pour les chapitres 5 et 8 (`test_chapter_levels`). Détail et [D] : `docs/tech/chapitre8.md`.

**Chapitre 9 « le Grand Fleuve » (ce fil, en cours).** Dossier 09 (Kamé, validé le 10 décembre).
Lots 1 et 2 (PR 84) : onze lieux en volumes neutres, bestiaire du fleuve, 22 combats calibrés
(Kamé 25 → 34), combat « Fuir », Modou, chaîne à deux treuils, fumée, Remous, Eau. Lot 3 (PR en
cours) : le chapitre se joue de bout en bout (`--depart=chapitre9`) : douze étapes, trahison
écrite, choix Briser la chaîne ou Racheter le passage, province du Fleuve (Pêcheurs, Sauniers),
Yao et Ekwalla, les Vannes, quatre quêtes, secret du roi, Chroniques ; deux bots en CI. Reste : le
raccord depuis la fin du chapitre 8. Le forgeron pendu du chapitre 7 s'appelle Mbeng.
Détail et [D] : `docs/tech/chapitre9.md`.

**Quêtes d'habitants des chapitres 3, 4 et 6 (ce fil).** Trois quêtes facultatives aux chapitres 3
et 4 [D] (PR 108, fusionnée), quatre au chapitre 6 (dossier 06, 7.2 : grenier brûlé, pirogue du
passeur, remèdes de Mama Ékané, cache-cache) avec leurs actes d'Allégeance, sans toucher à
l'histoire. Textes et récompenses à relire avec Kevin ; reportés : la technique de Soin améliorée
et le raccourci des chenaux promis par le dossier. Le chapitre 7 en a déjà trois. Détail :
`docs/tech/chapitre3.md`, `chapitre4.md`, `chapitre6.md`.

**Combats et coins facultatifs des chapitres 3, 5 et 11 (ce fil).** [D] Six groupes visibles
gardent un coin (source cachée et belvédère du Chemin des pèlerins ; abri du berger au col, champ
de la lance aux falaises ; grenier à sel de la rive est, abri de la rive ouest), trois coins neufs
(source cachée, pointe de la lance, banc de sable du gué). Bots des trois chapitres les livrent.
Détail : `docs/tech/chapitre3.md`, `chapitre5.md`, `chapitre11.md`.

**Chapitre 10 « les Hautes Terres » (fusionné).** Dossier 10 (Sika, validé le 10 décembre).
Lots 1 et 2 fusionnés (PR 89) : dix lieux en volumes neutres, Tamo, combats calibrés (Sika 29 → 38),
meute, rafale, Piqué du Grand Aigle, Lien vital, Feu de berger. Lot 3 (fusionné, PR 92) : chapitre
jouable de bout en bout depuis la fin du chapitre 9 (`--depart=chapitre10`), seconde trahison
(Mvondo), choix Hospitalité / Renvoi, province `hautes_terres`, cinq quêtes, fragment, combats de
jour ou de nuit, deux bots en CI. Reportés : récompenses des feux éteints et des manteaux de laine.
Détail et [D] : `docs/tech/chapitre10.md`.

**Chapitre 7 « les Collines de fer » (ce fil, en cours).** Dossier 07 (validé). Lots 1 et 2
fusionnés (PR 73, 75) : huit lieux, vingt combats, Abena, le Colosse de fer. Lot 3a (PR 77,
fusionné) : le chapitre se joue de bout en bout (`--depart=chapitre7`, bot en CI, voie de la Lame
fêlée) : douze étapes, choix de la forge commune, province des Collines (Forgerons, Mineurs),
la dette et son registre, serment devant le gibet. Lot 3b (PR 79,
fusionné) : trois quêtes d'habitants, forgeron pendu, secret du roi (Garde lointaine), rang de
forge, Chroniques, bot du Fourneau éteint. Nafi dans l'équipe, entrée au niveau 20 (fin du
chapitre 5), vingt combats rééquilibrés, raccord depuis la fin du chapitre 6 (PR 85). Reste : le décor (Fourneau
allumé ou éteint, gibet décroché) avec la DA. Détail et [D] : `docs/tech/chapitre7.md`.

**Chapitre 11 « le piège et les retrouvailles » (fusionné, PR 87).** Trois lieux en volumes
neutres autour du Gué des Deux Rives, six combats calibrés (dont le combat des jumeaux en deux
moitiés et Kouassi qui se retire), Sika devient Alma (`alma.nommee`), équipe commune menée par Kamé,
Lance d'orage et Braise de vie, huit étapes jusqu'à « Partie III. La guerre. », bot du chapitre en
CI. Reste : le raccord sur `chapitre10.fini` et Tamo quand le chapitre 10 sera fusionné. Détail et
[D] : `docs/tech/chapitre11.md`.

**Chapitre 12 « rallier » (ce fil, en cours).** Lots 1 à 4a fusionnés (PR 90, 91, 93, 94) : le
camp de l'Aube et ses bannières, la carte qui fait voyager, Aya (liée 7), Awa, Mariam (liées 3 et
5 ; ratée au bout de 3 voyages ailleurs, délai choisi par Kevin le 11 décembre), Bakary, la fin,
les quatre quêtes communes (liées 4, 6, 8, 9). Lot 4b (PR 98) : secondes chances des provinces
qui ont refusé, peurs cachées non réglées (unité renforcée), Koffi et Yao (+40 possible avant leur
choix du chapitre 13), quête et technique de fin des huit compagnons (Tamo compris), Hautes Terres (seconde trahison déjouable). **Contenu [D] provisoire**
à reprendre ; montants de Koffi et Yao à valider. Deux bots en CI. Raccord 10→11 fait (PR 106).
Détail : `docs/tech/chapitre12.md`.


**Chapitre 14 « le siège », conseil, plaine, brèche (en cours).** Dossier 11, sections 6.1 à
6.3 ; le palais, le duel et les épilogues sont la seconde moitié (`docs/tech/chapitre14_palais.md`).
Lot 1 (fusionné, PR 96) : force de l'armée, fin et être cher, bataille des trois couloirs. Lots 2
et 3 (PR en cours) : trois lieux en volumes neutres, bestiaire du siège calibré, écrans du conseil
et de la bataille, front divisé, cinq scènes du camp à la grande cour (`ch14.siege=fini`), quatre
départs directs, bot des trois fins en CI. **Contenu [D] provisoire** (textes, lieux, chiffres) à
peaufiner. Détail : `docs/tech/chapitre14.md`.

**Chapitre 13 « la chambre scellée » (ce fil, écrit en entier).** Lot 1 (fusionné, PR 97) : la
preuve, les jardins et le couloir en discrétion (liées 10, 11). Lots 2 et 3 (PR en cours) : la
chambre scellée (testament, Souffle du roi, liée 14), l'alarme et la garde d'Akissi (liées 12, 13),
le choix des frères selon leur loyauté (+40 / 0, `choix_frere`), le retour de Sékou et
`chapitre13.fini` ; bot en CI de bout en bout. Drapeaux partagés avec les fils 14 et 15 : `docs/tech/chapitre13.md`.

**Chapitre 14, seconde moitié « le palais, le duel, les fins » (ce fil, en cours).** Décision de
Kevin du 11 décembre : 14 chapitres, pas de 15. Lot 1 livré (#99) : antichambre, duel contre
Essomba en trois combats, Les Deux Moitiés, équipe de la partie au combat. Lot 2 livré (#104) :
tout le récit du palais à l'épilogue, l'exil perdu au tour 30 [D], trois bots en CI qui finissent
le jeu. Lot 3 : Yao, Koffi et Sékou au couronnement selon le chapitre 13, Chroniques
du chapitre 14. Suite : Bakary au duel (attend son profil de compagnon). Détail et [D] : `docs/tech/chapitre14_palais.md`.

**Écran titre et menus hors combat, lot 1 (fusionné, PR 23).** Le jeu s'ouvre sur un
écran titre devant la vraie salle du trône (CONTINUER avec le lieu et le temps, NOUVELLE PARTIE en
deux touchers sur une partie existante, RÉGLAGES). En jeu, le bouton du menu (haut droite) fige et
floute le monde et ouvre le menu du royaume « Sceau solaire » de la bible : plaque de Kamé
(portrait tiré de `DA_KAME`), six médaillons (Serments, Carte, Chroniques éteints avec leur
raison), bandeau d'or avec l'objectif du récit et l'état de la sauvegarde ; le médaillon touché
tourne en grandissant jusqu'au centre. Réglages appliqués tout de suite : niveau graphique, quatre
volumes (bus audio), texte, vibrations, mouvements réduits, gaucher, retour au titre. Bot des menus
en CI (`tools/bot.sh menus`, vrais touchers). Détail : `docs/tech/menus.md`.

**Sauvegarde v2 (fusionnée, PR 25).** La partie garde l'équipe (quatre actifs au plus,
Kamé toujours actif, réserve), les réglages de chaque compagnon (PV, arme, posture,
imprégnation), le sac (dix par objet au plus) et les Cauris ([PartyState], `core/party/`). Une
partie v1 est migrée avec l'équipe de départ (`data/partie/depart.json`) ; témoin
`tests/fixtures/save/v2.json`. Les compteurs du menu du royaume en viennent. **À valider seule
par Kevin sur téléphone** : installer l'APK par-dessus une partie v1, la retrouver intacte.

**Écrans Équipe et Sac (fusionnés, PR 31).** Équipe : quatre places en combat et la
réserve, cartes à portrait en médaillon (Kamé, Alma tirée de `PERSO_01_JUMEAUX`), vie, Énergie,
arme et posture ou voies ; toucher un compagnon puis un autre les échange, une place libre
l'accueille, Kamé reste en combat ; la fiche s'ouvre à droite. Sac : onglets Soins, Combat,
Histoire, Trésors, liste et fiche ; les soins s'utilisent sur un compagnon, un objet se jette en
deux touchers ; les objets de l'histoire viennent des drapeaux `objet.<id>` du récit (la
Demi-clé au prologue 7) et ne se jettent pas. Chaque changement est sauvegardé. Le bot des menus
les traverse.

**Menus habillés « palais » (fusionné, PR 34).** DA d'interface validée par Kevin le
9 décembre (maquette 3, anneau turquoise et grand cadre gravé de la 1), avec les pièces peintes du
fil du combat (`assets/ui/palais/`, `UiStyle`, `UiPalace`) : grand cadre d'écran sur le titre et
le menu, longs boutons à médaillon et icône gravée sur l'écran titre, médaillons peints (anneau
turquoise à la sélection), portrait de Kamé dans le médaillon allumé, plaques de bronze et de verre
sombre pour les écrans, bandeau de l'objectif, rails sous les titres, curseurs à socle de bronze,
fiches d'équipe. Aide : `PalaceDraw` (`game/ui/menu/palace_draw.gd`).

**Écran titre enrichi (PR en cours).** Choix de Kevin du 10 décembre parmi 6 images cibles Kling
(`docs/design/reference/titre_kling/`, branche `claude/titre-kling-cibles`) : blason lion et
soleil peint au-dessus du titre (piste 1b), Kamé et Alma de dos devant le trône vide (piste 2),
rayon de lune froid sur le trône et braises (piste 3). `TitleSet` (`game/ui/title/title_set.gd`),
données `data/ui/titre.json` (« embleme », « scene »).
**Banques d'objets libres (11 décembre).** Pour économiser les crédits Higgsfield : étude de Quaternius, Poly Haven, Kenney, ambientCG et Sketchfab (`docs/droits/banques_libres.md`, sélection par région). Seul le *Stylized Nature MegaKit* de Quaternius (CC0) tient la DA ; outil `tools/assets/nature_quaternius.py`, modèles dans `assets/decor/nature/`. Lot 1 : trois arbres morts pour les Collines de fer et la lisière brûlée. Lot 2 : la bordure du tracé de 22 lieux sème l'herbe sèche (savanes [D] pas 2,6 ; Collines de fer pas 3,2 ; Hautes Terres pas 3,4), un buisson (savanes, vallée) et, en Forêt des Racines, la fougère du kit (288 triangles au lieu de 8 600) avec une plante à grandes feuilles [D] pas 8 ; tout est « dense », donc masqué au niveau bas. Lot 3 : champignon de sous-bois en Forêt des Racines [D] pas 6 ; les rochers du kit, essayés, faisaient plastique à côté du sol peint : les rochers du code restent. L'acacia du kit se lit comme un feuillu d'Europe : il reste une pièce unique. **À valider sur le S24** avec le prochain lot de rendu.

**Image → 3D sans crédit (`tools/image3d/`, essai du 11 décembre).** Hunyuan3D-2mini sur le Mac
(forme) + couleur projetée de l'image : bon pour un objet à symétrie de rotation vu de face (jarre
de Kossa), nettement sous Higgsfield sur un objet dissymétrique. **Licence Hunyuan hors UE,
Royaume-Uni et Corée : rouge pour la version vendue** (registre), volumes provisoires seulement.
Kevin (11 décembre) : on continue avec Hunyuan dans un premier temps. Piste de qualité aux droits
verts : TRELLIS (MIT) avec texture sur un GPU gratuit Kaggle (~30 h/semaine). **Essai réussi le
11 décembre** : enclume et jarre au niveau de Higgsfield, environ 1 min 30 par objet après
25 min d'installation (`tools/image3d/kaggle/lancer.sh <dossier d'images>`, compte Kaggle de Kevin).

## Prochaine étape

1. **Cible minimale : Galaxy S21** (Kevin, 11 décembre) : fait et mesuré sur son S21 Ultra
   (Snapdragon 888). Moyen à **30 images/s** (décision de Kevin), rendu à **0,75**, le reste
   gardé (MSAA 2×, ombres des torches) : 30 images/s tenues 10 min dans la salle du trône. La
   carte graphique limite, la résolution est le seul vrai levier (`docs/tech/budget-s21.md`).
2. Kevin valide sur le S24, en une session : Kamé (marche lente, marche, course, virages, pieds
   qui ne glissent pas) et la salle du lot 2 (lisible, bien placée, fluide).
3. Kevin valide le combat (lots 1 et 2) sur le S24 avec `--depart=salle_du_trone_combat`.
   Combat imperdable et moments écrits prêts pour le prologue (`docs/tech/combat.md`).
4. Prologue : Kevin joue le prologue sur téléphone (`--depart=prologue`) et valide la
   mécanique (rythme des scènes, couloir, forêt) dans les six lieux peints.
5. Sauvegarde : Kevin valide seule la sauvegarde v7 (Maîtrise), puis la v5 sur téléphone (récolte et rangs compris) (APK installé par-dessus une
   partie existante, qui revient intacte, équipe, sac et niveaux compris), puis l'écran titre, le menu, les Réglages, l'Équipe et le Sac habillés en palais,
   ensemble sur le S24.
   Le combat lira l'équipe et le sac de la partie (fil du combat).
6. Passe de perf faite et mesurée sur le S24 (10 décembre) : 60 images/s stables au niveau haut
   (p95 16,7 ms, 394 000 triangles, avant 23,4 ms et 916 000) et moyen (16,7 ms, 215 000) ;
   voile de 6 à 7 s, plus aucune compilation de shader en jeu. Reste le S21 (moyen), cible
   minimale. Kevin teste sur le S24 : Kamé, la salle,
   la caméra qui s'incline, les rayons de lune.

## Valeurs par défaut [D] du climat, lot 1

Tous les chiffres de `data/climat/` (lumières, guet, vitesses, états, rendu) ; tour de table =
nombre de combattants au début ; feu à 8 m ; Ralenti des pulsations : 1 tour. Lot 2 : brouillard
des régions × 0,5, nappes à 9 m au moins, particules ×1 / ×0,6 / ×0,3, éclairs à 25 % avec
« mouvements réduits », ambiance jamais sous une luminance de 0,2, banc d'essai de 60 × 60 m.
Lot 3 : zones du banc (taille, place, couleur), gardes du banc à 6 m de portée. Lot 5 : un moment
sauvegardé vaut partout jusqu'à ce que l'histoire le change ; le chapitre est celui en cours si la région le décrit, sinon celui du lieu (chapitre 2).

## Questions ouvertes pour Kevin

- **Routes** : valider sur le S24, avec le chapitre 1 (Sentier et Forêt des brumes) et la forêt du
  prologue, que les virages, montées, détours et hautes herbes se lisent et se jouent au pouce ;
  trouvailles [D] (`docs/tech/traces.md`).
- **Foyer et forge** : recettes, coûts de forge et bonus [D] à juger ; faut-il des modèles 3D
  pour les points de récolte (Higgsfield, prix à annoncer) ou le scintillement suffit-il ?

- **Chapitre 1** : répliques [D] et texte de l'inscription de Ndoumbé jeune à relire, avec les textes [D] des Chroniques.
- **Chapitre 2** : répliques [D], compositions des combats de la Passe, pièges, rôle d'Éla et Boué, texte du serment : à relire et juger (`docs/tech/chapitre2.md`).
- **Chapitre 3** : répliques hors dossier 02 [D] (gestes entre parenthèses), 9 combats au lieu d'une douzaine, titre « L'enfant de la Source », Owona sans modèle propre : à relire et juger.

- **Musique et sons** : à écouter et juger (rien n'a été écouté par une oreille humaine).
- **ElevenLabs** : la musique doit être générée sur une formule payante (Starter ou plus).
- **Habillage « palais » du combat** : à juger sur téléphone (maquette 3 validée le 10 décembre).

## Valeurs par défaut [D] du jalon A

Réglages des trois niveaux et du budget (`data/graphics/`, `data/perf/`) ; vitesses de marche
2,0 m/s et de course 4,8 m/s, course quand le joystick est poussé au bout (`data/player/motor.json`) ;
caméra à 6,5 m, inclinée de 28°, champ de 55° ; Android inconnu → niveau moyen ; un seul
emplacement de sauvegarde ; APK sans plafond (Kevin, 10 décembre) ; package `dev.kevin.tronevacant`.

## Valeurs par défaut [D] du lot « Kamé animé »

Vitesses = vitesses naturelles des animations : marche 1,2 m/s, course 3,73 m/s (foulées mesurées
par `tools/assets/mesurer_foulees.gd`) ; seuils de mélange de la démo ; inclinaison 12° au plus ;
caméra à 6 m, 28°, champ 42°, visée à 1 m ; lumière de personnage 0,6 ; capsule 1,35 × 0,25 m.
Pieds droits : ouverture de la pointe 6° au plus, correction 40° au plus, pied tendu à 45° au
moins entre tibia et pied (section `pieds` de `locomotion.json`). Compagnons : deux au plus, 1,4 m
d'écart, rattrapage 4,4 m/s, place gardée à 1,3 m, retour sans marcher au-delà de 9 m. Poids :
0,5° par m/s², 7° au plus. Gestes : durées 0,75 à 1,6 s (clips Mixamo étirés), arcs 0 à 0,55 m ; arrêt joué dès 70 % de la course, demi-tour au-delà de 150°,
rayon d'offre 1,1 m ; plané 4,5 m/s, 0,8 à 6 s (`data/player/gestes.json`).

## Valeurs par défaut [D] du lot 2

Positions, hauteurs et orientations des objets (trône 3,8 m, lions 1,7 m, braseros 1,5 m,
colonnes 8 m de rayon de collision 0,85 m, sphères 1,7 m, vases 1,1 m) ; colonnes à x = ±5 m ;
estrade de 9 m, marches de 0,7 m ; feu : 28 particules, vacillement de 18 %. Textures : dalles de
1,2 m (tuile de 2,4 m), briques en tuile de 4 m, motif du tapis tous les 1,26 m, marches en marbre
comme le sol, sol brillant (rugosité 0,55), filtrage anisotrope. Bannières de 1,2 × 4,8 m (1,3 × 5,2 m
derrière le trône), centrées à 5,2 m, ondulation de 4 cm ; fenêtres 2,2 × 3,9 m à z = 2,25, lumière 1,6 ;
vitrail 3,4 m à 6,3 m de haut ; tapisserie 3,4 × 4,5 m. Rayons : 8 m, pente 0,75, 36 grains,
volume 0,2 par mètre, tache 1,0. Caméra inclinable de −60° à −10° (départ −28°), glisser vers le
haut = regarder plus haut.

## Valeurs par défaut [D] du récit, lot 1

Bouton contextuel à 1,5 m + rayon de l'objet, regard à ±60° ; plan sur l'épaule à 2,8 m, −10°,
0,9 m à droite, visée à 1,5 m, en 0,6 s ; panneau de 3 lignes ; bannière de 900 px, objectif de
1 300 px ; cartes de choix de 620 px ; au-delà de 3 bannières en file, regroupement « N nouveautés ».

## Valeurs par défaut [D] du prologue, lot 2

Répliques marquées [D] dans les scènes (hors celles du dossier 00), à retravailler avec Kevin ;
tailles des sept lieux en volumes neutres ; couloir : soldat sur 16 m à 1,2 m/s, pause 2 s, vue
5 m à ±30°, deux cachettes ; forêt : deux chasseurs à 1,5 m/s, vue 7 m à ±40°, deux cachettes ;
pris = retour au départ ; fondu de voyage 0,5 s ; la scène 8 sépare les jumeaux aux jardins
(avant la forêt) ; Kamé court prévenir son père après le couloir (scène 6) ; combat des jardins :
Kamé à la lance (le bâton de cour du dossier n'est pas une arme du jeu) et ses trois postures,
Fatou 170 PV, soldats 165 PV, deux baumes, réplique de l'étincelle 1,8 s.

## Valeurs par défaut [D] du prologue, lot 3

Positions, tailles et orientations des objets, des tentures et des zones ; murs de 7 m (cour,
forêt), 4 m (jardins), 2,5 m et falaise de 12 m (portes) ; couleurs du ciel et de la brume de
chaque lieu ; porte de la cour : déclencheur avancé à z = −10,6 (la porte occupe le mur) ;
fromagers teintés 9a7a5e ; textures de surface rendues raccordables (fondu en demi-tuile) ;
bannière safran recadrée sur le tissu ; images non retenues : feuillage de forêt ; textures
3D compressées pour la carte graphique (ETC2/ASTC, contrôle de budget), normales et
rugosité des objets du prologue limitées à 512 px ; lieux garnis (cour, chambre, portes) : 8 objets
ajoutés, positions et tailles, nattes de la cour (tissu propre, tuile de 3 m), petits objets
simplifiés à 15–40 % de leurs triangles.

## Valeurs par défaut [D] du combat, lot 1

Chiffres de `data/battle/*.json` (ceux du dossier des systèmes, plus : soin = puissance × Esprit ÷
(Esprit + 30), Lié = 50 % en plus, IA 45 % de techniques) ; interprétations listées dans
`docs/tech/combat.md` ; arène d'essai (pierre sombre, lune, deux braseros turquoise), camps face à
face sur l'axe x, caméra à 10 m et 4,6 m de haut ; plaques de 250 px, cartes de 440 × 150 px,
actions de 300 × 140 px.

## Valeurs par défaut [D] des personnages

Budgets : héros 22 000 triangles, principal 20 000, soldat 12 000, figurant 6 000 (Meshy simplifié
par gltf-transform) ; textures 2 048 px (héros, principal) ou 1 024 px ; 160 000 triangles de
personnages à l'écran. Tailles : Ndoumbé 1,80 m, Essomba 1,85 m ; Kouassi 1,85, Bakary 1,85, Modou 1,80,
Koffi 1,78, Seydou 1,75, Akissi 1,72, Awa 1,68, Yao 1,65, Mariam 1,15. Chapitre 1 : Sékou 1,80, Tidiane 1,45, berger 1,72, marchand 1,75, loup 0,90 au garrot, léopard 1,10 ; Sékou, Tidiane et le léopard en principal, les autres en soldat ; Mixamo « Breathing Idle », « Standard Walk », « Talking », « Running » ; bêtes : cycles et attaque maison. Grande cour : les six qu'on
y croise en soldat (12 000), Seydou, Akissi et Mariam en principal. Repères Mixamo : placés trop
bas, le rigging échoue (« Unknown error ») ; les remonter d'un cran (Kevin, 10 décembre). Fondu entre
animations 0,2 s. Fatou : environ 40 ans, foulard ocre, tenue indigo délavé, tablier et couteau au
fourreau ; Nalé : robe de fête indigo à soleil levant, diadème de laiton ; garde : tunique
matelassée rouge latérite, écailles de bronze à veine braise, écharpe rouge et noir. Maison de
la Lance (choix laissé à Claude par Kevin, 9 décembre) : rouge latérite, noir de fumée et bronze à
veine braise, emblème un fer de lance de bronze ; ses soldats portent la tenue du garde d'Essomba. Coiffures variées pour les personnages à venir
(Kevin, 10 décembre : afro, locks, nattes…), sans retoucher ceux qui sont faits.

## Valeurs par défaut [D] du combat, lot 2

`data/battle/presentation.json` (arrêt 0,07 s, secousses 0,05 / 0,14, ralentis, caméra, terrain)
et `placements/salle_du_trone.json` (guet 6 m, ±35°, balayage ±40° en 6 s, contact 1,4 m, dos
> 110°, répit 4 s ; terrain centré en z = 4,6 entre braseros et colonnes, caméra à 6,8 m) ;
bouton de vitesse en haut à droite ; bilan de 760 px.
Portraits de la file des tours : disque de 0,62 du côté du médaillon palais (0,86 sur la
piste bible), teinte braise éclaircie (1,25 ; 1,06 ; 1) pour un ennemi, bord assombri de 0,15, initiale sans portrait.

## Valeurs par défaut [D] des menus

Composition de l'écran titre (la bible ne la décrit pas), raisons des entrées Carte et Chroniques
fermées, plaque en marbre du sol de la salle, tailles et durées : liste dans `docs/tech/menus.md`.

## Valeurs par défaut [D] de la sauvegarde v2, d'Équipe et du Sac

- Partie neuve : Kamé seul, lance en Assaut, trois baumes, aucun Cauris ; les compagnons
  rejoindront l'équipe par le récit. « Dix de chaque sorte » = dix d'un même objet. Cauris
  plafonnés à 999 999. Un compagnon sans `pv` a ses PV pleins.
- Sac : seuls les soins s'utilisent hors combat ; Sel de réveil et Remède rangés dans Soins,
  Tonique dans Combat ; textes des objets (`data/partie/objets.json`) provisoires. Jeter : deux
  touchers en 3 s. Équipe : la carte montre l'Énergie maximale (100) ; seule l'arme portée est
  citée, les armes apprises viendront avec la progression.

## Valeurs par défaut [D] de la progression

Courbe 30 × (niveau − 1)² (niveau 3 = 120, 7 = 1 080), niveau 60 au plus ; niveaux visés : prologue 3,
chapitre 1 = 7, chapitre 2 = 12 ; rattrapage ×2 ; la quête ne donne pas encore d'Expérience (pas de
quêtes) ; Expérience des ennemis (éclaireur 25, loup 30, léopard 160…), niveau des rencontres
(`niveau_equipe`) et croissance de Kamé, Alma, Fatou ; éclaireurs (140 PV, Force 26), loup gris
(100 PV, Force 25) et léopard (Force 42, Vitesse 41) renforcés pour un Kamé qui monte (simulation :
88 à 100 % de victoires, dans les cibles). Maîtrise de Sika : six branches de voies (`sika_<voie>` dans
`data/progression/maitrise.json`), ouvertes au Bassin (chapitre 4) quand la voie l'est ; crans 2, 3 et
2 points ; techniques Souffle de la Source, Regard d'ensemble, Faille, Rempart commun, Mur qui rend,
Voile commun, Brume trompeuse, Nœud serré, Chaîne des âmes, Foudre en chaîne, Ciel ouvert (noms et
chiffres à juger par Kevin) ; l'Appel n'a pas de branche (un esprit par province).

## Valeurs par défaut [D] des Chroniques

Tous les textes (récit, visages, phrases d'interface) et les titres des chapitres (« La nuit du
palais », « Les Monts Voilés ») sont à relire avec Kevin. Les frères et sœurs de la fête comptent
comme rencontrés dès la grande cour ; Mère Aya n'y est pas (Kamé ne la rencontre pas). Onglet
« Secrets » (le nom entier ne tient pas), page 1,5 fois plus large que la liste.

## Valeurs par défaut [D] du son

Musique -18 LUFS, jingles -17, bruitages -20 ; OGG q5 / q4 ; fondu 1,2 s ; pas aux phases 0 et
0,5 au-dessus de 0,3 m/s ; feu audible à 9 m ; budget audio 12 Mo (`data/audio/audio.json`).

## Pour plus tard

- **À voir après, une fois le jeu fini** (Kevin, 12 décembre) : Play Store (achat 9,99 € et fin
  de l'essai, clé de release, fiche du Store, confidentialité, crashs et mesures anonymes), voix
  des scènes clés, services Play Games, et trois questions ouvertes. `docs/design/a-voir-apres.md`.

**Chantiers 2D à traiter (demande de Kevin du 14/12)** : fluidité mesurée sur S21/S24 et coupe des effets au niveau bas ; respiration et clignement des personnages à l'arrêt ; sons par lieu (musique, ambiance, feux, pas selon le sol : en 2D la musique du titre reste partout) ; poussière sous les pas, herbe et brume qui s'écartent, éclaboussures dans l'eau, lumière des torches sur les personnages ; météo (vent, feuilles, pluie) ; lumière selon le moment de la journée ; transitions entre lieux et caméras de scène ; compagnons qui suivent Kamé, animaux, aides du prologue, récolte et trouvailles (existent en 3D).

## Reportés (rendu)

- **Région des Hautes Savanes habillée (22/12)** : 17 pièces Blender, version lointaine au-delà de 48 m, plus aucun volume gris ; reste l'entrée des caves, les habitants, le grand oiseau des tours, la mesure sur S24 et S21. Base : 300 × 300 m sans écran noir, bot de bout en bout ; à parcourir sur S24 (`--depart=savanes_region`, `docs/tech/region.md`). Lumière turquoise gardée pour les deux sciences. Kevin aime la taille (22/12). Ajoutés ensuite : course de Kamé, caméra vers le ciel, dos des 18 personnages repeints (`tools/assets/dos_peint.py`). Ahou : textures retouchées aussi dans le `.glb` (sinon perdues).
- **Kélenga futuriste (22/12)** : pièces du vent modelées dans Blender (`KitWind`), 814 000 triangles au niveau haut, 584 000 au moyen ; à valider sur S24. Cartes de lumière à recuire (ombres au sol des anciennes cases). Suite : https://claude.ai/artifact/6XwRdcpKmE4DMnnQ8iz5KJ (nouvelle direction, vision mise à jour, relecture du récit faite ; reste à décider : couleur de la lumière des habitants). Prochaine étape : la région des Hautes Savanes en volumes gris.
- **Kélenga** : Assiatou, Tiémoko, l'enfant, Kadi, la femme du puits et Lamine n'ont pas de modèle 3D (capsules bleues) ; à traiter à l'étape 4 de la vitrine.
- **Kélenga validé sur S24 le 22/12** (60 images/s au niveau haut, héros immobile). Corrigé ensuite : compagnons hors du regard de la caméra, ombres du soleil sans dents de scie (tous les lieux en plein air), tas de bois.
- **QA Mac du 20/12 (main 8d52f96d)** : import, tests `-f 2d` (11 026 assertions) et bot du prologue verts ; 16,7 à 18 ms par image, gels seulement aux chargements de lieu (80 à 86 ms) et à l'écran de voyage (416 ms au pire) ; GPU non mesuré (S24 branché : `tools/mesure_2d.sh <série>`). **À juger sur S24** : (1) le mot flottant « Protégé » en combat est voulu (`BattleEventView`, événement `effet`, ancré sur la tête), seule sa taille « grand » au début du saut est à voir sur téléphone ; (2) le nom du lieu centré pendant un dialogue (`PlaceTitle.set_centered`) n'a plus de voile, seulement le contour : à relire sur fond chargé, la ligne de contexte surtout ; (3) les menus se capturent avec `tools/capture/capture_menus.gd` (pas avec `capture_2d.gd`). Les bots plantaient sans `timeout` sur Mac : corrigé (PR 383, `gtimeout`).

- Combat actif : un mot qui flotte (« Trop tôt ») peut passer un instant sur la plaque du
  garde quand la caméra suit l'attaquant ; l'arène d'entraînement est un sol nu sur fond de nuit.

- Kamé et Alma adultes : quelques taches noires dans la texture Meshy (dos de la tunique de
  Kamé, robe d'Alma) ; un point sombre au front des deux. Le départ du chapitre 4 est noyé dans
  une brume blanche (déjà ainsi avec Sika enfant).

- Lot B2 : le bassin sacré garde des ombres en taches sur son rebord ; quelques taches blanches au
  dos de l'étagère de remèdes (tournée vers le mur) ; la passerelle de bambou des rizières de
  Kossa est un décor (on ne marche pas dessus).

- Chapitre 2 : la roche des Crêtes reste très claire (texture pâle, la teinte n'agit pas sur la
  roche du terrain) ; les fanions pendent d'un mât invisible près des poteaux du pont.

- Réglages : les commandes de droite (segments, curseurs) débordent du cadre, en français comme en
  anglais (déjà là avant la traduction).

- Chapitre 4 : la pierre sans nom des Portes est un petit rocher du kit, bleu sombre le soir ;
  la brume du matin noie le milieu du Chemin des pèlerins pendant le siège ; Sika à 19 ans, Ewané
  et les gens de Kossa en volumes (lot peint).

- Chapitre 1 : la brume froide du matin blanchit la cour d'armes vue de haut ; les grandes
  stèles du Cercle restent sombres à contre-jour ; nuit des Monts éclaircie [D] (lune 0,45,
  ambiance #3A4664, brouillard 0,025 ; brouillard du matin 0,015). Sékou, Tidiane, berger, marchand et
  bêtes en volumes (fil des personnages) ; dans l'arène, le nom d'un ennemi à droite passe sous
  les boutons d'action (« Léopard des brum… »).

- Prologue : Mariam se tient à côté de Bakary, pas sur ses épaules ;
  feuillages des manguiers et des fromagers à facettes (Meshy), murs d'enceinte plats (forêt peinte
  sur un mur, falaise des portes en un bloc) ; plafond des appartements et du couloir dans la
  texture des murs ; Nalé blessée se tient debout ; Kamé ne s'accroupit pas dans
  une cachette ; à la scène 9 on joue encore le modèle de Kamé (Alma viendra du fil des
  personnages) ; les gestes des scènes (le sourire du roi, le murmure de Ngono, l'ombre
  d'Essomba) sont dits entre parenthèses en attendant la mise en scène.

- Combat : en course, la robe d'Alma s'étire avec les cuisses ; les médaillons de la file montrent les
  portraits (Kamé, Alma, les quatre ennemis Kling) ; Fatou garde son initiale en attendant le sien.

- La tenue du modèle 3D (tunique bleue) ne suit pas encore `DA_KAME` (prince en violet et or,
  brassards, demi-clé) : modèle de démo à refaire avant le jeu (registre des droits).

- Le trône doré paraît vert sous les braseros turquoise (volumes neutres, sans importance avant la phase 2).
- Salle éclaircie le 9 décembre après le premier essai sur S24 (ambiance [D] : 51626e × 1,5, exposition 1,3, torches 6,0 sur 13 m) ; le vrai éclairage viendra avec la salle modelée.


### QA campagne, suite du 24 décembre — Grenier et Lacs

Sur `codex/kelenga-arrivee-tribut`, sans fusion : les personnages des deux combats du Grand Grenier bénéficient d’un remplissage local de 1,8, sans changer l’ambiance de la salle ni les autres arènes (**5e8c41dc**). Deux comparaisons natives avant/après relues dans `docs/qa/captures/campagne-2026-12-24/`. Lot lié : 21 tests / 420 assertions. Test exact de caméra d’arrivée : 1 test / 10 assertions ; correctif typé **1b0030ad** poussé, CI générale `51660603527` attendue. La CI précédente avait 2 965/2 966 réussites, son dernier rouge concerne ce plan ; les trois rouges initiaux sont résolus. Une suite GUT locale complète tourne sur la version incluant le Grenier.

Survol du film des Lacs terminé (3 613 s, treize images) ; cadrages de dialogue et gestes à inspecter plus finement avant correction. Les films suivants restent en production distante. La traversée fonctionnelle du jeu est vérifiée séparément ; **la revue artistique et l’objectif 18/20 restent ouverts**. Détails et limites : `docs/tech/qa-campagne-3d.md`. Aucun son jugé, aucun test téléphone.


**Suite Lacs (24/12)** : `cf1dabc8` actualise les compagnons 3D au recrutement/départ sans attendre un changement de carte ; `fe39ad5a` filme Coumba de près à la pirogue ; `b3da9829` retire le double narratif d’Owona pour les combats Brume et Jour. Défauts reproduits dans une copie QA avant correction, puis 11 tests / 38 assertions et 1 test / 6 assertions réussis. Comparaison native de Coumba relue et versionnée. Rejeux intégraux chapitre 5 + Lacs Brume + Lacs Jour réussis, aucun problème de progression ou erreur de script. Les gestes de coque et d’étreinte encore décrits restent ouverts. La suite GUT complète et la CI générale attendent encore leur résultat ; six raccords entre profils de combat et modèles existants sont en cours de vérification.


**Raccords communs (24/12)** : `54b2534f` relie six profils à leurs modèles déjà livrés (Néné, Ekwalla, Pa Eboa, Tamo, Yandé et l’éclaireuse), puis explicite onze identités de profils pour éviter les doubles pendant entraînements, duel des jumeaux et siège. Défauts reproduits, 22 tests / 1 870 assertions réussis. Ancienne hypothèse « Yandé sans modèle » actualisée par `3ab1b48f` ; 5 tests / 23 assertions. Banc natif des six corps et prises des vrais combats de Yandé et des jumeaux relus, preuves dans le dossier QA. Les attaques des six corps et le reste des chapitres ne sont pas déclarés validés par ces captures. Film local du combat entier de Yandé à vitesse 1 / 24 images/s en cours. Les films de campagne 7/8/10/11 et le nouveau chapitre 9 restent en production distante ; leurs succès ne sont pas anticipés.


**Suite campagne (24/12, duels et films)** : dagues de Yandé (`fd9b83e4`) et cadrage anticipé des attaques ennemies au sol (`39325383`) poussés. Duel complet natif de 103,5 s relu au contact, résultat identique avant/après. Régression élargie 27 tests / 1 105 assertions, puis contrôle de l’angle final 4 tests / 83 assertions, réussis (comptes recouvrants). CI générale `51660603527` réussie sur une source antérieure ; nouvelle CI `51667500973` en attente. La suite locale longue s’est arrêtée à sa limite de temps, elle n’est pas verte. Films locaux complets chapitres 7 et 8 terminés et bots réussis, source figée `2b91211e` ; revue artistique en cours. Mine profonde encore provisoire, gestes du serment encore textuels : chantier ouvert, aucun 18/20 annoncé.


**Deuxième passe campagne (24/12)** : `e3d1de55` corrige le chargement régional dans l’éditeur, `b506ac13` remplace les abris génériques de la mine par les pièces des Collines et recuit sa lumière, `8ce01d7d` donne un corps et des plans rapprochés à Yandé lors de la rencontre et après Bakary. Prises natives avant/après relues ; 30 tests / 24 941 assertions réussis et chapitre 7 fonctionnel complet réussi, sauvegarde relue. Cuisson avec avertissements Metal, prises avec avertissements de ressources : limites conservées dans le journal QA. La CI récente signale deux anciens bots à leur limite de temps (9 et 11), diagnostic en cours, aucun succès global anticipé. Films locaux 9–14 en production sur code figé `39325383`.


**Délais QA (24/12)** : anciens chapitres 9 et 11 rejoués avec succès, 1528,37/808,87 s simulées ; seules leurs marges passent à 1800/1000 s, aucune attente retirée. Le film régional 9 coupait à 6000 s : contrôle temporisé réussi jusqu’à 6066 s avec limite explicite 6600. Le rapport d’un film interrompu indique désormais correctement `terminee=false`. 10 tests / 44 assertions GUT et 3 tests Python réussis. Le film natif incomplet reste invalide ; nouveau rendu et CI complète à suivre.


**Colosse et suite (24/12)** : `11550ed1` dégage Bilé en 3D et rend les matières du boss plus lisibles ; `999ec308` conserve la caméra de défense pendant le retrait. 30 tests / 541 assertions sur placement et lumière, puis 28 / 1110 sur les caméras, réussis (recouvrements). Combat construit complet filmé et prise précise du retrait relus, preuves versionnées. Rejeux fonctionnels chapitres 7 et 8 réussis. GUT de la CI `51667500973` réussi sur source antérieure ; les deux anciens délais restent ses seuls échecs connus. Nouvelle CI et nouveau film chapitre 9 lancés. Film 10 terminé et survolé ; locuteur Tamo et végétation masquant une parade à reprendre. Objectif artistique 18/20 toujours ouvert.


**Suite QA, compagnons et fort (24/12)** : `e8785e00` rend Tamo et les autres alliés actifs parlants visibles même au-delà des deux suiveurs habituels, stabilise leurs positions pendant les répliques et dégage la caméra des têtes voisines. Échange natif relu, 38 tests / 189 assertions réussis. `1b50820c` déplace la maison dont le toit masquait les attaques du fort : 12 cadrages contrôlés, 14 intrusions géométriques avant / zéro après ; comparaison native versionnée. Deux choix du chapitre 10 rejoués avec succès après le déplacement, avant le dernier raffinement des têtes. Nouveau film 9 complet et contrôlé (6066,5 s) ; films régionaux 10–14 disponibles, survol du 11 terminé. La revue continue sur les locuteurs absents et les décors coupant les contacts. Tous les bots de la CI `51672658547` passent, GUT encore attendu. Détails et limites dans `docs/tech/qa-campagne-3d.md` ; 18/20 non revendiqué.


**Suite Grand Fleuve (24/12)** : `a33516d1` rend l’aveu d’Étondè et les arguments du choix visibles sur leurs vrais interlocuteurs, puis donne un corps au pêcheur lors de l’assaut. Comparaison native relue, 56 tests / 865 assertions réussis ; deux variantes fonctionnelles réussies pendant la mise au point, rejeu final en cours. Le survol du chapitre 12 confirme des locuteurs encore absents et la chambre d’Aya trop noire ; suite sur les alliés en réserve et les poses du messager. Première fin Prix fort filmée et contrôlée sur `64ddcec8`, revue à faire. Objectif artistique 18/20 toujours ouvert.


**Alliés en réserve (24/12)** : `ae1d802a` permet aux alliés recrutés en réserve de parler avec leur propre corps, sans changer l’équipe de combat ; `9174250d` garde Awa au premier plan sur les toits. Prises Nafi/Coumba et Awa relues, 14 tests / 67 assertions réussis, preuves versionnées. Deux variantes du Grand Fleuve réussies avec le placement final (100,06 / 49,48 s). Trois fins rendues, revue artistique encore à faire. Prochain défaut prioritaire : combattants et caméras dans les murs du couloir au chapitre 13.


**Suite chapitres 12–14 (24/12)** : `a4057234` donne au messager son propre plan ; `f2dc0f7c` place le combat dans l’axe du couloir pour éviter les murs et la tête du compagnon dans les plans d’Awa ; `fd344e96` remplace le marqueur de nom brut de la notification de jonction par le compagnon choisi, en FR et EN. Lot final : 49 tests / 483 assertions réussis ; combat natif de couloir construit de 438,583 s relu par fenêtres, 38 tours et victoire. La lumière orange, la densité des motifs et la chorégraphie serrée restent à améliorer. CI `51672658547` entièrement verte sur `999ec308`, antérieur à ces lots. Trois fins filmées et contrôlées ; revue artistique en cours. Aucun 18/20 revendiqué, aucun son évalué.


**Suite du 25/12 — camp, siège et Mariam** : retrouvailles du camp dégagées des bannières en 2D (`21b75e48`), charrettes retirées des cadrages du grenier et du siège (`407cd2b4`, `d893357f`), Mariam présente au fleuve et son visage dégagé du bras de Kamé (`4a587e90`). Régression finale Mariam/dialogues/cartes : 46 tests / 2 334 assertions réussis. Rejeux complets 11, 12, 14 en 3D et 13/14 en 2D réussis, versions et durées dans le journal QA. CI `51687059293` sur source antérieure : bots et films techniques verts, GUT encore en cours. Revue des épilogues et gestes essentiels à poursuivre ; âge de Mariam à confirmer, modèle inchangé. Aucun 18/20 revendiqué.


**Palais et CI, suite du 25/12** : CI `51687059293` entièrement verte sur `5ac3a57d`, 3 005 tests / 248 012 assertions ; avertissements mémoire conservés dans le journal. Corps d’Essomba entre les phases et d’Akissi dans l’Exil (`5b4b657f`), émotions des épilogues (`123e3acb`), chute et derniers mots du roi au sol (`e051bdee`) ensuite ajoutés. Dernière régression : 51 tests / 2 593 assertions réussis, prises natives et limites versionnées. Les trois nouveaux films complets `5b4b657f` sont prêts ; ils précèdent les deux derniers lots. Vérification d’Awa rectifiée ensuite : elle est recrutée avant l’infiltration et bien visible dans le film réel ; le banc simplifié omettait son recrutement, aucun acteur ajouté. Kamé agenouillé et gestes de contact restent ouverts ; aucun 18/20 annoncé.


**Adieu de Kamé (25/12)** : `144a56f6` joue l’approche et l’agenouillement du vrai héros auprès d’Essomba. Genou et pied d’appui contrôlés ; lecture, passer, mouvements réduits et reprise retrouvent le même tableau, puis rendent le contrôle. Double regard de la tête supprimé, corps dégagé du socle. 52 tests / 2 671 assertions réussis ; prologue, 1, 5, 12 et trois fins rejoués avec succès. Film complet du Prix fort en production sur code figé. La fermeture des yeux par Akissi et la passe de lumière restent ouvertes ; aucun 18/20 annoncé.


Akissi ferme désormais les yeux d'Essomba (`5b601108`) avec un contact suivi dans le repère de la tête couchée et un appui contrôlé. Sauvegarde des deux tableaux et restitution du contrôle vérifiées : 66 tests / 3 009 assertions, cinq rejeux complets réussis (chapitres 5/12 et trois fins). Film construit 17,458 s relu. Le film complet antérieur de 24 min 54,5 s révèle encore une célébration « VICTOIRE » avant le deuil : raccord en cours de correction. [Preuves et limites](qa/captures/campagne-2026-12-24/akissi-adieu-controle.json). Objectif artistique 18/20 ouvert.


Prologue : choix de main joué en 3D (`0887aff9`), paumes orientées et appuis compatibles avec les collisions ; Passer et mouvements réduits rendent le contrôle. **79 tests / 3 152 assertions** passent ; prologue et chapitre 1 rejoués entièrement. Film complet du prologue en cours, transmission de la clé à traiter ensuite. [Preuves et limites](qa/captures/campagne-2026-12-24/prologue-mains-controle.json). CI générale antérieure `5d9dfccb` réussie : 3 010 tests / 248 128 assertions, avec 54 orphelins signalés. Aucun 18/20 ni validation sonore/téléphone.


### Premier Soin — référence en cours

Contact maintenu sous le texte, récupération avec appui, ancienne clé de reprise conservée, humeurs de Sika et regards de Tano corrigés. 114 tests / 5 599 assertions ; parcours headless chapitre 3 3D et 2D réussis. Revue native V11 jusqu’au choix, pas encore continuité intégrale. Texte de fuite après course et matières restent à corriger ; aucun 18/20 revendiqué. Voir `docs/tech/qa-campagne-3d.md` et le brief artistique des scènes de référence.


### Premier Soin — raccord de fuite

Didascalie non répétée après une fuite entièrement vue ; replis texte conservés. Choix réel cadré sur le visage, sans ancien panneau. Neuf tests / 35 assertions réussis ; sélection étendue en diagnostic, pas de nouveau succès global revendiqué. Parcours continu intermédiaire 4ff161a7 depuis le chapitre 2 réussi et sauvegarde valide ; les deux branches et le raccord final restent à refilmer. Voir le journal QA et les captures premier-soin-reference-fuite/choix.


### Premier Soin — preuve continue refusée

Le chapitre se termine dans les deux choix, mais le rendu continu 6454aa3c montre Ndèye flottant et traversant Sika pendant le soin. Correctif de base de repos neutre sans fondu, régression rouge avant / verte après. Nouveau film continu requis ; ne pas considérer le premier Soin terminé. Diagnostic du test comparatif de récompenses encore en cours.


Validation ciblée actualisée : 124 tests / 5 642 assertions / 19 scripts réussis sans instrumentation. Test comparatif remis sur la véritable équipe de Sika et instantanés indépendants des nœuds libérés. Quatre avertissements suivis ; rendu continu du correctif encore en cours, scène non déclarée aboutie.


Soin, contrôle après correction : 125 tests / 5 648 assertions, parcours headless 3D / 2D réussis. Contact natif désormais au sol (tête 16 cm, bassin 19 cm), mais les deux films ont été interrompus par une saturation du disque. Échec de capture documenté, reprise avec encodage au fil de l’écriture ; continuité finale non encore validée. Les preuves avant refusé / après partiel sont conservées.


Premier Soin, continuité finale cc5fa708 : deux décisions traversées depuis la vraie fin QA du chapitre 2, chapitre 3 terminé, sauvegardes valides, équipe de Kamé préservée, allégeance Ndèye 13 / 10. Films 6 612 / 6 568 images sans audio, sources comparées à Git ; contact au sol et suite relus. Pivot, doigts et matières encore stylisés, aucun 18/20. Antichambre diagnostiquée avant modification : tête sous le tapis et main du fils sans contact.


### Antichambre — premier lot de référence

Corps de Ngono et Ebongué hors du tapis, main offerte puis tenue et retirée, paupières pendant la narration, partenaires de regard explicites. Drapeau final de chute corrigé ; repli de paume pour le rig simplifié d’Essomba, brief artistique précis. Canon, conséquences et anciens points connus préservés. Banc muet V7 jusqu’au retour au contrôle ; 35 tests / 838 assertions ciblés après affichage partiel, 139 / 6 184 étendus avant ce dernier affichage. Corps encore disparus après la scène : prochain correctif, continuité finale non validée.


### Antichambre — corps et retour au contrôle

Les mêmes corps de Ngono et Ebongué restent couchés après la scène et se restaurent depuis les drapeaux existants. Collisions basses calculées sur les os ; aucune capsule debout invisible. Restauration différée après libération des anciennes prises, paupières fermées ; le tableau de lieu ne remplace pas un point de reprise narratif. Conditions 2D inchangées. Banc natif muet V9 : 1 673 images / 69,708 s, ensemble et passages critiques relus ; retour illustré dans `ngono-reference-retour.jpg`. Sélection étendue : **160 tests / 6 352 assertions, 26 scripts**, avant le dernier garde de checkpoint ; **19 tests / 180 assertions ciblés après garde réussis**. Prix fort 3D régional / 2D, couronnement 3D et exil 3D réussis. Parcours continu final sur archive figée encore à produire. Poignard tenu trop haut sous sa réplique, vêtements rigides et peaux restent à corriger ; aucun 18/20.


### Antichambre — revue continue et deuxième passe de réalisation

Archive **dfe6b15c** identique aux fichiers Git : traversée depuis la sauvegarde exacte du siège terminée en **1 324,983 s jouées / 85,73 s réelles**, Prix fort atteint ; enveloppe et GameState relus, Ngono/Ebongué morts et Les Deux Moitiés débloquée. Film muet **2 334 images / 97,25 s**, ensemble, main, paupières et retour relus. Cette revue révèle un plan presque vide pendant le départ d’Akissi : élargissement de la caméra en cours, contrôlé sur les vrais visages à six moments du trajet. Menace d’Ebongué abaissée et avant-bras orienté pour garder la lame verticale devant lui ; six poses comparées. **37 tests / 879 assertions ciblés réussis**. Capture finale V11 et ses deux fenêtres critiques relues : corrections visibles ; nouvelle continuité sur commit corrigé encore requise. Aucune note de 18/20.


### Antichambre — continuité corrigée vérifiée

Archive **02ed6895**, fichiers exécutés comparés à Git sans différence : même départ réel de fin du siège, chapitre 14 terminé, Prix fort atteint en **1 324,983 s jouées / 95,19 s réelles**. Enveloppe et GameState relus, morts et déblocage conservés. Film muet de **2 334 images / 97,25 s** : menace / interposition et départ / raccord corrigés relus ; preuves `ngono-final-*` et manifeste `ngono-reference-continuite-finale.json`. Les corps restent au retour et le conducteur passe la porte. Matières, vêtements, doigts et expressivité fine demeurent sous l’objectif ; aucun 18/20. Le serment des jumeaux est maintenant en cours de travail, non validé.


### Tamo — humeur reconnue par le récit

La validation complète du catalogue a détecté `triste`, introduit dans ma passe de référence mais absent des humeurs autorisées. Les deux réponses utilisent désormais `tristesse` ; textes et conséquences inchangés. Validation du catalogue verte dans **26 tests / 489 assertions** ; réponses natives 340 / 410 relues avec le vrai panneau (`tamo-humeur-*`). Matières encore imparfaites, aucun 18/20.


### Serment des jumeaux — prise de main réelle

Le texte annonçait une main tenue alors que les corps restaient séparés. Rapprochement depuis les positions réelles, contact maintenu sous les deux paroles, doigts parallèles et coudes relâchés, regards réciproques, témoins sobres ; lumière or / turquoise à la jonction des paumes ensuite. Un contact absent masque l’effet, aucune récompense donnée par l’animation. Caméra remise dans la pièce et mains remontées au-dessus du panneau après rejet des premiers bancs. Mots canoniques, déblocage, ordre des conséquences et voyage identiques. Anciennes reprises atteignables, mouvements réduits et passage rapide testés. **181 tests / 6 782 assertions, 28 scripts**, réussis en 89,104 s ; quatre avertissements GUT, pas de régression de script détectée. Banc natif V9 : **371 images / 15,458 s**, muet et minimisé, relu ; deux images de nettoyage QA exclues du film. Finesse des doigts, tissu et filaments restent stylisés. Parcours continu final sur commit figé encore à produire ; aucun 18/20.


Parcours de non-régression après le serment : Prix fort 3D régional **19,97 s**, Prix fort 2D **6,82 s**, couronnement 3D **15,54 s**, exil 3D **15,14 s**, tous réussis. Avertissements de ressources à la sortie immédiate de certains bots à comparer au parcours continu ; aucune erreur de script détectée. Ces parcours utilisent le HEAD 816f5f86 avec modifications du lot ; ils ne remplacent pas la capture continue sur commit figé.


### Serment — raccord vérifié en campagne

Archive **c4262af2** identique aux fichiers Git, même sauvegarde réelle de sortie du siège : chapitre 14 terminé, Prix fort atteint en **1 321,317 s jouées / 73,78 s réelles**. Enveloppe et GameState relus. Équipe, sac, gains et tous les drapeaux finaux **identiques** à la traversée 02ed6895 avant le nouveau serment. Film muet **707 images / 29,458 s** relu depuis le rapprochement jusqu’à la réponse de Kamé face à Essomba dans la salle du trône ; `serment-jumeaux-continuite.json`. La continuité ne reproduit pas les erreurs ObjectDB du bot à sortie immédiate ; sept textures GPU restent signalées à la fermeture. Mains et matières encore stylisées ; aucun 18/20. Prochain chantier : diagnostic natif du couronnement.


### Couronnement — diagnostic et caméra partagée

Banc régional avant modification : **1 249 images / 52,042 s**, ensemble relu. Deux inserts successifs du même corps gardaient le premier objet : la voix hors champ du griot cadre Kamé, puis sa réponse sur la couronne gardait la fête vue de dos. Correction reproduite par **2 tests rouges / 5 assertions**, puis **2 tests verts / 7 assertions** ; nouveau natif 200 comparé et cadrage de couronne rétabli. Un même objet conserve le plan et sa respiration légère. **183 tests / 6 789 assertions, 29 scripts**, réussis en 88,929 s ; quatre avertissements GUT, aucun script ignoré ou en erreur détecté. Les mains sont encore trop tardives / peu lisibles, Sékou ne touche pas l’épaule décrite, lumière orangée et cadre final à reprendre. Aucune nouvelle animation ni aucun 18/20 revendiqués pour ce correctif.


### Couronnement — premiers contacts et lumière

Première main tenue avant la promesse, retrait après la réponse ; Sékou approche à côté de Kamé, pose la paume sur sa vraie épaule animée et la retire avant de repartir. Plan large d’approche pour montrer les appuis, puis contact sous les paroles. Dernière prise visible avant retour aux visages ; couronne relevée. Variante lumineuse limitée au couronnement : climat hors lumière et siège inchangés, générateur accordé au JSON. Anciennes réponses avec tableau de fête restaurées en nouveau contact sans replay ni double couronne ; équipe inchangée. Canon et conséquences comparés : identiques. **32 tests / 581 assertions ciblés**, puis **193 tests / 6 922 assertions étendus après le dernier plan et le ralentissement**, tous réussis (31 scripts, 96,68 s, quatre avertissements GUT connus). Banc V7 muet **1 531 images / 63,792 s** : approche ralentie 33–38 s et contact 38–42 s relus chaque seconde, raccord et prise finale 44–54 s relus. Appuis de Sékou vérifiés pendant le pas ; aucune fluidité humaine déduite de la cadence fixe. Les alertes de ressources venaient de l’arrêt du banc au milieu du générique : terminer le motion après arrêt du film les élimine. **Mariam sur les épaules et le balcon restent à matérialiser**, gestes fins / décor encore à améliorer ; couronnement non déclaré terminé, aucun 18/20.


### Couronnement — raccord continu sur 61c2aed1

Archive core/game/data/tools comparée à Git : aucun écart. Départ debug auteur couronnement, adaptation spatiale seule à la capitale régionale ; il ne s’agit pas d’une vraie sortie du siège. Palais, antichambre, trois combats, retour et couronnement atteints en **1 303,567 s jouées / 89,44 s réelles**. Enveloppe et GameState relus, fin couronnement, choix / gains conservés. Film muet **2 218 images / 92,417 s**, ensemble relu toutes les dix secondes ; capture jusqu’au début du générique, conducteur poursuivi sans passer le générique. Le champ `scene_finie` du banc signifie ici « générique commencé », pas scène terminée ; fin contrôlée séparément. Sept textures, quatre ObjectDB et une ressource signalées à la fermeture : origine encore à isoler. Premier lancement bloqué par service graphique macOS avant image, classé défaut de capture puis relancé. Mariam / balcon encore absents sur cette source, aucun 18/20. Preuves `couronnement-continuite-*`.


### Couronnement — portage de Mariam rejeté, ressource documentée

Prototype réel avec assise liée aux épaules, contacts des mollets et contrôle des genoux séparés : **34 tests / 675 assertions passaient**, mais la jupe traverse le visage / cou de Bakary dans le natif V12. Versions de dos et genoux croisés également rejetées. Prototype retiré des fichiers jouables ; patch de reproduction, trois rejets et demande Blender précise dans `art/animation/mariam_portee/`. Il faut une tenue dédiée correctement déformée en pose assise ; ne pas masquer ce défaut par le cadrage ni réécrire la réplique. Le balcon peut avancer indépendamment.


### Couronnement — balustrade, première étape architecturale

Garde-corps original pierre / bronze / incrustations, présent dès l’ouverture et transféré sans duplication entre les prises. Socle au sol et position derrière le couple testés ; canon / récompenses inchangés. **33 tests / 589 assertions ciblés**, puis **194 tests / 6 930 assertions étendus réussis** (31 scripts, 93,102 s, quatre avertissements GUT connus). Banc V13 muet **1 531 images / 63,792 s**, ensemble relu toutes les dix secondes, natifs ouverture / final examinés : visages et main tenue restent visibles. Ce garde-corps ne suffit pas à un vrai balcon : volume de terrasse et panorama encore à reprendre, Mariam absente, aucun 18/20. Les quatre ObjectDB / une ressource de fermeture sont identifiés comme playback Ogg dans le journal détaillé. V14 arrête explicitement les lecteurs du banc après la capture : ces fuites ne se reproduisent pas ; aucun code audio du jeu ou volume système modifié. Alertes GPU du parcours continu non déclarées résolues. Preuves `couronnement-balustrade-*`.


### Couronnement — raccord du garde-corps vérifié sur b71f7e96

Même parcours continu depuis le profil auteur et adaptation spatiale documentée : **1 303,567 s jouées / 94,47 s réelles**, fin atteinte, sauvegarde / GameState relus. **4 285 fichiers** comparés à Git et balustrade contrôlée par SHA-256. Équipe, sac, gains et tous les drapeaux finaux identiques à la traversée 61c2aed1. Film muet **2 218 images / 92,417 s**, ensemble relu jusqu’au début du générique ; conducteur poursuivi sans le passer. Nettoyage audio du conducteur supprime les quatre ObjectDB / une ressource Ogg ; sept textures GPU restent signalées. Balcon toujours partiel et Mariam absente, aucun 18/20. Preuves `couronnement-balustrade-continuite-*`. Prochaine revue : vraies chutes du siège depuis la sauvegarde QA de fin du chapitre 13, pour distinguer l’état du jeu des erreurs de placement du banc isolé.


### Siège — revue continue : faux vert Kouassi confirmé

Reprise exacte du chapitre 13 `film-ch13-12dc5698`, serment du Grand Fleuve réellement présent, archive e6d8f0e2. Deux extraits natifs muets du même parcours : Étondè **493 images**, jonction **740 images** ; combats joués normalement entre les deux. Tête d’Étondè à **6,07 cm** du sol et d’Abéna à **3,82 cm**, caméra coupe la tête avant la chute ; à corriger. Avertissement **combat Kouassi introuvable** malgré bot vert : collision confirmée de `combat.kouassi` entre chapitres 11 et 14. **Parcours non validé** sur cette source. Deux tests rouges 3D / 2D reproduisent le problème. Nouveau groupe `kouassi_siege`, ancienne ancre du récit conservée par `id` historique ; migration d’une victoire ancienne seulement sur preuve du bestiaire du siège et branche Bakary rallié, sans gain. **23 tests / 1 655 assertions ciblés réussis**, anciennes reprises avant / après boss comprises. Dix RefCounted à zéro référence signalés sur ce banc court avant et après correction, origine à qualifier ; ne pas annoncer une fermeture sans avertissement. **242 tests / 8 833 assertions étendus réussis**, 38 scripts, 124,726 s ; quatre avertissements GUT, quatre dépréciations et quatorze ObjectDB signalés à la sortie, non déclarés résolus. Ancienne issue de victoire et preuve du bon adversaire toutes deux exigées ; fuite / défaite refusées. Validation native après correction à produire sur commit identifié. Trois tests rouges distincts reproduisent les défauts visuels, exclus du présent lot fonctionnel. Preuves `siege-reference/`.


### Sauvegardes — coordonnée native presque nulle

La traversée QA du siège après le correctif Kouassi a réellement joué le boss, puis échoué en relecture : le fichier principal a été quarantainé pour somme de contrôle fausse, la sauvegarde de secours plus ancienne a été relue. Reproduction minimale sur `Vector3(5.0526703135078635e-17, 15, -65.93421173095703)` : JSON modifie un dernier bit lors de sa propre relecture. L’écriture scelle maintenant le contenu effectivement sérialisé et remplace uniquement le champ de contrôle racine, sans réencoder le corps. Algorithme FNV-1a et validation stricte inchangés ; aucune tolérance ajoutée, aucune position arrondie manuellement. Prévalidation avant toute écriture / promotion ; une enveloppe invalide laisse l’ancienne partie intacte. **23 tests / 62 assertions ciblés réussis**, corruption et sauvegarde atomique comprises. Profils QA exclusivement ; aucun fichier personnel lu ou réparé. Le parcours natif reste non validé tant qu’il n’a pas été rejoué sur le commit final.


### QA — un combat introuvable invalide le parcours

Les outils `reference_audit.py` et `check_session.py` rejettent désormais l’avertissement du récit « introuvable dans ce lieu : la scène reprend. », même avec marqueur BOT RÉUSSI et session terminée. Ce garde-fou répond au faux vert du siège e6d8f0e2 ; il ne rend pas les anciennes traversées valides rétroactivement. **18 tests Python exécutés et réussis** (audits référence / campagne et contrôle de session), sans moteur ni fenêtre.


### Siège — corps soutenus, mains tenues et retrait du Prix fort

Étondè et les trois victimes possibles gardent désormais le crâne hors du terrain, y compris pendant le clip de chute. Le plan d’Étondè inclut aussi sa tête debout. Au Prix fort seulement, Kamé et Sika se rapprochent des vraies paumes ; leurs mains restent liées pendant l’appel puis sont reposées avant le relevé et le départ vers le palais. Rejet du premier essai trop voûté : dos redressés, têtes relevées et contrechamp choisi au natif pour montrer les contacts au-dessus du vrai panneau. Aucun nouvel événement de récit ni changement des indices de reprise ; variante pure de présentation, blessures / autres fins conservent leur relevé existant. Banc construit V4 relu pour le cadre, pas une preuve de campagne. Validation continue et reprise après sauvegarde encore en cours ; teinte orange du véritable soir et témoins insuffisants restent à reprendre. Aucun 18/20.

Validation ciblée de ce lot : **16 tests / 231 assertions, 3 scripts**, réussis en 8,472 s ; reprise d’une main tenue sans rejouer la chute, réduction des mouvements et passage rapide, gains / contrôle vérifiés. Deux assertions du premier test de sortie étaient prématurées : il vérifiait avant la libération différée du tableau ; conducteur corrigé pour attendre celle-ci. Première passe étendue : **311/312 tests**, erreur moteur de texture en 2D ; le même test passe isolément (**2 tests / 10 assertions**), origine intermittente encore à qualifier. Aucun vert global revendiqué.


### Siège — continuité sur daf75990 et auto-revue du retrait

**4 287 fichiers** de l’archive comparés à Git : aucun écart. Même sauvegarde exacte C13 avec serment, boss Kouassi effectivement joué ; fin du siège atteinte en **1 609,200 s jouées / 107,43 s réelles**. Enveloppe valide et GameState relu sans écart ; ancienne victoire C11 et victoire du siège distinctes. Équipe, sac et tous les drapeaux identiques au contenu de la sauvegarde QA rejetée avant correction du sérialiseur. Journal de ce parcours sans avertissement / erreur détecté. Trois extraits muets d’une traversée sans interruption entre les extraits : porte **493 images**, boss **143**, jonction **828**. Ensemble de la jonction relu, retrait 25–30 s chaque seconde et retour 32–34 s examinés. **314 tests / 9 286 assertions, 47 scripts**, réussis en 146,502 s sur daf75990 ; quatre avertissements GUT, quatre dépréciations et quatorze ObjectDB de fermeture restent signalés. Erreur de texture 2D du premier passage non reproduite, pas déclarée expliquée.

Auto-revue : à 28 s, Kamé paraît passer trop près du corps. Son départ est décalé à l’extérieur ; vraie distance des deux pieds au crâne / torse contrôlée sur sept instants. **16 tests / 259 assertions ciblés** réussis en 9,304 s. Banc natif V5 du retrait relu ; huit ObjectDB / deux ressources à sa fermeture, contrairement au parcours continu, origine du banc non qualifiée. Cette correction supplémentaire n’est pas encore validée dans un nouveau parcours continu. Dominante orange, témoins et persistance du corps au retour au contrôle encore à reprendre ; aucun 18/20. Preuves `siege-reference/continuite-daf75990.json`.


### Siège — persistance des mêmes corps et alias de Tidiane

Rejet du prototype qui ajoutait des modèles : les **mêmes corps de scène** restent après leur récit, au sol, yeux fermés et collision basse. Extension `si_3d_apres` exclusivement 3D ; aucune nouvelle mort, choix ou récompense. Treize proches possibles contrôlés géométriquement, Étondè comprise dans le contrôle de chaque cas ; reprise sauvegardée et rafraîchissements sans duplication. L’alias d’équipe Tidiane guerrier / élève vise son corps adulte de récit sans réécrire ses drapeaux ni son identité d’équipe. Avant une prise, visibilité des suiveurs synchronisée avec la distribution pour éviter de tenir le suiveur pendant qu’un double de scène reste debout. Un test dédié couvre Tidiane actif. Banc natif après relecture de la vraie sauvegarde du siège : corps présent, capture V3 relue ; caméra QA imposée, pas nouveau parcours continu et pas revue visuelle des treize cas.

Contrôles communs corps / étalonnage : **36 tests / 639 assertions, 6 scripts**, tous réussis en 19,167 s, aucun script ignoré dans cette exécution. Les premiers échecs du banc étaient un dossier manquant et une limite de recorder atteinte exactement ; corrigés dans le conducteur. Faute de syntaxe et fixture de reprise déclenchant la scène suivante corrigées dans les nouveaux tests, pas masquées. Témoins, flèches et mise en scène des gestes de la cour restent à reprendre ; aucun 18/20. Preuves `corps-et-lumiere-bancs.json`. `main` a avancé à 587ac984 (modèles / peaux / mains de Claude) : intégration et nouvelle revue des références à suivre avant conclusions artistiques.


### Siège — lumière du soir conditionnée au récit

Depuis l’étape du siège, la capitale régionale garde un soleil chaud mais moins orangé, des ombres plus neutres et une exposition mesurée ; soir repris à la sauvegarde identique. Condition de présentation `ch14.etape`, pas de drapeau ajouté. Étapes de jour, autres chapitres, profil propre du couronnement, brouillard et tous les effets climatiques de jeu inchangés. Générateur accordé au JSON. **15 tests / 49 assertions de lumière et climat** inclus dans les 36 / 639 contrôles communs réussis. Banc V6 au vrai moment `soir` relu avec le panneau : dalles et peaux moins rouges ; il ne valide pas toute la campagne. Nouveau parcours continu après intégration des modèles de Claude encore nécessaire. Aucune note automatique.


### Modèles de Claude — portage ciblé depuis 587ac984

`main` a avancé avec les lots 5 et 6 de Claude (#442). Portage ciblé des personnages, textures de peau, tenues, Ndèye, Kassoum, Tchakounté et prise d’arme d’Essomba, avec les dépendances des outils ; aucune refabrication des modèles. Les deux tests d’équipement (Yandé avec ses deux dagues et nouveau tranchant du sabre) sont conservés. Le lot complet dépend du système de flammes de main absent de cette branche : tentative globale annulée, aucun feu du décor retiré. Il ne s’agit pas d’une mise à jour complète sur main ni d’une fusion. Test local des cheveux et onze imports audio non suivis vérifiés identiques après annulation. Réimport headless / Dummy et nouvelle validation des contacts et films en cours ; les notes rapportées par Claude ne sont pas reprises comme notes indépendantes. Les anciennes réserves artistiques de peau de Tamo / Essomba doivent être réévaluées sur ces ressources.


### Modèles portés — paumes réadaptées et revalidation

Le nouveau rig d’Essomba place `HandIndex1` à la même origine que `Hand` : l’ancien calcul de paume devenait vide, ce que le test Ngono a détecté (**374/375 tests** avant adaptation). Repères des deux surfaces mesurés sur les vrais triangles du GLB et exportés pendant le modifier de pose ; aucun os ni contact fictif. **23 tests / 478 assertions ciblés** réussis, **26 tests Python** des ressources / surfaces réussis, puis **377 tests / 10 790 assertions dans 57 scripts** réussis en 152,367 s ; quatre avertissements GUT, quatre dépréciations et quatorze ObjectDB à la fermeture restent signalés. Premier lancement Python sans numpy : environnement de test existant utilisé, aucune installation système. Pré-requis du modèle dédié de Mère Aya également porté, plutôt que garder son ancien costume incompatible avec le nouveau masque d’Ahou.

Bancs natifs minimisés / muets après réimport : Tamo **620 images**, Essomba **520**, Ngono **1 673**. Ensemble Tamo relu toutes les 5 s, Essomba toutes les 4 s ; contact Ngono 28–36 s revu seulement. Peaux de Tamo / Essomba plus cohérentes sur ces plans ; mains tenues rétablies. Sept textures GPU à la fermeture du banc Essomba. Réserves nouvelles / confirmées : jambes du roi trop raides au sol ; descriptions du glissement / agenouillement après leur exécution ; châle de Ngono en plaque, demande artistique avec images dans `art/animation/ngono_chale/`. Ces bancs construits ne remplacent pas des parcours continus sur le commit livré. Aucun 18/20. Preuves `modeles-claude/provenance-controles.json`.


### Dernier souffle — jambes relâchées et paroles après geste

Auto-revue du banc après portage : chevilles à **29,4 / 25,2 cm** du tapis, jambes trop raides. Petite détente des cuisses, choisie après mesure et non nouvelle animation arbitraire : chevilles à **14,1 / 12,5 cm**, crâne maintenu à 12 cm. Natifs début / parole / contact relus : talons plus proches du tapis, contact d’Akissi conservé. Deux descriptions déjà jouées (glissement d’Essomba, agenouillement de Kamé) ne sont plus répétées à l’écran après un geste pleinement vu. Le canon complet reste dans le runner, l’historique et les ancres ; geste non vu, reprise, passage rapide, mouvements réduits et 2D gardent la description. Registre de gestes vus uniquement transitoire, vidé à chaque lecture / sortie, rien ajouté à la sauvegarde. Le temps de parole de l’animateur suit le texte effectivement visible.

**22 tests ciblés / 163 assertions** : trois rouges avant correction, tous verts ensuite (9,752 s, quatre avertissements GUT du banc). Anglais déjà traduit et seconde lecture sans geste couverts. Banc natif V2 **520 images / 21,667 s**, muet et minimisé, moments critiques relus ; sept textures GPU à la fermeture, non résolues. Le conducteur conserve les descriptions canoniques alors que le vrai panneau ne montre que les paroles. Parcours continu final encore nécessaire, aucun 18/20. Preuves `modeles-claude/essomba-relache-*`.


### Références — trois continuités sur 875ae2b7 après import des modèles

**380 tests / 10 801 assertions, 57 scripts**, réussis en 150,566 s. Quatre avertissements GUT, quatre dépréciations et quatorze ObjectDB de fermeture restent signalés. Archive de **11 204 fichiers Git**, assets figés et cache d’import indépendant : aucun écart après import / parcours. Modifications locales des autres intervenants vérifiées intactes.

Siège depuis exacte fin C13 avec serment : **1 609,317 s jouées / 99,46 s réelles** ; boss réellement joué, corps Étondè / Abéna persistants, retrait par l’extérieur revu toutes les demi-secondes. Chapitre 10 depuis exacte fin C9 : **5 278,550 / 277,36 s**, payload final intégralement identique à la précédente continuité. Palais depuis la sortie de ce siège : **1 304,533 / 108,30 s**, Ngono → serment → trois combats → dernier souffle → aube atteints. Les trois contrôles de session et trois enveloppes / GameState passent sans différence. Premier palais : mauvaise route de conducteur, exclu ; deuxième interrompu pour problème du recorder, exclu ; troisième complet. Sept textures GPU à la fermeture du palais ; avertissement Jolt de jobs au chapitre 10, pas déclarés résolus.

Revue des nouveaux films et natifs : soins / contacts / récupération plus lisibles, deux panneaux du roi synchronisés ; limites confirmées **Tamo disparaît à la notification de recrutement**, châle Ngono rigide, témoins génériques et sortie d’Essomba cadrée contre un mur. Ces scènes ne sont donc pas déclarées achevées ni notées 18. Le raccord de recrutement est le prochain correctif ciblé, sans toucher à l’ordre de combat ni aux récompenses. Preuves et méthode dans `docs/qa/captures/campagne-2026-12-24/reference-875/`.


### Tamo — transfert du corps au retour en exploration

Correction du diagnostic précédent : `actif:true` place Tamo parmi les quatre actifs ; il est ensuite troisième compagnon, hors du plafond de **deux corps d’exploration**. Le nouveau raccord privilégie son corps visible à la sortie du récit, reprend sa position / orientation réellement jouées et laisse le suivi normal agir. Équipe, ordre, actif / réserve, sac, gains et drapeaux inchangés ; aucune nouvelle étape du récit ni indice de sauvegarde. La 2D reste sur son chemin existant.

Test de disparition rouge avant correction ; fixture initiale « réserve » erronée corrigée pour tester le vrai actif et un cas alternatif en réserve. **5 tests / 65 assertions** ciblés, puis **34 tests / 193 assertions dans cinq scripts**, réussis en 18,339 s (suiveurs, relais, reprise, événements). Une mesure initiale laissait aussi le suivi avancer pendant la vérification des appuis ; mesure exacte isolée avec suivi gelé, mouvement réservé à la revue native. Banc natif minimisé / muet **620 images / 25,833 s**, Tamo présent à la notification et au retour ; fermeture sans avertissement dans ce journal. Ce banc construit ne vaut pas encore nouveau parcours continu sur le commit livré. Preuves `reference-875/tamo-raccord-banc-*`. Regard des témoins / passage du villageois restent à reprendre, aucune scène déclarée 18.

Auto-revue supplémentaire du raccord : **V1 rejetée**, panoramique à travers un cadre vide et compagnon coupant fortement devant Tamo. Retour Tamo désormais par coupe franche ; groupe replacé dans ses emplacements d’exploration avant reprise du nouveau compagnon depuis ses vrais appuis. V2 / V3 revues, natifs 564 / 576 / 588 / 600 / 698 / 739 conservés ; V3 instrumentée sur 180 images de retour : distance horizontale minimale des racines **1,121 m**, l’occultation n’était pas une traversée physique. **34 tests / 195 assertions**, cinq scripts, réussis en 20,196 s après cette correction ; aucune erreur / alerte dans le journal du banc V3. Le film construit ne valide pas encore la continuité ; parcours complet depuis C9 à rejouer sur le commit livré.


### Tamo — continuité sur 960c12c4 et dernière auto-correction caméra

Chapitre 10 complet depuis la fin exacte C9 : **5 278,550 s jouées / 265,14 s réelles**, fin atteinte et **payload final intégralement identique à 875** (temps, positions, équipe / sac / drapeaux compris). Enveloppe valide, GameState sans écart. **13 002 fichiers Git figés**, modèles / cache indépendants, aucun écart après parcours. Journal de cette traversée sans erreur / avertissement détecté. Film natif muet **1 150 images / 47,917 s**, recrutement et départ vers Bilong revus ; Tamo reste présent et marche avec l’équipe. **398 tests / 10 883 assertions, 58 scripts**, réussis en 164,302 s sur 960 ; quatre avertissements GUT, quatre dépréciations et quatorze ObjectDB de fermeture restent signalés.

La revue de la vraie traversée a néanmoins révélé une correction caméra incomplète : la coupe du dialogue rendait un bras d’exploration encore à 2,8 m, qui reprenait 6 m en 0,6 s. Deux assertions rouges reproduisent ce résidu. `FollowCamera.set_dialogue` accepte désormais une coupe explicite et applique directement distance, inclinaisons, côté, hauteur et lacet ; mouvements réduits empruntent aussi ce chemin sans tween. Seul le retour Tamo demandé par les données impose la coupe, les retours ordinaires conservent leur transition. Premier essai par tween de durée nulle rejeté car non synchrone ; affectation directe choisie. **34 tests / 197 assertions** ciblés, cinq scripts, réussis en 22,609 s. Banc V5 natif minimisé / muet : premiers retours 561 / 564 relus, héros entièrement cadré. Cette auto-correction supplémentaire nécessite sa propre continuité sur commit identifié ; aucune note de 18. Preuves `reference-960/`.


### Raccord Tamo — continuité finale de8186df

**13 014 fichiers Git figés**, aucun écart après parcours. Chapitre 10 complet depuis exacte fin C9 : **5 278,550 s jouées / 252,89 s réelles**, contrôle de session valide, **payload final intégralement identique à 960**. Enveloppe valide et GameState relu sans écart ; journal de cette traversée sans erreur / avertissement détecté. Derniers plans 40–47 s revus chaque seconde, natifs 983 / 984 / 985 relus : retour d’exploration entièrement cadré dès la coupe, Tamo présent puis en marche, dialogue Bilong atteint. Suite sur de8186 : **398 tests / 10 885 assertions, 58 scripts**, réussis en 173,875 s ; quatre avertissements GUT, quatre dépréciations et quatorze ObjectDB de fermeture restent signalés. Aucun 18/20. Main a avancé à **c1c889a6 (#443)** : prologue / cour / peaux d’habitants examinés, pas encore portés intégralement ; ne pas écraser ces corrections lors de l’intégration.

### Regards — attention au patient et maintien après reprise

Les témoins visibles de Tamo suivent désormais sa tête, avec une inquiétude retenue ; aucune création d’un troisième corps. Deux distributions testées, Ndèye présente puis absente. Tamo garde une humeur valide de tristesse, au lieu de `triste` silencieusement inconnu sur son relevé. Les yeux reçoivent leur cible directement du modifier de pose, pas seulement d’une piste encore en lecture : reprise et mouvements réduits gardent ainsi tête et yeux dirigés ensemble. Référence au visage mise en cache à l’attachement, aucune recherche récursive par image ; expressions et paupières restent gérées par leurs systèmes existants. Aucun texte, choix, ordre d’équipe, gain ou drapeau changé.

**7 tests / 100 assertions ciblés** réussis en 6,337 s. Fixture initiale de reprise corrigée (`frame` plutôt que `model` nul d’un suiveur) ; ancien modifier rejoué dans une copie QA avec la fixture corrigée et les mêmes données : **trois assertions réellement rouges** sur reprise / mouvements réduits, vertes après correction. **400 tests / 10 916 assertions dans 58 scripts**, réussis en 157,643 s. Premier passage : quinze ObjectDB de fermeture ; le nouveau banc ne terminait pas explicitement ses prises. Après correction du conducteur : retour aux **quatorze** déjà signalés, non déclarés résolus ; quatre avertissements GUT et quatre dépréciations restent présents.

Bancs natifs construits, minimisés / muets : Tamo **740 images**, Essomba **520** ; soin / retrait / relevé Tamo revus de 3 à 15 s, Essomba de 0 à 20 s toutes les 4 s et contact natif 400. Contacts conservés, main d’Akissi retirée ensuite ; sept textures GPU à la fermeture de son banc, toujours présentes. Ces bancs ne remplacent pas les nouvelles continuités sur le commit livré. Les compagnons d’Essomba restent trop passifs : prochain lot, sans forcer une distribution fixe. Preuves `reference-regards/`.


### Regards — deux continuités complètes sur 3f9c22e5

Deux copies indépendantes de **13 035 fichiers Git**, assets / cache figés, aucun écart après parcours. Chapitre 10 depuis fin exacte C9 : **5 278,550 s jouées / 236,98 s réelles**, fin atteinte, état final intégralement identique à de8186, journal sans erreur / avertissement détecté. Palais depuis la vraie sortie du siège : **1 304,533 / 89,94 s**, fin Prix fort atteinte, état final intégralement identique à la traversée 875. Les deux contrôles de session, les deux enveloppes et reconstructions GameState passent sans écart. Sept textures GPU de fermeture restent signalées au palais. Natifs et extraits nouveaux conservés ; revue artistique encore partielle, pas de note automatique. Preuve `reference-regards/continuite-3f9c22e5.json`.

La continuité confirme un raccord prioritaire restant : la description du soin apparaît encore après le geste. Prévoir un traitement des didascalies pleinement montrées, en gardant historique, texte intégral en 2D / mouvements réduits / passage rapide et indices de reprise.

### Ressource artistique — main gauche d’Akissi

Demande précise, images natives, inventaire et contrôle reproductible dans `art/animation/akissi_mains/`. Le GLB d’Akissi est identique sur cette branche et main c1c889a6. Godot n’y retrouve que Thumb / Index ; Alma aussi, Essomba Index seulement. La forme de la main au repos reste correcte quand on l’oriente pour le contact : **1 test / 12 assertions réussis** (contrôle livré : 0,754 s), erreur de point mesurée inférieure à 0,0002 mm. Hypothèse d’un problème de rotation du solveur non reproduite : aucun changement de calcul livré. La demande vise maillage, articulation réelle des doigts, poids et calibration de surface, d’abord sur Akissi, sans changer l’identité, le vêtement ou le récit. Script de vérification headless / Dummy à profil isolé exécuté avec succès ; ce contrôle n’est pas une validation artistique de la main.


### Raccords montrés — soin de Tamo et silence d’Essomba

La continuité et la revue des natifs confirmaient deux descriptions affichées après le geste. Les événements existants `tamo_soin` et `essomba_yeux_fermes` utilisent désormais le mécanisme de didascalie pleinement montrée : soin → relevé, et yeux fermés → retrait silencieux. Aucun mot canonique, index de reprise, choix, gain ou règle d’équipe changé ; historique conservé, passage rapide / mouvements réduits / hôte sans mise en scène 3D gardent la description. Régressions sur les vraies scènes : huit tests / 31 assertions réussis ; suite élargie **408 tests / 10 947 assertions, 60 scripts, 163,94 s**. Quatre avertissements GUT, quatre dépréciations et quatorze ObjectDB de fermeture connus demeurent.

Bancs natifs construits, minimisés / muets : Tamo 529 images, première parole après relevé à l’image 193 ; Essomba 429 images, geste / retrait 12–17 s relus chaque seconde, natif 400 examiné. Sept textures GPU à la fermeture du banc Essomba. Main d’Akissi encore trop fermée visuellement, témoins passifs et blanc de Sika trop lumineux : limites maintenues, aucune note de 18. Preuves `reference-narration/`. Nouvelles continuités sur commit identifié à exécuter après ce lot. Modifications cheveux et onze imports audio des autres intervenants vérifiés inchangés.


### Raccords montrés — continuités 0ebde397

Deux copies indépendantes de **13 068 fichiers Git**, assets / cache figés, aucun écart après parcours. C10 depuis fin exacte C9 : **5 227,68 s jouées / 247,98 s réelles** ; palais depuis vraie sortie du siège : **1 293,89 / 91,32 s**. Les deux sessions, enveloppes et reconstructions GameState sont valides. Équipe, sac, choix et drapeaux intégralement conservés ; **seul `play_time` change** (−7,44 s / −4,50 s), cohérent avec les panneaux retirés. C10 sans erreur / avertissement détecté ; sept textures GPU à la fermeture du palais.

Extraits natifs muets : Tamo 971 images / 40,458 s, Essomba 498 / 20,750 s. Passages critiques et retours relus selon les fenêtres documentées, pas de revue intégrale de tous les films de campagne revendiquée. Le film Tamo révèle un menton trop relevé chez Sika vers 8 s, redevenu normal vers 9 s ; aide Serments / notification encore superposées. Ancien plan du début du geste d’Akissi coupe les visages : correction de cadrage et réactions des compagnons en chantier, pas attribuées à 0ebde397. Aucun 18/20. Preuves `reference-narration/continuite-0ebde397.json`.


### Essomba — compagnons présents et préparation cadrée

Le geste d’Akissi commence par un plan d’ensemble qui laisse voir son agenouillement, Kamé, le corps et les deux compagnons réellement visibles. L’insert serré attend le contact. Premier angle élargi rejeté : un brasero cachait les acteurs ; angle final relu à quatre images/s sur la préparation et natifs 360 / 408 sur contact / retrait. La durée totale reste 2,8 s. Les compagnons dirigent tête et yeux vers le roi, tournent sur leurs propres appuis et prennent une posture retenue, légèrement décalée dans le temps. Maintien pendant le retrait, libération au retour ; aucun corps ajouté ni composition d’équipe imposée. Configuration dans les données ; helper séparé de 32 lignes, `ScenePerformance` reste à 400 lignes.

Trois tests réels / **54 assertions** réussis en 3,682 s : distributions différentes, tête et yeux, appuis, absence de compagnon, reprise, mouvements réduits et libération. Le contrôle de tête a refusé le premier sens de rotation inversé (>100° d’erreur) ; corrigé avant validation. Suite élargie **411 tests / 11 001 assertions, 61 scripts, 178,949 s**, réussie ; quatre avertissements GUT, quatre dépréciations et quatorze ObjectDB connus demeurent. Banc construit natif minimisé / muet 429 images, sept textures GPU à la fermeture. Continuité sur commit identifié suivante requise ; finesse des visages et main restent limitées, aucune note de 18. Preuves `reference-essomba-temoins/`.


### Essomba — continuité des témoins f1f88d1b

**13 089 fichiers Git figés**, assets / cache indépendants, zéro dérive. Même vraie sortie du siège : **1 293,89 s jouées / 85,75 s réelles**, fin atteinte, session valide. Enveloppe valide et reconstruction GameState sans écart. **Payload final intégralement identique à 0ebde397**, y compris temps joué ; aucun gain, équipe ou conséquence changé. Film muet 498 images / 20,750 s : préparation, contact, retrait et aube revus aux fenêtres documentées, natifs 336 / 348 également. Le nouveau plan montre le groupe au lieu de couper les visages ; pas de corps ajouté. Sept textures GPU à la fermeture restent signalées. Main d’Akissi et finesse faciale limitées, aucune note de 18. Preuve `reference-essomba-temoins/continuite-f1f88d1b.json`.

Diagnostic suivant : le menton trop relevé de Sika au raccord Tamo n’est pas reproduit par deux bancs reconstruits (même sauvegarde C9, puis tribut réellement joué). Aucun correctif runtime spéculatif appliqué. Un rejeu continu instrumenté sur copie figée 0ebde397 doit distinguer état antérieur, pilote et capture ; son arrêt volontaire après le passage n’est pas une traversée complète validée.


### Raccord Sika / Tamo — mouvement résiduel annulé

Le vrai parcours 0ebde397 reproduit le menton trop relevé, contrairement aux bancs de scène isolée : un freinage d’exploration reprend après le relevé. Quinze assertions rouges sur normal / passage rapide / mouvements réduits : ancienne vitesse de 4 m/s, clip encore actif et déplacement parasite d’environ 5 cm. Entrée d’une prise avec héros : vitesse annulée et arrêt / fondu précédents effacés ; calcul du chemin depuis le point courant inchangé. Les dialogues ordinaires gardent leurs déplacements habituels. **1 test / 27 assertions réussis en 2,782 s**, sans alerte de fermeture après initialisation correcte de l’historique de chapitres du conducteur. Aucun choix, gain ou texte modifié.

Même parcours continu interrompu volontairement après le passage ciblé : 270 images avant / après, anciens fichiers figés puis candidat à trois empreintes runtime identifiées. Tangage maximal de la tête sur images 165–240 : **+29,311° avant / −0,027° après**. Avant/après natifs 192 / 195 / 216 conservés, film corrigé 7,5–9,5 s revu à 2 images/s : posture d’écoute stable, plus de tête / bras rejetés en arrière. Premier arrêt direct du conducteur après rendu provoquait une exception de fermeture (code −6) ; nettoyage différé de Boot / audio corrige ce défaut de capture, candidat arrêté proprement code 0, sans erreur / avertissement détecté. Ces arrêts diagnostiques ne sont pas déclarés comme des traversées complètes.

Validation élargie **non acquise à ce stade** : la suite de 62 scripts est interrompue au test de sortie de meute dans le script 16 ; celui-ci passe isolément (**5 tests / 50 assertions, 4,009 s**). Préfixe instrumenté sur copie QA en cours pour diagnostiquer l’interférence, instrumentation non livrée. Nouvelles continuités complètes C10 / palais requises sur le commit livré. Preuves `reference-locomotion-soin/`. Aucune note de 18.


### Locomotion scénique — régressions complètes c5a3dfa2

Après le blocage initial conservé comme échec de suite, le préfixe instrumenté passe (**16 scripts / 117 tests / 5 680 assertions, 49,091 s**), puis la suite complète **sans instrumentation et sans capture concurrente** passe : **62 scripts / 412 tests / 11 028 assertions, 168,906 s**. Aucun script ignoré ou en erreur détecté ; quatre avertissements GUT, quatre dépréciations et quatorze ObjectDB de fermeture connus demeurent. Cause du premier blocage non établie, donc pas de défaut d’interférence déclaré résolu.

Deux copies indépendantes de **13 103 fichiers Git**, assets / cache figés sur c5a3dfa2, lancent les parcours C10 depuis fin exacte C9 et palais depuis vraie sortie du siège. Validations en cours à ce stade. Le défaut visuel du freinage est corrigé sur le diagnostic continu avant/après ; cela ne vaut pas encore validation des deux parcours complets.


### Traductions — identifiants de mains du serment

Le contrôle complet signalait `LeftHand` / `RightHand` comme traductions manquantes : les champs de liaison `main_premier` / `main_second` du serment étaient pris pour des textes. Les deux clés techniques sont désormais exclues par la règle partagée Python / Godot, comme `os` et `vers` ; aucune exclusion générale de ces mots et aucune traduction artificielle de noms d’os. Deux régressions Python rouges avant, vertes après, dont un vrai texte `LeftHand` qui doit rester traduisible. **10 tests Python i18n** réussis en 0,509 s ; **12 tests Godot / 234 assertions**, 2,365 s, headless / Dummy avec profil isolé. Contrôle complet : **5 035 textes anglais complets**. Aucun texte narratif ni choix changé.


### Locomotion scénique — continuités complètes c5a3dfa2

Deux copies de **13 103 fichiers Git**, assets / caches indépendants, zéro dérive après parcours. C10 depuis fin exacte C9 : **5 227,62 s jouées / 237,61 s réelles** ; palais depuis vraie sortie du siège : **1 293,89 / 95,66 s**. Les deux sessions, enveloppes et reconstructions GameState sont valides. Palais : payload intégralement identique à 0ebde397. C10 : seul temps joué différent, **−0,06 s**, tous les autres champs identiques. Journal C10 sans erreur / avertissement détecté ; sept textures GPU à la fermeture du palais.

Tamo : 971 images / 40,458 s, soin / première parole / recrutement / dialogue Bilong relus aux fenêtres documentées, natif 195 examiné ; le mouvement de tête et bras en arrière ne revient plus au raccord du soin. Essomba : 498 / 20,750 s, groupe / retrait / aube relus ; mêmes témoins, contact et dénouement. La superposition de l’aide Serments est encore visible sur cette source : correction UI distincte, non attribuée à ces films. Finesse des doigts / visages et ressources artistiques restent ouvertes. Preuve `reference-locomotion-soin/continuite-c5a3dfa2.json`. Aucun 18/20.


### Sortie du soin — aide Serments dégagée des notifications

La bulle garde son ancre près du vrai bouton du menu, mais descend sous les bannières visibles, y compris pendant leur sortie. Si une bannière disparaît, elle retrouve sa place. Aucun changement de délai, d’acquisition, de texte ni de règle du tutoriel. Adaptation commune aux couches 3D / 2D ; le temps réellement lu reste compté normalement.

Régression sur vrais lieux, vrai bouton du menu et vrais widgets, français / anglais, cinq dimensions logiques : **11 assertions rouges avant**, puis **69 tests / 673 assertions dans huit scripts, 19,341 s**, tous réussis. L’aide demeure visible, sa phrase entière reste dans l’écran et seul le vrai écran des Serments l’acquiert. Bancs natifs construits depuis sauvegarde QA C9, retour du soin réel, menu réel : **649 images / 27,042 s chacun**. Sur **107 images** avec aide et bannière présentes : **102 intersections avant / 0 après**. Natifs 600 avant/après et film corrigé 22/24/26 s relus ; sorties sans erreur / avertissement détecté. Fenêtres minimisées dès création, Dummy, MP4 sans audio. Ce banc ne remplace pas une nouvelle traversée de campagne et aucune validation téléphone revendiquée. Preuves `reference-coach-notifications/`.

Contrôles après ce lot : **2 127 données valides**, **1 821 fichiers de code ≤400 lignes**, **5 035 textes anglais complets**. Finesse des personnages / doigts toujours ouverte ; aucun 18/20 automatique.


### Antichambre — une destination visible pour Essomba

La dernière réplique montrait le roi devant un mur nu alors qu’il annonçait la salle du trône. Réemploi de la porte du palais déjà présente dans les assets, sans nouvelle collision, et cadrage dédié élargi : linteau complet, tête hors du vrai panneau et Akissi hors du bord du champ. Déclencheur OUVRIR, choix, texte, récompenses et équipe inchangés. Porte statique : aucune ouverture physique animée revendiquée.

Deux nouveaux tests sur les viewports paysage 1920×1080 / 2340×1080 et l’accès au déclencheur. Le premier conducteur utilisait par erreur le viewport carré de GUT, puis un conflit de nom empêchait de charger le script : ces exécutions ne valent pas validation. Après correction du banc : **13 scripts / 96 tests / 1 644 assertions, 32,025 s**, tous réussis ; quatre avertissements GUT suivis. Données / taille / traductions : **2 127 / 1 822 / 5 035**, contrôles réussis.

Banc natif canonique complet : **1 673 images / 69,708 s**, fenêtre minimisée, Dummy, MP4 sans audio. Dernières répliques et retour au contrôle revus entre 60 et 69 s ; sept textures GPU à la fermeture. Preuves `reference-antichambre-porte/`. Continuité sur commit livré à réaliser ; châle de Ngono, doigts d’Akissi et véritable franchissement de porte restent ouverts. Aucun 18/20.


### Antichambre — continuité 88f886e9 et ressource manquante

Parcours palais terminé depuis la vraie sauvegarde de sortie du siège, copie de **13 125 fichiers Git**, assets / cache indépendants, zéro dérive. **1 293,89 s jouées / 91,03 s réelles**, bot terminé sans problème, session / enveloppe / reconstruction GameState valides. **Payload final intégralement identique à c5a3dfa2** ; sept textures GPU à la fermeture.

Extrait Ngono → serment → salle du trône : **2 798 images / 116,583 s**. Fenêtres 86 / 88 / 90 / 92 / 94 / 104 / 114 s et natifs 2125 / 2650 / 2785 relus. Porte et roi lisibles avec vrai panneau, passage au serment puis dialogue de salle du trône fonctionnels. Cela ne vaut pas revue exhaustive du film : contact des jumeaux encore trop peu lisible dans le gros plan lumineux, châle Ngono toujours rigide et doigts Akissi limités. Aucun 18/20. Preuves `reference-antichambre-porte/continuite-88f886e9.json`.

L’asset de porte est un mesh unique non animé : demande précise préparée dans `art/decors/porte_trone/DEMANDE-ARTISTIQUE.md`, source et empreinte jointes. Vantaux / pivots / revers, dimensions, ouverture du vrai mur, collisions, sauvegardes et raccords y sont spécifiés. Aucun message envoyé à Claude, aucun changement narratif ni art livré présenté comme validé.


### Serment / couronnement — vraies normales des paumes

Le gros plan continu révèle une orientation étrange malgré les anciens tests verts. `PerformanceReach.palm` fournit **Y = normale de paume, Z = doigts** ; la branche côte à côte et deux anciennes assertions les inversaient. Avant correction, les vrais tests anatomiques donnent **4 tests rouges / 68 assertions rouges** (130/198 réussies). Correction limitée à cette branche : normales opposées, doigts parallèles, centres toujours joints. Aucune modification du contact ordinaire, des règles de récompense ou des textes.

Serment et couronnement, tenue / relâchement à leurs vrais instants, reprises / passage rapide / mouvements réduits : **14 tests / 331 assertions, 12,983 s**, réussis. Une première extension du banc demandait à tort un contact après le retrait ; corrigée pour vérifier début tenu puis fin libérée, sans changer l’animation. Régression élargie **62 scripts / 413 tests / 11 041 assertions, 183,198 s**, tous réussis ; quatre avertissements GUT, quatre dépréciations et 14 ObjectDB de fermeture restent suivis.

Comparaisons natives avant / orientation seule / cadrage 24° rejeté / cadrage 16° retenu : **371 images / 15,458 s** chacune, fenêtres minimisées, Dummy, MP4 sans son. Mains désormais au centre du gros plan, témoin et corps au sol écartés. Images 72 / 288 / 300 et fenêtres 0 / 1 / 2 / 3 / 4 / 8 / 12 s revues. Sept textures GPU à la fermeture des bancs. La finesse des doigts et la lueur encore schématique ne sont pas déclarées abouties. Preuves `reference-serment-paumes/`. Contrôle visuel du couronnement et continuité sur commit livré encore à terminer ; aucun 18/20.


### Paumes corrigées — couronnement revu et continuité 76567ee9

Couronnement construit canonique : **1 531 images / 63,792 s**, sans alerte détectée, natifs 260 / 1200 et fenêtres 8 / 10 / 48 / 50 / 52 s relus. Orientation des mains conservée au premier lien et aux derniers mots ; retrait et état final couverts par les tests. Balcon et panorama encore trop sommaires, finesse de la couronne / des doigts non aboutie ; ce banc n’est pas une nouvelle traversée depuis le siège.

Parcours palais sur **76567ee9**, **13 140 fichiers Git** et assets / cache indépendants, zéro dérive : **1 293,89 s jouées / 130,47 s réelles**, terminé sans problème du bot. Session / enveloppe / reconstruction GameState valides, **payload final intégralement identique à 88f886e9**. Extrait Ngono → serment → salle du trône : 2 798 images ; natifs 2736 / 2785 relus, mains et cadre corrigés confirmés dans le vrai enchaînement. Sept textures GPU à la fermeture. Preuves `reference-serment-paumes/continuite-76567ee9.json` et natifs couronnement. Fenêtres minimisées, Dummy, MP4 sans son ; cadence fixe non assimilée à la fluidité humaine. Aucun 18/20.


### Reprise 18 — tombeau C4 et transmission du tissu

Jeu `c3a837ac`, accessoire `989dcc45`, système `57390c4f`. Découverte / ramassage / arrivée / remise du même lambeau / départ d’Aya désormais visibles. Dialogue cadré avec le panneau réel ; descriptions préservées en 2D et gestes non vus. Reprises anciennes et effets canoniques conservés. Une image fautive du transfert trouvée dans le film a été corrigée jusque dans les transformations rendues, sans assimiler les tests de repère à une validation visuelle.

**25 tests / 459 assertions** ciblés, puis **81 / 3 926** élargis, 14 038 fichiers sans dérive ; deux natifs construits de 1 288 images, film muet et images critiques relus. C4 continu / 2D complets en cours sur ce commit. [Preuves et limites](qa/captures/campagne-2026-12-24/reprise18-tombeau/REVUE.md). Tissage, expressions et perception de la terre / Vision restent à affiner ; aucune note 18 revendiquée. Même branche / PR #431, aucune fusion, WIP coiffure et onze imports audio préservés.


C4 continu `c3a837ac` clos : **417,690 s**, 90 repères / 19 831 images, sources sans dérive. Sauvegarde identique à 954 hors temps +16,916667 s ; enveloppe / état / clé / équipe reconstruits. C4 2D complet : **40 sauvegardes relues**, aucun défaut de script / matériau. Sept textures GPU de fermeture restent suivies. [Preuves et critique en contexte](qa/captures/campagne-2026-12-24/reprise18-continuite-c3a/REVUE.md). Le lot du tombeau est poussé sur la PR #431, sans fusion ; la poursuite C5 repart d’un film actuel, pas des critiques anciennes.


C5 `fdc42833` / cadrage étroit `1b6f914a` : regard de Kamé plus droit face à Assiatou, jeu de Koffi retenu, coiffe cadrée avec le vrai panneau. Aucun texte / effet / choix changé ; sauvegardes ciblées strictement identiques avant/après. **33 tests / 197 assertions**, natifs ciblés en deux formats ; C5 2D justice terminé, **55 sauvegardes relues**. Revue complète 3D sur la vraie fin QA C4 en cours, non déclarée terminée. [Preuves et limites](qa/captures/campagne-2026-12-24/reprise18-c5-retenue/REVUE.md). Sourire de Koffi / entrée de Kamé encore perfectibles ; capuche manquante décrite dans un brief. Même branche / PR #431, sans fusion.


C5 continu `fdc42833` terminé depuis la vraie fin QA C4 : **74 repères / 30 146 images**, progression justice et sauvegarde reconstruite, clé / équipe Sika conservées. **Film global refusé**, un timeout Metal dans le recorder ; le succès du bot ne vaut pas validation visuelle. [Bilan explicite](qa/captures/campagne-2026-12-24/reprise18-continuite-fdc/REVUE.md). `3e8c8d0c` renforce l’admission des journaux et l’isolation des compilations, 24 tests Python QA ; incident de compilation sans profil signalé et contrôle exclu. Correction faciale de Koffi en cours de validation, aucune note 18.

C5 : correction locale du sourire de Koffi livrée (`35f0f3ce`), 31 tests / 444 assertions verts. [Preuves et limites](qa/captures/campagne-2026-12-24/reprise18-koffi-visage/REVUE.md).

C6 — pagaie de Ndèye livrée dans `25d07221`, contacts / coque / eau et récupération revus, **20 tests / 499 assertions**, deux formats natifs. [Preuves et limites](qa/captures/campagne-2026-12-24/reprise18-chenal-pagaie/REVUE.md). Témoin continu C6 142 terminé, 109 repères ; prochain lot : soin de Mbanda.

C6 continu sur `25d07221` validé fonctionnellement et pagaie revue dans le parcours : 451,004 s, 109 repères, sauvegarde binaire identique au témoin. [Preuves](qa/captures/campagne-2026-12-24/reprise18-continuite-25d-c6/REVUE.md). Soin de Mbanda en prototype séparé ; aucune fusion.


### C7 — soin de l'apprenti, contacts de peau livrés

`0e25148b` / `93b0d5ae` / `c3be7313` : Abena se tourne avant le court trajet, presse les feuilles dans la main de l'apprenti avec deux doigts puis se retire. Les appuis sont calibrés sur les vrais triangles de peau ; aucun étirement d'os. La prise pleine paume est abandonnée après constat de traversées du pouce / des autres doigts. Effets, choix, 2D, passage rapide et reprises conservés. **71 tests / 1 105 assertions**, aucun échec ni erreur moteur ; quatre avertissements GUT numériques préexistants. Deux captures natives 1170/960 propres, geste et raccord relus. [Film, mesures et critique](qa/captures/campagne-2026-12-24/reprise18-soin-apprenti/REVUE.md).

C7 continu c3b validé après correction du recorder de fermeture : 236,436 s, 81 repères, journal propre et sauvegarde strictement identique au contrôle headless 93b, reconstruite dans Godot. Forge revue dans le parcours réel ; C7 2D natif complet propre, 36,614 s. C8 headless : **76 repères**, route du bois terminée, sauvegarde v8 reconstruite et arrivée C9 ; [contrôle et limites](qa/captures/campagne-2026-12-24/reprise18-controle-c3b-ch8/REVUE.md). La qualité visuelle du C8 n'est pas déduite de ce succès fonctionnel. Aucune fusion, aucune note 18 revendiquée.


### C8 — revue native actuelle

C8 continu c3b terminé depuis la vraie fin QA C7 : **340,098 s**, 76 repères, sources sans dérive, journal propre et sauvegarde strictement identique au contrôle headless, temps compris. [Extraits et critique initiale](qa/captures/campagne-2026-12-24/reprise18-continuite-c3b-ch8/REVUE.md). Le soin de l'enfant est raconté hors champ et le piroguier n'a pas de corps régional ; ces deux points sont traités avant d'étendre le lot. `b03f292d` rétablit le piroguier sans changer le récit : **7 tests / 1 520 assertions**, deux captures natives complètes 1170/960 propres, rumeur et raccords relus. Soin d'Ekok encore hors jeu livré, candidats refusés quand les cheveux masquent les mains ou le héros cache l'enfant au dialogue.


C8 — soin de l’enfant livré (`93e6323d`, correction caméra `1ed4967f`, tests `94cffce4`) : **15 tests / 2 007 assertions**, deux natifs ciblés 1170/960 propres et relus. Le premier cadre traversait Coumba et a été refusé, puis corrigé et protégé sur quatre arrivées. Continu 94 propre depuis la vraie fin QA C7 : **214,236 s / 75 repères**, état reconstruit et sauvegarde strictement identique au contrôle headless, temps compris. [Films, refus et limites](qa/captures/campagne-2026-12-24/reprise18-soin-ekok/REVUE.md). Jarres, nuit et blessés du camp restent ouverts ; aucun 18/20 automatique. Même branche / PR #431, sans fusion.


C8 — réserves visibles (`5e5a41e6`, `c0d4d02a`) : trois jarres dégagées, deux sentinelles armées qui gardent leur posture, inserts des deux didascalies et trajet conservé. **19 tests / 2 119 assertions**, plus **40 / 213** sur dialogues et distribution (un avertissement intentionnel), quatre natifs ciblés 1170/960 propres et relus. C8 bois natif **231,827 s / 75 repères**, sauvegarde strictement identique à 94 et reconstruite. Route paix headless **158,443 s / 104 repères**, reconstruite, après correction séparée du raccord QA `3e7887b9` (**11 / 56**). [Preuves, films, refus et limites](qa/captures/campagne-2026-12-24/reprise18-reserve-ekok/REVUE.md). La nuit trop diurne et le soin des blessés restent ouverts ; aucun 18/20 automatique. Même branche / PR #431, sans fusion.


C8 — nuit du camp livrée (`8c1d5816`) et identifiants de traduction protégés (`223fe037`) : **30 tests / 726 assertions** et **13 / 240** de traduction, fermetures QA propres après nettoyage explicite des lecteurs du banc. Deux natifs ciblés 1170/960 relus, puis paix native **253,541 s / 104 repères** et Bois headless **119,118 s**, sauvegardes finales strictement identiques aux témoins précédents. Nuit, carton du matin et retour au jour revus dans le parcours réel ; 2D native propre **44,121 s**. [Films, journaux et refus](qa/captures/campagne-2026-12-24/reprise18-nuit-camp/REVUE.md). Le soin des blessés et la peinture du batelier restent ouverts ; aucun 18/20 automatique. Même branche / PR #431, sans fusion.


C8 — soin du blessé joué (`c003d455`), raccord composé du carton (`fbe6c8e7`) : appui léger mesuré à **2,53 mm**, retrait et départ du patient, quatre approches à vitesse bornée. **58 tests / 1 155 assertions** sur c003 (quatre avertissements numériques GUT connus), **13 / 243** pour le raccord final. Deux natifs ciblés 1170/960 propres ; paix native finale **237,296 s / 104 repères**, sauvegarde identique à c003 ; Bois headless propre **125,281 s**. États comparés aux témoins : seuls **+13,5 / +13,417 s** de soin, checksum dérivé ; conséquences et statistiques conservées. 2D native propre **39,764 s / 57 sauvegardes relues** après fermeture explicite du banc, premier refus conservé. [Films, mesures et critique](qa/captures/campagne-2026-12-24/reprise18-soin-blesse-ekok/REVUE.md). Le corps blessé dédié reste une ressource à créer. Le contrôle C9 a ensuite révélé le Grand Silure sauté par une victoire du chapitre 6 : lot distinct en cours. Même branche / PR #431, sans fusion ; aucune note 18/20 automatique.


C8 — clôture du soin du blessé et des témoins : `a8977bc6` tient les vrais compagnons jusqu’à la fin des répliques, puis libère le tableau technique. **59 tests / 1 182 assertions**, huit scripts, réussis ; quatre avertissements numériques GUT connus, aucune erreur moteur ni fuite. Deux natifs ciblés 1170/960 propres et relus. Continu paix final a897 **239,247 s / 104 repères**, sauvegarde strictement identique à fbe et reconstruite v8 ; film relu aux contacts, au carton et aux réactions. [Preuves et limites](qa/captures/campagne-2026-12-24/reprise18-soin-blesse-ekok/REVUE.md). Les validations Bois et 2D fbe restent sourcées séparément. Corps blessé dédié manquant ; aucune note 18/20 automatique. Correctif Grand Silure C9 `19c1c0a7`, **12 tests / 46 assertions** sur commit figé ; parcours continu en cours. Même branche / PR #431, sans fusion.


C9 — Grand Silure `19c1c0a7` confirmé en vraie continuité : headless **168,119 s**, natif minimisé **332,882 s / 87 repères**, Grand Silure vaincu une fois, sauvegardes strictement identiques et reconstruites v8. **12 tests / 46 assertions** ; 2D native propre **58,916 s / 74 sauvegardes relues**, combat requis et gagné. Première capture refusée à sa limite QA, conservée séparément ; seconde prise propre. [Preuves et critique](qa/captures/campagne-2026-12-24/reprise18-fleuve-silure/REVUE.md). Revue de la rive et de la fin C9 : contacts coque / pagaie, chute masquée, pirogue funéraire absente, Étondè debout au lieu d’agenouillée et étreinte d’Akwa non jouée restent à traiter. Correction de la chute en cours, aucune note 18/20 automatique. Même branche / PR #431, sans fusion.


C9 — chute de Pa Eboa `a36d716e` : clip entier, support réel de peau, berge dégagée et caméra composée. **24 tests / 270 assertions** sur commit figé ; natif continu **254,147 s**, sources sans dérive et sauvegarde strictement identique à 19c. Deux captures ciblées 1170/960 relues. [Preuves, refus et limites](qa/captures/campagne-2026-12-24/reprise18-berge-pa-eboa/REVUE.md). Contacts coque / pagaie et funérailles encore ouverts ; aucune note 18/20 automatique. Même branche / PR #431, sans fusion.


C9 — coque et pagaie `baace323` : vraie paume contre vraie poupe (environ **3,8 mm**, aucun croisement sur 27 instants), même bateau transportant ses passagers, même pagaie guidée par deux mains. **12 tests / 998 assertions**, natifs ciblés 1170/960 propres et relus. C9 continu **257,956 s**, 12 373 sources sans dérive, sauvegarde strictement identique à a36. [Preuves, refus et critique](qa/captures/campagne-2026-12-24/reprise18-pirogue-rive/REVUE.md). Estoc / perche, réactions fines, aveu et funérailles restent à traiter ; aucun 18/20 automatique. Même branche / PR #431, sans fusion.


C9 — estoc de Modou et contrôle du soutien de nuque C3, source finale `93b6460b` : deux mains sur la lance, vrai contact au torse et fondu du raccord vers la chute ; main liée à la tête pendant la respiration. **61 tests / 2 330 assertions par profil haut et moyen** (quatre avertissements numériques GUT connus). C9 natif **267,232 s / 87 repères**, sauvegarde strictement identique à baace ; C3 headless **71,490 s**, natif **106,985 s / 78 repères**, sauvegardes strictement identiques. Sept textures GPU signalées à la fermeture C3, déjà présentes sur le témoin 6b4 : réserve maintenue. Patch intermédiaire du soin refusé puis corrigé, preuves conservées. [Films, mesures, refus et limites](qa/captures/campagne-2026-12-24/reprise18-estoc-nuque/REVUE.md). Perche en prototype distinct, réactions fines et funérailles ouvertes ; aucun 18/20 automatique. Même branche / PR #431, sans fusion.


C9 — perche tenue sur la vraie main et lâcher continu (`5651f150`) : contact peau–bois mesuré à 0,90–1,49 mm, aucun croisement des doigts ni traversée du corps contrôlée ; raccord de main et coude vers le clip, sans étirement. **65 tests / 2 826 assertions par profil haut et moyen**, quatre avertissements numériques GUT connus. Deux natifs ciblés 1170/960 propres et relus. C9 continu **265,612 s / 87 repères**, sauvegarde strictement identique à 93 ; 2D native propre **57,797 s**. [Films, mesures, refus et limites](qa/captures/campagne-2026-12-24/reprise18-perche-main/REVUE.md). Posture finale de Modou, réactions fines, aveu et funérailles restent ouverts ; aucun 18/20 automatique. Même branche / PR #431, sans fusion.


C9 — aveu d’Ekwalla (`a6474d47`) : couteau porté par la vraie main, interposition de Kamé, retour du même accessoire à la ceinture et témoins dégagés. Textes, choix et conséquences conservés. **81 tests / 3 408 assertions par profil haut et moyen**, quatre avertissements numériques GUT connus. Deux natifs ciblés 1170/960 relus, 243 images de contacts contrôlées par format, aucun croisement main/corps–couteau. C9 continu **268,117 s / 87 repères** : seuls +4,345 s de temps de jeu et le checksum diffèrent du témoin. 2D : premier arrêt refusé pour ressources retenues ; troisième passage propre **57,219 s / 74 sauvegardes relues**, après drainage prolongé du banc, sans correction de fuite du jeu revendiquée. [Films, mesures, refus et limites](qa/captures/campagne-2026-12-24/reprise18-aveu-ekwalla/REVUE.md). Funérailles et agenouillement restent ouverts ; aucun 18/20 automatique. Même branche / PR #431, sans fusion.


C9 — funérailles (`d091ea25` / `66c3c706`) : vraie pirogue fleurie en dérive, deux coques avec enfants et rameurs, gestes précédant les paroles, prises de pagaie reproductibles au chargement et pales sorties pendant la récupération. **103 tests / 4 181 assertions par profil haut et moyen**, quatre avertissements numériques GUT connus. Deux natifs ciblés 1170/960 propres et relus ; C9 continu **267,074 s / 85 repères**, sauvegarde strictement identique au témoin d091, 12 386 sources sans dérive. 2D native propre **56,546 s / 74 sauvegardes relues**. [Films, mesures, refus et limites](qa/captures/campagne-2026-12-24/reprise18-funerailles/REVUE.md). Chant / pleurs détaillés, silhouettes enfantines et agenouillement d'Étondè restent ouverts. Aucun 18/20 automatique. Même branche / PR #431, sans fusion.
