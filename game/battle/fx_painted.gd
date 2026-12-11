class_name FxPainted
extends RefCounted
## Effets peints du combat (lot A4) : textures de `data/battle/effets_peints.json`, peintes en
## blanc sur fond transparent pour que la couleur de chaque famille les teinte (couleur des
## sommets et du matériau). Une gerbe ou une forme sans texture garde son dessin calculé : le jeu
## reste juste si une image manque. Une texture = un matériau, préparé au début du combat.

const PATH := "res://data/battle/effets_peints.json"

static var _data: Dictionary = {}
static var _loaded: bool = false
static var _particle_mats: Dictionary = {}
static var _shape_mats: Dictionary = {}


static func data() -> Dictionary:
	if not _loaded:
		_loaded = true
		var f := FileAccess.open(PATH, FileAccess.READ)
		if f != null:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			if parsed is Dictionary:
				_data = parsed
	return _data


## Texture peinte de la gerbe [param kind] (« particules ») ou de la forme [param form]
## (« formes ») ; null si aucune.
static func texture(section: String, key: String) -> Texture2D:
	var entry: Variant = (data().get(section, {}) as Dictionary).get(key)
	if not entry is Dictionary:
		return null
	var path := String((entry as Dictionary).get("texture", ""))
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D


## Les particules de [param kind] tournent-elles au hasard (une flamme reste droite) ?
static func spins(kind: String) -> bool:
	var entry: Variant = (data().get("particules", {}) as Dictionary).get(kind)
	return entry is Dictionary and bool((entry as Dictionary).get("tourne", true))


## Taille des particules peintes de [param kind] par rapport au dessin calculé (une image
## peinte couvre moins de son carré qu'une tache ronde).
static func scale(kind: String) -> float:
	var entry: Variant = (data().get("particules", {}) as Dictionary).get(kind)
	return float((entry as Dictionary).get("echelle", 1.0)) if entry is Dictionary else 1.0


## Matériau des particules [param kind] : peint s'il a sa texture, sinon null.
static func particle_material(kind: String) -> StandardMaterial3D:
	if not _particle_mats.has(kind):
		var tex := texture("particules", kind)
		var mat: StandardMaterial3D = null
		if tex != null:
			mat = FxParticles.additive(true)
			mat.albedo_texture = tex
		_particle_mats[kind] = mat
	return _particle_mats[kind]


## Matériau de base (à dupliquer) de la forme [param form] : peint s'il a sa texture.
static func shape_material(form: String) -> StandardMaterial3D:
	if form.is_empty():
		return null
	if not _shape_mats.has(form):
		var tex := texture("formes", form)
		var mat: StandardMaterial3D = null
		if tex != null:
			mat = FxParticles.additive(false)
			mat.albedo_texture = tex
		_shape_mats[form] = mat
	return _shape_mats[form]


## Toutes les gerbes et formes peintes dont l'image existe (préchauffage, tests).
static func painted() -> Dictionary:
	var out := {"particules": [], "formes": []}
	for section: String in out:
		for key: String in (data().get(section, {}) as Dictionary):
			if texture(section, key) != null:
				(out[section] as Array).append(key)
	return out


## Oublie les matériaux (tests : nouvelles données).
static func reset() -> void:
	_loaded = false
	_data = {}
	_particle_mats.clear()
	_shape_mats.clear()
