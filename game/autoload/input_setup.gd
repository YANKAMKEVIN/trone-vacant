extends Node
## Déclare les actions d'entrée depuis `data/input/actions.json` (données, pas de touches
## codées dans project.godot). Autoload `InputSetup`, chargé avant tout le reste.

const PATH: String = "res://data/input/actions.json"


func _ready() -> void:
	register(DataFile.load_dict(PATH).get("actions", {}))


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
