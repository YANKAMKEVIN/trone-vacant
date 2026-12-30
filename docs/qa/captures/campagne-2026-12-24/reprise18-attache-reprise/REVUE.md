# Reprise d’un accessoire dans la même main

Une restauration pouvait retirer un objet de sa main, puis le replacer dans cette même image. L’attache ancienne, encore présente mais programmée pour suppression, était réutilisée : elle détruisait l’objet neuf à la fin de l’image. Une nouvelle attache est maintenant créée dans ce cas. L’objet reste unique et les autres propriétaires continuent à libérer leurs accessoires.

Correctif isolé du prototype artistique du tombeau, qui n’est pas livré avec ce lot. **4 tests / 14 assertions**, 3,45 s, sur la source de jeu `954c766e` et les deux fichiers candidats ; le code de base concerné est identique à `86300ac8`. 14 032 fichiers figés, sans dérive. [Journal](tests.log), [source](validation.json). Profil QA isolé, headless, Dummy.

Le banc signale encore **4 objets / 1 ressource** à la fermeture. Le correctif ne prétend pas résoudre ces avertissements intermittents ni valider la qualité artistique d’un échange de tissu.
