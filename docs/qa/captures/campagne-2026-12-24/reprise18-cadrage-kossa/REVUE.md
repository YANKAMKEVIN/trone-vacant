# Kossa — cadrage depuis les vrais points d’arrivée

Code `a21f0423`, même branche, aucune fusion. Le parcours continu `ed1d15a8` avait révélé [Sika coupée dans le plan d’entrée](../reprise18-continuite-ed1/c4-02545.jpg), contrairement au banc construit qui partait plus près.

## Essai rejeté et correction retenue

Élargir seulement le plan éloignait trop la mère et l’enfant et plaçait Sika sous le bouton d’historique : [candidat rejeté](rejete-zoom.jpg). Ce résultat n’est pas livré.

Le plan est maintenant **recentré sur les vrais visages présents**, puis légèrement élargi si nécessaire. L’axe de regard reste celui du plan écrit. Les points du patient couché sont inclus explicitement ; le repère physique de la natte n’est pas déplacé. Le cadrage protège la zone au-dessus du panneau **et de ses boutons**.

[Entrée large](large-000100.jpg), [entrée 960](960-000100.jpg), [arrivée](960-000195.jpg), [soin](960-000360.jpg), [réponse](960-000540.jpg), [film silencieux](cadrage-960.mp4).

L’option `inclure` / `inclure_points` est limitée aux plans d’entrée déclarés. Les prises existantes sans cette option gardent leurs données, notamment Tamo, Essomba et l’antichambre. Aucun déplacement de personnage, texte, choix ou gain changé par ce correctif.

## Contrôles

- **8 scripts, 51 tests / 1 733 assertions**, **144,879 s GUT**, journal final propre sur `a21f0423` figé. **13 980 fichiers**, aucune dérive pendant l’exécution ; **153,540 s réelles** avec les contrôles de sources. [Journal](tests-fines.log), [traçabilité](tests-sources.json).
- Le contrôle d’entrée utilise les sept départs testés, dans les deux formats : trois visages et leurs marges projetées dans le vrai cadre, au-dessus du vrai panneau et du bouton d’historique. Les positions autour du rayon d’interaction sont couvertes ; les reprises anciennes gardent les contrôles du lot de soin.
- Le conducteur reproduit le canevas virtuel de 1080 pixels de haut utilisé par les captures natives ; les projections sont converties dans les pixels du JPEG. Le premier test utilisait directement un SubViewport de 540 pixels de haut, avec une boîte de texte artificiellement deux fois plus grande ; [échec conservé](conducteur-canevas-rouge.log). Correction du conducteur, pas réduction de la boîte du jeu.
- Natifs complets depuis le départ éloigné `[85.7,72.8]` : **638 images chacun**, 1170×540 / 960×540, même fin de scène et mêmes gains, journaux propres. Le large part de `ed1d15a8` + candidat dont le code de jeu correspond à `a21f0423` ; les tests ont été enrichis ensuite. Le 960 part du commit complet `a21f0423` avec **13 980 fichiers sans dérive**. [Code du large](equivalence-code-large.json), [sources 960](960-sources.json).
- Dans le JPEG 960, centres projetés à l’entrée : mère **253 / 95**, enfant **390 / 226**, Sika **858 / 267** ; la marge des visages est contrôlée séparément par les tests.

Le film est construit à cadence fixée, sans audio. Fenêtres minimisées dès création, audio Dummy ; volume système et sauvegarde personnelle préservés. Ces contrôles ne prouvent pas la fluidité humaine ou mobile.

Le nouveau C4 continu depuis la vraie sauvegarde QA de fin C3 est lancé sur `a21f0423`, **pas encore déclaré validé**. Le résultat reste stylisé : poses / regards et matières simples, caméra encore assez haute. Aucun 18/20 automatique. La sœur, sa tisane et le tombeau restent à reprendre.
