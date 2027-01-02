# Nuit au camp d’Ekok

Le carton de `ch8_05_blesses` annonçait la nuit sans changer le moment du lieu ; le piroguier et Kassoum restaient au soleil. Le champ explicite `moment_3d: "nuit"` demande maintenant ce changement pendant le noir opaque du carton, avant sa levée. Aucun changement de texte, choix, récompense ou indice ; aucune étape insérée, les ancres et indices de reprise restent stables.

`scene_moment_3d.gd` fournit un callback faible au carton et rétablit l’heure des cartons déjà passés lors d’une ancienne reprise. Le piroguier retrouve donc sa nuit avant sa première ligne, même depuis une sauvegarde antérieure au correctif. Une reprise avant le carton conserve sa transition normale. Sans champ ni hôte 3D, le comportement existant du carton reste inchangé ; les scènes 2D ne reçoivent pas cette mise en scène 3D.

`place_moment.gd` recalcule le climat avec les réglages existants et l’éventuel override de lancement. Il remplace ciel, éclairage, lointain, lumière cuite si disponible, ambiance, milieu, habitants et faune liés à l’heure. Les nœuds du héros, des compagnons, du récit, de sa distribution, de la caméra d’exploration et du sol sont conservés. Aucun double de personnage ni reconstruction de la carte physique. Les anciennes branches sont retirées avant l’ajout des nouvelles ; un second appel à la même heure est idempotent.

Le moment est enregistré dans `GameState.moment`, comme pour un voyage. Le voyage du matin déjà écrit dans `ch8_region_camp` doit ainsi refaire réellement le lieu au matin, au lieu de devenir une marche sans changement d’heure. Son point d’entrée reste celui du récit existant ; ce raccord doit être revu dans un parcours continu, pas seulement avec un appel direct au helper.

Les halos reconstruits suivent l’énergie sauvegardée de la région. Une vague d’éveil en cours conserve son état et n’est pas relancée. Le volume système et les réglages audio du joueur ne sont pas modifiés ; les contrôles QA emploient Dummy.

Tests ciblés : changement sous opacité complète, mêmes instances physiques, équipe / flags conservés, aller-retour matin / nuit, ciel unique, appel idempotent, ancienne reprise, heure sérialisée, vrai besoin de voyage au matin, état 2D inchangé et halos pendant / hors vague. Les captures natives vérifient ensuite les visages, la levée du noir et le dialogue réel. La peinture du batelier et le soin des blessés restent des chantiers distincts ; aucune note 18/20 n’est déduite d’un changement d’heure.
