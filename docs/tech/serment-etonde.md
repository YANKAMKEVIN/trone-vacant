# Serment d’Étondè : geste, tissu et branche choisie

Sources : `6beec8f0` / `572d081b` pour les premières prises, `6de7bfdd` / `f58b2928` pour l’arrêt du voile, les appuis et les axes réels, `19274e21` pour les portraits dégagés. Elles précèdent les paroles existantes de `ch9_12_serment` ; textes canoniques, recrutement d’Ekwalla, actes provinciaux, serment, rêve et passage à Sika restent inchangés.

La préparation cadre Kamé. Les compagnons présents deviennent témoins et, s’ils occupent la place d’Étondè, reculent avant la flexion. Le cadre suivant montre le geste, puis la parole. La branche `jure` s’agenouille ; `refuse` demeure debout et baisse la tête. Le héros conserve sa position réelle.

La robe est un dérivé du modèle existant, avec repos, rig, animations, triangles et textures conservés. Trois formes correctives mesurées, deux actives au plus. `PerformancePose` ne charge le correctif que lorsque `_robe_etonde` est demandé ; sa libération remet les valeurs à zéro sous contrôle du propriétaire. La posture de refus n’hérite pas du tissu agenouillé. Les vrais points de pieds sont propres au corps d’Étondè et ne modifient pas les autres corps. Les jambes sont repliées à 96°, les chevilles à 80° et 78°. Le minimum d’un pied seul ne prouve pas l’appui du second : le contrôle les mesure séparément, ainsi que l’écart pied–genou. Le mode `_sol` gère les genoux dans le tableau final ; les appuis de pieds mesurés protègent la descente.

`reprises_phases` accepte une condition `si` optionnelle. Elle est testée avant de choisir la prise : une dernière réplique d’Ekwalla ne doit pas restaurer le refus simplement parce que son index vient après l’étiquette de refus dans le JSON. Les usages sans condition restent identiques. Anciennes ancres et anciens index sont conservés sans rejouer les conséquences.

Les fixtures et le générateur sont documentés dans [l’atelier de tissu](../../tools/animation/etonde_serment/README.md). La régénération réelle est identique octet pour octet au GLB intégré. Les contrôles de peau tiennent compte des formes correctives ; mesurer la seule géométrie au repos aurait conservé le faux rouge de la première robe.

[Films, refus et validations](../qa/captures/campagne-2026-12-24/reprise18-serment-etonde/REVUE.md). Les captures ciblées reconstruisent explicitement une phase et s’arrêtent après la première parole. La traversée continue est qualifiée séparément. Ces correctifs ne remplacent pas un drapé artistique dédié et ne valent pas attribution automatique d’une note.

## Correction de la première intégration

La continuité sur `572d081b` était fonctionnellement verte mais visuellement refusée : arrivée de Kamé dans l’axe d’Étondè, voile de course restant actif, tibias relevés. Le nouvel `axe_relation` est optionnel : les prises sans cette clé gardent leur axe écrit. La caméra se compose autour des positions réelles des interlocuteurs ; `vers_joueur` permet à l’acteur de s’orienter vers le héros pendant la préparation. La première pose du héros est déjà tournée à la coupe, sans translation de son arrivée.

`PlayerMoves.cancel_for_scene` libère le voile de déplacement. La prochaine course peut le recréer : on ne désactive pas durablement le pouvoir. Le contrôle reproduit l’ancien échec et vérifie l’arrêt puis la recréation de l’émetteur.

La terrasse visuelle est au-dessus du terrain logique, avec un relief différent en qualité haute et moyenne. `surfaces_appui` désigne explicitement la pièce du décor pour Étondè ; `PerformanceFootSurface` construit une seule fois son TriangleMesh local, puis mesure les points de semelles sur cette surface. Hors de cette option, le terrain historique demeure la référence. Le refus utilise aussi ces appuis. Aucun collider ou décor global n’est déplacé. `hauteur_heros` et `hauteurs` placent les autres corps sur la plateforme sans changer leurs X/Z.

Le banc de peau complet mesure indépendamment chaque sommet skinné, formes correctives comprises, au-dessus des vrais triangles de terrasse. Le contrôle d’occlusion utilise les deux faces des vrais triangles du héros et sept arrivées, dont une arrivée alignée qui échouait sur l’ancienne intégration. Les anciens verts n’effacent pas ce contre-exemple.

Les portraits finaux utilisent une distance de 1,60 m et un champ vertical de 32°. La non-occlusion du visage ne suffit pas : le contrôle cherche aussi les sommets visibles du héros dans le rectangle supérieur du portrait 16:9, pour les sept arrivées et les deux branches. Le grand plan du geste conserve sa composition distincte.
