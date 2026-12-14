# À voir après (une fois le jeu fini)

_Audit du 12 décembre 2026, par rapport à la barre « jeu commercial / Expedition 33 »._
Décision de Kevin (12 décembre) : **finir le jeu d'abord**, puis revenir sur ces chantiers.
Rien n'est commencé ; rien n'est décidé tant que Kevin n'a pas répondu aux questions ci-dessous.

## Questions ouvertes pour Kevin

1. **Prix et essai** : confirmer l'achat unique à 9,99 € [D] (vision) et la fin de l'essai
   gratuit après la partie I (prologue et partie I, environ 6 h).
2. **Mesures** : accepter des mesures anonymes d'usage (où les joueurs s'arrêtent, durée des
   chapitres) en plus de la remontée des crashs ?
3. **Voix** : quelles scènes clés reçoivent une voix ElevenLabs (prix annoncé avant toute génération) ?

## Manques, du plus urgent au moins urgent

| # | Manque | Impact | État constaté |
|---|---|---|---|
| 1 | Achat et essai gratuit (Google Play Billing, verrou en fin d'essai, restauration de l'achat) | sans lui, le jeu ne rapporte rien | rien dans le code ; prévu par `vision.md` |
| 2 | Publication : clé de release, AAB, fiche du Play Store (captures, vidéo, textes FR/EN), politique de confidentialité, classification d'âge (IARC), fiche « sécurité des données » | bloque la mise en ligne | seule la clé de débogage existe (`export_presets.cfg`) |
| 3 | Remontée des crashs (et mesures anonymes si Kevin les accepte) | aveugle sur les téléphones des joueurs ; le Play Store pénalise crashs et ANR | rien |
| 4 | Voix des scènes clés (ElevenLabs) avec sous-titres | promesse de la vision | aucun fichier de voix |
| 5 | Mise en scène des dialogues : champ et contrechamp, gestes, expressions | plus gros écart avec Expedition 33 côté récit | une caméra sur l'épaule ; gestes écrits entre parenthèses |
| 6 | Tutoriel hors combat : joystick, caméra, bouton d'action, menus, forge, Allégeance | premières minutes, rétention | **prologue fait le 12 décembre** (`docs/tech/premieres_minutes.md`) : marcher, regarder, bouton, sauvegarde, courir, menu, se cacher ; récolte, foyer, forge et Allégeance (Serments) au lot 2 ; reste l'historique |
| 7 | Services Play Games : sauvegarde dans le cloud (validée seule, règle 1) et succès | partie perdue au changement de téléphone ; attendu sur le Store | rien |
| 8 | Bestiaire et codex : ennemis vaincus, faiblesses, lexique d'Ekondo | profondeur, aide au joueur | **fait le 14 décembre** : bestiaire (`docs/tech/bestiaire.md`) et lexique d'Ekondo (`docs/tech/lexique.md`) |
| 9 | Difficulté (mode histoire) et manette | accessibilité ; manette prévue par la vision [D] | taille du texte, gaucher, mouvements réduits déjà là ; **manette faite le 14 décembre** (`docs/tech/manette.md`) : reconnue sans réglage, exploration, combat actif, menus et dialogues au focus, aides qui suivent l'appareil ; **mode histoire fait le 14 décembre** (`docs/tech/combat.md`, « Difficulté ») : Histoire / Normal dans les Réglages, dégâts reçus réduits, parade et esquive élargies, coups annoncés plus tôt, défaite reprise sur place |
| 10 | Faune visible (oiseaux, troupeaux, papillons) | vie des décors | **lot F1 fait le 12 décembre** (`docs/tech/faune.md`) : bêtes du bestiaire, oiseaux, insectes, poissons ; modèles paisibles au lot F2 |
| 11 | Passe d'écoute et de mixage | finition | **mixage mesuré fait le 14 décembre** (`docs/tech/mixage.md`) : volumes réglés sur des cibles LUFS, contrôle en CI ; reste l'écoute sur le S24 |
| 12 | Mode photo | bonus | **fait le 14 décembre** (`docs/tech/photo.md`) : depuis le menu du royaume, caméra libre bornée, zoom, inclinaison, flou au niveau haut, six filtres, compagnons, galerie Android |

La météo est couverte par le climat (`docs/tech/climat.md`) ; la vie des PNJ dans les villes
dépend du fil des villages.

## Jalons proposés

- **J1, prêt pour le Play Store** : clé de release, AAB, achat avec essai gratuit, remontée des
  crashs, confidentialité, fiche du Store. L'achat touche la sauvegarde : validé seul.
- **J2, dialogues mis en scène** : champ et contrechamp, gestes Mixamo, expressions, puis les
  voix des scènes clés (prix annoncé avant).
- **J3, premières minutes** : tutoriel progressif, aides contextuelles, mode histoire, manette.
- **J4, services Play Games** : sauvegarde dans le cloud (validée seule), succès, bestiaire et codex.
