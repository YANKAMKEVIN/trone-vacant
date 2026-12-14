class_name PadPresses
extends RefCounted
## Événements de manette fabriqués pour les bots ([PadBot], [PadCombatBot]) : ils passent par
## [method Input.parse_input_event], donc par le même chemin qu'une vraie manette Bluetooth
## (InputMap, [Manette], écrans). Un appui = enfoncé, relâché à l'image suivante, puis une image
## vide (la croix est lue en continu par [PadNavigator] : deux appuis doivent se séparer).

const DEVICE: int = 0

var _queue: Array[Dictionary] = []
var _axes: Dictionary = {}


static func button_event(button: String, pressed: bool) -> InputEventJoypadButton:
	var e := InputEventJoypadButton.new()
	e.device = DEVICE
	e.button_index = int(PadLayout.BUTTONS[button]) as JoyButton
	e.pressed = pressed
	e.pressure = 1.0 if pressed else 0.0
	return e


static func axis_event(axis: String, value: float) -> InputEventJoypadMotion:
	var e := InputEventJoypadMotion.new()
	e.device = DEVICE
	e.axis = int(PadLayout.AXES[axis]) as JoyAxis
	e.axis_value = value
	return e


## Met en file un appui sur [param button] (« a », « bas », « rb »…).
func tap(button: String) -> void:
	_queue.append({"bouton": button, "appui": true})
	_queue.append({"bouton": button, "appui": false})
	_queue.append({})


func busy() -> bool:
	return not _queue.is_empty()


## Une étape de la file par image.
func step() -> void:
	if _queue.is_empty():
		return
	var next: Dictionary = _queue.pop_front()
	if not next.is_empty():
		Input.parse_input_event(button_event(str(next.bouton), bool(next.appui)))


## Stick gauche (x à droite, y vers l'avant de l'écran, comme [method Player.read_input]).
func left_stick(v: Vector2) -> void:
	_axis("gauche_x", v.x)
	_axis("gauche_y", -v.y)


## Envoie l'axe seulement s'il change (une vraie manette n'envoie rien quand le stick est immobile).
func _axis(axis: String, value: float) -> void:
	if absf(float(_axes.get(axis, 0.0)) - value) < 0.01:
		return
	_axes[axis] = value
	Input.parse_input_event(axis_event(axis, value))


## Relâche tout (fin du bot).
func release_all() -> void:
	left_stick(Vector2.ZERO)
	_queue.clear()
