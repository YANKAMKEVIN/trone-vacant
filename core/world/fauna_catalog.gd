class_name FaunaCatalog
extends RefCounted
## Faune ambiante (`data/monde/faune.json`) : quelles bêtes vivent dans un lieu en plein air, à
## quel moment, combien selon le niveau de graphismes. Logique pure et sans hasard : mêmes
## entrées, même faune (la graine vient de l'identifiant du lieu).

const PATH: String = "res://data/monde/faune.json"
const KINDS: Array[String] = ["bete", "vol", "volee", "nuee", "poissons"]

static var _shared: FaunaCatalog

var species: Dictionary = {}
var regions: Dictionary = {}
var places: Dictionary = {}
var tiers: Dictionary = {}
var water_surfaces: Array[String] = []


static func shared() -> FaunaCatalog:
	if _shared == null:
		_shared = from_data(DataFile.load_dict(PATH))
	return _shared


static func from_data(data: Dictionary) -> FaunaCatalog:
	var catalog := FaunaCatalog.new()
	catalog.species = data.get("especes", {})
	catalog.regions = data.get("regions", {})
	catalog.places = data.get("lieux", {})
	catalog.tiers = data.get("niveaux", {})
	catalog.water_surfaces.assign(data.get("surfaces_eau", []))
	return catalog


## Graine stable d'un lieu (somme FNV-1a de son identifiant) : la faune ne change pas d'une
## visite à l'autre.
static func seed_of(place_id: String) -> int:
	var h := 2166136261
	for b in place_id.to_utf8_buffer():
		h = ((h ^ b) * 16777619) & 0xFFFFFFFF
	return h


## Groupes à poser dans le lieu [param place_id] de la région [param region], au milieu
## [param milieu] du climat, au moment [param moment] sous la météo [param weather], au niveau
## [param tier]. [param shown] : modèles déjà montrés en ennemis dans le lieu (repris nulle part).
## Chaque groupe : `espece`, `genre`, `def` (la fiche de l'espèce), `nombre` (corps ou individus).
func plan(region: String, place_id: String, milieu: String, moment: String,
		weather: Array, tier: String, shown: Array = []) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var override: Variant = places.get(place_id, [])
	if override is bool and not override:
		return out
	var rules: Array = (regions.get(region, []) as Array).duplicate()
	if override is Array:
		rules.append_array(override)
	var caps: Dictionary = tiers.get(tier, tiers.get("moyen", {}))
	var used: Dictionary = {}
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_of(place_id)
	var seen: Dictionary = {}
	for rule: Dictionary in rules:
		var id := String(rule.get("espece", ""))
		var def: Dictionary = species.get(id, {})
		if def.is_empty() or seen.has(id) or not applies(rule, milieu, moment, weather):
			continue
		# Un enclos est du décor en plus : il reste vide au niveau bas.
		if rule.has("parc") and tier == "bas":
			continue
		if String(def.get("modele", "")) in shown:
			continue
		seen[id] = true
		var kind := String(def.get("genre", ""))
		var room := int(caps.get(kind, 0)) - int(used.get(kind, 0))
		if room <= 0:
			continue
		var count := _count(def, rng)
		# Une bête en 3D compte un corps par individu ; les autres genres, un groupe.
		var cost := mini(count, room) if kind == "bete" else 1
		if kind == "bete":
			count = cost
		used[kind] = int(used.get(kind, 0)) + cost
		var group := {"espece": id, "genre": kind, "def": def, "nombre": count}
		# Bêtes parquées : elles restent dans leur enclos, sans fuir.
		if rule.has("parc"):
			group["parc"] = rule.parc
			group["def"] = def.merged({"fuite": 0.0, "pature": float(rule.parc.rayon) * 0.3}, true)
		out.append(group)
	return out


## Vrai si la règle [param rule] vaut au milieu, au moment et sous la météo donnés.
static func applies(rule: Dictionary, milieu: String, moment: String, weather: Array) -> bool:
	var moments: Array = rule.get("moments", [])
	if not moments.is_empty() and not moment in moments:
		return false
	var milieux: Array = rule.get("milieux", [])
	if not milieux.is_empty() and not milieu in milieux:
		return false
	for w in rule.get("sauf_meteo", []):
		if w in weather:
			return false
	return true


## Ombres portées des bêtes au niveau [param tier].
func shadows(tier: String) -> bool:
	return bool((tiers.get(tier, {}) as Dictionary).get("ombres", false))


## Problèmes des données (vide si tout va bien), pour les tests.
func validate(known_models: Callable) -> Array[String]:
	var problems: Array[String] = []
	for id: String in species:
		var def: Dictionary = species[id]
		var kind := String(def.get("genre", ""))
		if not kind in KINDS:
			problems.append("%s : genre inconnu %s" % [id, kind])
		if kind in ["bete", "vol"] and not bool(known_models.call(String(def.get("modele", "")))):
			problems.append("%s : modèle absent %s" % [id, def.get("modele", "")])
	for region: String in regions:
		for rule: Dictionary in regions[region]:
			if not species.has(String(rule.get("espece", ""))):
				problems.append("%s : espèce inconnue %s" % [region, rule.get("espece", "")])
	for tier: String in tiers:
		for kind in KINDS:
			if not (tiers[tier] as Dictionary).has(kind):
				problems.append("niveau %s sans plafond pour %s" % [tier, kind])
	return problems


static func _count(def: Dictionary, rng: RandomNumberGenerator) -> int:
	var span: Array = def.get("groupe", def.get("nombre", [1, 1]))
	return rng.randi_range(int(span[0]), int(span[span.size() - 1]))
