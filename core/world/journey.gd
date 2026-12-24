class_name Journey
extends RefCounted
## Le voyage de la partie III (dossier 11, chapitre 12) : la carte du royaume devient un choix de
## destinations (`data/monde/destinations.json`), et la liste de gens à retrouver suit les trois
## quêtes de l'histoire. Logique pure, sans écran : [JourneyScreen] ne fait qu'afficher.
##
## Une destination : id, nom, lieu (data/lieux), position et orientation d'arrivée, moment,
## « repere » ou « region » (sa place sur la carte, `data/monde/carte.json`), « si » (elle paraît
## sur la carte), « ouvre_si » et « raison » (on peut y aller), « quete » (la quête qu'on y fait)
## ou « quetes » (plusieurs : secondes chances, peurs cachées, compagnons, frères).
## Une quête : id, nom, texte, « faite_si », « ratee_si » (une quête qu'on peut rater), « si »,
## « facultative » (elle ne retient pas la fin du chapitre).

const PATH: String = "res://data/monde/destinations.json"
const MAP_PATH: String = "res://data/monde/carte.json"
const REGIONS_PATH: String = "res://data/climat/regions.json"

enum QuestState { HIDDEN, OPEN, DONE, MISSED }

static var _data: Dictionary = {}
static var _map: Dictionary = {}
static var _regions: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


static func map_data() -> Dictionary:
	if _map.is_empty():
		_map = DataFile.load_dict(MAP_PATH)
	return _map


## Texte d'interface [param key], {clés} remplacées.
static func text(key: String, values: Dictionary = {}) -> String:
	return str((data().get("textes", {}) as Dictionary).get(key, key)).format(values)


## Vrai quand la carte sert à voyager (drapeau « ouvre_si » du fichier, chapitre 12).
static func travel_open(flags: Dictionary) -> bool:
	return StoryScene.holds(str(data().get("ouvre_si", "")), flags)


static func _raw() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for d: Variant in data().get("destinations", []):
		if d is Dictionary:
			out.append(d)
	return out


## Destination [param id] telle qu'écrite dans les données ({} si inconnue).
static func raw(id: String) -> Dictionary:
	for d in _raw():
		if str(d.get("id", "")) == id:
			return d
	return {}


## Place d'une destination sur la carte (repère de 1000 × 680, nord en haut).
static func map_position(destination: Dictionary) -> Vector2:
	var map := map_data()
	var key := str(destination.get("repere", ""))
	var spot: Dictionary = (map.get("reperes", {}) as Dictionary).get(key, {})
	if spot.is_empty():
		spot = (map.get("regions", {}) as Dictionary).get(str(destination.get("region", "")), {})
	var at: Array = spot.get("position", [0.0, 0.0])
	return Vector2(float(at[0]), float(at[1]))


## Nom d'une région : le nom court de la carte (« nom »), sinon celui du climat.
static func region_name(region_id: String) -> String:
	var short := str(((map_data().get("regions", {}) as Dictionary).get(region_id, {}) as Dictionary).get("nom", ""))
	if short.is_empty():  # un repère (gué, camp, Kossa…) : son nom, jamais son identifiant brut sur la carte du chapitre
		short = str(((map_data().get("reperes", {}) as Dictionary).get(region_id, {}) as Dictionary).get("nom", ""))
	if not short.is_empty():
		return short
	if _regions.is_empty():
		_regions = DataFile.load_dict(REGIONS_PATH).get("regions", {})
	var regions := _regions
	var nom: Variant = (regions.get(region_id, {}) as Dictionary).get("nom", region_id)
	return str((nom as Dictionary).get("fr", region_id)) if nom is Dictionary else str(nom)


## Région de la carte où se trouve le lieu [param place_id] ("" si aucune).
static func region_of(place_id: String) -> String:
	return str((map_data().get("lieux", {}) as Dictionary).get(place_id, ""))


## Vrai si la destination [param lieu] est le lieu [param here], ou la seule que la région [param here] remplace
## (le camp de l'Aube dans la région du gué). Une région à plusieurs destinations (la capitale) les laisse ouvertes.
static func _is_here(lieu: String, here: String) -> bool:
	if lieu == here:
		return true
	var inside: Dictionary = RegionStory.of(here).get("arrivees", {})
	if not inside.has(lieu):
		return false
	return _raw().filter(func(d: Dictionary) -> bool: return inside.has(str(d.get("lieu", "")))).size() == 1


## Destinations visibles : {id, nom, texte, carte (Vector2), ouverte, raison, quete, faite, ici}.
## [param here] : le lieu où se tient Kamé (sa destination est marquée « ici », sans départ).
static func destinations(flags: Dictionary, here: String = "") -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for d in _raw():
		if not StoryScene.holds(str(d.get("si", "")), flags):
			continue
		var shown := _visible_quests(d, flags)
		var quest := ""
		var settled := not shown.is_empty()
		for q in shown:
			if quest_state(flags, q) == QuestState.OPEN:
				quest = q
				settled = false
				break
		if quest.is_empty() and not shown.is_empty():
			quest = shown[0]
		var is_here := _is_here(str(d.get("lieu", "")), here)
		var open := StoryScene.holds(str(d.get("ouvre_si", "")), flags) and not is_here
		out.append({"id": str(d.id), "nom": str(d.get("nom", d.id)), "texte": str(d.get("texte", "")),
			"carte": map_position(d), "ouverte": open, "ici": is_here,
			"raison": "" if open or is_here else str(d.get("raison", "")), "quete": quest,
			"quetes": shown, "faite": settled})
	return out


## Quêtes d'une destination : « quete » (une) et « quetes » (plusieurs, chapitre 12 lot 4b).
static func quest_ids(destination: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if not str(destination.get("quete", "")).is_empty():
		out.append(str(destination.quete))
	for q: Variant in destination.get("quetes", []):
		out.append(str(q))
	return out


## Quêtes de la destination qui se montrent (cachées exclues) : la borne reste turquoise tant
## que l'une d'elles est à faire.
static func _visible_quests(destination: Dictionary, flags: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for q in quest_ids(destination):
		if quest_state(flags, q) != QuestState.HIDDEN:
			out.append(q)
	return out


static func _raw_quests() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for q: Variant in data().get("quetes", []):
		if q is Dictionary:
			out.append(q)
	return out


static func quest_state(flags: Dictionary, quest_id: String) -> QuestState:
	for q in _raw_quests():
		if str(q.get("id", "")) != quest_id:
			continue
		if q.has("faite_si") and StoryScene.holds(str(q.faite_si), flags):
			return QuestState.DONE
		if q.has("ratee_si") and StoryScene.holds(str(q.ratee_si), flags):
			return QuestState.MISSED
		return QuestState.OPEN if StoryScene.holds(str(q.get("si", "")), flags) else QuestState.HIDDEN
	return QuestState.HIDDEN


## Liste des gens à retrouver : {id, nom, texte, etat (« en cours », « faite », « manquée »)}.
static func quests(flags: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var names := {QuestState.OPEN: "en_cours", QuestState.DONE: "faite", QuestState.MISSED: "manquee"}
	for q in _raw_quests():
		var state := quest_state(flags, str(q.get("id", "")))
		if state == QuestState.HIDDEN:
			continue
		out.append({"id": str(q.id), "nom": str(q.get("nom", q.id)), "texte": str(q.get("texte", "")),
			"etat": text(str(names[state])), "facultative": bool(q.get("facultative", false))})
	return out


## Vrai quand toutes les quêtes de l'histoire sont faites ou manquées : le chapitre peut finir.
## Les quêtes « facultative » n'attendent pas.
static func all_settled(flags: Dictionary) -> bool:
	for q in _raw_quests():
		if bool(q.get("facultative", false)):
			continue
		var state := quest_state(flags, str(q.get("id", "")))
		if state != QuestState.DONE and state != QuestState.MISSED:
			return false
	return true


## Étape de voyage vers [param id] (même forme qu'une étape « lieu » d'une scène) ; {} si inconnue.
static func travel_step(id: String) -> Dictionary:
	var d := raw(id)
	if d.is_empty():
		return {}
	var step := {"lieu": str(d.lieu), "position": d.get("position", [0.0, 0.0]),
		"orientation": float(d.get("orientation", 0.0))}
	if d.has("moment"):
		step["moment"] = str(d.moment)
	step["eclairage"] = str(d.get("eclairage", ""))
	return step


## Erreurs des données (lieux absents, quêtes inconnues, doublons) pour `check_data` et les tests.
static func problems(place_exists: Callable) -> Array[String]:
	var out: Array[String] = []
	var seen := {}
	var quest_ids_known := {}
	for q in _raw_quests():
		quest_ids_known[str(q.get("id", ""))] = true
	for d in _raw():
		var id := str(d.get("id", ""))
		if seen.has(id):
			out.append("destination en double : %s" % id)
		seen[id] = true
		if not place_exists.call(str(d.get("lieu", ""))):
			out.append("%s : lieu inconnu %s" % [id, d.get("lieu", "")])
		if map_position(d) == Vector2.ZERO:
			out.append("%s : ni repère ni région sur la carte" % id)
		for quest in quest_ids(d):
			if not quest_ids_known.has(quest):
				out.append("%s : quête inconnue %s" % [id, quest])
	return out
