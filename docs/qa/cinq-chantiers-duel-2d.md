# Duel peint et Porte-conduit — réception du lot

17 décembre 2026 ; branche `codex/kame-garde-approche`, PR #339, sans fusion.
Les cinq axes autorisés sont traités ensemble ; les observations humaines restent ouvertes.

## Résultat jouable

- Deux contacts compacts du garde, appuis et pointe recalibrés ; portée commune vérifiée
  pour les deux camps et les trois attaques de Kamé. Les dessins historiques restent archivés.
- Exercice « Trois usages de la lance » : capitaine résistant et deux gardes voisins.
  Frapper restitue l'énergie selon la règle existante, Percée ignore 30 % de défense,
  Balayage touche un voisin. Pas de multiplicateur de dégâts créé pour l'exercice.
- Effets de contact différenciés : bref, dirigé ou dispersé selon la technique.
  Les effets restent petits et peints ; les sons existants sont conservés. Les plans courts
  des attaques liées restent réservés aux actions exceptionnelles ; pas de cinématique
  répétitive ajoutée aux trois attaques courantes.
- Porte-conduit peint, huit dessins : garde, préparation sèche, contact sec, pression,
  contact chargé, parade, réception et purge. Réserve asymétrique de laiton/céramique,
  outil de forge ; le piston et le levier complètent la couleur. Pilote d'entraînement 2D,
  sans insertion dans la campagne ni annonce d'un modèle 3D livré.
- Session de référence et fiches d'observation rassemblées dans `reference-jouable/`.
  Le prologue et le chapitre 1 existent déjà. Une découverte de 20–30 minutes est proposée,
  avec point atteint réellement relevé ; cette durée n'est pas encore mesurée chez un joueur.

## Garanties du pilote

Pointe → préparation → charge ciblée → frappe → purge → pointe.
Le tour de préparation ne blesse pas. Au moins une action alliée complète est nécessaire
avant la frappe chargée, même si la vitesse donnerait un deuxième tour au porteur.
Un coup normal conserve la charge ; un coup brise-bouclier qui inflige des dégâts l'annule.
Paralysie, mort ou perte de la cible annulent ; aucune substitution silencieuse.
La purge n'inflige aucun dégât et ne recharge pas immédiatement. Valeurs initiales [D] :
420 PV, force 24, vitesse 22, puissances 90/150, à éprouver humainement.
Fracas et la masse sont disponibles dans cet exercice, indépendamment de la partie.

Le terrain d'entraînement suit maintenant la version 2D. Le pilote reste masqué dans
le terrain 3D, qui n'a pas encore son modèle équipé. Le bouton « suivant » saute les
exercices indisponibles. Aucun progrès, PV ou objet de la campagne n'est consommé.

## Contrôles

- Catalogue, écran d'entraînement et duo : 28 tests GUT / 412 assertions réussis.
- Suite ciblée finale sur le code et les contacts bas : **93 tests GUT / 1 507 assertions réussis**.
- Cycle étendu après revue : 9 tests / 52 assertions réussis, y compris cible Voilée,
  Paralysie au début du tour et reprise trop rapide. Le bilan compte les annulations.
- Prologue 2D : bot réussi jusqu'à `recit.prologue_09`, sauvegarde et position relues ;
  124,9 secondes de simulation, qui ne mesurent pas la durée humaine.
- Duel headless : 25 actions vérifiées, contacts et deux temps de Taillade conservés.
- Porte-conduit headless : sept actions, contacts secs/chargés ancrés et à portée,
  charge interrompue suivie de purge ; aucun refus ni dégât pendant la préparation/purge.
- Données, traductions, taille du code, budget et version vérifiés.
- Python : **57 tests réussis** (19 de montage, 38 de contrats de capture).
  Les neuf tests de l’outil d’audit de référence passent aussi.
- Réserve visible entre les tours et portée du pilote : 2 tests / 7 assertions.
- Caméra du terrain 2D fixe et liste défilante : 7 tests / 105 assertions, dont sélection de Quitter par le navigateur manette.
- Hauteur réelle des contacts : bande de buste mesurée, 12 tests / 101 assertions
  sur hauteur, pilote et référence ; trois contacts inclinés remplacent les estocs
  qui passaient au-dessus du corps. Les contrats natifs refusent maintenant ce cas.
- Première revue native : poussée chargée trop projetée, corrigée par une nouvelle
  peinture compacte ; retour « Quitter » coupé, remplacé par un contenu défilant.
- Mixage : 96 sons dans leur plage, aucune crête au-dessus de −1 dBTP.
- Exercice tactique : capitaine remis derrière les deux gardes après une superposition
  avec Kamé observée dans la capture ; 11 tests / 192 assertions écran/catalogue réussis.
- Suite globale locale commencée avant les dernières retouches : 352 scripts,
  2 303 tests, 2 302 réussis, un seul échec de registre, corrigé ci-dessous.
  Ce passage intermédiaire ne certifie pas le SHA final ; sa CI reste obligatoire avant fusion.
- Identité : entrée `sans_modele` ajoutée après échec du contrôle global ;
  quatre tests / 366 assertions repassés. Aucune comparaison 3D inventée.
- Revue native : à consolider ci-dessous.

Tests locaux sans fenêtre et avec audio Dummy. Le profil de sauvegarde est celui de Codex,
isolé du jeu ; l'accès en écriture nécessaire au bot a été accordé. Les messages CA macOS
et les avertissements de ressources retenues à la fermeture sont consignés dans les logs ;
ce lot ne prétend pas résoudre les fuites de ressources globales du moteur/jeu.

## Revue native et limites

En attente des images et films Xvfb/Dummy de ce lot. Les images des lots précédents ne
valident pas les nouveaux dessins. Les films livrés doivent être sans piste audio.
Les sources et prompts ImageGen sont dans `art/deux_d/garde_lance/contacts/` et
`art/deux_d/porte_conduit/` ; montage reproductible dans `tools/assets/`.
Le portrait de la file des tours du pilote reste hérité du garde source ; son modèle 3D,
son insertion dans la campagne et le réglage humain de ses valeurs restent à produire.
Les poses enrichies ne sont pas une animation dessinée image par image. Le rangement
très proche et l’orientation des armes au repos restent des axes de finition ; ce lot
corrige le contact offensif, pas chaque silhouette de toute la campagne.
Aucun essai humain, validation sur téléphone ou note 16/20–18/20 n'est déclaré acquis.
