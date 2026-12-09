class_name CinemaBars
extends Control
## Bandes noires de cinéma (bible UI/UX) : l'image passe au format 2,35:1, les bandes glissent en
## 400 ms. Aucun élément d'interface en dehors des sous-titres pendant une cinématique.

var top: ColorRect
var bottom: ColorRect
var shown: bool = false
var _tween: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	top = _bar("Haut")
	bottom = _bar("Bas")
	_fit()
	get_viewport().size_changed.connect(_fit)


func _bar(bar_name: String) -> ColorRect:
	var bar := ColorRect.new()
	bar.name = bar_name
	bar.color = Color.BLACK
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bar)
	return bar


## Hauteur de chaque bande pour un écran de [param screen] au format [param ratio].
static func bar_height(screen: Vector2, ratio: float) -> float:
	return maxf(0.0, (screen.y - screen.x / maxf(0.1, ratio)) / 2.0)


func _fit() -> void:
	position = Vector2.ZERO
	size = get_viewport_rect().size
	var h := bar_height(size, UiTokens.size("cinema_rapport"))
	top.size = Vector2(size.x, h)
	bottom.size = Vector2(size.x, h)
	_place(1.0 if shown else 0.0)


func _place(amount: float) -> void:
	top.position = Vector2(0, -top.size.y * (1.0 - amount))
	bottom.position = Vector2(0, size.y - bottom.size.y * amount)


## Fait glisser les bandes ([param on] = vrai pour entrer en cinématique).
func set_shown(on: bool) -> void:
	shown = on
	if _tween != null:
		_tween.kill()
	_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	_tween.tween_method(_place, 0.0 if on else 1.0, 1.0 if on else 0.0, UiTokens.duration("cinema_bandes"))
