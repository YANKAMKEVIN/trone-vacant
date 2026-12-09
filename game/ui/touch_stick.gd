class_name TouchStick
extends Control
## Commandes tactiles du socle : joystick flottant sous le pouce gauche (moitié gauche de
## l'écran), rotation de la caméra en glissant le pouce droit (moitié droite).
## Dessin minimal provisoire : le vrai joystick suit la bible UI/UX (cibles de 48 dp).

const RADIUS: float = 110.0
const CAMERA_SPEED: float = 0.006

## Inclinaison du joystick, longueur ≤ 1 (y vers le haut de l'écran = vers l'avant).
var vector: Vector2 = Vector2.ZERO
var camera: FollowCamera
var _stick_finger: int = -1
var _origin: Vector2 = Vector2.ZERO
var _knob: Vector2 = Vector2.ZERO
var _camera_finger: int = -1


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed and touch.position.x < size.x / 2 and _stick_finger == -1:
			_stick_finger = touch.index
			_origin = touch.position
			_knob = touch.position
		elif touch.pressed and touch.position.x >= size.x / 2 and _camera_finger == -1:
			_camera_finger = touch.index
		elif not touch.pressed and touch.index == _stick_finger:
			_stick_finger = -1
			vector = Vector2.ZERO
		elif not touch.pressed and touch.index == _camera_finger:
			_camera_finger = -1
		queue_redraw()
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == _stick_finger:
			var offset := (drag.position - _origin).limit_length(RADIUS)
			_knob = _origin + offset
			vector = Vector2(offset.x, -offset.y) / RADIUS
			queue_redraw()
		elif drag.index == _camera_finger and camera != null:
			camera.rotate_by(-drag.relative.x * CAMERA_SPEED)


func _draw() -> void:
	if _stick_finger == -1:
		return
	draw_arc(_origin, RADIUS, 0.0, TAU, 48, Color(0.85, 0.66, 0.23, 0.55), 3.0, true)
	draw_circle(_knob, 34.0, Color(0.18, 0.78, 0.72, 0.55))
