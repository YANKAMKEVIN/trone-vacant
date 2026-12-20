class_name PauseRules
extends RefCounted
## Quand le menu de pause peut s'ouvrir (logique pure). Le menu du royaume couvre l'exploration ;
## la pause couvre le reste : combat, dialogue, cinématique. Elle ne s'ouvre pas au milieu d'une
## fenêtre de frappe ou de défense (leur chronomètre suit l'horloge réelle : le figer fausserait
## la note), ni par-dessus un menu déjà ouvert.

const WINDOW_GROUP: String = "fenetre_combat"
const PATH: String = "res://data/ui/pause.json"

static var _data: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


static func text(key: String) -> String:
	return str(data().get(key, ""))


## [param busy] : combat, dialogue ou cinématique en cours ; [param window_open] : une fenêtre de
## frappe ou de défense est ouverte ; [param menu_open] : le menu du royaume, le mode photo ou
## la pause elle-même est déjà ouvert.
static func can_open(busy: bool, window_open: bool, menu_open: bool) -> bool:
	return busy and not window_open and not menu_open


## Vrai si l'une des fenêtres de combat de [param tree] est ouverte.
static func any_window_open(tree: SceneTree) -> bool:
	for node: Node in tree.get_nodes_in_group(WINDOW_GROUP):
		if node.has_method("is_open") and bool(node.call("is_open")):
			return true
	return false
