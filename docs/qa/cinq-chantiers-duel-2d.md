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

- **98 tests GUT / 1 880 assertions réussis** sur le SHA `a0d981d9` : duel, menu,
  gestes, réception, références peintes, hauteurs, cycle et identité du pilote, terrain et formation.
- **57 tests Python réussis** : 19 de montage, 38 de contrats de capture.
  Les neuf tests de l’outil d’audit de référence passent aussi.
- Prologue 2D : bot réussi jusqu’à `recit.prologue_09`, sauvegarde et position relues ;
  124,9 secondes de simulation, qui ne mesurent pas la durée humaine.
- Duel headless : 25 actions ; Porte-conduit : sept actions ; aucun refus.
  Les pointes restent à portée et dans la bande du buste ; deux temps de Taillade conservés.
  Préparation/purge sans dégâts ; interruption, cible perdue, Voile et Paralysie éprouvés.
- Exercice tactique : capitaine placé après les deux gardes dans l’ordre de formation après une superposition avec
  Kamé observée en capture. Régression reproduite avant correction, puis 11 tests / 192 assertions
  écran/catalogue réussis. Sortie de liste testée avec le navigateur manette.
- Données : 1 860 fichiers ; traductions : 4 723 textes ; code : 1 226 fichiers ≤ 400 lignes.
  Version 0.1.0 / code 100 cohérente ; budget : **92,6 Mo de ressources 2D**, conforme.
- Mixage : 96 sons dans leur plage, aucune crête au-dessus de −1 dBTP.
  Bords clairs des trois nouvelles planches : 1,11 %, 1,97 %, 1,38 %, sous le seuil de 2 %.
- Suite globale locale commencée avant les dernières retouches : 352 scripts, 2 303 tests,
  2 302 réussis, un seul échec de registre. L’entrée `sans_modele` du Porte-conduit a été ajoutée,
  puis quatre tests d’identité / 366 assertions repassés, également inclus dans les 98 tests finaux.
  Aucune comparaison avec un modèle 3D inexistant n’a été inventée.
  Ce passage intermédiaire ne certifie pas le SHA final ; sa CI reste obligatoire avant fusion.

Tests locaux sans fenêtre et avec audio Dummy. Le profil de sauvegarde est celui de Codex,
isolé du jeu ; l'accès en écriture nécessaire au bot a été accordé. Les messages CA macOS
et les avertissements de ressources retenues à la fermeture sont consignés dans les logs ;
ce lot ne prétend pas résoudre les fuites de ressources globales du moteur/jeu.

## Revue native et limites

**213 PNG relus**, issus de deux rendus Xvfb/Dummy réussis :

| Preuve | Source | Résultat conservé |
|---|---|---|
| [Duel, run 50090079011](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/50090079011) | `4033175d235c11018d14b3b660eca3af7ddd17e9` | 187 PNG relus ; film muet 52,13 s, jour/nuit, ×2, parades et victoire |
| [Terrain et pilote, run 50093644315](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/50093644315) | `a0d981d969b0026fa84ed9a8193c934d594ba1b6` | 26 PNG relus ; film muet 12,30 s, exercice dégagé et Quitter accessible |

Les deux films sont en 1280 × 720, 30 images/s fixes et **zéro piste audio**.
Les actions et défenses du banc sont scriptées ; aucun essai de joueur n’est simulé comme une session humaine.
Ils ont été inspectés via le skill Video Understanding : contact normal à 15,1–15,4 s
pour le duel, survol de la séquence du pilote de 1 à 11 s. Les 213 PNG couvrent aussi
les autres contacts, reprises, parades, accélération et nuit ; cette cadence de capture
ne constitue pas une mesure de performance sur téléphone.

![Contacts corrigés](../../art/deux_d/garde_lance/contacts/native/apercu.jpg)

[Film du duel](../../art/deux_d/garde_lance/contacts/native/duel.mp4) ·
[Film du pilote](../../art/deux_d/porte_conduit/native/conduit.mp4) ·
[Aperçu du pilote](../../art/deux_d/porte_conduit/native/apercu.jpg).

Dix PNG choisis par preuve, films complets, manifestes, empreintes et provenance sont
conservés dans ces dossiers `native/`. Les autres PNG restent dans les artefacts GitHub
pendant 30 jours. La première revue, dont la pointe passait trop haut, reste explicitement
marquée intermédiaire dans `native-premiere-revue/` et ne valide pas les nouveaux contacts.

Les sources et prompts de création/édition **ImageGen intégré** sont archivés :
[prompts du garde](../../art/deux_d/garde_lance/contacts/prompts.md) et
[prompts du Porte-conduit](../../art/deux_d/porte_conduit/prompts.md). Pillow assure uniquement
le montage technique reproductible dans `tools/assets/`. Droits inscrits au registre.
Les résultats JUnit sont conservés dans le dossier `validation/` du Porte-conduit.

Le portrait de la file des tours du pilote reste hérité du garde source ; son modèle 3D,
son insertion dans la campagne et le réglage humain de ses valeurs restent à produire.
La plaque compacte abrège le détail de l’interruption ; la consigne complète reste dans
l’aide de l’exercice. Les poses enrichies ne sont pas une animation dessinée image par image.
Le rangement très proche et l’orientation des armes au repos restent des axes de finition ;
ce lot corrige le contact offensif, pas chaque silhouette de toute la campagne.
Aucun essai humain, validation sur téléphone ou note 16/20–18/20 n’est déclaré acquis.
La CI complète de la PR est relancée sur la livraison, sans fusion.
