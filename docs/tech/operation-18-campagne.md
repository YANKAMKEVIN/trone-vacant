# Opération 18/20 — reprise de toute la campagne

Reprise autorisée le 30 décembre 2026. Même branche `codex/kelenga-arrivee-tribut`, PR #431, aucune fusion. Base de code : `5d6cbaac` ; documentation de livraison : `1ed05c56`. `origin/main` vérifié : `c1c889a6`, aucun nouvel apport distant depuis le lot Ngono. WIP coiffure et onze imports audio préservés.

## Méthode et condition de sortie

Chaque chapitre passe par une séquence jouée, une revue native, un registre de défauts reproduits, des correctifs avec tests et preuves, puis une reprise continue identifiée. Les anciennes critiques ne sont pas assimilées à des défauts actuels. Histoire, choix, identités, statistiques et fins conservés ; gros changements narratifs proposés séparément. Audio réservé à Kevin ; tests headless / Dummy, natifs minimisés / Dummy, volume système et sauvegarde personnelle préservés.

La grille reste : progression / confiance, UI / UX, DA / caméra, animation / combat, récit / émotion, chacun sur quatre points. Aucun score n’est déduit des tests. Un défaut majeur visible empêche de conclure à 18. Le jugement exige aussi une validation humaine du plaisir ; tactile, fluidité matérielle et son ne sont pas revendiqués par le banc.

## Registre de progression

| Segment | Prochain périmètre à revoir | État au départ de cette reprise |
|---|---|---|
| Prologue | Première minute, famille, mort de Nalé, mains / clé, pouvoir, séparation, accueil de Sika | Film continu courant en relecture ; Mère Aya absente du casting 3D et mains traversantes reproduites |
| 1 — Monts | Refuge, lance, entraînement, aveu, Cercle, épreuve et ellipse | Preuves historiques ; nouvelle revue continue requise |
| 2 — Guerrier | Ramata / Ngando, lettre, apprentis, Tidiane et départ | Nouvelle revue continue requise |
| 3 — Source | Rêve, premier soin, choix et ellipse | Premier soin livré / revu ; vérifier le reste de l’ensemble |
| 4 — Vallée | Digue, maladie, attaque et conséquences visibles | Reprendre les films après les modèles récents |
| 5 — Savanes | Arrivée / tribut / Assiatou, conseil, Massamba, puits et rêve | Nombreuses corrections antérieures ; aucune note 18 acquise |
| 6 — Lacs | Découverte, infiltration, Ébène, trahison et sortie | Revue actuelle des raccords / regards / actions |
| 7 — Collines | Bilé / apprenti, soufflet, registre, choix et serment | Reproduire les limites de contacts / outils / feux |
| 8 — Racines | Camp, Kassoum / Yandé, Zoa et conséquences | Revoir la lisibilité et le retour au contrôle |
| 9 — Fleuve | Akwa / Ékwalla, crue, funérailles et passage | Revoir les scènes avec les corps et décors actuels |
| 10 — Terres | Tamo, Bilong, crêtes, vision et serment | Soin de référence livré ; reste du chapitre à réexaminer |
| 11 — Gué | Duel, retrouvailles, clé, Kouassi et nuit | Revoir mains / eau / corps et transitions en contexte |
| 12 — Ralliement | Camp, rapports, Mariam / Aya, rassemblement | Revoir les réactions / accessoires et menus de voyage |
| 13 — Chambre | Infiltration, preuve, frères et sortie | Vérifier les gestes / objets et conséquences des loyautés |
| 14 — Siège | Brèche, pertes, être cher et accès au palais | Revue actuelle des réactions / armes et scènes de deuil |
| Palais / fins | Ngono, serment des jumeaux, Essomba, couronnement, exil, prix fort | Ngono / Essomba livrés avec limites artistiques ; fins à reprendre ensemble |
| Transversal | Menus, combat humain simulé par commandes, objectif / reprise, accessibilité et sauvegardes | 24 parcours / variantes exécutés : 23 verts, rouge C12 du conducteur corrigé et rejoué sur e1dba4fb ; ne remplace pas l’essai humain |

## Premier lot — prologue, constats effectivement reproduits

Film continu de référence `5d6cbaac`, 4 435 images à 8 images/s (simulation 24), profil QA isolé et muet : progression complète jusqu’aux premières répliques des Monts. Les 80 premières secondes correspondent à l’introduction, incluse. La cadence réduite ne permet pas de noter la fluidité d’une attaque rapide.

- Vers 520–525 s, Mère Aya parle mais n’existe pas dans `StoryCatalog.actors` ni la distribution exclusivement 3D des Portes. Le moteur filme Alma à sa place et laisse une partie de Fatou coupée sur le bord. Ajouter le corps canonique disponible, cadrer et relire le vrai dialogue.
- Les choix de main utilisent des repères osseux proches, mais la mesure indépendante de peau trouve des traversées : Nalé 8–14 croisements, Alma 9–12 aux trois instants contrôlés. Les repères ne suffisent donc pas. Corriger sans changer choix / conséquence / durée, puis contrôler approche et retrait.

Les limites de fermeture du lot précédent (textures / ObjectDB), les expressions stylisées et l’animation de chute restent ouvertes. Le dernier lot Ngono n’est pas assimilé à une validation artistique de toute la campagne.


## État fonctionnel du redémarrage

Les 24 départs / variantes du manifeste ont été exécutés sur `5d6cbaac` : **23 réussites / un échec**, en 1 182,36 s réelles, sources inchangées après les parcours. Ce sont des départs QA indépendants ; aucune traversée d’un seul tenant de la campagne n’est déduite. Le seul échec concerne le conducteur après le tombeau d’Aya au chapitre 12 : geste déjà réussi, mais retour insistant vers son ancien point. Correction séparée **e1dba4fb**, 19 tests / 74 assertions, puis C12 complet sur 13 549 fichiers figés, **23,58 s**, vert. Les résultats bruts antérieurs sont conservés dans `reprise18-etat-initial/`.

La qualité artistique reste à revoir chapitre par chapitre. Ce contrôle ne juge ni plaisir du combat, ni émotion sonore, ni fluidité réelle sur téléphone.

## Continuité du premier lot

`1548593a` : prologue → C1 → C2 sans réinitialisation, 206 repères, trois phases vertes et 13 578 fichiers figés sans dérive après exécution. Capture native minimisée / muette, 8 images/s pour une simulation à 24 Hz ; ce contrôle ne démontre pas la fluidité réelle. Premières images C1 : blancs de Sékou trop forts, gestes d’accueil seulement décrits, forêt géométrique. Revue intégrale encore en cours ; preuves `reprise18-continuite-1548/`. Le second contrôle des 24 parcours a révélé une omission d’objectifs secondaires du conducteur C10 : diagnostic en cours, exigences conservées.

## Conducteur C10

Point du secret trop près du bord de son rayon après le retrait animé de la Pierre. Marge de trajet corrigée dans le manifeste et son générateur ; exigences conservées. Régression unitaire reproduite, **20 tests / 79 assertions** verts, puis C10 complet **87,89 s** vert avec secret et trois feux. Preuves `reprise18-conducteur-secret/` ; confirmation figée à exécuter.

## Second contrôle de campagne clos

`1548593a`, 24 parcours indépendants en 1 271,785 s réelles : **23 verts / C10 rouge**, 13 578 fichiers sans dérive. C12 corrigé passe. Rapport brut `reprise18-controle-1548/`. C10 seul rejoué après correctif sur **8123b471**, 13 609 fichiers sans dérive, **108,30 s**, vert avec secret et trois feux. Il ne s’agit pas de 24 parcours réexécutés sur un même nouveau commit. Les trois sauvegardes de la continuité prologue → C1 → C2 ont été décodées par SaveEnvelope puis reconstruites par GameState ; clés et progression présentes.

## Revue du Cercle : prototype rejeté

Dans C1 à 750 s, l’insert de l’inscription vise la face vide de la stèle. Un axe rapproché a été essayé ; un texte géométrique projeté sur la pierre a été généré, mais reste typographique et masqué par les losanges / veine. **Prototype rejeté**, aucune modification de cette scène livrée ; fabrication et vues conservées localement dans `build/reprise18/rejected-inscription/` et `/private/tmp/codex-inscription-v3/`. Ressource à produire : véritable gravure enfantine sur une face dégagée, avec caméra de lecture dédiée puis raccord à « Père… ». Ne pas confondre ajout de géométrie et qualité artistique. Revue espacée C1 complétée par les images 500/550/600/650/700/750/800/850 s ; ce n’est toujours pas une revue du film image par image.

Demandes artistiques précises préparées : `docs/art/brief-monts-objets-emotion.md` (gravure enfantine dédiée, puis bol et couverture avec contacts réels, budgets et preuves Godot). Ces ressources manquantes ne bloquent pas la revue des autres séquences.

## Chapitre 2 — confidences de Tidiane

Bustes des trois interactions orientés vers Kamé ; corps de veille aligné au dernier dialogue, supprimant le saut de 1,414 m. Portraits / doute lisibles pour les indices 1 et 3, plan plus large conservé sur le charbon ; textes / deux souvenirs / indices inchangés. **25 tests / 414 assertions** normaux, **2 / 168** hauts verts ; reprises sérialisées et mouvements réduits, deux formats. C2 3D **41,24 s**, 2D **12,06 s**, verts. Film construit des trois confidences revu, continuité figée à suivre. Preuves `reprise18-tidiane-veille/`. Essais de forge non retenus ; aucun 18 automatique.

## Continuité du lot Tidiane

**1fae3b37** figé, **13 634 fichiers sans dérive**, reprise du point QA de fin C1 (`1548593a`) puis C2 → C3 sans réinitialisation, **549,605 s réelles**, deux phases vertes, 163 repères, vitesse normale et aucune cinématique passée. Question / doute de Tidiane revus en contexte. Fin C2 identique à la précédente hors temps joué +0,141667 s ; reconstruction des enveloppes à compléter. Preuves `reprise18-continuite-1fae/`. C3 à relire aux moments critiques.

## Chapitre 3 — accueil à la Source

Ndèye orientée vers Sika au lieu de parler par-dessus l’épaule, clef locale de portrait plus douce / moins jaune ; scènes et conséquences inchangées. **24 tests / 12 924 assertions** normaux, **1 / 22** haut verts ; C3 3D **45,10 s**, C4 3D **54,95 s**, C3 2D **8,56 s**, verts. Vues d’accueil, Bassin, soir / nuit relues ; candidats à confirmer en continuité. Preuves `reprise18-source-accueil/`. Deux sauvegardes de la continuité `1fae3b37` reconstruites, niveaux / clés intacts.

Prochain défaut reproduit en contexte C3 : le texte dit qu’Aya soulève le cordon alors qu’elle reste à environ 4,6 m de Sika. Traiter approche, demi-clé, contact, retrait et reprise, sans modifier l’histoire. Le réveil reste une autre scène à incarner ; il n’est pas assimilé à un geste terminé.

## Raccord des prises du héros — 30 décembre

Défaut reproduit dans le prototype Aya / clé : la suppression du premier tableau pendant son signal empêchait le geste suivant. Suppression différée, régression avant / après rouge puis verte ; 4 tests / 31 assertions en 2,754 s, profil QA réellement créé et fermeture sans avertissement dans cette reprise. Le premier lancement dont le profil était refusé par le sandbox est conservé comme historique, sans servir de preuve finale. [Preuves](../qa/captures/campagne-2026-12-24/reprise18-raccord-prises/REVUE.md). La rencontre Aya / Sika reste en chantier, sans conclusion de qualité acquise.

## Source — continuité figée `93ea335f`

C3 → C4 terminé sans réinitialisation : 13 670 sources / assets figés sans dérive, progression verte, 179 repères, 634,265 s réelles. Deux sauvegardes reconstruites ; Sika niveau 7, équipe conservée après le retour à Kamé. Le départ direct QA ne sème pas le drapeau de demi-clé : ne pas assimiler cette absence à une perte de sauvegarde. Fermeture native : 7 textures, non corrigée. [Revue ciblée et données](../qa/captures/campagne-2026-12-24/reprise18-continuite-93ea/REVUE.md).

Ndèye confirme son nouveau portrait dans le parcours. Le film a aussi reproduit le manque de contact Aya / clé (lot en cours), les soins de Kossa seulement décrits et le tombeau sans lambeau visible / départ joué. Les appuis couchés de Ndèye requièrent une mesure du dos et des vêtements : enveloppe Spine jusqu’à −7,61 cm, semelles au moins à +3,15 / +5,24 cm. Ne pas modifier ce tableau avant d’isoler les vrais contacts et de protéger le premier soin déjà réalisé. Aucun de ces segments n’acquiert une note 18 par la seule progression verte.

## Source — Aya / demi-clé jouée

La rencontre intègre l’approche adaptée au vrai départ, le corps d’Aya vers l’enfant, une seule moitié de clé et son cordon, le premier mot en contrechamp, une réaction puis un retrait monté hors champ. Textes / effets narratifs préservés, didascalie conservée pour 2D et mouvements réduits. Reprises anciennes et caméra de réponse restaurées.

10 tests / 255 assertions en 10,775 s ; haut 4 / 193 en 10,561 s (recoupement), verts. Contacts de peau mesurés à 2,48–2,52 mm, aucune intersection aux moments testés. Deux formats natifs figés, 755 images chacun / 24 Hz, sans son. GUT haut ferme avec 8 instances / 2 ressources non attribuées ; journaux natifs ciblés propres. C3 3D 51,97 s, C4 3D 56,92 s, C3 2D 9,16 s, verts. [Revue et limites](../qa/captures/campagne-2026-12-24/reprise18-aya-cle/REVUE.md).

L’idle reste incliné et le sourire stylisé. La remise de la clé est traitée par montage, sans simulation de tissu revendiquée. Prochaine vérification : parcours natif continu sur le commit livré, avec véritable voyage vers Ahou ; ensuite appuis couchés de Ndèye, réveil, puis Kossa / tombeau. Aucun passage automatique à 18/20.

## Aya — raccord contrôlé sur `34be896b`

La nouvelle continuité depuis la vraie sauvegarde QA de fin C2 est terminée : C3 → C4 verts, 13 730 fichiers figés sans dérive, 173 repères, 592,217 s réelles. Demi-clé et équipe de Sika conservées dans les deux sauvegardes reconstruites ; fin C3 identique à `1fae3b37` hors temps +11,155 s. Revue native ciblée du Bassin jusqu’au retour à l’exploration puis à Ahou : raccord confirmé. Fermeture 7 textures, non corrigée. [Preuves](../qa/captures/campagne-2026-12-24/reprise18-continuite-34be/REVUE.md). À ce stade historique, les appuis couchés de Ndèye restaient au stade de recherche ; voir le lot suivant pour la correction et ses limites.


## Lot suivant — Ndèye, vrais appuis et contournement de la tête

Les mesures indépendantes reproduisaient un fourreau dorsal 7,6 cm sous le terrain et des pieds 3,2 / 5,2 cm au-dessus. La nouvelle posture repose sur ses surfaces réelles ; la main gauche soutient la nuque puis revient au sol pour le relevé. Contacts de chaque bras indépendants, orientation du coude et des doigts contrôlée durant le trajet. Le bras droit cesse de viser le chien après la morsure. Le contrôle intermédiaire a rejeté deux trajectoires qui traversaient le sol ou le crâne.

La revue native a ensuite révélé le pied de Tano sur la main libre : placement corrigé en restant près de Ndèye, sans rupture lors de la fuite ou du retour. Vérification des arêtes et distances entre les deux personnages. Au total, 17 instants de chute et 14 de récupération contrôlent les surfaces ; 11 instants supplémentaires contrôlent la séparation avec Tano. Aucun changement de récit, récompense ou choix. Six prises de la Gorge modifiées, dont trois uniquement pour conserver le nouveau placement du témoin.

Le lot conserve une limite artistique explicite : basculement encore raide et chevilles à affiner ; pas de note 18/20. [Preuves, tests et critique](../qa/captures/campagne-2026-12-24/reprise18-ndeye-appuis/REVUE.md). [Brief de ressource précis](../art/brief-ndeye-chute-recuperation.md). Après la validation ciblée, vérifier la continuité réelle sur le commit livré, puis poursuivre le réveil et les soins de Kossa / le tombeau.

Validation du lot : `8c056175` puis `1de4c75c`. **55 tests / 1 420 assertions**, 67,353 s ; géométrie basse et haute **4 / 370** chacune (recoupement), 24,612 / 35,795 s, journaux finaux propres. Deux captures natives silencieuses figées : chute 260 images, soin/récupération/dialogue/fuite 653, arrêts QA volontaires. Les six sources de production correspondent au runtime livré ; WIP coiffure et onze imports intacts. Les captures ne remplacent pas le parcours réel sur `1de4c75c`.


### Complément de revue — arrivée de Tano (`1185cb7b`)

Le témoin passait dans Sika pendant sa course : 11,2 cm entre racines / 409 traversées d’arêtes à 4 s, reproduits avant correction. Trajet extérieur, rotation puis agenouillement raccordés ; zéro traversée aux douze instants contrôlés, distance minimale 63,8 cm. **56 tests / 1 469 assertions**, 69,107 s, puis contrôle de main densifié **4 / 386**, 14,427 s, verts. Capture native construite 260 images, 13 782 fichiers figés sans dérive, revue comparative. [Preuves](../qa/captures/campagne-2026-12-24/reprise18-tano-trajet/REVUE.md). Parcours continu C3 → C4 lancé sur `1185cb7b` ; résultat en attente. La didascalie de chute après le geste reste à reprendre ; aucune note 18.


## Raccord narratif et clôture des parcours — 1cb6938d / 1185cb7b

La chute montrée en entier enchaîne maintenant sur l’appel de Tano ; description complète dans l’historique, en 2D, mouvements réduits, passage rapide et ancienne reprise sur la légende. **9 / 28** ciblés, puis **61 tests / 1 501 assertions**, 72,793 s, verts. Capture native du vrai panneau : premier appel à l’image 202, 260 images, 13 799 fichiers figés. Quatre objets / une ressource à la fermeture, non attribués. C3 2D complet **11,16 s**, vert, six objets à la sortie.

La continuité native **1185cb7b** est terminée : C3 → C4, 173 repères, **613,225 s**, 13 782 fichiers sans dérive ; deux sauvegardes **identiques octet pour octet à 34be896b**, temps compris. Clé et équipe conservées, Sika 7 puis 13 rangée après C4, Kamé actif. Sept textures à la fermeture. [Revue native et défauts C4](../qa/captures/campagne-2026-12-24/reprise18-continuite-1185/REVUE.md).

Le dernier raccord narratif est vérifié séparément en C3 continu **headless 1cb6938d**, vraie fin C2 : **122,537 s**, 78 repères, 13 799 fichiers sans dérive, état hors temps identique, delta −21,536667 s (texte et cadences différentes). Vérification fonctionnelle distincte d’un film, enveloppe/GameState relus. Le premier post-traitement appelait le mauvais vérificateur de film ; les champs de cadence nominale 24 du conducteur ne décrivent pas un rendu, absent, moteur headless lancé à 60. [Détails et limites](../qa/captures/campagne-2026-12-24/reprise18-chute-narration/REVUE.md).

La revue actuelle reproduit les soins de Kossa seulement décrits, une mère portée par le modèle enfant de Mariam, et le tissu / départ au tombeau absent. Priorités suivantes : cohérence adulte de la mère, puis un soin réellement incarné ; les ressources de chute restent demandées séparément. Aucune note 18 acquise.


## Kossa — mère adulte et garde-fou QA

`c6be6809` : corps adulte, texture existante compatible, peau acajou conservée, regard vers Sika ; comparatif natif construit relu. 54 tests / 4 576 assertions, puis C4 complet depuis la vraie fin C3 : 84,367 s, 94 repères, sauvegarde reconstruite, 13 839 fichiers sans dérive. Les soins restent à jouer. En 2D, 94 erreurs de matériau sans rendu identiques avant/après ; parcours natif minimisé 36,662 s sans ces erreurs. Le banc QA refuse maintenant les erreurs moteur génériques, avec régression dédiée (11 tests Python verts). [Preuves, journaux et limites](../qa/captures/campagne-2026-12-24/reprise18-kossa-mere/REVUE.md). Prochain lot : Adjo, contact et réaction réellement visibles.


## Kossa — soin d’Adjo incarné (`7ccec2d7`)

Écoute, arrivée sans demi-tour au milieu d’un pas, contacts réels des deux paumes, réaction, lueur localisée et retrait ; témoins installés hors des mains, puis réponse de Ndèye avec regard détourné. Effets canoniques et sauvegardes / reprises préservés, description maintenue pour les variantes non vues. Options de doigts, orientation et rythme livrées séparément. 25 tests / 644 assertions ; haute qualité 4 / 517 (recoupement), verts. Deux formats natifs de 533 images, 13 863 fichiers sans dérive ; 4 objets / 1 ressource à la fermeture du format étroit, non attribués. [Revue et vidéo](../qa/captures/campagne-2026-12-24/reprise18-adjo/REVUE.md). Le premier test de libération oubliait la fin d’image différée : conducteur corrigé et contrôle des vrais modèles maintenu. C4 natif continu terminé : 321,161 s, 93 repères, état final identique à C6 hors temps +8,5 s, clé et équipe relues ; 7 textures à la fermeture non corrigées. C4 2D natif 35,603 s, 40 sauvegardes relues, journal propre. [Revue ciblée et prochains défauts](../qa/captures/campagne-2026-12-24/reprise18-continuite-7c/REVUE.md). Prochaines lacunes : deux autres malades, pivots / rire spécifiques, tissu et départ du tombeau. Pas de note 18 déduite des tests.

## Kossa — enfant visible, canalisation et retour au repos (`ed1d15a8`)

Le fils décrit par sa mère existe maintenant dans le lieu, sur une natte calibrée et dégagée des herbes. Son repos est restauré après le récit et au rechargement, sans recruter de personnage ni changer le compteur / les gains. Approche depuis le vrai départ, détour autour du lit et de la mère, canalisation lumineuse explicitement à distance, réveil, réaction sobre de la mère et retrait de Sika. Le vrai visage de Ndèye est cadré au-dessus du panneau pour la réplique suivante. L’appui de tête, qui traversait le terrain de 4,58 cm, est mesuré maintenant à 26,12 / 22,31 mm au niveau de la natte.

Commits distincts : `479184d7` (accessoire transmis), `41b13d73` (dégagement des plantes sans déplacer les voisines), `655140ee` (patient au repos / reprises), `25a43397` (contournement), `1865304e` (réveil synchronisé), `ed1d15a8` (scène). **47 tests / 1 052 assertions**, 120,604 s, sources figées sans dérive ; cadres réels en deux formats, progression / 2D / anciennes reprises / passage rapide / mouvements réduits / corps réels et régressions existantes compris. Deux bancs natifs complets, **604 images chacun**, journaux propres ; aucun avertissement global de campagne déclaré corrigé. Données / code / traductions / droits : **2 131 / 1 915 ≤400 lignes / 5 036 / 2 925 assets**. [Revue et film](../qa/captures/campagne-2026-12-24/reprise18-enfant/REVUE.md), [brief artistique](../art/brief-kossa-patients.md).

C4 2D natif minimisé terminé sur `ed1d15a8` : **95,501 s réelles**, progression réussie, **41 sauvegardes relues**, 13 925 fichiers sans dérive, aucune erreur de matériau / script. La traversée continue C4 3D depuis la vraie fin QA C3 est terminée sur `ed1d15a8` : **446,972 s**, **92 repères**, **19 620 images**, 13 925 fichiers sans dérive, état final identique à 7c hors temps +10,416667 s ; clé et équipe relues. Sept textures GPU à la fermeture. [Revue ciblée](../qa/captures/campagne-2026-12-24/reprise18-continuite-ed1/REVUE.md). Le vrai départ révèle un plan d’entrée coupant Sika : correction de cadrage en cours, premier élargissement trop lointain rejeté. Prochains lots : sœur / tisane, harmonisation du regard fin de Ndèye dans les trois ordres de soins, puis tissu et départ d’Aya au tombeau. Enfant / vêtements / marche et expressions restent génériques : aucun 18/20 déduit des tests. Main distant revérifié : `c1c889a6`. WIP coiffure et onze imports audio préservés ; même branche, aucune fusion.

## Kossa — cadrage du vrai départ (`a21f0423`)

Le parcours continu avait révélé Sika coupée à l’entrée. Un simple éloignement a été rejeté à la revue : mère / enfant trop petits, visage sous le bouton d’historique. Le recentrage optionnel garde maintenant les trois visages au-dessus des contrôles, avec les points du patient couché ; les plans non déclarés restent inchangés. **51 tests / 1 733 assertions**, 144,879 s, 13 980 fichiers figés sans dérive ; deux natifs complets de 638 images, vus depuis le départ éloigné. [Comparaison et limites](../qa/captures/campagne-2026-12-24/reprise18-cadrage-kossa/REVUE.md). Nouveau C4 continu sur `a21f0423` lancé ; pas encore validé. Sœur / tisane ensuite, même branche et aucune fusion.

### Parcours continu C4 après recentrage — a21f0423

Terminé en 422,088 s réelles : 92 repères, 19 620 images, 13 980 fichiers figés sans dérive. Sauvegarde finale strictement identique à ed1d15a8, temps compris ; enveloppe et état reconstruits. Revue ciblée : Sika reste dans le cadre dès la première réplique de la mère. Sept textures GPU historiques signalées à la fermeture, non corrigées. [Preuves et limites](../qa/captures/campagne-2026-12-24/reprise18-continuite-a21/REVUE.md). Le prototype du soin de la sœur reste hors production tant que les contacts ne sont pas crédibles.

### Sœur de Kossa — repos persistant

La patiente existe avant/après le soin et au rechargement, sur natte / coussin existants ; les drapeaux et récompenses sont inchangés. **11 tests / 194 assertions**, 9,706 s ; 14 015 fichiers figés sans dérive. Appui de tête réel à moins de 6 mm et aucune traversée avec le coussin, deux états natifs relus. [Preuves et critique](../qa/captures/campagne-2026-12-24/reprise18-soeur-repos/REVUE.md). Le soin joué / la tisane restent en prototype ; ne pas confondre ce repos validé avec la scène complète.


## Kossa — soin de la sœur (`954c766e`)

Tisane au chevet, approche adaptée aux témoins réels, contacts stabilisés, ouverture des yeux, pivot avant remontée et repos final cohérent. Quête / texte / 2D / reprises préservés. **51 tests / 3 247 assertions**, 170,267 s ; 14 032 fichiers figés sans dérive. Revue du film et deux formats natifs, plus arrivée nord avec recul conditionnel de Tano. [Preuves et limites](../qa/captures/campagne-2026-12-24/reprise18-soeur/REVUE.md). Des avertissements de fermeture restent à attribuer ; parcours continu source 954 en cours. Prochain lot : tissu et départ d’Aya, sans dévoiler l’identité de la pèlerine. Aucune note 18 déduite des tests.


C4 continu terminé sur `954c766e` : **364,533 s réelles / 2 461,350 s simulées, 91 repères, 19 696 images**, 14 032 fichiers sans dérive. État final identique à a21 hors temps +9,535 s, enveloppe et état relus. C4 2D natif : 40 sauvegardes relues, aucune erreur de script / matériau. Sept textures GPU historiques à la fermeture du continu. [Preuves et critique](../qa/captures/campagne-2026-12-24/reprise18-continuite-954/REVUE.md). Le tissu et le départ d’Aya sont absents des plans actuels : prochain lot, sans toucher aux prises de gravure du chapitre 12.


## Tombeau C4 — tissu visible et départ d’Aya (`c3a837ac`)

Accessoire original indigo / or pâle (`989dcc45`), portage depuis les paumes réelles / deux coins distincts / correction locale par instance (`57390c4f`), puis découverte, ramassage, arrivée, dialogue, transmission et départ (`c3a837ac`). Le film a révélé une image de transfert incorrecte malgré un test de repère vert : les transformations des maillages sont désormais publiées avant le rendu. Anciennes reprises, geste passé, mouvements réduits et 2D conservent leurs descriptions / conséquences. Mystère du nom préservé ; prises de gravure C12 inchangées.

**25 tests / 459 assertions** ciblés, puis **81 / 3 926** élargis, 14 038 fichiers figés sans dérive. Deux natifs construits, **1 288 images** chacun, 1170×540 / 960×540 ; film silencieux revu par échantillonnage et transfert contrôlé sur les images consécutives. [Preuves, défaut rejeté et critique](../qa/captures/campagne-2026-12-24/reprise18-tombeau/REVUE.md), [fonctionnement réutilisable](etoffes-interpretees.md). Continuité C4 et 2D complètes lancées sur le commit livré, pas encore validées. Une première capture continue utilisait un ancien dossier : conducteur interrompu / corrigé, exécution exclue des résultats. Tissu encore lisse, doigts stylisés, Vision / terre du tombeau à mieux matérialiser ; aucun 18/20 automatique. Suite : conclure cette validation puis revue actuelle du C5, avant de corriger les défauts réellement reproduits.


### Clôture de la validation C4 sur `c3a837ac`

Continuité depuis la vraie fin QA C3 terminée : **417,690 s réelles / 2 478,267 s simulées**, **90 repères / 19 831 images**, 14 038 sources figées sans dérive. Sauvegarde identique à `954c766e` hors temps **+16,916667 s** ; enveloppe et état relus, clé / équipe Sika niveau 13 conservées, Kamé actif aux Savanes. Sept textures GPU historiques à la fermeture. C4 2D natif minimisé : **36,773 s / 40 sauvegardes relues**, aucune erreur de script ou matériau. [Preuves continues et critique](../qa/captures/campagne-2026-12-24/reprise18-continuite-c3a/REVUE.md). Le coffre suivant montre encore surtout Sika et un bandeau d’objectif précédent reste temporairement sur la Vision : défauts distincts du transfert livré. Prochaine passe C5 : échange avec Assiatou trop incliné, jeu de Koffi trop expansif, capuche absente à documenter sans changer la réplique canonique.


## C5 — Assiatou / Koffi : jeu retenu, pas de réécriture (`fdc42833`, `1b6f914a`)

La revue actuelle reproduit tête trop baissée de Kamé, grands gestes de Koffi pendant un avertissement et coiffe coupée. Métadonnées par réplique corrigées, plans intermédiaires et cadrage étroit repris sans changer un mot, un choix ou une conséquence. **33 tests / 197 assertions**, parcours ciblés natifs en deux formats, sauvegardes strictement identiques au témoin c3a. C5 2D complet justice : **55 sauvegardes relues**, journal sans erreur de script / matériau. [Preuves, films et critique](../qa/captures/campagne-2026-12-24/reprise18-c5-retenue/REVUE.md). Le C5 complet 3D depuis la vraie fin QA C4 est en cours sur fdc ; ne pas le confondre avec le parcours ciblé. Sourire de base de Koffi / freinage d’entrée du héros restent à corriger ; capuche absente [documentée séparément](../art/brief-kame-capuche-kelenga.md). Aucun 18/20 déduit de ces contrôles.


### C5 continu clos — succès fonctionnel, rendu non admis

Sur `fdc42833`, vraie fin QA C4 : **841,093 s réelles / 3 767,700 s simulées**, 74 repères / 30 146 images, 14 038 sources sans dérive. Fin justice / Nafi / Vent / province / clé et équipe Sika 13 reconstruits. Un timeout Metal de capture et sept textures à la fermeture empêchent de valider le film global. [Bilan et extrait relu](../qa/captures/campagne-2026-12-24/reprise18-continuite-fdc/REVUE.md). Le vérificateur refuse désormais les erreurs moteur génériques, avec régression rouge avant / verte après ; la compilation a aussi son [lanceur obligatoirement isolé](qa-profils-captures.md). 24 tests Python QA verts. Un contrôle de compilation non isolé est exclu et signalé, sans prétendre une absence de lecture personnelle ; aucune scène ni écriture de sauvegarde n’a été déclenchée par ce contrôle. Captures natives séquentielles ensuite.

C5 — `35f0f3ce` : repos local de la bouche de Koffi, 31 tests / 444 assertions verts ; deux natifs construits 1170/960 examinés. Preuves : [revue du visage](../qa/captures/campagne-2026-12-24/reprise18-koffi-visage/REVUE.md). La capuche et le freinage à l’arrivée restent ouverts ; aucun 18/20 revendiqué.

C6 — `25d07221` : pagaie tenue par les deux paumes, coups raccordés à l’eau et au bord de coque, récupération et variante de pirogue sans perche statique. **20 tests / 499 assertions**, deux natifs naturels 943 images / 1170 et 960, reprise du contrôle examinée ; contrôle 2D relancé propre. [Preuves et essais refusés](../qa/captures/campagne-2026-12-24/reprise18-chenal-pagaie/REVUE.md). [Témoin C6 continu 142](../qa/captures/campagne-2026-12-24/reprise18-continuite-142-c6/REVUE.md) : 439,727 s, 109 repères / 27 753 images, sauvegarde reconstruite ; revue partielle révèle soin de Mbanda, Sadio, identité Owona, sauvetage et étreinte à reprendre. Nouveau continu `25d07221` terminé : 451,004 s, 109 repères / 27 753 images, journal propre et sauvegarde strictement identique au témoin 142, temps compris. [Preuves](../qa/captures/campagne-2026-12-24/reprise18-continuite-25d-c6/REVUE.md). Aucun 18/20 déclaré.

C6 continu après `25d07221` terminé : **451,004 s**, 109 repères / 27 753 images, 14 052 sources sans dérive, journal propre. Sauvegarde binaire strictement identique au témoin 142, temps compris ; pagaie revue aussi dans le vrai parcours (32–39 s). [Preuves continues](../qa/captures/campagne-2026-12-24/reprise18-continuite-25d-c6/REVUE.md). Aucun 18/20 automatique ; soin de Mbanda en prototype isolé.

C6 — [Soin de Mbanda intégré](soin-mbanda.md) : patient persistant, contournement, paumes sur la peau, lueur, retrait / relevé et remise du linge ; 27 tests / 2 519 assertions, six scripts, sans erreur ni orphelin. [Prototype antérieur et essais refusés](../qa/captures/campagne-2026-12-24/reprise18-mbanda-prototype/REVUE.md) conservés. Captures définitives et continu sur commit en cours de validation. [Brief du corps enfant Sadio](../art/brief-sadio-mbanda.md) livré séparément.

C6 — Mbanda livré sur `e0e0df08`, après témoins / deux relais de caméra / marque selon LOD. **42 tests / 474 assertions**, deux captures complètes 1170/960 de 2 259 images, source sans dérive, contrôle et patient persistant. [Film et limites](../qa/captures/campagne-2026-12-24/reprise18-mbanda/REVUE.md). [Continu 60c](../qa/captures/campagne-2026-12-24/reprise18-continuite-60c-c6/REVUE.md) : succès fonctionnel, état conservé hors temps, 2D 57 sauvegardes ; défaut artistique de caméra révélé, corrigé ensuite. Nouveau C6→C7 sur e0e en cours. Aucun 18/20 automatique.

C6 / C7 — `f55d73de` garde le vrai corps et la peinture d'Owona sur ses trois profils ; [6 tests / 35 assertions et deux natifs construits](../qa/captures/campagne-2026-12-24/reprise18-owona-identite/REVUE.md). Chaîne e0e C6→C7 headless réussie, C7 natif terminé (81 repères, 35 976 images) ; [revue initiale](../qa/captures/campagne-2026-12-24/reprise18-continuite-e0e-ch7/REVUE.md). `2342311f` corrige l'arrivée sur foyer, l'apprenti absent le soir et les ouvertures Abena / Kalla : [17 tests / 253 assertions, deux natifs construits 1170/960, film et critique](../qa/captures/campagne-2026-12-24/reprise18-abena-raccord/REVUE.md). Contrôle et continu sur commit relancés. Visage / main / lame / forge / registre / serment à poursuivre, aucun 18/20.

C7 — [continu 234](../qa/captures/campagne-2026-12-24/reprise18-continuite-234-ch7/REVUE.md) propre, 483,205 s / 81 repères, sauvegarde strictement identique à e0e et reconstruite. `3bce94b5` suit le même apprenti au soir et à la forge : [18 tests / 258 assertions, deux natifs construits 2 953 images, film et critique](../qa/captures/campagne-2026-12-24/reprise18-apprenti-continuite/REVUE.md). [Contrôle complet 28ab](../qa/captures/campagne-2026-12-24/reprise18-controle-28ab-ch7/REVUE.md) propre, 117,084 s, conséquences conservées et reprise réelle avant soin. [Brief de ressource Seydou](../art/brief-lame-seydou-sombe.md). Main / lame / soufflet / registre / marteau / corde restent ouverts. C6 final en natif relancé, aucune note 18 revendiquée.

### 31 décembre — fermeture du contrôle continu Mbanda

[C6 final](../qa/captures/campagne-2026-12-24/reprise18-continuite-3bce-c6/REVUE.md) : 427,265 s, 108 repères / 27 845 images, reprise C5 réelle, source 3bce sans dérive, sauvegarde strictement identique à 60c et reconstruite. Soin / linge / regards / relais combat / Owona relus dans le parcours. C6 complet 2D sur runtime identique 28ab : 35,588 s, bot réussi, journal propre. Les limites de doigts, visages, éclairage, passants et poteau restent consignées. Le prochain lot C7 travaille le soin de la main : première mesure de prototype refusée malgré une IK correcte, car le centre de paume ne prouve pas le contact de peau. Aucun prototype intégré sans revue native.

### C7 — contact de soin : diagnostic visuel conservé

[Prototype hors jeu refusé](../qa/captures/campagne-2026-12-24/reprise18-apprenti-contact-prototype/REVUE.md) : les centres osseux convergent mais la peau se traverse ; la variante doigts étendus produit une main trop verticale. Aucun geste ajouté au jeu. Les captures, mesures et prochaine procédure de calibration sont conservées pour reprendre sans confondre convergence numérique et contact crédible. La reprise réelle de forge, les conséquences et les corrections d’identité / humeur déjà livrées restent intactes.


### C7 — soin de l'apprenti intégré ; C8 engagé

`c3be7313` clôt le geste ciblé : deux pulpes mesurées sur la peau, herbe originale dans la paume offerte, courte approche précédée de sa rotation, retrait / regard / vrai panneau raccordés. **71 tests / 1 105 assertions** réussis, deux natifs ciblés 1170/960 propres ; [preuves, refus et limites](../qa/captures/campagne-2026-12-24/reprise18-soin-apprenti/REVUE.md). Continu C7 c3b final propre après correction du recorder : 236,436 s / 81 repères, forge revue en contexte et sauvegarde strictement identique au contrôle headless 93b, reconstruite. C7 2D natif propre, 36,614 s ; essai headless Dummy refusé pour erreurs de matériau. C8 route bois contrôlé et reconstruit ; [bilan fonctionnel](../qa/captures/campagne-2026-12-24/reprise18-controle-c3b-ch8/REVUE.md). Prochaine revue native : Ekok, soin de l'enfant et camp, en préservant les animations déjà présentes.


C8 — [traversée native c3b et critique initiale](../qa/captures/campagne-2026-12-24/reprise18-continuite-c3b-ch8/REVUE.md) : **340,098 s / 76 repères**, journal propre, sauvegarde strictement identique au témoin headless. Film filtré sur les scènes et brefs raccords, pas un enregistrement de tous les déplacements ; limites de cadence explicites. Piroguier régional rétabli dans `b03f292d`, 7 tests / 1 520 assertions ; deux captures finales ciblées 1170/960 propres et relues. Le soin de l'enfant reste en prototype, pas annoncé intégré sur des mesures seules.


C8 — soin de l’enfant livré (`93e6323d`, correction caméra `1ed4967f`, tests `94cffce4`) : **15 tests / 2 007 assertions**, deux natifs ciblés 1170/960 propres et relus. Le premier cadre traversait Coumba et a été refusé, puis corrigé et protégé sur quatre arrivées. Continu 94 propre depuis la vraie fin QA C7 : **214,236 s / 75 repères**, état reconstruit et sauvegarde strictement identique au contrôle headless, temps compris. [Films, refus et limites](../qa/captures/campagne-2026-12-24/reprise18-soin-ekok/REVUE.md). Jarres, nuit et blessés du camp restent ouverts ; aucun 18/20 automatique. Même branche / PR #431, sans fusion.


C8 — réserves visibles (`5e5a41e6`, `c0d4d02a`) : trois jarres dégagées, deux sentinelles armées qui gardent leur posture, inserts des deux didascalies et trajet conservé. **19 tests / 2 119 assertions**, plus **40 / 213** sur dialogues et distribution (un avertissement intentionnel), quatre natifs ciblés 1170/960 propres et relus. C8 bois natif **231,827 s / 75 repères**, sauvegarde strictement identique à 94 et reconstruite. Route paix headless **158,443 s / 104 repères**, reconstruite, après correction séparée du raccord QA `3e7887b9` (**11 / 56**). [Preuves, films, refus et limites](../qa/captures/campagne-2026-12-24/reprise18-reserve-ekok/REVUE.md). La nuit trop diurne et le soin des blessés restent ouverts ; aucun 18/20 automatique. Même branche / PR #431, sans fusion.


C8 — nuit du camp livrée (`8c1d5816`) et identifiants de traduction protégés (`223fe037`) : **30 tests / 726 assertions** et **13 / 240** de traduction, fermetures QA propres après nettoyage explicite des lecteurs du banc. Deux natifs ciblés 1170/960 relus, puis paix native **253,541 s / 104 repères** et Bois headless **119,118 s**, sauvegardes finales strictement identiques aux témoins précédents. Nuit, carton du matin et retour au jour revus dans le parcours réel ; 2D native propre **44,121 s**. [Films, journaux et refus](../qa/captures/campagne-2026-12-24/reprise18-nuit-camp/REVUE.md). Le soin des blessés et la peinture du batelier restent ouverts ; aucun 18/20 automatique. Même branche / PR #431, sans fusion.


C8 — soin du blessé joué (`c003d455`), raccord composé du carton (`fbe6c8e7`) : appui léger mesuré à **2,53 mm**, retrait et départ du patient, quatre approches à vitesse bornée. **58 tests / 1 155 assertions** sur c003 (quatre avertissements numériques GUT connus), **13 / 243** pour le raccord final. Deux natifs ciblés 1170/960 propres ; paix native finale **237,296 s / 104 repères**, sauvegarde identique à c003 ; Bois headless propre **125,281 s**. États comparés aux témoins : seuls **+13,5 / +13,417 s** de soin, checksum dérivé ; conséquences et statistiques conservées. 2D native propre **39,764 s / 57 sauvegardes relues** après fermeture explicite du banc, premier refus conservé. [Films, mesures et critique](../qa/captures/campagne-2026-12-24/reprise18-soin-blesse-ekok/REVUE.md). Le corps blessé dédié reste une ressource à créer. Le contrôle C9 a ensuite révélé le Grand Silure sauté par une victoire du chapitre 6 : lot distinct en cours. Même branche / PR #431, sans fusion ; aucune note 18/20 automatique.


C8 — clôture du soin du blessé et des témoins : `a8977bc6` tient les vrais compagnons jusqu’à la fin des répliques, puis libère le tableau technique. **59 tests / 1 182 assertions**, huit scripts, réussis ; quatre avertissements numériques GUT connus, aucune erreur moteur ni fuite. Deux natifs ciblés 1170/960 propres et relus. Continu paix final a897 **239,247 s / 104 repères**, sauvegarde strictement identique à fbe et reconstruite v8 ; film relu aux contacts, au carton et aux réactions. [Preuves et limites](../qa/captures/campagne-2026-12-24/reprise18-soin-blesse-ekok/REVUE.md). Les validations Bois et 2D fbe restent sourcées séparément. Corps blessé dédié manquant ; aucune note 18/20 automatique. Correctif Grand Silure C9 `19c1c0a7`, **12 tests / 46 assertions** sur commit figé ; parcours continu en cours. Même branche / PR #431, sans fusion.


C9 — Grand Silure `19c1c0a7` confirmé en vraie continuité : headless **168,119 s**, natif minimisé **332,882 s / 87 repères**, Grand Silure vaincu une fois, sauvegardes strictement identiques et reconstruites v8. **12 tests / 46 assertions** ; 2D native propre **58,916 s / 74 sauvegardes relues**, combat requis et gagné. Première capture refusée à sa limite QA, conservée séparément ; seconde prise propre. [Preuves et critique](../qa/captures/campagne-2026-12-24/reprise18-fleuve-silure/REVUE.md). Revue de la rive et de la fin C9 : contacts coque / pagaie, chute masquée, pirogue funéraire absente, Étondè debout au lieu d’agenouillée et étreinte d’Akwa non jouée restent à traiter. Correction de la chute en cours, aucune note 18/20 automatique. Même branche / PR #431, sans fusion.


C9 — chute de Pa Eboa `a36d716e` : clip entier, support réel de peau, berge dégagée et caméra composée. **24 tests / 270 assertions** sur commit figé ; natif continu **254,147 s**, sources sans dérive et sauvegarde strictement identique à 19c. Deux captures ciblées 1170/960 relues. [Preuves, refus et limites](../qa/captures/campagne-2026-12-24/reprise18-berge-pa-eboa/REVUE.md). Contacts coque / pagaie et funérailles encore ouverts ; aucune note 18/20 automatique. Même branche / PR #431, sans fusion.


C9 — coque et pagaie `baace323` : vraie paume contre vraie poupe (environ **3,8 mm**, aucun croisement sur 27 instants), même bateau transportant ses passagers, même pagaie guidée par deux mains. **12 tests / 998 assertions**, natifs ciblés 1170/960 propres et relus. C9 continu **257,956 s**, 12 373 sources sans dérive, sauvegarde strictement identique à a36. [Preuves, refus et critique](../qa/captures/campagne-2026-12-24/reprise18-pirogue-rive/REVUE.md). Estoc / perche, réactions fines, aveu et funérailles restent à traiter ; aucun 18/20 automatique. Même branche / PR #431, sans fusion.


C9 — estoc de Modou et contrôle du soutien de nuque C3, source finale `93b6460b` : deux mains sur la lance, vrai contact au torse et fondu du raccord vers la chute ; main liée à la tête pendant la respiration. **61 tests / 2 330 assertions par profil haut et moyen** (quatre avertissements numériques GUT connus). C9 natif **267,232 s / 87 repères**, sauvegarde strictement identique à baace ; C3 headless **71,490 s**, natif **106,985 s / 78 repères**, sauvegardes strictement identiques. Sept textures GPU signalées à la fermeture C3, déjà présentes sur le témoin 6b4 : réserve maintenue. Patch intermédiaire du soin refusé puis corrigé, preuves conservées. [Films, mesures, refus et limites](../qa/captures/campagne-2026-12-24/reprise18-estoc-nuque/REVUE.md). Perche en prototype distinct, réactions fines et funérailles ouvertes ; aucun 18/20 automatique. Même branche / PR #431, sans fusion.


C9 — perche tenue sur la vraie main et lâcher continu (`5651f150`) : contact peau–bois mesuré à 0,90–1,49 mm, aucun croisement des doigts ni traversée du corps contrôlée ; raccord de main et coude vers le clip, sans étirement. **65 tests / 2 826 assertions par profil haut et moyen**, quatre avertissements numériques GUT connus. Deux natifs ciblés 1170/960 propres et relus. C9 continu **265,612 s / 87 repères**, sauvegarde strictement identique à 93 ; 2D native propre **57,797 s**. [Films, mesures, refus et limites](../qa/captures/campagne-2026-12-24/reprise18-perche-main/REVUE.md). Posture finale de Modou, réactions fines, aveu et funérailles restent ouverts ; aucun 18/20 automatique. Même branche / PR #431, sans fusion.


C9 — aveu d’Ekwalla (`a6474d47`) : couteau porté par la vraie main, interposition de Kamé, retour du même accessoire à la ceinture et témoins dégagés. Textes, choix et conséquences conservés. **81 tests / 3 408 assertions par profil haut et moyen**, quatre avertissements numériques GUT connus. Deux natifs ciblés 1170/960 relus, 243 images de contacts contrôlées par format, aucun croisement main/corps–couteau. C9 continu **268,117 s / 87 repères** : seuls +4,345 s de temps de jeu et le checksum diffèrent du témoin. 2D : premier arrêt refusé pour ressources retenues ; troisième passage propre **57,219 s / 74 sauvegardes relues**, après drainage prolongé du banc, sans correction de fuite du jeu revendiquée. [Films, mesures, refus et limites](../qa/captures/campagne-2026-12-24/reprise18-aveu-ekwalla/REVUE.md). Funérailles et agenouillement restent ouverts ; aucun 18/20 automatique. Même branche / PR #431, sans fusion.


C9 — funérailles (`d091ea25` / `66c3c706`) : vraie pirogue fleurie en dérive, deux coques avec enfants et rameurs, gestes précédant les paroles, prises de pagaie reproductibles au chargement et pales sorties pendant la récupération. **103 tests / 4 181 assertions par profil haut et moyen**, quatre avertissements numériques GUT connus. Deux natifs ciblés 1170/960 propres et relus ; C9 continu **267,074 s / 85 repères**, sauvegarde strictement identique au témoin d091, 12 386 sources sans dérive. 2D native propre **56,546 s / 74 sauvegardes relues**. [Films, mesures, refus et limites](../qa/captures/campagne-2026-12-24/reprise18-funerailles/REVUE.md). Chant / pleurs détaillés, silhouettes enfantines et agenouillement d'Étondè restent ouverts. Aucun 18/20 automatique. Même branche / PR #431, sans fusion.


## C9 — serment d’Étondè : refus du premier continu, appuis et portraits corrigés

Sources initiales `6beec8f0` / `572d081b`, puis `6de7bfdd` / `f58b2928` / `19274e21`. Le premier continu fonctionnellement vert masque Étondè, garde le voile de course et replie mal les tibias : refus conservé. Nouveaux axes à partir des vrais interlocuteurs, semelles sur la vraie terrasse, trois correctifs de robe régénérés à empreinte identique. Un second continu révèle encore le héros tronqué dans le portrait ; distance et champ sont affinés, contrôle étendu aux deux branches et sept arrivées. **8 / 2 177 par profil haut et moyen**, contenu strictement identique au commit final. Contrôle commun f58b : **122 / 5 495 par profil**, quatre avertissements GUT numériques connus, aucune erreur moteur ni fuite. Les 122 tests ne sont pas annoncés réexécutés après le seul affinage optique.

C9 continu final 19274e21 : **364,864 s réelles / 5 896,283 s simulées / 85 repères**, **12 415 sources sans dérive**, journal propre. Sauvegardes finales 572d / f58b / 19274e21 strictement identiques, puis reconstruction Godot **1 / 7**, propre. 2D f58b : **57,366 s / 74 lectures**, propre. Natifs cibles, reprise de capture depuis l’état d’entrée réel, puis vrai continu distingués ; fenêtres minimisées avant création, Dummy et profils QA isolés. Serment → Ekwalla revu en contexte, 162 relevés sans voile. Le vrai chargement de la pagaie et le retour furtif au village pendant le fondu du rêve restent à traiter. [Preuves, films, contre-exemples et limites artistiques](../qa/captures/campagne-2026-12-24/reprise18-serment-etonde/REVUE.md). Aucun 18/20 automatique ; aucune fusion.
