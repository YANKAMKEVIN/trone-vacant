class_name GameState
extends RefCounted
## État sauvegardé d'une partie (format v8).
##
## v1 (socle) : le lieu, la position et l'orientation du joueur, le temps de jeu et des drapeaux
## d'histoire. v2 : l'équipe, le sac et les Cauris ([PartyState], clé `party`). v3 : le moment
## de la journée (`moment`). v4 : l'expérience de chaque compagnon (`party.membres.<id>.xp`).
## v5 : la récolte prise depuis le dernier repos (`recolte`) et les rangs de forge des armes
## (`party.membres.<id>.rangs`). v6 : chaque héros a son équipe (`party.chef`) ; celle du héros
## qu'on ne joue pas attend dans `equipes` ([HeroSwitch]). v7 : crans de maîtrise. v8 : ce que
## le joueur sait des ennemis et de la faune (`bestiaire`, [BestiaryLog]).
## Les autres systèmes (Allégeance…) ajouteront leurs champs avec une nouvelle version de
## [SaveMigrations].
## Un champ absent ou mal typé prend sa valeur par défaut : une partie n'est jamais refusée
## pour un champ, seulement pour une enveloppe illisible.

const DEFAULT_PLACE: String = "salle_du_trone"

var place: String = DEFAULT_PLACE
var position: Vector3 = Vector3.ZERO
## Orientation du joueur autour de l'axe vertical, en radians.
var yaw: float = 0.0
var play_time: float = 0.0
## Drapeaux d'histoire : nom → valeur JSON (booléen, nombre ou texte).
var flags: Dictionary = {}
## Équipe, sac et Cauris (v2).
var party: PartyState = PartyState.defaults()
## Moment de la journée posé par l'histoire ou « Attendre » (v3) ; "" = le moment du lieu.
## Les drapeaux du climat (états levés, accès) vivent dans [member flags].
var moment: String = ""
## Points de récolte pris depuis le dernier repos au foyer (v5) : lieu → [id de point].
var harvested: Dictionary = {}
## Équipes des héros qu'on ne joue pas en ce moment (v6) : héros → [method PartyState.to_dict].
var parties: Dictionary = {}
## Ennemis vus, vaincus, faiblesses connues et faune aperçue (v8).
var bestiary: BestiaryLog = BestiaryLog.new()


func to_dict() -> Dictionary:
	return {
		"place": place,
		"position": [position.x, position.y, position.z],
		"yaw": yaw,
		"play_time": play_time,
		"flags": flags.duplicate(true),
		"party": party.to_dict(),
		"moment": moment,
		"recolte": harvested.duplicate(true),
		"equipes": parties.duplicate(true),
		"bestiaire": bestiary.to_dict(),
	}


static func from_dict(data: Dictionary) -> GameState:
	var state := GameState.new()
	var raw_place: Variant = data.get("place")
	if raw_place is String and not (raw_place as String).is_empty():
		state.place = raw_place
	state.position = _vector3(data.get("position"))
	state.yaw = _number(data.get("yaw"), 0.0)
	state.play_time = maxf(0.0, _number(data.get("play_time"), 0.0))
	var raw_flags: Variant = data.get("flags")
	if raw_flags is Dictionary:
		state.flags = (raw_flags as Dictionary).duplicate(true)
	state.party = PartyState.from_dict(data.get("party"))
	var raw_moment: Variant = data.get("moment")
	if raw_moment is String:
		state.moment = (raw_moment as String).strip_edges()
	state.harvested = _harvest(data.get("recolte"))
	var raw_parties: Variant = data.get("equipes")
	if raw_parties is Dictionary:
		for id: Variant in raw_parties:
			if id is String and not (id as String).is_empty() and id != state.party.chief \
					and raw_parties[id] is Dictionary:
				state.parties[id] = PartyState.from_dict(raw_parties[id]).to_dict()
	state.bestiary = BestiaryLog.from_dict(data.get("bestiaire"))
	return state


## Récolte lue : seuls les lieux et les points nommés par un texte non vide restent.
static func _harvest(value: Variant) -> Dictionary:
	var out := {}
	if not value is Dictionary:
		return out
	for place_id: Variant in value:
		if not place_id is String or (place_id as String).is_empty() or not value[place_id] is Array:
			continue
		var ids: Array[String] = []
		for id: Variant in value[place_id]:
			if id is String and not (id as String).is_empty() and not ids.has(id):
				ids.append(id)
		if not ids.is_empty():
			out[place_id] = ids
	return out


static func _number(value: Variant, fallback: float) -> float:
	if (value is float or value is int) and is_finite(float(value)):
		return float(value)
	return fallback


static func _vector3(value: Variant) -> Vector3:
	if not value is Array or (value as Array).size() != 3:
		return Vector3.ZERO
	var array: Array = value
	var result := Vector3.ZERO
	for i in 3:
		if not (array[i] is float or array[i] is int) or not is_finite(float(array[i])):
			return Vector3.ZERO
		result[i] = float(array[i])
	return result
