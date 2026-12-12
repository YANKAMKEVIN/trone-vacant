class_name SaveSeal
extends Control
## Sceau de sauvegarde : un petit soleil gravé sous le bouton du menu, qui s'allume et tourne
## 1,6 s à chaque sauvegarde réussie de la partie (fin de scène, voyage, menu). La première fois,
## l'aide « sauvegarde » s'y pose ([CoachLayer]). Rien quand l'écriture échoue : le menu le dit.

const SIDE: float = 72.0
const SHOW: float = 1.6
const RAYS: int = 12

## Vrai tant qu'une aide est posée à côté : le sceau reste allumé.
var held: bool = false
var _left: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(SIDE, SIDE)
	size = custom_minimum_size
	modulate.a = 0.0
	_fit()
	get_viewport().size_changed.connect(_fit)


## Sous le bouton du menu (haut droite) [D].
func _fit() -> void:
	var view := get_viewport_rect().size
	var margin := UiTokens.size("marge_ecran") * 0.5
	var button := UiTokens.size("menu_bouton")
	position = Vector2(view.x - margin - button / 2.0 - SIDE / 2.0, margin + button + 16.0)


## Une sauvegarde vient de réussir.
func pulse() -> void:
	_left = SHOW
	queue_redraw()


func is_lit() -> bool:
	return _left > 0.0 or held


func _process(delta: float) -> void:
	if held:
		_left = maxf(_left, 0.4)
		modulate.a = 1.0
		queue_redraw()
		return
	if _left <= 0.0:
		return
	_left = maxf(0.0, _left - delta)
	var t := 1.0 - _left / SHOW
	# Monte vite, tient, puis s'efface.
	modulate.a = clampf(t / 0.15, 0.0, 1.0) * clampf(_left / 0.4, 0.0, 1.0)
	queue_redraw()


func _draw() -> void:
	var c := size / 2.0
	var turn := (1.0 - _left / SHOW) * PI / 3.0
	var gold := UiTokens.color("OR")
	draw_circle(c, SIDE * 0.36, UiTokens.color("NUIT_FORTE"))
	for i in RAYS:
		var a := turn + TAU * i / RAYS
		var dir := Vector2(cos(a), sin(a))
		draw_line(c + dir * SIDE * 0.22, c + dir * SIDE * (0.34 if i % 2 == 0 else 0.29), gold, 3.0, true)
	draw_circle(c, SIDE * 0.15, gold)
	draw_arc(c, SIDE * 0.42, 0.0, TAU, 48, UiTokens.color("LAITON"), 2.0, true)
