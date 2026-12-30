# Aya / Sika — la demi-clé au Bassin

La continuité `93ea335f` montrait Sika à plusieurs mètres derrière Aya pendant un texte décrivant le soulèvement de son cordon. L’image ne racontait pas le geste. Le corps d’Aya regardait le Bassin, à l’opposé de l’enfant.

## Réalisation retenue

- Aya tournée vers Sika ; après « Approche », la vraie enfant de douze ans rejoint la Veilleuse, sans changement de corps ni double. Marche raccordée à sa position réelle, vitesse maximale visée 1,2 m/s, arrêt à 60 cm. La durée opt-in ne s’applique qu’à une approche simple ; aucun objet, acteur mobile ou contournement n’est retimé.
- Inclinaison du buste, main et doigts, prise puis soulèvement d’une **seule moitié** de la clé existante. Le bronze demeure vertical ; le cordon suit les vrais os du cou et la main. Le même objet et les mêmes attaches traversent les deux gestes, puis sont supprimés à la fin de la scène.
- Gros plan au moment de la prise, avertissement cadré avec la clé au-dessus du vrai panneau, premier « Pourquoi ? » sur Sika, puis réaction d’Aya. Le retrait se fait **hors champ** dans un portrait, avant le retour au plan des deux personnages. Ce montage remplace une version où la disparition de l’objet était trop visible ; il ne revendique pas une simulation de tissu ni un enfouissement de l’objet montré à l’image.
- Texte et effets narratifs identiques. La didascalie du soulèvement reste dans les données / l’historique ; elle n’est plus réaffichée après le geste effectivement joué en 3D. La 2D et les mouvements réduits la conservent. Anciennes reprises rétablies au bon tableau ; repère de la caméra de réponse aussi présent dans le contexte ancien, sans repli silencieux sur le portrait générique.

## Contrôles réellement exécutés

**Normal : 4 scripts, 10 tests, 255 assertions, 10,775 s, verts. Haut : 1 script, 4 tests, 193 assertions, 10,561 s, verts (recoupement).** Aucun script ignoré ni erreur de compilation dans ces deux preuves finales. Profils QA effectivement créés, headless / Dummy.

Le contrôle examine les vrais maillages : cordon à 2,48–2,52 mm de la main pendant la prise / tenue et jusqu’au retrait ; aucune intersection main / corps de l’enfant aux quatre temps de prise et sept temps de retrait. Le cadrage du retrait maintient la clé hors de la zone cinéma avant son masquage. Visage d’Aya et clé testés avec le vrai panneau, 1920×1080 et 2340×1080. Objet / attaches uniques, nettoyage après scène, équipe et drapeaux narratifs inchangés, sauvegardes sérialisées antérieures et mouvements réduits vérifiés. Ce sont des échantillons de contact, pas une preuve mathématique de tous les instants.

Le test de reprise renforcé était rouge avant le dernier repère contextuel : 240/242 assertions, le plan retombait sur « rapproche » au lieu de « insert ». Il est conservé. Un test antérieur ne contrôlait que la visibilité du visage et ne détectait pas ce défaut.

Parcours complets contrôlés : C3 régional 3D **51,97 s**, C4 régional 3D **56,92 s**, C3 2D **9,16 s**, verts. Les derniers ajustements du montage n’ont changé que les durées des plans et l’œil de la caméra, sans nouvelle logique de progression. Journaux de ces parcours conservés, sans erreur de script. La fermeture GUT haut signale encore **8 instances ObjectDB / 2 ressources** ; non attribuée, pas de fuite de campagne démontrée ni de correction revendiquée. Les deux journaux natifs ciblés sont propres.

## Provenance et relecture visuelle

Captures retenues V11 : base `6e6c393c` + candidat Aya, **13 682 fichiers figés sans dérive**, deux formats natifs 960×540 / 1170×540, 755 images chacun à 24 Hz, sans audio. Les neuf fichiers de réalisation / générateur du manifeste sont identiques aux sources livrées ; le test a reçu depuis un contrôle supplémentaire du cadrage, sans changer les fichiers joués. Captures minimisées dès démarrage, profils isolés, volume système intact.

Film : `/private/tmp/aya-cle-finale-v11.mp4`, 31,458 s, 960×540, 24 images/s, sans audio. Référence de lecture : `sediment://file_00000000a4f891f4af511582e2a7b294`. Originaux : `/private/tmp/codex-aya-final-v11-{960,1170}/approche/`. La capture construite s’arrête sur la dernière réplique : elle ne réalise pas le voyage vers le terrain d’exercice. Ce raccord a depuis été vérifié dans la [continuité sur le commit livré 34be896b](../reprise18-continuite-34be/REVUE.md).

V10 relue de 0 à 30 s toutes les 2 s, toutes les pages. V11 retenue examinée de 0 à 31 s à pas de 4 s, et aux moments critiques de prise / retrait : 960 — images 0, 96, 192, 264, 272, 288, 308, 384, 480, 576, 672, 744 ; 1170 — images 192, 288, 384, 514, 526, 538, 550, 620. Les images intermédiaires ne démontrent pas la fluidité sur le matériel du joueur ; aucun score 18 n’en est déduit.

Versions rejetées : clé sur la tranche / dans la paume, cadrage de réponse sous le panneau, perte d’attaches lors d’un changement de parent (corrigée par nettoyage à la destruction), apparition / disparition trop visible de la clé, première capture construite qui prétendait atteindre le voyage alors que son hôte n’était pas connecté au contrôleur de lieux. Le conducteur a aussi subi des erreurs de compilation, distinctes du défaut réel d’enchaînement corrigé dans `6e6c393c` ; ces prises ne servent pas de preuve finale.

## Critique restante

L’intention et la relation se comprennent mieux sans texte. L’idle d’attente d’Aya reste assez incliné vers l’arrière, le visage projeté garde un sourire stylisé et les ors / blancs sont encore forts. Le montage simplifie la remise de la clé hors champ ; un gros plan explicite de rangement sous le tissu demanderait un geste et des appuis supplémentaires. Le retour à l’exploration et le raccord vers Ahou sont confirmés dans la continuité 34be896b ; sa relecture ne constitue pas celle de toute la campagne. Le réveil C3, les appuis couchés de Ndèye, les malades de Kossa et le tissu du tombeau restent des chantiers distincts.
