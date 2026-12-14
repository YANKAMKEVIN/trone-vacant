class_name RoundButton
extends Control
## Bouton rond de la bible : disque NUIT, filet LAITON, icône gravée ([EngravedIcon]).
## Sert au bouton du menu du royaume (haut droite, 128 px, 60 % d'opacité au repos, plein quand
## on le touche) et au retour ‹. Il garde son toucher : le joystick et la caméra l'ignorent.

signal pressed

var icon: String = "menu"
var rest_alpha: float = 1.0
var _down: bool = false


static func create(icon_kind: String, rest_opacity: float = 1.0) -> RoundButton:
	var b := RoundButton.new()
	b.icon = icon_kind
	b.rest_alpha = rest_opacity
	var side := UiTokens.size("menu_bouton")
	b.custom_minimum_size = Vector2(side, side)
	b.size = b.custom_minimum_size
	b.modulate.a = rest_opacity
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	PadNavigator.target(b)
	return b


func _ready() -> void:
	if icon == "menu":
		Manette.device_changed.connect(_on_device_changed)


func _on_device_changed(_kind: String) -> void:
	queue_redraw()


func pad_press() -> void:
	pressed.emit()


func _gui_input(event: InputEvent) -> void:
	if not UiStyle.is_tap(event):
		return
	accept_event()
	if event.is_pressed():
		_set_down(true)
		return
	var inside := Rect2(Vector2.ZERO, size).has_point(event.position)
	_set_down(false)
	if inside:
		Settings.vibrate("toucher")
		pressed.emit()


func _set_down(down: bool) -> void:
	_down = down
	var t := create_tween()
	t.tween_property(self, "modulate:a", 1.0 if down else rest_alpha, UiTokens.duration("micro_min"))
	queue_redraw()


func _draw() -> void:
	var c := size / 2.0
	var r := minf(size.x, size.y) / 2.0 - 4.0
	if UiStyle.palace() and PalaceDraw.disc(self, c, r + 4.0, 0.0, 1.0 if _down else 0.0, true, "medaillon_petit"):
		EngravedIcon.draw(self, icon, c, r * 0.8, UiTokens.color("TURQUOISE") if _down else UiTokens.color("OR"), 3.5)
		_draw_pad_glyph(c, r)
		return
	draw_circle(c + Vector2(0, 3), r, Color(0, 0, 0, 0.35))
	draw_circle(c, r, UiTokens.color("NUIT"))
	var ring := UiTokens.color("TURQUOISE") if _down else UiTokens.color("LAITON")
	draw_arc(c, r, 0, TAU, 64, ring, UiTokens.size("filet") * 1.5, true)
	if _down:
		draw_arc(c, r + 4.0, 0, TAU, 64, UiTokens.color("LUEUR"), 6.0, true)
	EngravedIcon.draw(self, icon, c, r * 0.9, UiTokens.color("OR"), 3.0)
	_draw_pad_glyph(c, r)


## Le bouton du menu montre Start à la manette (bord bas gauche du disque).
func _draw_pad_glyph(c: Vector2, r: float) -> void:
	if icon == "menu" and Manette.is_pad():
		PadGlyph.draw(self, c + Vector2(-r, r) * 0.72, r * 0.32, Manette.glyph("menu"))
