# Revue native du début — poursuite vers 18/20

Branche `codex/kelenga-arrivee-tribut`, aucune fusion. Cette revue décrit des images réellement examinées et distingue les corrections livrées de leurs validations visuelles encore attendues. La cible 18/20 n'est pas déclarée atteinte.

## Sources relues

| Source native | Périmètre et résultat | Relecture |
|---|---|---|
| 51488825206, source 4220105e | Prologue réussi, 84 captures, 1490,73 secondes réelles, audio Dummy | Toutes les 21 planches p00–p20, soit 84 captures |
| Même lot, chapitre 1 | 116 captures jusqu'à l'entrée de l'épreuve nocturne, arrêt au délai de 1500 secondes, aucune erreur de script retenue | Toutes les 29 planches p00–p28 ; ce résultat partiel ne valide pas la fin du chapitre |
| 51488829157, source 4220105e | Fuite ciblée réussie, 28 captures ; état initial construit aux jardins | Toutes les sept planches p00–p06 |
| 51489724695, source 891c89d5 | Film royal muet, 3,375 secondes à 24 images/s encodées | Réaction à 0,125 s, coupe sur Kamé à 1,125 s, conséquence à 2,42 et 2,73 s ; pas de prétention de lecture exhaustive de chaque image |

**228 captures fixes relues** au total, avec leurs journaux. Les cadences imposées du banc logiciel ne mesurent pas la fluidité sur téléphone. Aucun son n'a été écouté et aucun essai humain n'est inventé.

## Constats et corrections

| Constat visible | Suite livrée | Preuve et limite |
|---|---|---|
| Le roi gardait les mains dressées après sa chute | Contacts de repos proches des épaules, caméra haute | Le film 51489724695 montre le visage dégagé et les mains abaissées ; aucun coup ni contact d'arme montré |
| Aux Veilleuses, Mère Aya nommait Sika en regardant le corps de Kamé | Le passage du fleuve active le héros jouable Sika avec son corps d'Alma ; nom temporaire Alma au prologue ; retour à Kamé avant le Sentier | 19 tests / 86 assertions, dont reprise sérialisée et restauration exacte de l'équipe de Kamé. Nouvelle capture native requise pour le rendu corrigé |
| Fatou demandait l'ouverture à l'autre bout de la cour | Placement auprès de la porte, près de l'enfant arrivé au seuil | Test de distance dans le vrai lieu ; rendu après correction encore attendu |
| Le mur du Refuge raccourcissait le recul et coupait le crâne de Sékou | Le champ s'ouvre pour conserver l'échelle du portrait ; recherche d'un autre angle si le champ devrait dépasser 65° | 20 tests / 69 assertions sur visibilité, marges du visage et suivi de tête ; revue native ciblée lancée |
| L'ancien contrôle du chapitre 1 pouvait s'arrêter avant le voyage après le saut de sept ans | Dernière étape au Sentier ; rapport du modèle réellement chargé | Rejeu complet réussi à 216,36 secondes simulées, modèle `res://assets/personnages/kame_adulte/kame_adulte.glb` confirmé. La nouvelle image du raccord reste à capturer |
| Kamé présentait son dos au premier plan de sa désobéissance | Plan rapproché initial, Tidiane explicitement interlocuteur | Modification de cadrage ; pas de nouvelle réplique. Revue native de cette version restant à faire |
| Pins lointains réduits à des triangles plats, surtout visibles dans le travelling de forêt | Trois couronnes irrégulières en volume, 18 triangles par pin, intégrées à l'anneau existant | 14 tests / 5308 assertions ; un dessin par anneau, moins de 35 000 triangles par forêt sur les cinq lieux contrôlés. Le rendu artistique reste à relire |
| Le délai logiciel du chapitre 1 expirait pendant une progression normale | Budget de 2400 secondes pour les deux parcours complets ; autres petits parcours à 1500 secondes | Les erreurs et l'exigence de réussite du bot restent bloquantes ; neuf tests Python du banc réussis |

La distribution des enfants trouvés, Nalé et Awa est visuellement présente sur ces sources ; Tidiane n'a plus de double dans le duel et la végétation procédurale est moins blanche. Les images du combat montrent les silhouettes mieux dégagées, mais certains branchages proches traversent encore les bords de plans : ce n'est pas une validation universelle de tous les angles de caméra.

## Vérifications complémentaires

- Prologue 3D complet après le changement de personnage : réussi, 135,40 secondes simulées, retour au corps enfant de Kamé.
- Prologue 2D, affecté par les données partagées : réussi, 127,9 secondes, 34 sauvegardes relues, aucun repérage par les gardes. Aucun rendu 2D n'est jugé sur ce contrôle sans écran.
- Chapitre 1 complet prolongé : réussi, 216,36 secondes, arrivée réelle au Sentier avec Kamé adulte.
- Données : 1949 fichiers valides ; traductions : 4820 textes couverts en anglais ; fichiers de code sous 400 lignes.
- Avertissements de ressources retenues à la fermeture encore présents dans certains contrôles. Aucun bilan mémoire sans réserve.

## Captures de remplacement

- 51544460138 : prologue et chapitre 1 après le passage à Alma, avec le budget logiciel relevé. Source 5725ee8c, donc antérieure au nouveau raccord adulte du bot, aux pins et au réglage de portraits contre les murs.
- 51544464164 : fuite après la correction du personnage aux Veilleuses, même source.
- 51545715739 : forêt et Refuge ciblés, source b1944646. Les deux états de départ sont construits : la forêt ne prouve aucun combat ; le Refuge marque la leçon suivante vue pour isoler le don de la lance et sa sortie. Aucun de ces états ne remplace le parcours complet.

## Limites artistiques prioritaires

1. La mer de nuages et le panorama présentent une limite horizontale trop nette ; le lointain doit mieux raccorder les différentes profondeurs.
2. Les pins proches restent anguleux et certaines matières des rochers / talus trop répétitives ; les nouvelles couronnes concernent le lointain.
3. Les didascalies du Refuge annoncent un bol, une couverture et une lance offerts sans que ces gestes soient encore véritablement joués.
4. Fatou ne joue pas encore son effondrement aux portes. Mère Aya et le griot n'ont pas de modèle dédié disponible : ne pas leur substituer arbitrairement un autre personnage.
5. La tension de la séparation, le rythme et la lisibilité des leçons doivent encore être jugés en continu par un joueur. Les essais sans écran ne valident pas ces qualités.

Le chapitre 5 reste au palier éditorial provisoire de 16/20 déjà documenté. Les améliorations transversales de cadrage peuvent lui profiter ; elles ne justifient pas de lui attribuer artificiellement deux points supplémentaires. Les visages, les doigts, la finesse des gestes et une relecture continue restent nécessaires vers 18.
