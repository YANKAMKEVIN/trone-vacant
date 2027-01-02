# C9 — pousser la vraie coque, tenir la pagaie

Source jeu `baace323d259b8435fecceae6b0dc415216c2d0a`, même branche / PR #431, sans fusion. La scène utilise la pirogue déjà présente dans le lieu : contact de la main gauche, retrait, dérive et transport de ses passagers, puis raccord vers l’ordre et la chute. Une pagaie unique suit les deux vraies paumes ; les inserts suivent le siège déplacé.

## Mesures et tests exécutés

**12 tests / 998 assertions**, cinq scripts sur commit figé, **25,268 s moteur / 30,341 s réelles**, tous réussis, journal sans erreur ni fuite. Profils QA isolés, headless, audio Dummy. [Exécution](boat-paddle-baace.json), [journal](boat-paddle-baace.log), [inventaire des sources](source-baace.json).

Le contrôle de poussée mesure les vrais triangles de peau et de coque à **27 instants sur 3,25 s**, approche et retrait compris. Aucun croisement d’arête au-delà de la marge de 3 mm ; appui de paume à environ **3,8 mm** pendant le contact. [Mesures](boat-contact-measures.json). Le contrôle de pagaie parcourt 53 instants : repères des deux paumes à 18 mm de l’axe, rigidité, longueurs de bras conservées, absence de traversée de coque et pale atteignant l’eau. Il ne faut pas présenter ce dernier contrôle comme une mesure de tous les triangles des doigts contre le cylindre. Le lot teste aussi l’unicité des objets, les trois prises successives, la restauration, le passage rapide, les mouvements réduits et les conséquences/statistiques inchangées. Les contrôles existants C6 et de chute C9 restent verts.

**2 131 données valides**, **1981 fichiers de code ≤ 400 lignes** et diff sans erreur d’espacement après intégration. Textes, choix, récompenses et règles conservés ; la 2D n’exécute pas ces prises. Le parcours 2D historique 19c reste sourcé dans son propre lot et n’est pas présenté comme une nouvelle exécution 2D sur baace.

## Captures ciblées et corrections refusées

[Film final](candidat-final/rive.mp4), **559 images / 23,292 s à 24 Hz**, sans piste audio. Natifs 1170 et 960 : **12,329 / 11,782 s réelles**, fenêtres minimisées avant création, journaux propres. Départ d’un vrai checkpoint QA après le combat C9 a36 ; ciblage reconstruit à l’index 8, combat non rejoué ici. Ce n’est pas une traversée continue : celle-ci est distinguée ci-dessous. Les trois fichiers du prototype correspondent exactement au commit baace : [hashes](candidat-final/correspondance-commit.json).

Revue finale : aperçu 0/4/8/12/16/20 s ; contact 0,5 à 2,5 s tous les 0,5 s ; dialogue 21/22/23 s ; captures 960 aux images 36, 60, 384 et 540. Le retrait ne superpose plus un pas à la pose de poussée. L’insert initial se plaçait dans une racine après la dérive : refusé, puis recomposé au-dessus du bateau, visage et main supérieure lisibles. La main inférieure reste partiellement cachée par le panneau pendant la réplique finale ; elle est visible et contrôlée pendant le geste sans panneau.

La première proximité de paume passait mais les doigts traversaient le bois : **61/71 assertions**, puis **76/77** après une première correction. Les refus sont conservés dans `refus/`. La main est maintenant orientée avant l’approche et retirée avant relâchement ; la flottaison ambiante de cette seule coque est suspendue pendant la prise puis restaurée. Un natif 960 intermédiaire avait une fermeture sale (26 objets / 10 ressources) ; le conducteur détache ses lecteurs et laisse finir les libérations. Le diagnostic verbeux suivant ne conserve que des conversions RGB8→RGBA8 préexistantes, puis les deux dernières prises normales sont propres. Aucun correctif de fuite du jeu n’est revendiqué.

## Limites artistiques

La poussée et la tenue de pagaie progressent ; toute la mort de Pa Eboa n’est pas terminée. Prise de la perche, estoc de Modou, chute physique de l’accessoire et réactions fines de Kamé restent ouverts. La peinture du vêtement d’Ekwalla est toujours trop contrastée. La pirogue funéraire, les enfants des îles, Étondè agenouillée et l’étreinte d’Akwa doivent encore être mis en scène. Aucun 18/20 automatique et aucune validation mobile revendiquée.

## Parcours continu

C9 natif complet sur baace depuis la vraie fin QA C8 paix a897 : **257,956 s réelles**, **12 373 sources sans dérive**, journal propre et sauvegarde finale **identique octet par octet** à a36, elle-même identique au témoin 19c reconstruit v8. [Exécution](continuite-baace/execution.json), [comparaison](continuite-baace/comparaison-sauvegardes.json).

[Film en contexte](continuite-baace/rive-aveu-funerailles.mp4) : **143 s / 572 images à 4 Hz**, sans piste audio. Tout le parcours est joué et rendu ; seuls rive après le vrai combat, aveu et funérailles sont enregistrés puis concaténés. [Bornes des segments](continuite-baace/capture.json). Revue 0 à 140 s tous les 20 s, puis 1/2/3 s et 29/30 s pour le contact et le dialogue d’Ekwalla. Le dernier insert reste dégagé dans ce vrai parcours ; les poses génériques de l’aveu et les funérailles hors champ restent visibles et constituent la suite du chantier. Aucune conclusion de fluidité réelle depuis ce film à 4 Hz.
