# Soin bref d’un blessé au camp d’Ekok

`ekok_soin_blesse` ajoute une prise au chapitre 8, uniquement dans `foret_region`. La didascalie canonique reste présentée **avant** le geste : elle conserve les blessures et la durée du travail que ce seul patient ne montre pas entièrement. Le héros joué est Sika ; le patient est le vrai `camp_blesse` / corps `jeune_ekok`, sans double ni nouveau recrutement.

Sika contourne le patient depuis sa position réelle, à une vitesse maximale de 1,4 m/s, puis se tourne avant le contact. Le blessé offre une main ; Sika regarde le geste, laisse paraître une lueur locale faible, retire ses doigts, puis le patient tourne et s’éloigne avant de reprendre une position attentive. Aucun étirement des bras pour compenser une cible hors de portée. Les trois plans suivent le même recalage temporel que les corps et la Source.

Il s’agit d’un léger appui des doigts, pas d’une pression pleine paume revendiquée. Le contrôle utilise les peaux skinnées, leurs triangles et leurs arêtes ; une petite distance entre sommets seuls ne démontre ni contact ni absence de traversée. `skin_mesh_distance.gd` complète le contrôle sommet-face avec la distance arête-arête. Le soin ne prétend pas montrer une jambe brûlée ni la fatigue de toute une nuit : ces détails restent dans la didascalie d’origine.

Le champ local `fin_au_noir` demande au routeur de tenir le noir après une prise réellement vue, avant son carton suivant. Il évite de réexposer une image de caméra d’exploration entre le geste et la nuit. Son comportement par défaut reste inchangé pour les autres événements. Le mode 2D et les prises passées / mouvements réduits conservent le carton ordinaire.

La prise est éphémère : les poses et la caméra sont libérées, aucun nouveau tableau persistant ni effet de guérison de statistiques n’est ajouté. Le contexte de reprise rétablit le tableau final, avec le patient dégagé, sans rejouer la Source. Les ancres canoniques retrouvent les anciennes répliques ; les indices sans ancre restent couverts par la version existante de `reprises_legacy.json`. Le positionnement de dialogue d’une ancienne reprise est recalé au résultat de la nouvelle prise.

Le récit, les choix, récompenses, objets, PV et règles de la quête optionnelle `ch8_q_blesses` restent conservés. Une réaction visible du patient ne donne aucun soin de statistiques au groupe. Les validations ciblées, natives et en parcours continu restent à associer à leur commit réel dans la revue QA ; aucun objectif de note n’est déduit du seul ajout de cette prise.
