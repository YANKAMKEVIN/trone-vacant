class_name BattleStaging
extends RefCounted
## Mise en scène des techniques (`data/battle/mises_en_scene.json`) : pour chaque action, le
## geste du combattant, le plan de caméra, les effets, les sons et la vibration. Logique pure :
## la présentation ([BattleDirector]) joue le plan rendu ici, sans rien décider.
##
## Une technique prend sa ligne de `techniques` si elle en a une, sinon la famille de la
## première règle qui lui va (voie, élément, arme, mots de son identifiant, cible). Les attaques
## liées ont une cinématique écrite : une suite de temps (instant, qui, geste, effets, caméra).

const PATH: String = "res://data/battle/mises_en_scene.json"
## Effets posés sur un combattant ou un point du terrain ([BattleFx]).
const EFFECTS: Array[String] = ["choc_masse", "fracture_masse", "tambour_masse", "contact_lance", "eclat", "eclat_lourd", "etincelles", "motes", "flammes",
	"flammes_main", "eclaboussure", "poussiere", "aura", "brume", "trainee", "estoc", "griffes",
	"tourbillon", "onde", "onde_large", "colonne", "dome", "runes", "revelation", "anneaux",
	"eclair_ciel", "chaine", "arc_electrique"]
## Effets qui voyagent du lanceur à la cible.
const PATHS: Array[String] = ["fleche", "boule_de_feu", "goutte", "regard", "esprit", "fauve",
	"pierre", "harpon", "trait_ancestral", "arc_ancestral", "front_royal"]
## Gestes du corps ([BattleDirector]).
const GESTURES: Array[String] = ["melee", "estoc", "bond", "tir", "incantation", "soi", "cri",
	"fantome", "charge_longue"]
## Qui joue un temps de cinématique.
const WHO: Array[String] = ["acteur", "partenaire", "cibles", "centre", "equipe"]

static var _shared: BattleStaging

var data: Dictionary = {}


static func shared() -> BattleStaging:
	if _shared == null:
		_shared = BattleStaging.new(DataFile.load_dict(PATH))
	return _shared


func _init(data_: Dictionary = {}) -> void:
	data = data_


## Plan de la technique [param id] ([param tech] : sa fiche, telle que jouée). [param weapon] :
## l'arme du combattant, pour un « Frapper » qui n'en nomme pas ; [param imprint] : son
## imprégnation (le feu, le vent… de Kamé teintent ses coups). Toujours complet : chaque clé de
## `base` y est.
## Point 30 : une action sur plusieurs cibles quitte un plan serré pour le plan de groupe
## (`mises_en_scene.json` → « groupe », [D]) ; les autres plans restent les siens.
func group_camera(camera: String, targets: int) -> String:
	var rule: Dictionary = data.get("groupe", {})
	if targets < int(rule.get("cibles_min", 2)) or not camera in (rule.get("plans_serres", []) as Array):
		return camera
	return String(rule.get("camera", camera))


func plan_for(id: String, tech: Dictionary, weapon: String = "", imprint: String = "") -> Dictionary:
	var own: Dictionary = (data.get("techniques", {}) as Dictionary).get(id, {})
	var family := String(own.get("famille", family_of(id, tech, weapon)))
	var plan: Dictionary = (data.get("base", {}) as Dictionary).duplicate(true)
	plan.merge((data.get("familles", {}) as Dictionary).get(family, {}).duplicate(true), true)
	plan.merge(own.duplicate(true), true)
	plan.merge((tech.get("presentation", {}) as Dictionary).duplicate(true), true)
	plan["famille"] = family
	plan["technique"] = id
	plan["geste"] = BattleMotions.gesture(id, weapon, String(plan.geste))
	var motion := BattleMotions.recipe(BattleMotions.usage(id, weapon, String(plan.geste)))
	for field in ["trajet", "son_lancer"]:
		if motion.has(field):
			plan[field] = motion[field]
	if not own.has("coups") and int(tech.get("coups", 1)) > 1:
		plan["coups"] = int(tech.get("coups", 1))
	var tint: Dictionary = (data.get("impregnations", {}) as Dictionary).get(imprint, {})
	if not tint.is_empty() and String(tech.get("categorie", "")) == "frapper":
		plan["impact"] = (plan["impact"] as Array) + (tint.get("ajout", []) as Array)
		plan["couleur"] = tint.get("couleur", plan["couleur"])
		if String(tint.get("son", "")) != "":
			plan["son_impact"] = tint["son"]
	var scene: Dictionary = linked(id)
	if scene.is_empty() and String(tech.get("categorie", "")) == "liee":
		scene = linked("modele")
	if not scene.is_empty():
		plan["famille"] = "liee"
		plan["couleur"] = scene.get("couleur", plan["couleur"])
		plan["temps"] = scene.get("temps", [])
	return plan


## Famille donnée par les règles (la dernière, sans condition, attrape tout le reste).
func family_of(id: String, tech: Dictionary, weapon: String = "") -> String:
	var fields := tech.duplicate()
	if not fields.has("arme") and weapon != "" and String(tech.get("categorie", "")) == "frapper":
		fields["arme"] = weapon
	for rule: Dictionary in data.get("regles", []):
		if matches(rule.get("si", {}), id, fields):
			return String(rule.get("famille", "coup"))
	return "coup"


## Une condition de règle : chaque clé doit aller (valeur seule ou liste de valeurs permises ;
## `mot` : un des mots dans l'identifiant).
static func matches(cond: Dictionary, id: String, tech: Dictionary) -> bool:
	for key: String in cond:
		var want: Variant = cond[key]
		var allowed: Array = want if want is Array else [want]
		if key == "mot":
			if not allowed.any(func(w: String) -> bool: return w in id):
				return false
		elif not tech.has(key) or not String(tech[key]) in allowed.map(func(w: Variant) -> String: return String(w)):
			return false
	return true


## Cinématique de l'attaque liée [param id] ({couleur, temps}), ou {} ; une liée sans la
## sienne joue « modele » (une liée ajoutée par un autre lot reste jouable).
func linked(id: String) -> Dictionary:
	var scenes: Dictionary = data.get("liees", {})
	return scenes.get(id, {}) if id != "_doc" and id != "cinematique_max" else {}


## Durée d'une cinématique de liée : l'instant du dernier temps.
static func scene_length(scene: Dictionary) -> float:
	var last := 0.0
	for beat: Dictionary in scene.get("temps", []):
		last = maxf(last, float(beat.get("a", 0.0)))
	return last


## Plan de caméra [param shot] ({part, recul, hauteur, cote}) ; {} pour le plan large.
func camera_shot(shot: String) -> Dictionary:
	return (data.get("cameras", {}) as Dictionary).get(shot, {})


func camera_time(key: String) -> float:
	return float((data.get("cameras", {}) as Dictionary).get(key, 0.3))


## Charge des effets au niveau de graphismes [param tier] ({particules, lumieres, detail}).
func load_for(tier: String) -> Dictionary:
	var tiers: Dictionary = data.get("niveaux", {})
	return tiers.get(tier, tiers.get("moyen", {"particules": 0.65, "lumieres": true, "detail": false}))


## Toutes les erreurs de références du fichier (effet, geste, caméra, son ou vibration
## inconnus ; cinématique trop longue) : vide si tout va. [param sounds] : sons connus de
## `audio.json` ; [param vibrations] : vibrations des jetons.
func problems(techniques: Dictionary, sounds: Array, vibrations: Array) -> Array[String]:
	var out: Array[String] = []
	var plans: Dictionary = {}
	for family: String in data.get("familles", {}):
		plans["famille " + family] = plan_from_family(family)
	for id: String in data.get("techniques", {}):
		if not techniques.has(id):
			out.append("technique inconnue : %s" % id)
	for id: String in data.get("liees", {}):
		if not id in ["_doc", "cinematique_max", "modele"] and not techniques.has(id):
			out.append("liée inconnue : %s" % id)
	for id: String in techniques:
		if id.begins_with("_"):
			continue
		var tech: Dictionary = techniques[id]
		plans[id] = plan_for(id, tech)
	for key: String in plans:
		_check_plan(key, plans[key], sounds, vibrations, out)
	var longest := float((data.get("liees", {}) as Dictionary).get("cinematique_max", 2.0))
	for id: String in data.get("liees", {}):
		var scene := linked(id)
		if scene.is_empty():
			continue
		if scene_length(scene) > longest:
			out.append("%s : cinématique de %.2f s (> %.1f)" % [id, scene_length(scene), longest])
		if not (scene.get("temps", []) as Array).any(func(b: Dictionary) -> bool: return b.get("impact", false)):
			out.append("%s : aucun temps « impact »" % id)
	return out


func plan_from_family(family: String) -> Dictionary:
	var plan: Dictionary = (data.get("base", {}) as Dictionary).duplicate(true)
	plan.merge((data.get("familles", {}) as Dictionary).get(family, {}), true)
	return plan


func _check_plan(key: String, plan: Dictionary, sounds: Array, vibrations: Array,
		out: Array[String]) -> void:
	if not String(plan.get("geste", "")) in GESTURES:
		out.append("%s : geste « %s » inconnu" % [key, plan.get("geste")])
	for fx: String in (plan.get("lancer", []) as Array) + (plan.get("impact", []) as Array) + (plan.get("zone", []) as Array):
		if not fx in EFFECTS:
			out.append("%s : effet « %s » inconnu" % [key, fx])
	if String(plan.get("trajet", "")) != "" and not String(plan["trajet"]) in PATHS:
		out.append("%s : trajet « %s » inconnu" % [key, plan["trajet"]])
	if String(plan.get("camera", "large")) != "large" and camera_shot(String(plan["camera"])).is_empty():
		out.append("%s : caméra « %s » inconnue" % [key, plan["camera"]])
	for s: String in [String(plan.get("son_lancer", "")), String(plan.get("son_impact", ""))]:
		if s != "" and not s in sounds:
			out.append("%s : son « %s » inconnu" % [key, s])
	var vib := String(plan.get("vibration", ""))
	if vib != "" and not vib in vibrations:
		out.append("%s : vibration « %s » inconnue" % [key, vib])
	for beat: Dictionary in plan.get("temps", []):
		if not String(beat.get("qui", "")) in WHO:
			out.append("%s : temps pour « %s » inconnu" % [key, beat.get("qui")])
		if beat.has("geste") and not String(beat["geste"]) in GESTURES:
			out.append("%s : geste « %s » inconnu" % [key, beat["geste"]])
		for fx: String in beat.get("fx", []):
			if not fx in EFFECTS:
				out.append("%s : effet « %s » inconnu" % [key, fx])
		if beat.has("trajet") and not String(beat["trajet"]) in PATHS:
			out.append("%s : trajet « %s » inconnu" % [key, beat["trajet"]])
		if beat.has("camera") and String(beat["camera"]) != "large" and camera_shot(String(beat["camera"])).is_empty():
			out.append("%s : caméra « %s » inconnue" % [key, beat["camera"]])
		if beat.has("son") and not String(beat["son"]) in sounds:
			out.append("%s : son « %s » inconnu" % [key, beat["son"]])
		if beat.has("vibration") and not String(beat["vibration"]) in vibrations:
			out.append("%s : vibration « %s » inconnue" % [key, beat["vibration"]])
