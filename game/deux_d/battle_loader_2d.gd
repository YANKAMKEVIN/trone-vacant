class_name BattleLoader2D
extends Node
## Charge d'avance, en arrière-plan, les peintures des combats du lieu (fond, planches de l'équipe
## et des ennemis) pendant que Kamé marche : le combat s'ouvre sans attendre le stockage. Les
## images restent tenues ici tant que le lieu existe.

var paths: Array[String] = []
var held: Array[Resource] = []


static func attach(field: EncounterField2D, encounters: Array[String]) -> BattleLoader2D:
	var loader := BattleLoader2D.new()
	loader.name = "Prechargement"
	loader.paths = needed(encounters, str(field.backdrop().get("image", "")), field.place.state)
	field.add_child(loader)
	return loader


## Peintures des rencontres [param encounters] devant le fond [param image], sans doublon.
static func needed(encounters: Array[String], image: String, state: GameState) -> Array[String]:
	var found: Array[String] = []
	if encounters.is_empty():
		return found
	var who: Array = state.party.members.keys()
	var catalog := BattleCatalog.shared()
	for id in encounters:
		for enemy: Dictionary in (catalog.encounters.get(id, {}) as Dictionary).get("ennemis", []):
			who.append(str(enemy.get("id", "")))
	var wanted: Array[String] = [image]
	for id: Variant in who:
		var figure := str((catalog.fighters.get(str(id), {}) as Dictionary).get("figure", str(id)))
		var entry := Figure2D.entry(figure)
		wanted.append(str(entry.get("planche", "")))
		for weapon: String in entry.get("combat", {}):
			wanted.append(str(entry.combat[weapon].get("planche", "")))
	for path in wanted:
		if not path.is_empty() and not path in found and ResourceLoader.exists(path):
			found.append(path)
	return found


func _ready() -> void:
	for path in paths:
		ResourceLoader.load_threaded_request(path)


func _process(_delta: float) -> void:
	for path: String in paths.duplicate():
		match ResourceLoader.load_threaded_get_status(path):
			ResourceLoader.THREAD_LOAD_LOADED:
				held.append(ResourceLoader.load_threaded_get(path))
				paths.erase(path)
				return  # une image par passage : aucune pointe
			ResourceLoader.THREAD_LOAD_FAILED, ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
				paths.erase(path)
	if paths.is_empty():
		set_process(false)
