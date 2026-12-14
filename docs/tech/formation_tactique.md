# Défi de formation (12 décembre 2026)

Demande de Kevin : une rencontre de trois ennemis complémentaires, sur la branche Codex,
avec commits distincts, sans fusion ni validation téléphone. Le défi d'arène copie son
catalogue et ne touche ni à la campagne ni à la partie. Données : `data/battle/formation.json`.

## Règles et choix

- Gardien : posture Garde, intercepte les coups simples qui visent son allié le plus vulnérable.
  Il commence par couvrir le tireur ; sa couverture peut changer si un autre allié est blessé.
  Il alterne défense et frappe. Sa chute retire la protection.
- Tireur : frappe à distance l'allié le plus blessé. Le rang arrière reste soumis aux règles
  de portée existantes : lance, Foudre, zones et rebonds permettent de l'atteindre.
- Meneur : prépare une salve à son tour, puis la lance au suivant. Une vraie perte de PV,
  une paralysie ou sa chute interrompt la préparation. Un bouclier qui absorbe tout le coup
  conserve la préparation. La puissance de la salve dépend des trois membres encore debout.

Le Cercle de lance et Foudre en chaîne sont prêtés à Kamé et Alma ; sa lance porte la Foudre
pour rendre la liée disponible lorsque les deux ont assez d'Énergie. Tout est limité au défi.
Les valeurs [D] (PV 240/150/190, vitesses 18/30/21, puissance de salve 110 à trois) sont dans
les données. Les rebonds et attaques de zone conservent leurs règles actuelles ; ils passent
la protection des coups simples. Il n'y a pas de contournement ajouté à une technique existante.

## Architecture

`BattleTactics` est facultatif et lit le champ `tactique` de la rencontre. Sans ce champ,
aucune décision, caractéristique, événement ou donnée de bilan ne change. Il garde ses états
par combat, avec lien faible vers `Battle`. `BattleAI` consulte sa décision avant son choix
habituel. `PracticeFormation` construit profils, prêts et techniques dans le catalogue isolé.
Les préparations et interruptions découlent des actions enregistrées : le rejeu retrouve
les mêmes PV, le même bilan et les mêmes choix tactiques.

## Vérification des règles

`test_battle_tactics` vérifie interception, zone, chute du gardien, interruption, absorption,
salve affaiblie, données communes inchangées et rejeu. Une régression garantit que la réduction
d’interception conserve le bonus du timing offensif (elle le remplaçait auparavant). `tests/helpers/formation_sim.gd`
compare trois politiques sans défense active ni bonus de timing, sur dix graines chacune.
Premier réglage [D] : gardien 9/10 (25,2 tours), zone 10/10 (10,4 tours), meneur 10/10
(18,3 tours). Les zones sont plus rapides ; ces chiffres ne prétendent pas établir un
équilibre définitif ni une difficulté sur téléphone.

## Lisibilité

Les plaques indiquent le rôle et la protection ou la salve prête (membres debout / 3).
Une cible protégée montre le gardien qui recevra le coup et son aperçu de perte de PV ;
les zones conservent leur aperçu sur chaque cible. Le bilan compte les interceptions,
salves et interruptions. Les effets utilisent le catalogue isolé de l’exercice, en FR/EN.
Deux tests vérifient ces libellés et un aperçu sans mutation des PV ni du hasard.

Le tireur possède un placement propre au défi pour rester visible derrière les deux
ennemis de front. Les autres rencontres gardent leur placement automatique.

En largeur compacte, la zone des plaques réserve la colonne de commandes. Les longs
apercus sont tronqués dans leur plaque pour ne pas élargir le contenu des voisines.

## Validation du 12 décembre 2026

- Suite complète : 1 586/1 586 tests, 119 648 assertions, 826,143 s.
  Lancée avant les derniers ajustements visuels ; leur version finale a été revérifiée
  par les 16 tests ciblés (177 assertions).
- Bots chapitre 1 et salle du trône : réussis.
- Taille, données, budget, personnages, traductions et version : contrôlés.
- 24 captures natives Metal : FR/EN, références 1 920 et 2 340 × 1 080,
  menu, rôles, interception, salve, interruption et bilan.
- APK construit ; ZIP intègre, profil de test et override absents.
  SHA-256 : `b94b22af906bd79b94bf9225db628c2c8f906eb397584acbe6becd206b217fd9`.
- Avertissements de ressources et orphelins à la fermeture de Godot toujours présents.
  Aucun résultat de CI revendiqué pour cette nouvelle tête ; aucune fusion ni essai téléphone.

Reproduction des captures : `godot --path . --resolution 1170x540 -s
 tools/capture/capture_formation.gd -- --langue=fr` (également `en`, largeur 960).
Livrables locaux dans le dossier `outputs/trone-vacant-formation-tactique` de la tâche Codex.

## Intégration de main du 12 décembre

Branche rebasée sur `31e666a`. Les anciens commits de combat étaient déjà fusionnés : seuls
les commits de formation et d’audit ont été rejoués. Les conflits conservent les plaques de
main sous les annonces de défense, le Déséquilibre explicite en arène, le fond réduit au
contenu, l’écart entre plaques et leur placement au voisinage du personnage.

Après rebase : import sans erreur et 76 tests ciblés réussis (3 821 assertions), dont une
régression de formation sous les annonces de défense. Les chiffres de suite globale et l’APK
ci-dessus concernent la validation initiale ; la CI de la nouvelle PR vérifie la tête rebasée.

![Formation en français, largeur compacte](captures/formation_salve_fr.png)

![Aperçu d’interception en anglais](captures/formation_interception_en.png)
