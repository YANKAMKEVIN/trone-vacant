class_name QualityTiers
extends RefCounted
## Niveaux de graphismes (`data/graphics/tiers.json`) et choix du niveau d'un appareil
## (`data/graphics/devices.json`). Logique pure : l'application au rendu est faite par
## l'autoload `Graphics` (game/autoload/graphics.gd).

const TIERS_PATH: String = "res://data/graphics/tiers.json"
const DEVICES_PATH: String = "res://data/graphics/devices.json"
## Clés obligatoires de chaque niveau (vérifiées par les tests et tools/check_data.py).
const KEYS: Array[String] = ["label", "render_scale", "msaa", "fxaa", "shadow_size",
	"soft_shadows", "positional_shadows", "glow", "fog", "lod_threshold", "max_fps", "modeles"]

var tiers: Dictionary = {}
var order: Array = []
var rules: Array = []
var android_default: String = "moyen"
var desktop_default: String = "haut"


static func load_default() -> QualityTiers:
	return QualityTiers.from_data(DataFile.load_dict(TIERS_PATH), DataFile.load_dict(DEVICES_PATH))


static func from_data(tier_data: Dictionary, device_data: Dictionary) -> QualityTiers:
	var result := QualityTiers.new()
	result.tiers = tier_data.get("tiers", {})
	result.order = tier_data.get("order", [])
	result.rules = device_data.get("rules", [])
	result.android_default = device_data.get("android_default", "moyen")
	result.desktop_default = device_data.get("desktop_default", "haut")
	return result


## Écarts d'un autre jeu du dépôt (2D) : [param changes] = niveau → réglages remplacés.
func change(changes: Dictionary) -> void:
	for id: String in changes:
		if tiers.has(id):
			tiers[id] = (tiers[id] as Dictionary).merged(changes[id], true)


func has_tier(id: String) -> bool:
	return tiers.has(id)


## Réglages du niveau [param id] ({} s'il n'existe pas).
func settings(id: String) -> Dictionary:
	return tiers.get(id, {})


## Niveau d'un appareil : [param override] s'il est valide (choix du joueur ou `--graphismes`),
## sinon la première règle dont le préfixe correspond au modèle, sinon le défaut de la
## plateforme.
func pick(model: String, is_android: bool, override: String = "") -> String:
	if has_tier(override):
		return override
	if is_android:
		var upper := model.to_upper()
		for rule in rules:
			if upper.begins_with(str(rule.get("prefix", "")).to_upper()) and has_tier(rule.get("tier", "")):
				return rule.tier
		return android_default
	return desktop_default


## Réglages essayés par-dessus un niveau (option `--reglages=cle:valeur,…`, mesures sur
## téléphone) : seules les clés connues du niveau sont gardées, avec le type de la valeur du
## niveau (booléen ou nombre). Les morceaux refusés vont dans [param rejected].
func parse_overrides(id: String, text: String, rejected: Array[String] = []) -> Dictionary:
	var base := settings(id)
	var result := {}
	for part in text.split(",", false):
		var key := part.get_slice(":", 0).strip_edges()
		var raw := part.substr(key.length() + 1).strip_edges() if part.contains(":") else ""
		if not base.has(key) or key == "label" or raw.is_empty():
			rejected.append(part)
			continue
		var current: Variant = base[key]
		if current is bool:
			if not ["true", "false", "1", "0", "oui", "non"].has(raw):
				rejected.append(part)
				continue
			result[key] = ["true", "1", "oui"].has(raw)
		elif raw.is_valid_float():
			result[key] = raw.to_float()
		else:
			rejected.append(part)
	return result


## Version des modèles de personnages au niveau [param id] ([ModelVariants]) : « haut » ou « leger ».
func model_detail(id: String) -> String:
	return str(settings(id).get("modeles", ModelVariants.LIGHT))


## Niveau juste en dessous (pour une baisse automatique si le budget n'est pas tenu), ou
## [param id] s'il est déjà le plus bas.
func lower(id: String) -> String:
	var index := order.find(id)
	return order[index - 1] if index > 0 else id


## Liste des problèmes des données (vide si tout va bien).
func validate() -> Array[String]:
	var problems: Array[String] = []
	if order.is_empty():
		problems.append("order vide")
	for id in order:
		if not tiers.has(id):
			problems.append("niveau %s absent de tiers" % id)
	for id in tiers:
		for key in KEYS:
			if not (tiers[id] as Dictionary).has(key):
				problems.append("%s : clé %s absente" % [id, key])
		var scale: float = tiers[id].get("render_scale", 0.0)
		if scale < 0.5 or scale > 1.0:
			problems.append("%s : render_scale hors de [0.5, 1]" % id)
		if not [0, 2, 4].has(int(tiers[id].get("msaa", -1))):
			problems.append("%s : msaa doit valoir 0, 2 ou 4" % id)
		if not ModelVariants.DETAILS.has(str(tiers[id].get("modeles", ""))):
			problems.append("%s : modeles doit valoir %s" % [id, " ou ".join(ModelVariants.DETAILS)])
	for rule in rules:
		if not tiers.has(rule.get("tier", "")):
			problems.append("règle %s : niveau inconnu" % rule.get("prefix", "?"))
	for fallback in [android_default, desktop_default]:
		if not tiers.has(fallback):
			problems.append("défaut %s inconnu" % fallback)
	return problems
