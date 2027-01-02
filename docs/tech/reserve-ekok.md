# Réserves d’eau d’Ekok

La région continue montrait le texte des jarres sans les objets ni leurs deux sentinelles. Les trois jarres du modèle existant sont maintenant placées près du déclencheur `jarres`, sans loot ajouté. Deux corps de lanciers distincts surveillent le village ; ils tiennent leur lance pendant les répliques et disparaissent lorsque l’eau est libérée ou que l’étape 10 est atteinte. Aucun nouveau combat ou drapeau d’histoire.

`tools/region/eau_foret.py` pose les trois props et dégage les semis sous les poteries ; `foret.py` utilise le même module. Son exécution seule actualise ces données sans recalculer le relief, les arbres et la texture du sol. Le résultat est idempotent. Trois fougères retirées au contact ; reste du semis inchangé. La première jarre a été décalée après contrôle du trajet existant, pour conserver son passage.

Le générateur `recit_foret.py` et son résultat portent les deux gardes, leurs profils et conditions. `StoryCast` lit seulement sur demande le champ `arme`, via le système de prise existant ; `geste_pendant_dialogue` garde une posture déjà tenue lors d’une reprise. Les autres travaux restent interrompus pendant une conversation. `WorkPose.hold` installe cette posture immédiatement, sans bras qui se lève au chargement.

Les deux didascalies canoniques (`ch8_03_soir`, `ch8_indice_jarres`) utilisent un insert régional sur les réserves. Les jarres sont devant la caméra et Sika reste du côté du village, pour ne pas masquer les poteries à l’interaction. `coupe_camera` impose uniquement sur ces répliques une coupe, sans survol des maisons depuis l’exploration. Aucune modification du réglage partagé des autres dialogues. Le contexte `ekok_jarres` rétablit le repère à la reprise de l’indice, sans rejouer un geste ni changer son attribution. La 2D et l’ancien lieu gardent leurs présentations habituelles.

Les tests vérifient corps, armes réelles liées aux os, maintien de posture et orientation visible, trois jarres posées au sol, sujets au-dessus du panneau dans les deux formats, ancienne reprise, indice obtenu à la même étape, présentation 2D conservée et distance au trajet existant. Les films natifs et le parcours continu restent nécessaires : une projection mathématique ne prouve pas l’absence de feuillage dans un objet ni la qualité du plan.

La nuit annoncée à Ekok et au camp garde encore une ambiance trop diurne ; ce lot ne la présente pas comme corrigée. Le modèle d’enfant reste documenté dans [le brief dédié](../art/brief-enfant-ekok.md).
