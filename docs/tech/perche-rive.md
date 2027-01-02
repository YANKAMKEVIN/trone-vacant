# Perche de Pa Eboa : vraie prise et lâcher

Source du correctif : `5651f1504ac1dee82aa075d6b6e107513c897e32`. Seul le tableau `rive_perche` change dans les données ; aucune réplique, conséquence, récompense ou durée de scène modifiée.

La perche existante reste le même objet. Un modificateur de squelette optatif `prise_une_main` aligne sa hampe verticale sur la vraie main. Le repère `prise_main_m` est calibré dans l’os de cette main contre les triangles de peau ; ce repère n’est pas une estimation du centre de la paume. Le poignet est corrigé dans la pile des modificateurs, jamais par un appel manuel qui réécrirait la pose de base.

À 2,5 s, le même objet se détache depuis son dernier transform rendu. `chute_duree` interpole l’orientation et la translation horizontale, avec descente quadratique, pendant 0,7 s. La rotation finale est réappliquée après la sortie de l’attache `top_level`, qui pouvait altérer la rotation locale. La perche rejoint la vraie nappe à y = 0 ; le sol immergé de cette zone vaut −0,264 m. Une reprise, le passage rapide et les mouvements réduits rejoignent directement le tableau final.

Le départ du clip de chute pouvait provoquer un saut de la main. `transition_mains` est optatif et concerne ici uniquement la main droite : interpolation depuis la dernière pose réellement jouée, direction du coude conservée, solveur géométrique sans étirement des os. Le raccord s’efface à la fin de `transition_clip`. Les scènes sans ce champ conservent le comportement précédent.

Les contrôles mesurent peau et bois dans la même image après la pile des modificateurs. Le nouveau test protège la continuité de la perche, les reprises et mouvements réduits, 24 instants de chute sans traversée du corps hors doigts, puis trois vrais contacts doigts–bois sans croisement. Le contrôle existant de l’estoc parcourt désormais sa préparation avant de comparer les surfaces de tête, torse, main et avant-bras au raccord du clip ; une lecture immédiate de la première pose non stabilisée produisait un faux saut supplémentaire.

Les prototypes avec deux mains derrière le dos, collisions du corps ou doigts enfouis dans le bois ont été refusés. Le fondu du seul poignet était également insuffisant : il déplaçait trop brutalement le coude. Les mesures et limites de livraison sont dans la [revue du lot](../qa/captures/campagne-2026-12-24/reprise18-perche-main/REVUE.md).
