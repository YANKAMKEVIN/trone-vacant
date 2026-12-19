class_name AlertMark2D
extends Node2D
## « ! » BRAISE au-dessus d'un garde qui vient de voir Kamé : la rencontre commence par un temps
## d'alerte lisible, au lieu d'un rideau tombé sans prévenir. Dessiné (aucune police, aucune image).

## Rayon de la bulle, en part de la taille du garde [D].
const RADIUS_SHARE: float = 0.17
const POP_SECONDS: float = 0.16

var radius: float = 24.0


## Pose la marque sur [param body], au-dessus de sa tête ; elle apparaît d'un petit rebond
## (sans rebond ni mouvement avec « mouvements réduits »).
static func over(body: Figure2D, calm: bool) -> AlertMark2D:
	var mark := AlertMark2D.new()
	mark.name = "Alerte"
	mark.radius = maxf(14.0, body.height_px * RADIUS_SHARE)
	mark.position = Vector2(0.0, -body.height_px - mark.radius * 1.3)
	mark.z_index = 50
	body.add_child(mark)
	if calm:
		return mark
	mark.scale = Vector2.ONE * 0.2
	var tween := mark.create_tween()
	tween.tween_property(mark, "scale", Vector2.ONE * 1.18, POP_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(mark, "scale", Vector2.ONE, POP_SECONDS * 0.6)
	return mark


func _draw() -> void:
	var night := UiTokens.color("NUIT")
	var ember := UiTokens.color("BRAISE")
	var ivory := UiTokens.color("IVOIRE")
	draw_circle(Vector2.ZERO, radius + 4.0, Color(night, 0.92))
	draw_circle(Vector2.ZERO, radius, ember)
	draw_arc(Vector2.ZERO, radius - 2.0, 0.0, TAU, 28, Color(ivory, 0.35), 2.0)
	var bar := Rect2(-radius * 0.11, -radius * 0.58, radius * 0.22, radius * 0.72)
	draw_rect(bar, ivory)
	draw_circle(Vector2(0.0, radius * 0.4), radius * 0.13, ivory)
