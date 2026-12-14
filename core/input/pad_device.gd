class_name PadDevice
extends RefCounted
## L'appareil utilisé en dernier (docs/tech/manette.md) : « tactile », « clavier » ou « manette ».
## Les aides et les icônes de bouton le suivent. Logique pure : [Manette] lui passe chaque
## événement. Un stick qui dérive sous [member threshold] ne compte pas ; un toucher fabriqué par
## le moteur à partir de la souris (ou l'inverse) non plus.

const TOUCH: String = "tactile"
const KEYBOARD: String = "clavier"
const PAD: String = "manette"

var kind: String = TOUCH
var threshold: float = 0.5
## Dernière manette touchée (son numéro pour [method Input.get_joy_name]).
var pad_id: int = -1


## Appareil d'un événement ("" : il ne dit rien de l'appareil).
func classify(event: InputEvent) -> String:
	if event is InputEventJoypadButton:
		return PAD if (event as InputEventJoypadButton).pressed else ""
	if event is InputEventJoypadMotion:
		return PAD if absf((event as InputEventJoypadMotion).axis_value) >= threshold else ""
	if event.device == InputEvent.DEVICE_ID_EMULATION:
		return ""
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		return TOUCH
	if event is InputEventKey and (event as InputEventKey).pressed:
		return KEYBOARD
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		return KEYBOARD
	return ""


## Note [param event] ; vrai si l'appareil change.
func note(event: InputEvent) -> bool:
	var seen := classify(event)
	if seen == PAD:
		pad_id = event.device
	if seen.is_empty() or seen == kind:
		return false
	kind = seen
	return true


func is_pad() -> bool:
	return kind == PAD
