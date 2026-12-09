class_name BattleCatalog
extends RefCounted
## Données du combat (`data/battle/*.json`) : règles, combattants, techniques, postures,
## imprégnations, effets, objets et rencontres. Un catalogue se construit aussi depuis des
## dictionnaires (tests), pour éprouver une règle sans toucher aux données du jeu.

const DIR: String = "res://data/battle/"
const FILES: Array[String] = [
	"regles", "combattants", "techniques", "postures", "impregnations", "effets", "objets",
	"rencontres",
]

static var _shared: BattleCatalog = null

var rules: Dictionary = {}
var fighters: Dictionary = {}
var techniques: Dictionary = {}
var postures: Dictionary = {}
var imprints: Dictionary = {}
var effects: Dictionary = {}
var items: Dictionary = {}
var encounters: Dictionary = {}


## Catalogue du jeu, lu une fois.
static func shared() -> BattleCatalog:
	if _shared == null:
		var sources := {}
		for name in FILES:
			sources[name] = DataFile.load_dict(DIR + name + ".json")
		_shared = from_dicts(sources)
	return _shared


## Catalogue fait de [param sources] (clés = noms de [constant FILES]).
static func from_dicts(sources: Dictionary) -> BattleCatalog:
	var catalog := BattleCatalog.new()
	catalog.rules = _clean(sources.get("regles", {}))
	catalog.fighters = _clean(sources.get("combattants", {}))
	catalog.techniques = _clean(sources.get("techniques", {}))
	catalog.postures = _clean(sources.get("postures", {}))
	catalog.imprints = _clean(sources.get("impregnations", {}))
	catalog.effects = _clean(sources.get("effets", {}))
	catalog.items = _clean(sources.get("objets", {}))
	catalog.encounters = _clean(sources.get("rencontres", {}))
	return catalog


## Valeur de règle [param path] (« energie.depart »), ou [param fallback].
func rule(path: String, fallback: Variant = 0.0) -> Variant:
	var node: Variant = rules
	for key in path.split("."):
		if not node is Dictionary or not (node as Dictionary).has(key):
			return fallback
		node = node[key]
	return node


func rule_f(path: String, fallback: float = 0.0) -> float:
	return float(rule(path, fallback))


func technique(id: String) -> Dictionary:
	return techniques.get(id, {})


func effect(id: String) -> Dictionary:
	return effects.get(id, {})


## Poids d'une action (rapide, normal, lourde) → multiplicateur du délai.
func weight(kind: String) -> float:
	return float((rules.get("poids", {}) as Dictionary).get(kind, 1.0))


## Les clés « _doc » documentent les fichiers : elles ne sont pas des entrées.
static func _clean(source: Dictionary) -> Dictionary:
	var out := {}
	for key: String in source:
		if not key.begins_with("_"):
			out[key] = source[key]
	return out
