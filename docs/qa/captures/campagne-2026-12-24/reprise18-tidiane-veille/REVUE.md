# C2 — confidences de Tidiane, corps et regard lisibles

## Défaut reproduit

Continuité `1548593a`, C2 vers 1 082 s : question sur la mère filmée derrière Tidiane. Les trois déclencheurs `pnj` recréent successivement son corps au même point, sans orientation ; il doit regarder Kamé en tordant le cou. À la fin du troisième indice, l’acteur de veille était posé 1,414 m plus loin avec une rotation différente. Une simple métadonnée de gros plan ne corrigeait pas ces corps ; cet essai intermédiaire a été dépassé.

## Résultat livré

Les trois interlocuteurs font désormais face à la direction d’approche de Kamé (−90°), positions et rayons des interactions conservés. Le corps qui reste après le troisième indice conserve le même point et la même orientation ; plus de saut à ce raccord. Les questions et aveux des indices 1 / 3 gardent des portraits au-dessus du vrai panneau ; question puis doute, sans geste de discours générique. L’indice du charbon conserve son plan plus large. Générateur régional synchronisé.

Aucun texte, embranchement, choix du prologue, indice, recrutement, récompense ou règle changé. Les deux souvenirs de Kamé restent différents : main de Nalé / protection d’Alma. Métadonnées de réalisation seules ajoutées aux scènes ; les ancres de reprise sont basées sur locuteur / texte, conservés.

## Validation effectuée

- Ancien code `1548593a` : **1 test rouge, 104/120 assertions**, défauts de buste et de raccord reproduits, sans erreur de parseur. Ce rapport précède l’ajout du test de reprise supplémentaire.
- Final normal : **3 scripts / 25 tests / 414 assertions**, **18,943 s**, verts.
- Final haut : **1 script / 2 tests / 168 assertions**, **12,609 s**, verts ; recoupement des tests normaux.
- Deux souvenirs × deux formats ; vraie peau de la tête au-dessus du panneau / sous la bande cinéma, buste vers Kamé ; les trois conversations se terminent, indices acquis et équipe / récompenses identiques. Derniers aveux sérialisés par SaveEnvelope puis GameState et relus en mouvements réduits.
- C2 complet 3D régional **41,24 s** ; C2 complet 2D **12,06 s**, verts, mêmes objectifs exigés, sauvegardes / reprises contrôlées par le bot. Rapports candidats identifiés par HEAD `3e56791f` avec les fichiers de ce lot non encore commités ; continuité figée à suivre.
- Données **2 131**, code **1 890 fichiers ≤ 400 lignes**, traductions **5 035**, onze tests Python i18n verts.

## Revue native et limites

Film construit `sediment://file_0000000019909210ad8df98d6ed2dd1d` : **710 images / 29,583 s**, 960×540, 24 images/s imposées, sans audio. Les trois conversations sont jouées successivement, puis le dialogue se ferme et le corps persiste. Relu de 0 à 28 s tous les 2 s, toutes les pages de l’outil examinées ; points 60 / 240 / 320 / 500 / 620 / 700 également contrôlés en pleine définition. Le héros est immobilisé par le conducteur ciblé : cette capture ne prouve pas à elle seule le mouvement libre au retour.

Ancien premier essai des trois scènes rejeté : le conducteur rappelait `_end` après la fin normale, d’où une erreur sur `runner == null`. Nettoyage du conducteur corrigé et capture répétée ; **aucune erreur de script dans le film final**. Ce défaut de capture n’est pas attribué au jeu.

Les visages et les matériaux restent stylisés. Kamé demeure parfois de profil / en amorce ; la peau orange et les fenêtres lumineuses de l’École restent à améliorer. La forge a fait l’objet d’essais de lumière et d’axes **non retenus** : le contact existant reste plus lisible, aucun de ces essais ne fait partie du commit. Le texte de la gravure et les accessoires de Sékou demandent encore la ressource décrite dans le brief artistique. Ce lot améliore les confidences ; il ne valide ni tout C2 à 18, ni le plaisir humain, ni la fluidité sur téléphone, ni le son.

Même branche / PR #431, aucune fusion ; profils QA isolés, headless / Dummy et natif minimisé / Dummy ; sauvegarde personnelle et volume système préservés.
