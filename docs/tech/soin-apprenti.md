# Soin de l'apprenti à Sombe

Prise `sombe_soin_apprenti`, dans `ch7_07_forge`, uniquement dans `collines_region` et seulement lorsque l'herbe a réellement été obtenue. La 2D et l'ancien lieu `sombe` conservent la didascalie. Aucun changement de texte canonique, de choix de forge, de statistiques ou de récompenses : deux remèdes et 80 Cauris après la réplique.

Abena se tourne avant de marcher et rejoint le côté libre du blessé, approche l'herbe, presse puis retire sa main. Le blessé présente sa paume, regarde le geste puis Abena. Kamé se décale pendant le soin. Un insert en hauteur montre les mains sans panneau ; la réplique de soulagement revient sur le vrai visage de l'apprenti avec le panneau réel.

## Contacts et objet

Les repères droits d'Abena et gauches du profil `mineur` sont mesurés dans les mains réellement importées par Godot, pas au centre des os. `contacts_surface_seulement` limite ces repères aux contacts de surface explicitement demandés ; les poignées de main et prises d'armes existantes gardent leur fonctionnement.

La pression stabilise le repos des deux corps pour éviter qu'un cycle d'idle éloigne l'épaule et mette la cible hors de portée. Les bras ne sont pas étirés. Les doigts utilisent uniquement les articulations existantes : le corps Yao du mineur ne possède pas quatre chaînes de doigts indépendantes.

`herbe_cendre_soin.tscn` est une petite touffe de sept feuilles originales. Les feuilles appartiennent aux couches 1 et 2 : elles reçoivent l'appoint de la caméra du soin comme les mains. `PerformanceProp.repere_os` permet le décalage local d'un petit objet dans le repère réellement animé de l'os. Les objets existants gardent leur ancien comportement lorsque cette option est absente.

Le même nœud passe de la main soignante à la main blessée à 4,1 s. La rotation de réception compense l'opposition des deux paumes. La pression et le retrait ne doivent ni déplacer brutalement ni retourner les feuilles. `regard_os` permet de viser la main pendant le soin puis le visage ; la tête reste la cible par défaut des scènes existantes.

## Reprises et accessibilité

L'événement précède la réplique et ne distribue rien. Une animation réellement jouée retire uniquement la didascalie du panneau ; l'historique conserve le texte complet. Un passage rapide, les mouvements réduits et la 2D gardent la didascalie. Les anciens repères de sauvegarde sur la réplique doivent continuer à la retrouver malgré l'insertion de l'événement. Un nouveau tableau sauvegardé restaure l'objet et les positions finales sans rejouer les effets de quête.

## Validation

Les essais de convergence osseuse antérieurs ont été refusés visuellement : [diagnostic](../qa/captures/campagne-2026-12-24/reprise18-apprenti-contact-prototype/REVUE.md). Les tests ciblés couvrent l'absence d'herbe, la vraie peau déformée, les appuis, les normales opposées, la proximité des paumes, le transfert du même objet, les récompenses différées, la 2D et une reprise ancienne. La validation finale demande aussi le film et la revue des contacts / de l'approche / du dialogue, puis le parcours continu C7 identifié. Aucun score artistique ne découle du nombre de tests.
