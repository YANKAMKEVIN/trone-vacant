# Dialogue → combat : conserver le propriétaire de la caméra

Le C6 continu `60c24efe` a révélé un combat après le dispensaire filmé par la caméra d’exploration : héros hors champ, falaise occupant l’image, ennemi coupé. [Image du parcours réel](combat-cadre-refuse-60c.jpg), vers 400 s du film 8 Hz ; ce défaut de composition ne dépend pas d’une appréciation de fluidité. L’ancien témoin `25d07221` ne le montrait pas à ce moment : le changement de durée du soin a exposé une course déjà possible entre deux caméras.

## Reproduction et correction

Le même banc nettoyé ouvre un dialogue, commence son retour d’exploration, engage une vraie scène de combat avant la fin du glissement, puis fait terminer ce retour. [Avant](avant.log) : un test sur deux échoue, la caméra d’exploration remplace celle du combat (7 / 9 assertions). Le correctif fait céder explicitement `DialogueStaging` au début de `EncounterField.engage`, avant de construire la scène de combat. [Après](apres.log) : **2 tests / 9 assertions**, propres. Le deuxième cas vérifie que la caméra d’exploration revient après le combat.

Le banc retire la scène de combat avant le lancement différé de son simulateur : il teste le relais de caméra, pas une simulation artificiellement abandonnée au milieu d’un `await`. Les premiers essais sans ce nettoyage signalaient huit objets / deux ressources à la fermeture ; ils ne sont pas assimilés à une validation propre.

Le correctif ne change ni placement, technique, statistique, récompense ou règle du combat, ni le système 2D. La suite élargie caméra / dialogue / Mbanda a initialement passé 33 cas sur 34 : la marque cutanée échoue sur le corps détaillé et est corrigée séparément. La revue native sur la source corrigée reste nécessaire ; aucune note 18/20 n’est déduite de ce banc.

## Deuxième retour différé : tableau du patient

La capture native complète sur `898cf2e4` a refusé la première correction seule : le tableau instantané du patient au repos reprenait aussi la caméra, après l'engagement du combat. [Image refusée](tableau-camera-refuse-898.jpg). `ScenePerformance.settle()` assimilait l'absence de caméra propre à une possession de la caméra courante. Il ne rend désormais l'exploration que si la prise possédait effectivement la caméra, ou si aucune caméra n'est active.

[Régression avant](tableau-avant.log) : 2 tests sur 3, 11 assertions sur 12. [Suite après les deux corrections](suite-finale.log) : **42 tests / 474 assertions**, 7 scripts, 55,478 s ; aucun échec ni fuite à la fermeture. Le banc de relais attend quatre frames physiques pour laisser les tableaux différés se nettoyer. Cette suite couvre aussi Mbanda, les contacts, les scènes visualisées et les prises consécutives. Le cas de repli d'insert inconnu émet son avertissement volontaire. La capture native finale reste le juge du cadrage réel.
