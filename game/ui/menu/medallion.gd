class_name Medallion
extends Control
## Une entrée du menu du royaume, direction « Sceau solaire » : médaillon de laiton martelé
## (anneau d'or gravé, cœur sombre, icône gravée), son nom en Marcellus et une ligne d'état.
## Sélection : l'anneau s'entoure d'une LUEUR et l'icône s'allume en TURQUOISE (150 ms).
## Entrée fermée : médaillon éteint et grisé, la raison à la place de l'état.

signal pressed(id: String)

var id: String = ""
var icon: String = ""
var open: bool = true
## 0 → 1 : allumage de la sélection (animé).
var lit: float = 0.0:
	set(value):
		lit = value
		queue_redraw()
## Rotation du disque (animation d'ouverture), en radians.
var spin: float = 0.0:
	set(value):
		spin = value
		queue_redraw()
## Rayon du disque en pixels (le contrôle grandit avec lui pendant l'ouverture).
var radius: float = UiTokens.size("medaillon") / 2.0

var _name_label: Label
var _status_label: Label
var _tween: Tween


static func create(entry: Dictionary) -> Medallion:
	var m := Medallion.new()
	m.id = entry.get("id", "")
	m.icon = entry.get("icone", "")
	m.open = entry.get("ouverte", true)
	m.name = "Medaillon_" + m.id
	PadNavigator.target(m)
	m._name_label = UiStyle.label(str(entry.get("nom", "")).to_upper(), "titre", "medaillon")
	m._name_label.add_theme_font_override("font", UiStyle.spaced_title_font())
	var status := str(entry.get("etat", "")) if m.open else str(entry.get("raison", ""))
	m._status_label = UiStyle.label(status, "legende")
	if not m.open:
		m._name_label.add_theme_color_override("font_color", UiTokens.color("ETEINT"))
		m._status_label.add_theme_color_override("font_color", UiTokens.color("ETEINT"))
	return m


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var w := radius * 2.0 + UiTokens.size("marge_ecran") * 1.5
	custom_minimum_size = Vector2(w, radius * 2.0 + 110.0)
	for l: Label in [_name_label, _status_label]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(l)
	resized.connect(_layout)
	_layout()


func _layout() -> void:
	_name_label.position = Vector2(0, radius * 2.0 + 14.0)
	_name_label.size = Vector2(size.x, 52)
	_status_label.position = Vector2(0, radius * 2.0 + 64.0)
	_status_label.size = Vector2(size.x, 34)


## Centre du disque dans le repère du contrôle.
func disc_center() -> Vector2:
	return Vector2(size.x / 2.0, radius)


## Les étiquettes s'effacent pendant que le disque vole au centre.
func set_labels_alpha(a: float) -> void:
	_name_label.modulate.a = a
	_status_label.modulate.a = a


func light(on: bool) -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "lit", 1.0 if on else 0.0, UiTokens.duration("lueur"))


func _gui_input(event: InputEvent) -> void:
	if not UiStyle.is_tap(event):
		return
	if event.is_pressed():
		accept_event()
		return
	if Rect2(Vector2.ZERO, size).has_point(event.position):
		accept_event()
		pressed.emit(id)


## A de la manette sur le médaillon tenu ([PadNavigator]) : comme un toucher.
func pad_press() -> void:
	pressed.emit(id)


func _draw() -> void:
	var c := disc_center()
	var r := radius
	if UiStyle.palace() and PalaceDraw.disc(self, c, r * 1.12, spin, lit, open):
		var ink := UiTokens.color("OR").lerp(UiTokens.color("TURQUOISE"), lit) if open \
			else UiTokens.color("ETEINT").darkened(0.2)
		draw_set_transform(c, spin, Vector2.ONE)
		EngravedIcon.draw(self, icon, Vector2.ZERO, r * 0.78, ink, maxf(3.0, r * 0.04))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	var brass := UiTokens.color("LAITON") if open else UiTokens.color("ETEINT")
	var gold := UiTokens.color("OR") if open else UiTokens.color("ETEINT").darkened(0.2)
	if lit > 0.0:
		var glow := UiTokens.color("LUEUR")
		for i in 6:
			var k := float(i) / 6.0
			draw_circle(c, r * (1.0 + 0.22 * (1.0 - k)), Color(glow, glow.a * lit * 0.35 * (k + 0.2)))
	draw_circle(c + Vector2(0, r * 0.06), r * 1.02, Color(0, 0, 0, 0.45))
	# Anneau martelé : dégradé du laiton à l'or, du bord vers l'intérieur.
	for i in 5:
		var k := float(i) / 4.0
		draw_circle(c, r * (1.0 - 0.045 * i), brass.lerp(gold, k).darkened(0.25 * (1.0 - k)))
	var heart := r * 0.78
	draw_set_transform(c, spin, Vector2.ONE)
	var tick := brass.darkened(0.45)
	for i in 48:
		var d := Vector2.RIGHT.rotated(i * TAU / 48.0)
		var long := 0.1 if i % 4 == 0 else 0.05
		draw_line(d * r * (0.97 - long), d * r * 0.97, tick, 2.0, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_arc(c, heart + 3.0, 0, TAU, 96, brass.darkened(0.5), 3.0, true)
	var core := UiTokens.color("MEDAILLON_COEUR") if open else UiTokens.color("MEDAILLON_COEUR").darkened(0.3)
	for i in 4:
		draw_circle(c, heart * (1.0 - 0.07 * i), core.lightened(0.04 * i))
	draw_arc(c, r, 0, TAU, 128, gold.lightened(0.15), 1.5, true)
	var icon_color := gold.lerp(UiTokens.color("TURQUOISE"), lit) if open else brass.darkened(0.2)
	draw_set_transform(c, spin, Vector2.ONE)
	EngravedIcon.draw(self, icon, Vector2.ZERO, r * 0.82, icon_color, maxf(2.0, r * 0.03))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if lit > 0.0:
		draw_arc(c, r + 2.0, 0, TAU, 128, Color(UiTokens.color("TURQUOISE"), lit), 3.0, true)
