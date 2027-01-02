# C9 — un Grand Silure réellement combattu

Correctif `19c1c0a7`, même branche et PR #431, sans fusion. [Contrat technique](../../../../tech/silure-fleuve.md).

## Défaut reproduit

La vraie fin C8 contient déjà la victoire `combat.silure` du chapitre 6. Le groupe C9 reprenait ce même nom. Le premier parcours continu fbe a fini avec les filets attribués, mais **zéro Grand Silure vaincu** ; un avertissement signalait le combat absent. Le bot attendait un drapeau déjà vrai au départ. [Parcours refusé](controle-fbe-refuse/), [diagnostic](controle-fbe-refuse/diagnostic.json). Le code de sortie moteur zéro ne vaut donc pas validation de ce combat.

La reproduction minimale, ajoutée avant les données corrigées, échoue dans les deux moteurs de rencontres et sur la distinction des anciennes victoires : **3/6 tests réussis, 13/17 assertions**, **1,570 s moteur / 6,563 s réelles**. [Rapport rouge](rouge.json), [journal](rouge.log). Aucune erreur moteur ; échecs fonctionnels attendus.

## Correction et reprises

Le groupe propre `silure_fleuve` conserve exactement la rencontre `ch9_silure`, ses combattants, statistiques, terrain et équipe. Les générateurs et les trois bots complets attendent maintenant ce groupe. L’alias canonique `id: silure` du récit conserve les ancres avant et après le combat.

La migration existante ne reconnaît une ancienne victoire C9 qu’avec l’ancienne victoire / issue, les filets acceptés et un Grand Silure effectivement vaincu dans le bestiaire. Elle ne réattribue aucun gain. Les anciennes quêtes déjà achevées ne sont pas rouvertes pour réparer rétroactivement une bataille autrefois sautée.

## Tests et parcours exécutés

- **12 tests / 46 assertions**, deux scripts, **1,615 s moteur / 6,445 s réelles**, réussis sur le commit figé, sans patch : [rapport](cibles-19c.json), [journal](cibles-19c.log). Indépendance 2D et 3D, preuve ancienne réelle, absence de double gain, défaites / fuites refusées, ancres stables ; les tests existants de Kouassi restent verts. Le vert candidat précédent est conservé séparément.
- Continu C9 headless depuis la vraie fin QA C8 paix fbe : **168,119 s réelles / 5 880,817 s simulées**, **87 repères**, journal propre et **12 364 sources sans dérive**. [Exécution](controle-19c/execution.json), [session](controle-19c/session.json), [reconstruction Godot v8](controle-19c/reconstruction.json). Cette fin C8 est strictement identique à la fin native a897 livrée ensuite.
- État final contrôlé : **1 Grand Silure vaincu**, victoire `combat.silure_fleuve`, chapitre 9 terminé, arrivée `terres_region`. [Sauvegarde QA](controle-19c/chapitre9_region-save.json). Les écarts avec le parcours défectueux sont explicites : [feuilles différentes](controle-19c/differences-feuilles.json). Bestiaire, expérience réellement acquise, nouveaux drapeaux et durée de jeu changent puisque le combat a enfin lieu ; les autres domaines sont identiques. Ce parcours n’est pas présenté comme strictement identique au parcours qui avait sauté le combat.

Profils isolés avant tout lancement et compilation, headless / Dummy, aucune sauvegarde personnelle et volume système inchangé. [Conducteurs](conducteurs/), [empreintes de sources](sources-19c.json).

## Compatibilité 2D et capture refusée

C9 2D natif minimisé depuis son départ QA dédié, et non depuis la fin 3D C8 : **58,916 s réelles / 891,3 s simulées**, **74 sauvegardes relues**, Grand Silure vaincu et nouveau drapeau vérifiés dans la sauvegarde finale. [Exécution](controle-2d/execution.json), [journal](controle-2d/moteur.log), [état final](controle-2d/final-save.json). Journal propre : aucune erreur de matériau, script ou fermeture. Le bot conserve sa validation réelle ; seule sa sortie est différée pour libérer le banc. [Conducteur](controle-2d/), aucune source du jeu modifiée par ce nettoyage QA.

La première capture native s’est arrêtée à sa limite de **6 000 images**, trop basse pour ce chapitre, puis Godot a terminé par une exception `recursive_mutex` lors de la sortie forcée. **Code -6, parcours non validé** : [exécution](natif-limite-refusee/execution.json), [journal](natif-limite-refusee/controle.log). Le défaut du conducteur est identifié par la limite exacte et l’erreur `QA_CAPTURE_C9_FAILED` ; on ne déduit pas de cette sortie que la progression du jeu est cassée. La seconde prise utilise une limite supérieure et sépare chaque changement de scène dans son manifeste. Le premier manifeste groupait plusieurs scènes consécutives sous le nom du segment initial : ses étiquettes ne sont pas un découpage narratif fiable. [Extrait de la prise interrompue](natif-limite-refusee/rive-avant.mp4), sans valeur de parcours complet.

## Continuité native et revue indépendante

Seconde prise native **19c**, depuis la vraie fin C8 a897 : **332,882 s réelles / 5 880,817 s simulées**, **87 repères**, journal propre et 12 364 sources sans dérive. [Exécution](continuite-19c/execution.json), [session](continuite-19c/session.json), [reconstruction Godot v8](continuite-19c/reconstruction.json). Sauvegarde finale **strictement identique au contrôle headless**, temps compris : [comparaison](continuite-19c/comparaison-controle.json). Le Grand Silure a réellement été vaincu dans les deux parcours.

Le parcours entier est rendu à 4 Hz ; les scènes C9 et leurs brefs raccords sont enregistrés : **10 965 images / 2 741,25 s**, [segments exacts](continuite-19c/capture.json). Le film complet local est conservé hors Git en raison de sa taille : [emplacement et provenance](continuite-19c/film-complet-local.json). Aucun verdict de fluidité humaine tiré de cette cadence.

Le [montage des répliques](continuite-19c/repliques.mp4) contient 83 fenêtres de trois secondes, **996 images / 249 s** ; [mapping exact vers les images sources](continuite-19c/selection-repliques.json). Il comporte des coupes et ne représente pas un film continu. Les quatre répliques C10 du journal sont hors de ce montage. Revue à 0 / 6 / 12 … / 246 secondes, complétée par la rive 201–233 toutes les deux secondes dans l’original, soit 6–38 secondes dans l’extrait précédent (début source 195 s) et les [funérailles / serment](continuite-19c/funerailles-serment.mp4), 0 / 10 … / 70 secondes.

## Limites artistiques observées

La progression est maintenant contrôlée en headless et en natif ; cela ne conclut pas à une qualité artistique aboutie. L’embuscade et la rive possèdent déjà des animations : elles seront examinées en contexte avant toute modification. Les funérailles restent une priorité de revue. Pas de note 18/20 automatique.

Quatre autres collisions de noms sont des candidats d’audit, pas des correctifs livrés : loups C1/C2, sanglier C2/C6, singes C3/C8, Bakary C8/C14. Ne pas effacer d’anciens drapeaux ni réattribuer des récompenses sans preuve.


Première critique visuelle de la rive (extrait source 19c, avant toute nouvelle correction artistique) : Pa Eboa pousse sans contact avec la coque ; la pirogue ne démarre pas avec le geste ; la perche change brutalement d’orientation et de position ; des troncs et herbes masquent le corps et le contact du coup ; Ekwalla ne guide pas vraiment sa pagaie avec les deux mains ; Kamé garde ses bras dans une pose d’action générique. Ce sont des défauts à corriger, pas des scènes déclarées abouties. Le bref menu du foyer à l’entrée du segment se ferme avant le dialogue : aucune panne de fermeture du menu conclue sur cette seule image.


La revue de la fin C9 ajoute trois priorités visibles : les funérailles décrivent la pirogue fleurie mais ne la montrent pas ; Étondè reste debout pendant une réplique qui la dit à genoux ; le retour d’Akwa ne montre pas l’étreinte annoncée. Des départs de répliques coïncident aussi avec des effets verticaux et une notification de Serments répétée : origine et comportement à vérifier avant de conclure à un défaut du jeu. La main de Yao manque le levier dans le montage de la tour. Le cadrage et l’appui de la chute de Pa Eboa sont travaillés dans le lot suivant, sans présenter ces autres points comme corrigés.
