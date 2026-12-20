class_name PlayerSettings
extends RefCounted
## Réglages du joueur (`data/ui/reglages.json`) : volumes, vitesse et taille du texte, niveau
## graphique, vibrations, confort. Logique pure : chaque valeur lue est vérifiée (type, bornes,
## option connue) et une valeur fausse reprend son défaut, sans jamais refuser le fichier.
## Le niveau graphique garde sa clé `graphics_tier` du socle (fichier `user://reglages.json`).

const DATA_PATH: String = "res://data/ui/reglages.json"
const GRAPHICS_KEY: String = "graphics_tier"

static var _data: Dictionary = {}

## Volumes : id → 0..1.
var volumes: Dictionary = {}
var text_speed: String = ""
var text_size: String = ""
## Esquive et parade en combat (`defense` : normale, large, tres_large, auto ; [BattleDefense]).
var defense: String = ""
## Difficulté du combat (`difficulte` : histoire, normale ; [BattleDifficulty]).
var difficulty: String = ""
## Vision des couleurs (`daltonisme` : aucun, rouge_vert, bleu_jaune ; palettes de [UiTokens]).
var colorblind: String = ""
## Interrupteurs : id → booléen (vibrations, mouvements_reduits, gaucher…).
var switches: Dictionary = {}
## Niveau graphique choisi par le joueur ; vide = celui du téléphone.
var graphics_tier: String = ""
## Langue choisie ([I18n]) ; vide = pas encore choisie (premier lancement : celle du téléphone).
var language: String = ""


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(DATA_PATH)
	return _data


static func defaults() -> PlayerSettings:
	var s := PlayerSettings.new()
	for v: Dictionary in data().get("volumes", []):
		s.volumes[v.id] = clampf(float(v.get("defaut", 1.0)), 0.0, 1.0)
	s.text_speed = data().get("vitesse_texte", {}).get("defaut", "")
	s.text_size = data().get("taille_texte", {}).get("defaut", "")
	s.defense = data().get("defense", {}).get("defaut", "")
	s.difficulty = data().get("difficulte", {}).get("defaut", "")
	s.colorblind = data().get("daltonisme", {}).get("defaut", "")
	for sw: Dictionary in data().get("interrupteurs", []):
		s.switches[sw.id] = bool(sw.get("defaut", false))
	return s


## Réglages lus depuis [param raw] (fichier du joueur) ; chaque champ faux garde son défaut.
static func from_dict(raw: Dictionary) -> PlayerSettings:
	var s := defaults()
	var raw_volumes: Variant = raw.get("volumes")
	if raw_volumes is Dictionary:
		for id: String in s.volumes:
			var value: Variant = (raw_volumes as Dictionary).get(id)
			if (value is float or value is int) and is_finite(float(value)):
				s.volumes[id] = clampf(float(value), 0.0, 1.0)
	if raw.get("vitesse_texte") is String and has_option("vitesse_texte", raw.vitesse_texte):
		s.text_speed = raw.vitesse_texte
	if raw.get("taille_texte") is String and has_option("taille_texte", raw.taille_texte):
		s.text_size = raw.taille_texte
	if raw.get("defense") is String and has_option("defense", raw.defense):
		s.defense = raw.defense
	if raw.get("difficulte") is String and has_option("difficulte", raw.difficulte):
		s.difficulty = raw.difficulte
	if raw.get("daltonisme") is String and has_option("daltonisme", raw.daltonisme):
		s.colorblind = raw.daltonisme
	var raw_switches: Variant = raw.get("interrupteurs")
	if raw_switches is Dictionary:
		for id: String in s.switches:
			if (raw_switches as Dictionary).get(id) is bool:
				s.switches[id] = raw_switches[id]
	if raw.get(GRAPHICS_KEY) is String:
		s.graphics_tier = raw[GRAPHICS_KEY]
	if raw.get("langue") is String and I18n.languages().has(raw.langue):
		s.language = raw.langue
	return s


func to_dict() -> Dictionary:
	return {
		"volumes": volumes.duplicate(),
		"vitesse_texte": text_speed,
		"taille_texte": text_size,
		"defense": defense,
		"difficulte": difficulty,
		"daltonisme": colorblind,
		"interrupteurs": switches.duplicate(),
		GRAPHICS_KEY: graphics_tier,
		"langue": language,
	}


static func has_option(group: String, id: String) -> bool:
	return not option(group, id).is_empty()


## Option [param id] du groupe [param group] (`vitesse_texte`, `taille_texte`, `defense`,
## `difficulte`), ou {}.
static func option(group: String, id: String) -> Dictionary:
	for o: Dictionary in data().get(group, {}).get("options", []):
		if o.get("id") == id:
			return o
	return {}


static func option_ids(group: String) -> Array[String]:
	var ids: Array[String] = []
	for o: Dictionary in data().get(group, {}).get("options", []):
		ids.append(o.id)
	return ids


## Change un volume (borné) ; faux si l'id est inconnu.
func set_volume(id: String, value: float) -> bool:
	if not volumes.has(id) or not is_finite(value):
		return false
	volumes[id] = clampf(value, 0.0, 1.0)
	return true


func set_choice(group: String, id: String) -> bool:
	if not has_option(group, id):
		return false
	match group:
		"vitesse_texte":
			text_speed = id
		"taille_texte":
			text_size = id
		"defense":
			defense = id
		"difficulte":
			difficulty = id
		"daltonisme":
			colorblind = id
		_:
			return false
	return true


func set_switch(id: String, on: bool) -> bool:
	if not switches.has(id):
		return false
	switches[id] = on
	return true


func switch(id: String) -> bool:
	return bool(switches.get(id, false))


## Caractères par seconde du dialogue (0 = instantané).
func characters_per_second() -> float:
	return float(option("vitesse_texte", text_speed).get("caracteres_s", 45))


func text_scale() -> float:
	return float(option("taille_texte", text_size).get("echelle", 1.0))


## Palettes de couleurs à poser sur [UiTokens] : le mode daltonien, puis le contraste renforcé.
func palettes() -> Array[String]:
	var ids: Array[String] = []
	if colorblind != "" and colorblind != "aucun":
		ids.append(colorblind)
	if switch("contraste_fort"):
		ids.append("contraste_fort")
	return ids


## Volume en décibels pour un bus (0 → silence).
static func linear_to_db_safe(value: float) -> float:
	return -80.0 if value <= 0.001 else linear_to_db(value)
