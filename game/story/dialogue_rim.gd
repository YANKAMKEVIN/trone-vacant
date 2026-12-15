class_name DialogueRim
extends Control
## Filets gravés d'un cadre de dialogue (maquettes 1 et 3 de Codex) : liseré or à l'extérieur,
## liseré turquoise à l'intérieur, coins coupés à 45°. Avec [member gem], le grand cadre du cinéma :
## filet or épaissi et gemme turquoise au milieu du bas. Le fond est celui du nœud qu'il couvre.

var cut: float = 14.0
var gem: bool = false
var thick: float = 4.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Contour fermé de [param rect] aux coins coupés de [param corner].
static func outline(rect: Rect2, corner: float) -> PackedVector2Array:
	var a := rect.position
	var b := rect.end
	var c := minf(corner, minf(rect.size.x, rect.size.y) / 2.0)
	return PackedVector2Array([Vector2(a.x + c, a.y), Vector2(b.x - c, a.y), Vector2(b.x, a.y + c),
		Vector2(b.x, b.y - c), Vector2(b.x - c, b.y), Vector2(a.x + c, b.y), Vector2(a.x, b.y - c),
		Vector2(a.x, a.y + c), Vector2(a.x + c, a.y)])


func _draw() -> void:
	var gold := UiTokens.color("OR")
	var brass := UiTokens.color("LAITON")
	var teal := UiTokens.color("TURQUOISE")
	var full := Rect2(Vector2.ZERO, size)
	draw_polyline(outline(full.grow(-thick / 2.0), cut), gold, thick, true)
	draw_polyline(outline(full.grow(-thick - 1.0), cut), brass, 1.5, true)
	var inset := thick + 7.0
	draw_polyline(outline(full.grow(-inset), maxf(4.0, cut - inset * 0.6)), teal, 2.5, true)
	if gem:
		_draw_gem(gold, brass, teal)


func _draw_gem(gold: Color, brass: Color, teal: Color) -> void:
	var center := Vector2(size.x / 2.0, size.y)
	var half_w := clampf(size.x * 0.05, 18.0, 40.0)
	var half_h := half_w * 1.35
	for side in [-1.0, 1.0]:  # deux ailes dorées de part et d'autre de la gemme
		var root := center + Vector2(side * half_w * 1.2, 0.0)
		draw_colored_polygon(PackedVector2Array([root + Vector2(0, -half_h * 0.5),
			root + Vector2(side * half_w * 1.5, 0), root + Vector2(0, half_h * 0.5)]), gold)
	var diamond := PackedVector2Array([center + Vector2(0, -half_h), center + Vector2(half_w, 0),
		center + Vector2(0, half_h), center + Vector2(-half_w, 0)])
	draw_colored_polygon(diamond, teal)
	draw_colored_polygon(PackedVector2Array([center + Vector2(0, -half_h), center + Vector2(half_w, 0),
		center + Vector2(0, 0)]), Color(1, 1, 1, 0.28))
	diamond.append(diamond[0])
	draw_polyline(diamond, gold, 4.0, true)
	draw_polyline(diamond, brass, 1.5, true)
