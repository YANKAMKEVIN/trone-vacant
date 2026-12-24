class_name RegionStory
extends RefCounted
## Un chapitre joué dans une région continue (`data/regions/<…>_recit.json`). Tant que la partie porte le
## drapeau de la région, tout voyage du récit vers un ancien petit lieu mène à la place qui le remplace :
## les scènes, écrites pour ces lieux, ne changent pas, et une partie commencée avant garde ses lieux.
## Logique pure.

const PATHS: PackedStringArray = ["res://data/regions/savanes_recit.json",
	"res://data/regions/foret_recit.json", "res://data/regions/collines_recit.json",
	"res://data/regions/fleuve_recit.json", "res://data/regions/terres_recit.json",
	"res://data/regions/lacs_recit.json", "res://data/regions/monts_recit.json",
	"res://data/regions/source_recit.json", "res://data/regions/gue_recit.json",
	"res://data/regions/capitale_recit.json"]

static var _all: Array[Dictionary] = []


static func all() -> Array[Dictionary]:
	if _all.is_empty():
		for path in PATHS:
			_all.append(DataFile.load_dict(path))
	return _all


## Récit de la région [param place], ou {}.
static func of(place: String) -> Dictionary:
	for story in all():
		if str(story.region) == place:
			return story
	return {}


## Vrai si la partie joue un chapitre dans une région.
static func active(flags: Dictionary) -> bool:
	return all().any(func(story: Dictionary) -> bool: return StoryScene.holds(str(story.drapeau), flags))


## Étape de voyage [param step], menée dans la région si la partie s'y joue. Clé `a_pied` : le héros est déjà
## dans la région [param place] et l'heure ne change pas ; il marche, sans écran noir. Une étape `sur_place`
## (Racines-chemins) déplace le héros dans le lieu où il est, sous un fondu ([method Boot.travel]).
static func redirect(step: Dictionary, flags: Dictionary, place := "", moment := "") -> Dictionary:
	for story in all():
		var arrivals: Array = (story.arrivees as Dictionary).get(str(step.get("lieu", "")), [])
		if arrivals.is_empty() or not StoryScene.holds(str(story.drapeau), flags):
			continue
		# Les retours tardifs ont encore leurs scènes dans les lieux d'origine.
		# Un ancien drapeau ne doit pas les envoyer sur une carte sans ces quêtes.
		if int(Chapters.current(flags).get("numero", 0)) > int(story.get("chapitre_max", 14)):
			continue
		var wanted: Array = step.get("position", [0.0, 0.0])
		var from := Vector2(wanted[0], wanted[1])
		var best: Array = arrivals[0]
		for arrival: Array in arrivals:
			if _at(arrival[0]).distance_to(from) < _at(best[0]).distance_to(from):
				best = arrival
		var moved := step.duplicate(true)
		moved["lieu"] = str(story.region)
		moved["position"] = best[1]
		var hours: Dictionary = story.get("heures", {})
		if hours.has(place):
			moved["moment"] = str(hours[place])
		# Une arrivée marquée `true` garde son fondu : la scène suivante s'y joue tout de suite.
		moved["a_pied"] = best.size() < 3 and place == str(story.region) \
				and moment == str(moved.get("moment", moment))
		return moved
	return step


## Vrai si une scène écrite pour [param scene_place] se joue dans [param place] : le même lieu, ou la région
## qui le remplace (une partie quittée au milieu d'une scène la reprend là).
static func stands_for(place: String, scene_place: String) -> bool:
	return scene_place in ["", place] or (of(place).get("arrivees", {}) as Dictionary).has(scene_place)


## Énergie des machines (0 à 1) selon l'avancée : la première règle tenue.
static func energy(story: Dictionary, flags: Dictionary) -> float:
	for rule: Dictionary in story.get("energie", []):
		if StoryScene.holds(str(rule.si), flags):
			return float(rule.valeur)
	return 1.0


static func _at(p: Array) -> Vector2:
	return Vector2(p[0], p[1])
