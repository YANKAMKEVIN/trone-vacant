# C8 — un soin visible avant la nuit du camp

Prise `c003d455`, raccord `fbe6c8e7`, témoins tenus jusqu’à la fin du dialogue `a8977bc6`. Même branche et PR #431, sans fusion. [Contrat technique](../../../../tech/soin-blesse-ekok.md).

La didascalie d’origine prépare le soin, puis Sika contourne le vrai blessé, se tourne, baisse le regard, appuie légèrement les doigts droits sur la main gauche offerte, laisse paraître la Source et se retire. Le patient baisse la main, tourne et s’éloigne ; il ne masque plus la réaction suivante de Sika. Le noir couvre la sortie de prise, un plan large composé accompagne la levée du carton, puis la rumeur coupe sur le vrai piroguier. Les vrais témoins restent à leur place jusqu’à la fin des répliques ; le tableau technique est ensuite libéré. Aucun double, recrutement, soin de PV ou récompense ajouté. La quête optionnelle conserve ses règles.

## Contacts et refus

Les premiers essais étaient insuffisants : main hors de portée, puis paumes traversées et annulaire engagé dans l’autre main. L’appui de Sika a été rapproché, les paumes orientées depuis leur vraie peau et le contact dégagé. Le résultat est un **léger appui des doigts**, pas une pression pleine paume revendiquée. La mesure arête-arête retient **2,53 mm** au moment central, sans traversée aux instants contrôlés. Les distances sommet-face seules surestimaient l’écart : le complément mesure aussi les arêtes entre leurs sommets.

[Mesures large](contacts-1170.json), [étroit](contacts-960.json), [contrôleur de peau](conducteurs/ekok_wounded-measure.gd.txt). Les tests échantillonnent préparation, appui, retrait et libération de l’IK. Cela ne démontre pas une absence d’intersection à tout instant mathématique. [Essais refusés conservés](prototypes/), avec images et mesures. Une sonde trop coûteuse a été arrêtée volontairement (`-15`) puis limitée aux moments critiques ; ce n’est pas un échec du jeu. Le premier repère de lueur du prototype était invalide : journal conservé, essai exclu.

Le premier test des quatre arrivées a également refusé un trajet qui traversait la zone du blessé : les points du détour n’étaient pas tous liés à la piste animée. [Rouge 12/13](route-rouge.log), [rapport](route-rouge.json). Neuf repères explicites relient désormais virages et déplacements au trajet calculé. Vitesse maximale **1,4 m/s** sur quatre départs. Le premier montage c003 réexposait encore brièvement l’exploration à la levée du carton ; le plan de sortie fbe remplace cette image.

## Contrôles

- Source c003 : **58 tests / 1 155 assertions**, huit scripts, **97,816 s moteur / 103,733 s réelles**, réussis. [Rapport](avant-cadre-c003/regressions-c003.json), [journal](avant-cadre-c003/regressions-c003.log). Quatre avertissements GUT préexistants Float/Int des tests de reprises ; aucune erreur moteur ni fuite. Soin, contacts, quatre approches, nuit, piroguier, enfant d’Ekok, réserves, langues, ancres de sauvegarde et raccord des deux routes.
- Dernier raccord : **13 tests / 243 assertions**, **60,181 s moteur / 65,772 s réelles**, réussis, journal propre. [Rapport](cibles-cadre-sortie.json), [journal](cibles-cadre-sortie.log). Exécution sur c003 avec patch dont les empreintes correspondent au commit fbe : noir immédiat, caméra composée tenue, coupe de la première rumeur, reprises, passage rapide, mouvements réduits et 2D. Le contrôle initial c003 de la prise était à **13 / 239** : [rapport](cibles.json).
- Témoins finaux a897 : **59 tests / 1 182 assertions**, huit scripts, **102,278 s moteur / 107,166 s réelles**, réussis : [rapport](regressions-finales.json), [journal](regressions-finales.log). Quatre avertissements numériques GUT connus, aucune erreur moteur ni fuite. Ciblage préalable : **14 / 266**, **66,351 / 70,776 s**, [rapport](cibles-temoins.json), [journal](cibles-temoins.log), source fbe avec patch dont les empreintes correspondent à a897. Le test attend quatre secondes avant et après le soin pour contrôler les vrais témoins, puis leur libération.
- Sources natives finales : **12 363 fichiers figés**, sans dérive : [empreintes](sources-a897.json). Données et limite de 400 lignes vérifiées ; assets inchangés. WIP coiffure et onze imports audio hors commits.

## Natifs ciblés finaux

Deux formats **1170×540 / 960×540**, **823 images / 34,292 s à 24 Hz**, **16,039 / 14,923 s réelles** : [large](natif-1170-execution.json), [étroit](natif-960-execution.json), journaux associés. [Film muet a897](soin.mp4), [appui étroit](rendu-960-240.jpg), [plan de sortie](rendu-1170-480.jpg), [réaction de Sika](rendu-960-700.jpg).

Point de départ issu de la vraie entrée QA du camp ; la scène est rejouée au début en mémoire, avec les titres marqués vus. Ce ciblage n’est pas un parcours précédent rejoué. Les titres brefs liés au rechargement du lieu restent un artefact du ciblage, absent à cet endroit du parcours complet. Revue du film final 0 / 8 / 16 / 24 / 32 et chaque seconde 18–20 du raccord ; appui, retrait et réaction contrôlés aussi sur les images natives étroites. Les [captures c003](avant-cadre-c003/) et [fbe avant correction des témoins](avant-temoins-fbe/) restent séparées. Le passage fbe montrait encore Ndèye au premier plan du carton et près du visage de Yandé ; a897 tient les témoins pendant tout le dialogue et non seulement pendant le geste.

## Parcours en contexte

Paix native finale **a897** depuis la même vraie fin C7 : **239,247 s réelles / 4 010,183 s simulées**, **104 repères**, journal propre et 12 363 sources sans dérive. [Session](continuite-a897/session.json), [exécution](continuite-a897/execution.json), [reconstruction Godot v8](continuite-a897/reconstruction.json). Sauvegarde finale **strictement identique à fbe, temps compris** : [comparaison](continuite-a897/comparaison-fbe.json). La tenue des témoins ne modifie donc pas les conséquences ni le temps simulé.

[Film final a897](continuite-a897/scenes.mp4), **592 images / 74 s à 8 Hz**, [segments exacts](continuite-a897/capture.json). Revue 0 / 10 / 20 / 30 / 40 / 50 / 60 / 70, chaque seconde 12–17 pour les mains, puis 24–27 pour le carton et la première rumeur. Les compagnons ne traversent plus le premier plan à la levée du carton ni celui de Yandé. Les autres déplacements du chapitre sont rendus mais non enregistrés ; cette faible cadence ne permet pas de juger la fluidité humaine.

Paix native intermédiaire **fbe** depuis la vraie fin QA C7, aucun départ debug : **237,296 s réelles / 4 010,183 s simulées**, **104 repères**, journal propre et sources sans dérive. [Session](continuite-fbe/session.json), [exécution](continuite-fbe/execution.json), [reconstruction Godot v8](continuite-fbe/reconstruction.json). Sauvegarde finale strictement identique au natif c003, temps compris : [comparaison](continuite-fbe/comparaison-c003.json).

Le natif c003 précédent était propre : **260,133 s / 104 repères**. Son état final reste strictement identique au témoin 8c1 **hors temps de jeu** : **+13,5 s**, durée du soin ajouté ; checksum dérivé différent. [Comparaison](continuite-c003/comparaison-8c1.json). Les flags, choix, récompenses, objets, statistiques, équipes, position finale et reprise sont conservés. Les durées réelles différentes ne démontrent aucune optimisation.

Le parcours entier est rendu à 8 Hz ; seuls camp, brefs raccords et indice des jarres sont enregistrés : **592 images / 74 s**, [film fbe avant tenue des témoins](continuite-fbe/scenes.mp4), [segments exacts](continuite-fbe/capture.json). Revue 0 / 10 / 20 / 30 / 40 / 50 / 60 / 70, chaque seconde 12–17 pour les mains, puis 24–27 pour le carton et la première rumeur. Les compagnons réels ne cachent pas le soin. Retour au jour et réserves revus dans le dernier segment ; le déplacement intermédiaire reste rendu mais non enregistré. Aucune fluidité humaine ni performance mobile déduite des 8 Hz.

Bois headless **fbe** : **125,281 s réelles**, journal propre et sources sans dérive. [Session](controle-bois-fbe/session.json), [exécution](controle-bois-fbe/execution.json), [reconstruction](controle-bois-fbe/reconstruction.json). Même état final que c0d hors temps de jeu : **+13,417 s**, [comparaison](controle-bois-fbe/comparaison-c0d.json). Cette route n’est pas une nouvelle revue native de toute la branche Bois.

## Compatibilité 2D et fermeture QA

La première 2D native a bien fini le chapitre et relu **57 sauvegardes**, sans erreurs de matériau ou de script, mais la fermeture laissait vingt objets / cinq ressources : [exécution refusée comme fermeture propre](2d-fermeture-refusee/execution.json), [journal](2d-fermeture-refusee/moteur.log).

Le conducteur dédié conserve exactement la fonction de validation du bot, hormis sa dernière instruction de sortie : il libère le boot, détache les lecteurs et attend des images physiques avant de quitter. [Contrat et empreinte](controle-2d/conducteur.json), [bot](controle-2d/bot_clean.gd.txt), [fermeture](controle-2d/cleaner.gd.txt). Aucun fichier du jeu changé par cette adaptation. Nouvelle exécution native **39,764 s**, progression et 57 relectures réussies, journal propre : [rapport](controle-2d/execution.json), [journal](controle-2d/moteur.log). Aucune correction de fuite du jeu prétendue sur ce nettoyage du banc.

Tous les profils sont isolés avant Godot, les fenêtres natives minimisées dès création, le pilote audio Dummy ; films muets et volume système inchangé. Les [conducteurs conservés](conducteurs/) permettent de distinguer leur comportement de celui du jeu.

## Critique et suite

La relation de soin devient lisible sans texte. Le contact et le départ du patient tiennent mieux ; le raccord de nuit ne dépend plus d’un cadre d’exploration peu composé. La blessure n’est cependant pas peinte sur le corps générique, la jambe brûlée et le travail d’une nuit ne sont pas entièrement montrés. Le texte d’origine est donc conservé avant le geste. [Demande artistique précise](../../../../art/brief-blesse-camp-ekok.md), ressource non livrée.

Les témoins sont tenus pendant ce dialogue, mais les passants du lieu restent à examiner ; les ombres diurnes sont dures, la végétation et la peinture du batelier restent perfectibles. Le contrôle suivant du chapitre 9 a détecté une collision d’identifiants de combats, à traiter dans un lot distinct. Les indicateurs de progression ne prouvent pas à eux seuls que tous les combats ont été joués. Aucun 18/20 automatique et aucun chapitre déclaré parfait.
