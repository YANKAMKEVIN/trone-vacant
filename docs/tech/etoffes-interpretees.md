# Étoffes interprétées — portage et transmission

Premier usage : `ch4_06_tombeau`, source `c3a837ac`. L’accessoire original `lambeau_aube.tscn` fournit deux coins distincts : `Prise` et `PriseReception`. Ce système règle une mise en scène ; il ne simule pas physiquement un vêtement.

Une phase d’accessoire peut déclarer `prise_tissu: true`, un `acteur`, un `os` et éventuellement `repere_tissu`. Le modificateur du squelette porte alors l’étoffe dans le monde, depuis la paume mesurée et la gravité. Le parent conserve sa fonction de propriétaire. Les transformations des maillages sont publiées avant le rendu : conserver seulement la bonne transformation côté script laissait une image native incorrecte au changement de main.

`appuis_tissu: true` met aussi à jour l’étoffe posée. La correction de surface aplatit localement le pli sous les paumes ; les tableaux de sommets sont copiés pour chaque instance. Le PackedScene partagé reste intact. La chute s’adapte à la hauteur de la main pour préserver le terrain. Les normales restent celles de l’accessoire de référence ; aucun tissage détaillé ni drapé physique n’est revendiqué. Le coût mobile de la reconstruction du petit maillage reste à profiler.

Une liaison de contact ou de regard accepte `objet` et `repere_objet`. Lors d’une transmission, `fige_contact: true` capture le repère avant le changement de parent ; la main qui reçoit ne poursuit ainsi pas son propre accessoire. La main précédente conserve un appui décroissant pendant le retrait. Les champs `repere_tissu` et `repere_objet` sont des identifiants exclus des traductions ; un même mot dans `texte` reste traduisible.

Les poses peuvent conserver le portage d’un bras via `_portage_Left` / `_portage_Right`, avec une cible locale en mètres dans `portage_mains`. Les jambes gardent l’allure. `allures_inversees` permet un retrait à reculons sans retourner le corps au milieu d’un appui. Ces options sont explicites ; aucun changement général des autres accessoires ou allures.

La reprise du tombeau distingue découverte, étoffe tenue et départ. Les bornes `inclut_avant` et `avant_fin` permettent de restaurer le bon tableau aux anciennes répliques ; elles ne rejouent ni geste ni conséquence. La 2D et les gestes non vus conservent les textes. Les prises `tombeau_grave` et `tombeau_eau` du chapitre 12 restent distinctes.

Validation : contacts de peau, corps / pierre / étoffe, terrain, propriété de l’objet et anciennes sauvegardes sont contrôlés, ainsi que l’image immédiate du transfert. Une bonne mesure de repère ne prouve pas une bonne image rendue : conserver une revue native des images avant / pendant / après la transmission.
