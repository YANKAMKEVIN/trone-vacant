# Funérailles : vraie coque, retour des enfants et deuil

Sources intégrées : **d091ea25**, puis **66c3c70622af033dba6747c7191e3e7a590d4101**. Même branche et PR #431, sans fusion. Les quatre prises utilisent le décor et les personnages réels. Tous les textes, choix, effets et objectifs sont conservés ; l'ajout des seuls événements visuels et cadres est vérifié sémantiquement.

## Résultat visible

La pirogue fleurie quitte le village puis poursuit sa dérive au large. Les enfants reviennent dans deux vraies coques avec leurs rameurs ; les passagers suivent le repère du bateau sans cumul de déplacement. Ekwalla regarde l'eau sans tourner ses pieds sur place. Étondè baisse la tête et ferme davantage les paupières ; cela ne constitue pas encore une performance faciale de pleurs aboutie.

![Départ](cible-1170-90.jpg)
![Retour des enfants](cible-1170-385.jpg)
![Réaction d'Étondè](cible-1170-640.jpg)

[Film ciblé silencieux, 28,125 s](cible-1170-24fps.mp4). **675 images à 24 i/s**, deux formats 1170/960, fenêtres minimisées avant création, profils isolés, pilote Dummy, volume système inchangé. Il s'agit d'une phase reconstruite explicitement depuis un vrai checkpoint post-combat C9, avec Vannes reprises et matin imposés ; ce film n'est pas une traversée continue. Les deux exécutions du commit 66c3 terminent proprement en **15,023 / 15,383 s réelles**, sans patch ni dérive des 12 386 sources. La revue espacée du film final couvre 0–28 s à 0,5 i/s ; contrôle direct supplémentaire des images 365/385/450 du prototype AA. Cette cadence forcée ne mesure pas la fluidité réelle sur appareil.

## Refus conservés et corrections

Les premiers axes rendaient la coque trop petite ou la masquaient par les papyrus. Le retour initial dressait les pales vers le ciel. Les cibles de mains hors portée réelle provoquaient des déformations ; une première mesure de centre de paume verte cachait des traversées de la vraie peau. Les relevés refusés sont conservés.

Le premier commit d091 passe **101 tests / 4 064 assertions en profil haut**, mais le moyen ne passe que **100/101** : main masculine trop éloignée et petits croisements féminins. Ce rouge est conservé comme défaut du jeu intégré, puis corrigé par 66c3. Il avait également des pales toujours immergées et une rotation des pieds d'Ekwalla sans pas.

Le prototype de poignet stable S–Y dépendait de la première image évaluée. C'était un défaut de notre nouveau prototype, corrigé avant intégration par des références explicites. Le contrôle final compare la vraie peau autour de l'accessoire en lecture complète et en reprise directe ; écart inférieur à 1 mm. Aucune tolérance de contact n'a été relâchée pour obtenir le vert.

Prototype AA : **10 tests / 628 assertions sur chacun des profils haut et moyen**, fermeture propre. Seize mesures de peau par profil, zéro croisement avec l'ensemble hampe + pale + pommeau ; écart maximal **5,601 / 5,646 mm**. Trente-quatre instants contrôlent aussi portée des bras, fond, coque, immersion et sortie de pale. Ces résultats de prototype restent distincts de la suite sur commit ci-dessous.

## Limites artistiques

Pas de chant synchronisé ni de larmes détaillées. Les silhouettes enfantines reprennent les mêmes modèles et vêtements ; une ressource dédiée améliorerait le tableau. La brume du fleuve, l'eau et les réactions fines restent perfectibles. Le temps de lecture est imposé par le conducteur ; il ne valide pas le rythme ressenti par un joueur. Les mesures de contact ne remplacent pas la critique visuelle. L'agenouillement d'Étondè et le chargement de la pagaie d'Ekwalla appartiennent au lot suivant. Aucun 18/20 automatique.

## Validation sur source intégrée

**103 tests / 4 181 assertions sur chacun des profils haut et moyen**, 18 scripts. Temps moteur **139,313 / 168,340 s**, réels **144,590 / 173,421 s**. Quatre avertissements numériques GUT connus, aucune erreur moteur ni fuite. Sources figées sans patch ni dérive. Les mesures de la vraie peau et le test de reprise directe sont inclus.

C9 continu depuis la vraie fin QA C8 paix a897 : **267,074 s réelles / 5 891,033 s moteur / 85 repères**, Grand Silure effectivement vaincu, bot réussi, **12 386 sources sans dérive**, fermeture propre. La sauvegarde est **strictement identique à d091, temps compris**. Par rapport au lot a647, le départ et le retour ajoutent 5,883333 s au temps de jeu ; aucun autre changement de contenu hors checksum dérivé.

Le film continu final contient **612 images / 153 s à 4 i/s** : seuls rive, aveu et funérailles sont enregistrés, le reste du parcours est joué et rendu. Revue ciblée **120–152 s tous les 4 s**, pages épuisées : départ, chant décrit, retour des enfants, deuil et retour à l'exploration. Une réplique d'ambiance sur la neige apparaît au raccord avant les funérailles ; elle appartient au système ambiant existant et reste à examiner. La progression n'est pas assimilée à une revue intégrale de tout le film. Film complet et empreinte référencés dans `films.json`.

**2D native : 56,546 s réelles**, progression réussie, 74 sauvegardes relues, aucune erreur de matériau, de script, avertissement moteur ou fuite signalée. Profil isolé, fenêtre minimisée dès création, Dummy. Le drainage de fermeture du banc reste celui déjà documenté au lot de l'aveu ; aucun correctif de fuite du jeu revendiqué.

Décompte corrigé : le témoin a647 contient 87 repères de paroles, d091 et 66c3 en contiennent **85**. Les deux éléments devenus exclusivement visuels sont le départ de la pirogue fleurie et le retour des enfants, déjà joués avant leurs descriptions. Le texte canonique reste conservé. Les 87 annoncés dans le premier bilan du lot étaient une erreur de transcription, sans échec de progression.
