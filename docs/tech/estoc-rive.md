# C9 — estoc de Modou

La même lance est tenue par les deux mains, avec une préparation horizontale, une poussée axiale et un retrait avant la chute de Pa Eboa. Le contact est contrôlé contre les vrais triangles du torse ; les paumes sont mesurées après les modificateurs du squelette, avant que Godot restaure sa pose de base. Lire les os hors de cette pile donnait un faux écart de plusieurs dizaines de centimètres.

`PerformanceClip` extrait la lecture déterministe des clips de `ScenePerformance`. Sans `transition_clip`, la lecture conserve le comportement précédent. Ce champ optionnel mélange la dernière pose de base au clip pendant la durée indiquée ; la fin de clip et les restaurations instantanées retrouvent directement le tableau final. Les poses mémorisées ne contiennent aucune référence de nœud et ne sont pas sauvegardées dans l’état narratif.

Le raccord de `rive_perche` emploie 0,22 s. Réduire uniquement la réaction de douleur laissait encore un redressement brutal de la tête au démarrage du clip ; cette version a été refusée. Le contrôle final suit la vraie peau du torse et de la tête de part et d’autre du raccord, en plus de la pointe et des prises de mains.

Les tests vérifient également la restauration après une vraie enveloppe de sauvegarde : un seul accessoire, aucun nouvel équipement, butin ou gain d’expérience. Les rapports géométriques sont facultatifs, via `TV_QA_FLEUVE_STAB` et `TV_QA_FLEUVE_STAB_SEAM` ; aucune écriture à un chemin macOS imposé dans la suite portable.

Limites : ce lot ne donne pas encore une trajectoire physique à la perche lâchée. Les réactions fines des proches et les funérailles restent à traiter. Les prises clairsemées du parcours continu permettent de contrôler la composition et les raccords narratifs, pas de conclure à la fluidité réelle.
