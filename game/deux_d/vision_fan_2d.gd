class_name VisionFan2D
extends RefCounted
## Éventail du regard d'un garde au sol (jeu 2D) : BRAISE franche au pied du garde, qui s'efface
## vers le bord de sa portée. Un aplat laissait un secteur opaque aux arêtes dures sur la peinture
## (forêt du prologue) ; le dégradé garde la zone lisible sans la barrer.

## Part de l'opacité gardée au bord de la portée [D].
const RIM_SHARE: float = 0.14


## Peint [param cone] (déjà tracé : le centre en premier) avec l'opacité [param alpha] au centre.
static func paint(cone: Polygon2D, alpha: float) -> void:
	var base := UiTokens.color("BRAISE")
	var colors := PackedColorArray()
	colors.resize(cone.polygon.size())
	for i in colors.size():
		colors[i] = Color(base, alpha if i == 0 else alpha * RIM_SHARE)
	cone.vertex_colors = colors
	cone.color = Color(base, alpha)
