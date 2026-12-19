class_name PadFocusRing
extends Control
## Le cadre de la cible tenue à la manette ([PadNavigator]) : un filet TURQUOISE doublé d'une
## LUEUR qui respire, qui glisse d'une cible à l'autre en 90 ms [D] ; un éclat bref quand A la
## presse. Rien à l'écran au toucher. Dessin 2D seul, un rectangle par image.

const GLIDE: float = 0.09
const PAD: float = 8.0

var _target: Control
var _rect: Rect2 = Rect2()
var _time: float = 0.0
var _flash: float = 0.0
var _glow_box: StyleBoxFlat = _box(10)
var _line_box: StyleBoxFlat = _box(int(maxf(3.0, UiTokens.size("filet") * 2.0)))


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false


## Suit [param control] (null : plus rien à montrer).
func track(control: Control) -> void:
	if not is_instance_valid(control) or not control.is_visible_in_tree():
		_target = null
		# Masquer efface aussi le dessin conservé quand l'ancienne cible a été libérée.
		visible = false
		return
	visible = true
	var goal := PadNavigator.rect_of(control).grow(PAD)
	if not is_instance_valid(_target) or control != _target or _rect == Rect2():
		_rect = goal if not is_instance_valid(_target) else _rect
		_target = control
	var dt := get_process_delta_time()
	var k := 1.0 if Settings.values.switch("mouvements_reduits") else clampf(dt / GLIDE, 0.0, 1.0)
	_rect = Rect2(_rect.position.lerp(goal.position, k), _rect.size.lerp(goal.size, k))
	_time += dt
	_flash = maxf(0.0, _flash - dt * 4.0)
	queue_redraw()


func flash() -> void:
	_flash = 1.0


func _draw() -> void:
	if not is_instance_valid(_target) or not _target.is_visible_in_tree():
		return
	var glow := UiTokens.color("LUEUR")
	glow.a = 0.25 + 0.2 * (0.5 + 0.5 * sin(_time * TAU / maxf(0.2, UiTokens.duration("pulsation")))) + 0.4 * _flash
	_glow_box.border_color = glow
	draw_style_box(_glow_box, _rect.grow(4.0))
	_line_box.border_color = UiTokens.color("TURQUOISE")
	draw_style_box(_line_box, _rect)


static func _box(border: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.draw_center = false
	box.anti_aliasing = true
	box.set_corner_radius_all(14)
	box.set_border_width_all(border)
	return box
