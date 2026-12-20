class_name SoundCues
extends RefCounted
## Quand jouer quel bruitage (`data/audio/declencheurs.json`) : portes des lieux intérieurs, cloche
## des gardes, sons d'étape de récit ; un son qui a une légende ([SoundCaptions]) la montre en même temps. Logique pure : le lecteur est [member sink] (l'autoload `Audio`
## par défaut ; les tests le remplacent). Un son absent de `audio.json` ne joue rien, sans erreur.

const PATH: String = "res://data/audio/declencheurs.json"

## Reçoit l'identifiant d'un son à jouer ; vide : l'autoload Audio.
static var sink: Callable = Callable()
static var _data: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


## Famille de porte d'un lieu ("" : lieu sans porte).
static func door_family(place_id: String) -> String:
	return str((data().get("portes", {}).get("lieux", {}) as Dictionary).get(place_id, ""))


## Son de porte au voyage de [param from] vers [param to] ; [param moment] : « ouvrir » ou « fermer ».
## La famille de pierre l'emporte sur celle de bois ; "" : aucune porte.
static func door(from: String, to: String, moment: String) -> String:
	var families := [door_family(from), door_family(to)]
	var family := "pierre" if "pierre" in families else ("bois" if "bois" in families else "")
	if family.is_empty():
		return ""
	return str(((data().get("portes", {}).get("familles", {}) as Dictionary).get(family, {}) as Dictionary).get(moment, ""))


## Son d'alerte des gardes qui repèrent Kamé dans [param place_id] ("" : aucun).
static func guard_alert(place_id: String) -> String:
	return str((data().get("alerte", {}).get("garde", {}) as Dictionary).get(place_id, ""))


## Joue [param id] s'il existe dans le catalogue des sons ; rend vrai si demandé.
static func play(id: String, catalog: AudioCatalog = null) -> bool:
	if id.is_empty():
		return false
	if sink.is_valid():
		SoundCaptions.announce_sound(id)
		sink.call(id)
		return true
	var tree := Engine.get_main_loop() as SceneTree
	var audio: Node = tree.root.get_node_or_null("Audio") if tree != null else null
	if audio == null:
		return false
	if catalog == null:
		catalog = audio.catalog
	if catalog == null or catalog.sound(id).is_empty():
		return false
	# Le sous-titre part avec le son (réglage « Sous-titres », `data/audio/legendes.json`).
	SoundCaptions.announce_sound(id)
	audio.play_sound(id)
	return true


static func play_door(from: String, to: String, moment: String) -> bool:
	return play(door(from, to, moment))
