# Chapitre 2 : le guerrier des Monts (dossier 01)

Le chapitre 2 du dossier 01 (« Les Monts Voilés », v1 validé par Kevin le 9 décembre,
https://claude.ai/artifact/LBZaN85WNVMKkcsubyV57Y) se joue de bout en bout, sur le modèle du
chapitre 1 : **lot 1 « mécanique »** en volumes neutres (ce document) ; les lieux peints et les
personnages en 3D viendront d'un autre fil. Départ direct : `--depart=chapitre2` (Kamé à 17 ans,
niveau 7, drapeaux du chapitre 1 posés). Le chapitre 1 y mène tout seul : après le carton « Sept
ans plus tard. », Kamé redescend le Sentier des brumes au matin. Le bot :
`tools/bot.sh chapitre2 --depart=chapitre2` (en CI, environ 20 s ; Kamé y passe du niveau 7 au 12).

## Les étapes

| Étape | Lieu (moment) | Scènes | Ce qui s'ouvre |
|---|---|---|---|
| 1. Le retour | Sentier des brumes (matin), École | `ch2_01_retour`, `ch2_01_porte` | loups et sanglier du Sentier, à guetter |
| 2. « Montre-moi » | Cour d'armes | `ch2_02_maitrise` | la Maîtrise (`deblocage.maitrise`, écran à venir) |
| 3. Les Crêtes | École, Crêtes | `ch2_03_ramata`, `ch2_03_cretes`, `ch2_03_duel` | le sabre ; aigles, duel d'entraînement contre Ramata |
| 4. La Forge éteinte | École, Forge du sommet | `ch2_04_ngando`, `ch2_04_forge`, `ch2_04_charbon_1..3` | la masse ; trois charbons à rapporter, sangliers des ravines |
| 5. Le feu | Forge du sommet | `ch2_05_feu` | imprégnation de feu, combat contre trois mannequins |
| 6. Le Cercle | Cercle des Rois, École (soir) | `ch2_06_cercle`, `ch2_06_veille` | le commandement ; Éla et Boué rejoignent l'équipe ; lettre de la Lance |
| Quête | École (veille) | `ch2_q_apprentis`, `ch2_tidiane_1..3` | entraîner les apprentis (+400 d'Expérience) ; trois indices sur Tidiane |
| 7. L'alerte | École (aube), Passe basse | `ch2_07_alerte`, `ch2_07_passe` | Tidiane guerrier rejoint ; CHANGER ; choix : apprentis à l'abri ou engagés |
| 8. Tchami | Passe basse | `ch2_08_tchami` | chasseurs (deux vagues) puis Tchami ; l'épargner ou l'abattre |
| 9. Le départ | École, Passe basse (soir) | `ch2_09_depart`, `ch2_fin` | Éla et Boué restent ; serment de Tidiane si Allégeance ≥ 20 ; `chapitre2.fini` |

Le fil tient dans `ch2.etape` (retour, porte, maitrise, ramata, cretes, ngando, forge, charbon,
feu, cercle, veille, alerte, passe, tchami, depart, fin). Lieux neufs, tracés selon
`docs/tech/traces.md` : `data/lieux/{cretes,forge_sommet,passe_basse}.json` (52 × 72 m) ; le
Sentier gagne deux clairières (loups, sanglier). Forêt des brumes : verbe PARTIR depuis l'École
(chasse libre, `ch2_chasse`).

## Combats (19 rencontres)

`data/battle/rencontres.json` (`ch2_*`), placements `data/battle/placements/{sentier_brumes,
cour_armes,cretes,forge_sommet,cercle_rois,ecole_monts,passe_basse,foret_brumes}.json`. Bêtes
(loups, sanglier noir, aigles des crêtes), trois entraînements (Sékou, Ramata, mannequins de
paille au feu), l'exercice du Cercle (Kamé commande Éla et Boué contre Tidiane et un élève),
les apprentis, la chasse, puis la Passe : deux vagues de chasseurs (archer, poseur de pièges,
porteur de bouclier) et Tchami. Ces trois derniers combats ont deux variantes, `_abri` et
`_engages`, selon le choix de l'étape 7. Fourchettes tenues par `test_battle_balance` ; chaque
combat (hors `_engages`) est gagné par la graine du bot (`test_chapter2`) ; Tchami se bat au
niveau 10 dans les deux variantes.

## Ce qui a été ajouté au moteur

- **Équipe par le récit** ([PartyEvents], `core/party/party_events.gd`) : événements
  `rejoint` (combattant, niveau relatif au chef), `quitte` (jamais le chef) et `experience`.
- **Pièges** (`effets.json` : `piege`) : posés par « Semer des pièges » ; le prochain coup au
  contact du porteur lui coûte 12 % de ses PV max ; une attaque à distance (`portee`) ne le
  déclenche pas ([BattleResolver]).
- **Climat par chapitre** : `chapitres.json` gagne `numero` ; le climat et les rencontres d'un
  lieu suivent le chapitre en cours si la région le décrit, sinon celui du lieu
  ([PlaceClimate].chapter_of, [EncounterField].chapter).
- **Conditions numériques** : `"allegeance.tidiane >= 20"` dans les scènes ([StoryScene]).
- **Verbe PARTIR** pour les sorties vers un autre lieu.

## Valeurs par défaut [D]

Toutes les répliques hors dossier ; Ramata alliée prévue (`ramata_alliee`) mais pas utilisée ;
compositions des combats de la Passe (à l'abri : Kamé, Tidiane, un « élève aîné » ; engagés :
Kamé, Tidiane, Éla, Boué) ; Éla à la fronde, Boué à la masse ; pièges à 12 % ; Allégeance de
Tidiane +4 si les apprentis restent à l'abri (22 au plus) ; texte du serment ; titre
« Le guerrier des Monts » ; positions des groupes, des charbons et des déclencheurs ; Tchami
950 PV.

## Pas encore là

Écran de la Maîtrise (PR suivante, sauvegarde v7) ; lieux peints et modèles de Ramata, Ngando,
Éla, Boué, Tchami et des chasseurs (volumes neutres) ; raccord vers le chapitre 3 (le fil du
chapitre 3 branche `ch2_fin`).
