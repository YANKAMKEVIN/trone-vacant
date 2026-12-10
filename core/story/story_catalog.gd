class_name StoryCatalog
extends RefCounted
## Les données du récit (`data/recit/`) : personnages, scènes et déclencheurs de chaque lieu.
##   personnages.json            {"personnages": {"<id>": {"nom": "…"}}}
##   scenes/<id>.json            une [StoryScene]
##   declencheurs/<lieu>.json    {"declencheurs": [{"id", "position": [x, z], "rayon", "recit",
##                                "verbe", "si", "auto", "arrivee", "pnj"}]}
## « verbe » = mot du bouton contextuel (PARLER, EXAMINER…) ; « auto » = la scène part dès que
## Kamé entre dans le rayon, sans bouton ; « arrivee » = elle part à l'arrivée dans le lieu (la
## première disponible) ; « pnj » = un personnage se tient là ; « si » = condition sur les drapeaux.

const ROOT: String = "res://data/recit/"
## SE REPOSER : le foyer (dossier 01) [D] ; SOIGNER : les malades de Kossa (dossier 02) [D] ;
## absents de la liste de la bible.
const VERBS: Array[String] = ["PARLER", "EXAMINER", "PRENDRE", "OUVRIR", "MONTER", "SE CACHER",
	"SE REPOSER", "FORGER", "SOIGNER"]

static var _shared: StoryCatalog

var characters: Dictionary = {}
var _scenes: Dictionary = {}


static func shared() -> StoryCatalog:
	if _shared == null:
		_shared = StoryCatalog.new()
		_shared.characters = DataFile.load_dict(ROOT + "personnages.json").get("personnages", {})
	return _shared


## Nom affiché du personnage [param id] (son id s'il est inconnu, pour se voir).
func display_name(id: String) -> String:
	var entry: Variant = characters.get(id)
	return str((entry as Dictionary).get("nom", id)) if entry is Dictionary else id


func has_scene(id: String) -> bool:
	return _scenes.has(id) or FileAccess.file_exists(scene_path(id))


func scene(id: String) -> StoryScene:
	if not _scenes.has(id):
		_scenes[id] = StoryScene.from_data(DataFile.load_dict(scene_path(id)))
	return _scenes[id]


static func scene_path(id: String) -> String:
	return ROOT + "scenes/%s.json" % id


## Déclencheurs du lieu [param place] ([] s'il n'en a pas).
static func triggers(place: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var path := ROOT + "declencheurs/%s.json" % place
	if not FileAccess.file_exists(path):
		return result
	for entry: Variant in DataFile.load_dict(path).get("declencheurs", []):
		if entry is Dictionary:
			result.append(entry)
	return result


## Personnages posés dans le lieu [param place] pour ses scènes (« acteurs » du fichier des
## déclencheurs : {"id", "personnage", "position": [x, z], "orientation_deg", "anim", "si"}).
static func actors(place: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var path := ROOT + "declencheurs/%s.json" % place
	if not FileAccess.file_exists(path):
		return result
	for entry: Variant in DataFile.load_dict(path).get("acteurs", []):
		if entry is Dictionary:
			result.append(entry)
	return result


## Identifiants de toutes les scènes du dossier.
static func scene_ids() -> Array[String]:
	var ids: Array[String] = []
	for file in DirAccess.get_files_at(ROOT + "scenes"):
		if file.ends_with(".json"):
			ids.append(file.get_basename())
	ids.sort()
	return ids


## Toutes les erreurs des données du récit (scènes, déclencheurs).
func validate_all() -> Array[String]:
	var errors: Array[String] = []
	for id in scene_ids():
		var story := scene(id)
		if story.id != id:
			errors.append("scenes/%s.json : id « %s » différent du nom du fichier" % [id, story.id])
		errors.append_array(story.validate(characters))
	for file in DirAccess.get_files_at(ROOT + "declencheurs"):
		if not file.ends_with(".json"):
			continue
		for trigger in triggers(file.get_basename()):
			errors.append_array(_check_trigger(file, trigger))
		for actor in actors(file.get_basename()):
			if not characters.has(str(actor.get("personnage", ""))):
				errors.append("declencheurs/%s, acteur %s : personnage inconnu" % [file, actor.get("id", "?")])
	return errors


func _check_trigger(file: String, trigger: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	var label := "declencheurs/%s, %s" % [file, trigger.get("id", "?")]
	if not has_scene(str(trigger.get("recit", ""))):
		errors.append("%s : scène inconnue « %s »" % [label, trigger.get("recit", "")])
	var at: Variant = trigger.get("position")
	if not at is Array or (at as Array).size() != 2:
		errors.append("%s : position attendue [x, z]" % label)
	var silent := bool(trigger.get("auto", false)) or bool(trigger.get("arrivee", false))
	if not silent and not str(trigger.get("verbe", "")) in VERBS:
		errors.append("%s : verbe inconnu « %s »" % [label, trigger.get("verbe", "")])
	return errors
