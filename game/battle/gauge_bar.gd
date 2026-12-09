class_name GaugeBar
extends Control
## Barre de vie ou d'Énergie de la bible UI/UX : la valeur tombe tout de suite, une traînée
## BRAISE suit en 400 ms pour que l'œil lise la perte ; l'aperçu d'une attaque montre en braise
## clair la part qu'elle devrait enlever. Couleur de la vie selon le seuil (PV_HAUT, MOYEN, BAS).

## « vie » (couleur selon le seuil) ou un jeton de couleur fixe (ENERGIE).
var kind: String = "vie"
var ratio: float = 1.0
var preview_loss: float = 0.0
var _trail: float = 1.0
var _tween: Tween


func _init(kind_: String = "vie") -> void:
	kind = kind_
	custom_minimum_size = Vector2(0, UiTokens.size("combat_barre"))
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_ratio(value: float, animate: bool = true) -> void:
	value = clampf(value, 0.0, 1.0)
	var falling := value < ratio
	ratio = value
	if _tween != null:
		_tween.kill()
	if falling and animate and is_inside_tree():
		_tween = create_tween()
		_tween.tween_method(_set_trail, _trail, value, UiTokens.duration("barre_trainee"))
	else:
		_trail = value
	queue_redraw()


func set_preview(loss: float) -> void:
	preview_loss = clampf(loss, 0.0, ratio)
	queue_redraw()


func fill_color() -> Color:
	if kind != "vie":
		return UiTokens.color(kind)
	if ratio > 0.5:
		return UiTokens.color("PV_HAUT")
	if ratio > 0.2:
		return UiTokens.color("PV_MOYEN")
	return UiTokens.color("PV_BAS")


func _set_trail(value: float) -> void:
	_trail = value
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	draw_rect(Rect2(0, 0, w, h), UiTokens.color("NUIT_FORTE"))
	if _trail > ratio:
		draw_rect(Rect2(0, 0, w * _trail, h), UiTokens.color("BRAISE"))
	draw_rect(Rect2(0, 0, w * ratio, h), fill_color())
	if preview_loss > 0.0:
		var light := UiTokens.color("BRAISE").lightened(0.35)
		draw_rect(Rect2(w * (ratio - preview_loss), 0, w * preview_loss, h), light)
	draw_rect(Rect2(0, 0, w, h), UiTokens.color("LAITON"), false, 1.0)
