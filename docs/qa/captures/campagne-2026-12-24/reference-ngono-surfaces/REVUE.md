# Ngono — antichambre, contact et mort

## Défauts corrigés

L’intervention utilise la course existante plutôt qu’une marche accélérée. La lame traverse les vrais triangles du haut du thorax sous l’épaule, avec garde extérieure ; une pointe à zéro millimètre ne prouverait pas une blessure. Kamé fait son pas trop tard, depuis la porte ; Sika reste témoin. Ebongué recule avec la foulée inversée. Essomba garde le raccord de position et sa réaction avant de s’agenouiller.

Le châle partagé traversait le corps : un dérivé dédié épouse le thorax et suit la pose couchée. Source partagée intacte, 300 sommets / 444 triangles, broche réancrée, aucun triangle nul. Fabrication reproductible dans `tools/animation/ngono_chale/`, mesures exactes / manifeste dans `art/animation/ngono_chale/`.

L’ancien crâne entrait d’environ 51 mm dans le tapis. Les appuis sont maintenant mesurés sur le corps rendu, pas seulement les os : tête ~1 mm, pieds ~6 / 14 mm ; tissu et jambes hors tapis aux instants de chute contrôlés. Main libre : doigts ~4 mm, paume légèrement creuse ~29 mm. Le profil de 67 points est opt-in pour Ngono ; les contrôles indépendants examinent les surfaces complètes correspondantes.

La prise d’Essomba présente plusieurs vrais points de contact (9 à moins de 12 mm ; minimum paume ~0,3 mm), sans traversée d’arêtes aux instants vérifiés. Poignet dans le prolongement de l’avant-bras ; une variante sans traversées mais poignet retourné a été rejetée. Alignement au-dessus de la paume, puis descente. Le décalage d’une main liée, auparavant ignoré, est désormais appliqué ; zéro préserve le comportement précédent. Les mesures de traversées ignorent les arêtes de moins de 6 mm et une marge de 3 mm aux extrémités : absence de croisements détectés, pas preuve mathématique d’absence de toute intersection.

Visage complet au-dessus du vrai panneau aux formats 16:9 et long. Les deux cadavres cessent de respirer dans toutes les prises suivantes ; Ngono respire encore avant sa mort et Ebongué avant son exécution. Textes, choix, récompenses et règles narratives conservés.

## Validation ciblée réellement exécutée

Les mêmes contrôles sur la copie des données a36 donnent **1/4 tests, 46/66 assertions** (blessure / appuis / traversées de mains) et **0/1 test, 0/2 assertions** pour le châle dédié manquant. Les tests ne sont pas déclarés rouges à cause du conducteur : ils exécutent bien la scène et relèvent les défauts de géométrie.

Deux scripts : **22 tests / 455 assertions**, verts en niveau normal (17,634 s) et haut (22,353 s). Contacts / poignard / tête / chaque pied / main libre / châle, raccords, témoins, marche arrière, lecture maintenue, reprise de sauvegarde / passage rapide / mouvements réduits et état d’équipe. Le haut signale à la fermeture 4 ObjectDB et une ressource ; ce défaut de fermeture n’est pas déclaré corrigé.

Données 2 131, code 1 886 fichiers ≤ 400 lignes, droits 2 925 assets / 394 motifs, modèles et traductions 5 035 textes : contrôlés. Onze tests Python i18n verts. Les noms techniques du châle sont exclus uniquement pour leur fichier, pas pour un éventuel dialogue qui les afficherait.

## Revue native

Film construit final v11 : **902 images / 37,583 s, 960 × 540, 24 images/s fixes**, sans piste audio. Capture minimisée dès sa création, pilote Dummy, profil QA isolé. Source vidéo : `sediment://file_00000000f36891f48f766c151c4b0d57` ; fichier local `/private/tmp/ngono-reference-v11.mp4`. Les SHA des fichiers de scène réellement copiés sont dans `source-candidat.json`. Ce n’est pas encore la preuve d’un parcours continu sur un commit figé.

Revue répartie de 0 à 35 s ; contrôle rapproché 6–9,5 s de l’intervention, blessure et recul ; 17–20,5 s de l’approche des mains, puis aveu / refus / fermeture des yeux. Les images natives sélectionnées montrent aussi les phases sans panneau. La fin revient à l’exécution d’Ebongué ; le raccord et la suite de campagne restent à vérifier dans le parcours continu.

## Limites artistiques

La chute et les doigts restent stylisés ; les visages / regards et le coude ne remplacent pas une performance faciale ou une animation corporelle d’auteur. Le châle a un correctif géométrique, pas une simulation de tissu. La broche cyan et le contraste du tapis proviennent de la palette existante et restent très présents dans le gros plan. Sept textures GPU sont signalées à la fermeture native. Une cadence de capture fixe ne valide pas la fluidité réelle sur téléphone. Aucun avis sonore ni note 18/20 automatique.

## Parcours continu figé — 5d6cbaac

**13 528 fichiers / assets vérifiés avant et après, zéro dérive**. Départ depuis la vraie sauvegarde QA de fin du siège, SHA `ec57d9d6a97539e1caecb976b4118c02b5042506ec3c3020d7566d9b612a598b`. Session complète 1 301,733 s, bot 1 295,59 s / **98,89 s réelles**, fin atteinte sans problème bot. Deux enveloppes et reconstructions valides. Contenu final identique à 415ff467 hors temps de jeu **−0,083333 s** (cinq pas de 1/60 s ; cause exacte non attribuée). Aucune sauvegarde personnelle utilisée.

Film antichambre → dialogue suivant : **2 796 images / 116,5 s**, 1 170 × 540, 24 images/s imposées, sans audio. Revue répartie 0–100 s et image finale ; fenêtres rapprochées **22,5–27 s** (interposition, contact, recul), **34–38 s** (raccord et prise), **49,5–63 s** (mort, retrait, exécution, arrivée d’Akissi). La main tenue reste visible avant l’aveu ; le visage reste au-dessus du panneau et le corps ne reprend pas une respiration dans l’après-scène. Raccord de porte et arrivée dans la salle du trône relus. La mort d’Essomba suivante est aussi atteinte ; contrôle ponctuel natif de ses deux doigts sur les paupières, sans prétendre avoir refait l’intégralité de sa revue précédente. Sept textures à la fermeture, défaut conservé dans le bilan.

Le premier soin de Sika a aussi été revu dans son film continu 1a716 (27 s) jusqu’à la fuite : approche / soin / récupération et dialogue lisibles. La végétation reste très présente dans le dernier plan ; limite de composition conservée, pas de modification de décor dans ce lot.

## Régressions finales sur le même code figé

**89 scripts / 516 tests / 14 283 assertions, tous verts**. Quatre processus : 30 scripts / 212 tests / 7 120 assertions (142,792 s), 30 / 205 / 4 098 (77,986 s), 28 / 94 / 3 015 (102,862 s), puis le fichier original `test_battle_outcome_shot.gd` seul : 1 / 5 / 50 (3,835 s). Couverture sans doublon des 89 scripts sélectionnés. Les deux copies ont leurs 13 528 fichiers inchangés après validations.

Cette suite élargie couvre entre autres Tamo, Essomba, Sika / Ndèye, Ngono, mains / tissu, narration, mises en scène / caméras, sauvegardes / reprises, mouvements réduits et systèmes partagés. Elle ne prétend pas résoudre le blocage intermittent antérieur de la reprise monolithique : le fichier de fin de combat est délibérément exécuté inchangé dans son propre processus. Quatre avertissements et quatre dépréciations GUT ; 14 ObjectDB à la fermeture du deuxième lot. Aucun de ces points n’est déclaré corrigé par le vert des assertions.

La suite valide le commit de code **5d6cbaac** ; le commit de livraison suivant ne contient que preuves / documentation. Les contrôles ciblés normal / haut restent ceux exécutés avant ce gel, avec les mêmes fichiers de jeu. Source et résultats sont identifiés séparément dans les JSON et journaux joints. Retouches artistiques restantes : `art/animation/ngono_chale/RETOUCHES_ARTISTIQUES.md`.
