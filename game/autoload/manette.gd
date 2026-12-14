extends Node
## La manette (docs/tech/manette.md) : reconnue dès qu'on la touche, jamais exigée. Autoload
## `Manette` : suit l'appareil utilisé en dernier ([PadDevice]) pour que les aides et les icônes
## de bouton le suivent, reconnaît la famille de la manette (Xbox, PlayStation, Nintendo) pour
## dessiner ses boutons, donne la rotation de caméra du stick droit, et porte le parcours des
## écrans au focus ([PadNavigator]). Ne consomme aucun événement.

## L'appareil utilisé en dernier change (« tactile », « clavier », « manette »).
signal device_changed(kind: String)

var layout: PadLayout = PadLayout.load_default()
var device: PadDevice = PadDevice.new()
var family: String = "generique"
var navigator: PadNavigator


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	device.threshold = layout.device_threshold
	navigator = PadNavigator.new()
	navigator.name = "Parcours"
	add_child(navigator)
	Input.joy_connection_changed.connect(_on_joy_connection)
	for id in Input.get_connected_joypads():
		family = layout.family_of(Input.get_joy_name(id))


func _input(event: InputEvent) -> void:
	if device.note(event):
		if device.is_pad():
			family = layout.family_of(Input.get_joy_name(device.pad_id))
		device_changed.emit(device.kind)


func is_pad() -> bool:
	return device.is_pad()


## Dessin du bouton de [param action] pour la manette reconnue ("" sans bouton).
func glyph(action: String) -> String:
	return layout.action_glyph(action, family)


## Dessin du bouton [param button] (nom de position : « a », « rb »…).
func button_glyph(button: String) -> String:
	return layout.glyph(button, family)


## Nom écrit du bouton de [param action] (pour une phrase) : la lettre, ou le mot de la forme
## dessinée (« Croix », « Carré »…). L'action « action » désigne le bouton d'action (A).
func button_word(action: String) -> String:
	var shown := glyph("interact" if action == "action" else action)
	match shown:
		"@croix":
			return I18n.t("Croix")
		"@rond":
			return I18n.t("Rond")
		"@carre":
			return I18n.t("Carré")
		"@triangle":
			return I18n.t("Triangle")
		"@menu":
			return I18n.t("Menu")
		"@vue":
			return I18n.t("Vue")
	return shown


## Remplace dans [param text] chaque {action} par le nom de son bouton (« Appuyez sur {parade} »).
func fill(text: String) -> String:
	var out := text
	for token in ["action", "interact", "menu", "run", "parade", "esquive", "saut", "historique",
			"ui_accept", "ui_cancel", "photo_reglages"]:
		var tag := "{%s}" % token
		if out.contains(tag):
			out = out.replace(tag, button_word(token))
	return out


## Stick droit : x à droite, y vers le bas, sans zone morte (appliquée par [PadLayout]).
func look_stick() -> Vector2:
	return Input.get_vector("camera_left", "camera_right", "camera_up", "camera_down", 0.0)


## Rotation de caméra de cette image (lacet, tangage) en radians.
func look_delta(delta: float) -> Vector2:
	return layout.look_delta(look_stick(), delta)


## Pose l'appareil sans événement (tests, bot).
func force_device(kind: String) -> void:
	if device.kind != kind:
		device.kind = kind
		device_changed.emit(kind)


func _on_joy_connection(id: int, connected: bool) -> void:
	if connected:
		family = layout.family_of(Input.get_joy_name(id))
	elif device.is_pad() and Input.get_connected_joypads().is_empty():
		# Manette éteinte : on revient au toucher, les aides tactiles reviennent.
		force_device(PadDevice.TOUCH)
