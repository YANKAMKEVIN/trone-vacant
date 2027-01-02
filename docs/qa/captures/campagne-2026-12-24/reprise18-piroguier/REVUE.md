# C8 — le piroguier parle enfin à l'écran

Source **b03f292d21ed841210f90d123d78cf3111d0c872**, 12 353 fichiers non documentaires figés sans dérive. Même branche, aucune fusion. Le piroguier dispose d'un corps de batelier dans la distribution régionale pendant `ch8_05_blesses`, près de Kassoum ; il est retiré après l'échange. Le générateur régional est mis à jour avec son résultat. Aucun changement de texte, de choix, de recrutement ni de récompense.

## Validation

**7 tests / 1 520 assertions**, trois scripts, **9,835 s moteur / 16,919 s réelles**, tous réussis, journal propre. Corps réel, cadrage sur le locuteur, ancien point de reprise, un seul messager, départ et passage au fromager, équipe inchangée ; relief / pont / fleuve et traqueurs régionaux couverts. [Résultat](regressions.json), [journal](regressions.log). Le champ historique `patch_non_committe` du conducteur a été remplacé dans le rapport livré par la vérification de ces trois empreintes contre les blobs du commit : les fichiers exécutés sont bien ceux de b03f.

Deux captures natives canoniques complètes 1170×540 / 960×540, **488 images chacune**, **16,589 / 18,984 s réelles**, journaux propres et sources sans dérive : [1170](execution-1170.json), [960](execution-960.json), [journaux](natif-1170.log) / [960](natif-960.log). Profils QA isolés avant démarrage, fenêtres minimisées dès création, Dummy ; aucun changement du volume système. Départ construit par le preset C8 au camp, pas de nouveau parcours continu sur ce commit. Le [parcours continu antérieur c3b](../reprise18-continuite-c3b-ch8/REVUE.md) reste une preuve distincte.

[Film complet, 20,333 s à 24 Hz, sans son](scene-complete.mp4), images natives 180 / 240 / 310 relues dans les deux formats : [piroguier 1170](piroguier-1170.jpg), [Kassoum](kassoum-1170.jpg), [réponse 960](reponse-960.jpg). Carton nocturne conservé, rumeur cadrée sur le batelier, question de Kassoum puis réponse du messager, réaction de Sika et prochaine destination. [Résultat de scène](resultat-1170.json), [conducteur](conducteur.py.txt). Cadence fixe / capture : aucune mesure de fluidité humaine ou mobile.

## Limites

Le batelier est un profil existant ; la peinture de sa peau reste irrégulière. Les gestes de travail au fond du plan de Kassoum attirent l'œil. Le carton annonce la nuit mais l'éclairage conserve une ambiance trop diurne. Les soins des blessés restent décrits. Ces limites ne sont pas déclarées corrigées par l'ajout du locuteur ; aucun 18/20 automatique. Le soin de l'enfant d'Ekok est un chantier distinct encore en prototype.
