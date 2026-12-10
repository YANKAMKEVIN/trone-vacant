class_name Chapters
extends RefCounted
## Les chapitres de l'histoire (`data/recit/chapitres.json`), dans l'ordre. Logique pure :
## les drapeaux de la partie → le chapitre en cours, ceux qui sont commencés, ceux qui sont achevés.

const PATH: String = "res://data/recit/chapitres.json"

static var _data: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


static func all() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for c: Variant in data().get("chapitres", []):
		if c is Dictionary:
			out.append(c)
	return out


## Chapitres commencés (leur condition « debut » tient), dans l'ordre.
static func started(flags: Dictionary) -> Array[Dictionary]:
	return all().filter(func(c: Dictionary) -> bool:
		return StoryScene.holds(str(c.get("debut", "")), flags))


## Le chapitre en cours : le dernier commencé (le premier s'il n'y en a aucun).
static func current(flags: Dictionary) -> Dictionary:
	var begun := started(flags)
	if not begun.is_empty():
		return begun.back()
	return all()[0] if not all().is_empty() else {}


static func finished(chapter: Dictionary, flags: Dictionary) -> bool:
	var end := str(chapter.get("fin", ""))
	return not end.is_empty() and StoryScene.holds(end, flags)
