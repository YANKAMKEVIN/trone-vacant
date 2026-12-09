class_name ClimateCatalog
extends RefCounted
## Données du climat (`data/climat/`) : régions (saisons, lumière et météo par moment, milieux),
## états de terrain en combat, déplacement par zone. Référence : « Climats et milieux » v1,
## validé par Kevin le 9 décembre. Se construit aussi depuis des dictionnaires (tests).

const DIR: String = "res://data/climat/"

static var _shared: ClimateCatalog = null

var moments: Array[String] = []
var regions: Dictionary = {}
var states: Dictionary = {}
var zones: Dictionary = {}
var weather: Dictionary = {}
## Un feu à moins de cette distance du terrain annule les états « annule_pres_du_feu ».
var fire_distance: float = 8.0


## Catalogue du jeu, lu une fois.
static func shared() -> ClimateCatalog:
	if _shared == null:
		_shared = from_dicts(DataFile.load_dict(DIR + "regions.json"),
			DataFile.load_dict(DIR + "etats.json"), DataFile.load_dict(DIR + "deplacement.json"))
	return _shared


static func from_dicts(regions_: Dictionary, states_: Dictionary,
		movement: Dictionary) -> ClimateCatalog:
	var c := ClimateCatalog.new()
	c.moments.assign(regions_.get("moments", ["matin", "jour", "soir", "nuit"]))
	c.regions = regions_.get("regions", {})
	c.fire_distance = float(states_.get("feu_distance", 8.0))
	for key: String in states_:
		if not key.begins_with("_") and states_[key] is Dictionary:
			c.states[key] = states_[key]
	c.zones = movement.get("zones", {})
	c.weather = movement.get("meteo", {})
	return c


func region(id: String) -> Dictionary:
	return regions.get(id, {})


func state(id: String) -> Dictionary:
	return states.get(id, {})


func milieu(region_id: String, place: String) -> Dictionary:
	return (region(region_id).get("milieux", {}) as Dictionary).get(place, {})
