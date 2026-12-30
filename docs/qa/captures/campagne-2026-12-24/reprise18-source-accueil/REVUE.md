# Source — accueil de Ndèye et portraits

## Constat et correction

À l’arrivée depuis C2, Sika est à `[-57 ; −30]`, Ndèye à `[-60 ; −32,4]`. La rotation 60° orientait son buste à l’opposé de l’enfant : son regard exigeait un retour au-dessus de l’épaule. Rotation **−129°**, vers la vraie position d’arrivée, sans déplacement ni changement de rayon / drapeau. Le portrait montre maintenant son visage dans l’axe de la conversation. Générateur régional synchronisé.

Clef des portraits de la Source : rapproché **2,2 → 0,85**, gros plan **3 → 1,15**, teinte **ffd9a8 → fff0df**. Lumière du monde, matériaux, caméras, scènes, choix et statistiques conservés. Réglage local à `source_region`, partagé par C3 / C4 ; pas d’augmentation de lumière sur les tissus. Les blancs restent forts en plein soleil : les textures / modèles ne sont pas déclarés corrigés.

## Validations

- Ancien état Source sur `8123b471` (avant ce lot, identique à la Source de `1fae3b37`) : **1 test rouge, 20/22 assertions**, les deux orientations de buste échouent ; pas d’erreur de parseur.
- Normal : **4 scripts / 24 tests / 12 924 assertions**, **80,710 s**, verts, accueil / leçon d’Ahou / systèmes C3 et C4.
- Haut : **1 script / 1 test / 22 assertions**, **2,879 s**, vert ; recoupement. Vraie peau de la tête au-dessus du panneau et sous les bandes cinéma en deux formats, identité de Sika conservée.
- C3 régional 3D **45,10 s**, C4 régional 3D **54,95 s**, C3 2D **8,56 s**, verts ; objectifs, sauvegardes et reprises vérifiés par le bot. Rapports candidats identifiés par HEAD `1fae3b37` avec les fichiers de ce lot non encore commités.
- Données **2 131**, code **1 891 fichiers ≤ 400 lignes**, traductions **5 035**, onze tests Python i18n verts ; droits **2 925 fichiers couverts**. Le contrôle de taille final doit confirmer le nouveau script.

## Preuves natives

Avant : copie `8123b471`, 538 images. Après : `1fae3b37 + candidat Source`, 538 images ; comparaison au même instant de la réplique « Bon. Je parlerai pour deux… ». Même profil haut, positions et phrase ; orientation / clef seules changées. Les SHA des lieux et acteurs sont joints. Les premiers essais à étiquette de conducteur héritée du Refuge ne constituent pas les preuves finales retenues ici.

Portraits de non-régression : Bassin du matin **552 images**, Aya le soir et de nuit **184 images chacun**. Sika orientée vers son interlocutrice dans ce conducteur ; ce sont des scènes construites, pas une preuve de l’approche réelle. Vues examinées : 240 / 330 au Bassin, 150 soir / nuit. Les sources SHA sont jointes. Rêve explicitement passé dans la capture ciblée d’accueil ; aucune validation artistique du rêve n’en est déduite. Tous les natifs sont minimisés dès création, à 24 images/s imposées, sans audio. Journaux natifs finaux sans erreur de script.

## Limites ouvertes

Le réveil reste décrit alors que Sika est debout ; la prise du cordon par Aya n’existe pas et les personnages restent trop éloignés pour ce contact. Ces scènes ne sont donc pas terminées. Aya conserve aussi un axe de buste à reprendre au Bassin ; prochain lot : approche, contact, vraie demi-clé et retrait. Les visages, plantes et reliefs restent stylisés, les fenêtres trop lumineuses.

Tests historiques en lieux séparés : avertissements d’inserts absents (`chute`, `appel`, `soin`, `mains`, `cachette`), sans erreur de script ni échec fonctionnel. Fermeture du runner C4 : **44 ObjectDB / 12 ressources**, non attribués à un bug visible du jeu et non déclarés corrigés ; aucune croissance mémoire en session n’est déduite. Les tests ne valident ni plaisir humain, ni fluidité sur téléphone, ni son. Aucune note 18/20 automatique.
