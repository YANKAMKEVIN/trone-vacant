# Premier soin de Sika — appuis, témoins et raccord

Base a36c2b37, données candidates identifiées par SHA256 dans `source-candidat.json`. Aucun changement de récit, durée, choix, points d’allégeance, voie de soin ou modèle d’âge : Sika reste une enfant de 12 ans.

## Défauts corrigés et preuves

L’ancienne pose laissait les jambes de Sika pénétrer de 11–12 cm dans le terrain, même quand les pieds semblaient poser. Genoux plus profonds, cuisses fléchies davantage et correction opt-in par vraie surface : jambes et tissu à 1 mm ou plus du sol ; semelles à 1–16 mm. Ndèye reposait avec l’arrière du crâne à environ 107 mm du terrain : maintenant environ 27 mm ; le relevé protège aussi le tissu des cuisses, sans tirer le corps vers le bas. Les anciennes bornes d’origine osseuse ont été remplacées par ces contrôles de peau plus exigeants.

Les paumes de Tano ont été mesurées depuis son GLB. Une proposition qui enfonçait les mains dans le bassin a été rejetée après capture native ; la pose retenue soutient la main gauche sur la cuisse et la droite au flanc. Les vraies paumes sont à environ 4 et 12 mm, sans traversée des arêtes du maillage dans le corps. Le raccord de fuite commence dans cette même pose puis libère les mains avant le pivot. Le plan du dialogue suivant a été élargi et relevé : Tano n’a plus la tête coupée par la bande cinéma.

**Régression reproduite** : les nouvelles mesures sur les données a36, dans une copie jetable isolée, donnent 0/2 tests, 127/148 assertions. Elles échouent sur les appuis et les contacts manquants de Tano ; aucun échec de conducteur n’est compté comme défaut du jeu. **Candidat : 10 scripts / 36 tests / 1 125 assertions verts, 35,759 s**. Les deux tests de surfaces passent aussi avec `ndeye_haut.glb` (166 assertions). Choix, gains, mouvements réduits, reprise, passage rapide et récit 2D couverts par les suites ciblées existantes.

## Revue native et limites

Capture `codex-gorge-reference-v4`, 653 images à 24 i/s imposées, arrêt volontaire au premier choix ; pas une fin de chapitre. Contact, retrait, relevé, parole de Ndèye et fuite revus ; images jointes. Le film v3 a révélé le cadrage coupé et motivé v4. L’approche a été relue, mais le plan latéral serré de récupération assume Tano partiellement hors cadre, sans cacher la soigneuse ni le geste de Ndèye. La première image du banc construit contient encore un raccord de création ; elle ne prouve pas le raccord continu du jeu.

Le modèle et les expressions restent stylisés. Le crâne de Ndèye conserve environ 27 mm de jeu ; les doigts de Tano ne sont pas un enlacement détaillé. La dernière capture signale 4 ObjectDB et une ressource à la fermeture, alors que la précédente n’en signalait pas ; cause non corrigée. Pas de note 18/20 automatique, d’écoute sonore, de mesure de cadence mobile ni de validation humaine. Parcours continu depuis une vraie fin C2 confirmé sur **1a716b24** : 13 490 fichiers figés, zéro dérive, session 1 809,55 s / 112,57 s réelles, sauvegarde finale identique octet pour octet à 843 et deux enveloppes / reconstructions valides. Capture continue de 648 images relue au contact, au relevé, aux paroles et au choix. Premier essai rejeté pour script de conducteur manquant ; reprise corrigée réussie. Sept textures à la fermeture native. Détail `continuite-1a716.json`.
