extends Node
## Déclare les actions d'entrée depuis `data/input/actions.json` (données, pas de touches
## codées dans project.godot), puis les double pour la manette (`data/input/manette.json`,
## [PadLayout]). Autoload `InputSetup`, chargé avant tout le reste.

const PATH: String = "res://data/input/actions.json"


func _ready() -> void:
	register(DataFile.load_dict(PATH).get("actions", {}))
	register_pad(PadLayout.load_default())


## Crée chaque action et lui associe ses touches ; une touche inconnue est signalée.
static func register(actions: Dictionary) -> void:
	for action: String in actions:
		if not InputMap.has_action(action):
			InputMap.add_action(action, 0.2)
		for key_name: String in actions[action]:
			var keycode := OS.find_keycode_from_string(key_name)
			if keycode == KEY_NONE:
				push_error("Touche inconnue « %s » pour %s" % [key_name, action])
				continue
			var event := InputEventKey.new()
			event.physical_keycode = keycode
			InputMap.action_add_event(action, event)


## Ajoute les boutons et axes de la manette ; une action qui n'existe que pour elle (caméra au
## stick droit, zoom aux gâchettes) est créée. Toutes les manettes branchées (device -1).
static func register_pad(layout: PadLayout) -> void:
	for problem in layout.problems:
		push_error("Manette : %s" % problem)
	for binding: Dictionary in layout.bindings:
		var action := str(binding.action)
		if not InputMap.has_action(action):
			InputMap.add_action(action, layout.action_dead_zone)
		var event := pad_event(binding)
		if not InputMap.action_has_event(action, event):
			InputMap.action_add_event(action, event)


## Événement de l'InputMap pour une liaison de [PadLayout].
static func pad_event(binding: Dictionary) -> InputEvent:
	if binding.kind == "bouton":
		var button := InputEventJoypadButton.new()
		button.device = -1
		button.button_index = int(binding.index) as JoyButton
		return button
	var motion := InputEventJoypadMotion.new()
	motion.device = -1
	motion.axis = int(binding.index) as JoyAxis
	motion.axis_value = float(binding.sign)
	return motion
