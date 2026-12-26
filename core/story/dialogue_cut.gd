class_name DialogueCut
extends RefCounted
## Le découpage d'une scène de dialogue (logique pure, `data/recit/mise_en_scene.json`) : pour
## chaque réplique, le plan à filmer et la façon d'y aller.
##
## Plans : « large » (les deux personnages, de profil), « epaule » (par-dessus l'épaule de celui
## qui écoute, vers celui qui parle : le champ-contrechamp), « rapproche » (celui qui parle,
## seul, de trois quarts), « gros_plan » (son visage). Règles [D] :
## - première réplique : plan large (on situe la scène) ; seul en scène : plan rapproché ;
## - le locuteur change : plan par-dessus l'épaule, coupé (champ-contrechamp) ;
## - le même locuteur continue : on se rapproche de lui, en glissant ;
## - humeur forte (colère, tristesse, peur, surprise, solennel) : gros plan ;
## - après [code]max_serres[/code] plans serrés de suite, un plan large pour respirer ;
## - une réplique ou un choix peut imposer son plan (« plan » de l'étape) ; « plongee » filme de
##   haut qui est à terre.
## Choix : contrechamp sur le héros qui décide (par-dessus l'épaule de son interlocuteur).

const PATH: String = "res://data/recit/mise_en_scene.json"
const KINDS: Array[String] = ["large", "epaule", "rapproche", "gros_plan", "plongee"]
const TIGHT: Array[String] = ["rapproche", "gros_plan", "plongee"]
## Plan d'insert : gros plan sur un objet du lieu (réplique avec « objet »), voix hors champ.
const INSERT: String = "insert"
const NEUTRAL: String = "neutre"

static var _shared: Dictionary = {}

var data: Dictionary
var previous_speaker: String = ""
var previous_kind: String = ""
var tight_streak: int = 0
var lines: int = 0


func _init(settings: Dictionary = {}) -> void:
	data = settings if not settings.is_empty() else shared()


## Réglages de `mise_en_scene.json`, lus une fois.
static func shared() -> Dictionary:
	if _shared.is_empty():
		_shared = DataFile.load_dict(PATH)
	return _shared


## Humeur de la réplique [param step] : son « humeur » si elle est connue, sinon devinée d'après
## sa ponctuation finale (`inference`), sinon neutre.
static func mood_of(step: Dictionary, settings: Dictionary = shared()) -> String:
	var moods: Dictionary = settings.get("humeurs", {})
	var given := str(step.get("humeur", ""))
	if moods.has(given):
		return given
	var text := str(step.get("texte", "")).strip_edges()
	var guesses: Dictionary = settings.get("inference", {})
	var best := ""
	for ending: String in guesses:
		if text.ends_with(ending) and ending.length() > best.length():
			best = ending
	return str(guesses[best]) if best != "" and moods.has(str(guesses[best])) else NEUTRAL


## Posture de l'humeur [param mood] (vide si inconnue).
static func posture_of(mood: String, settings: Dictionary = shared()) -> Dictionary:
	var found: Variant = (settings.get("humeurs", {}) as Dictionary).get(mood, {})
	return found if found is Dictionary else {}


## Posture de l'humeur [param mood] pour le plan [param kind] : si ce plan borne l'inclinaison
## (`penche_max_deg`), le buste, le cou et la tête se partagent ce total et le hochement s'y tient,
## pour que le menton reste au-dessus du panneau.
static func posture_for(mood: String, kind: String, settings: Dictionary = shared()) -> Dictionary:
	var posture := posture_of(mood, settings)
	var spec: Dictionary = (settings.get("plans", {}) as Dictionary).get(kind, {})
	if not spec.has("penche_max_deg"):
		return posture
	var cap := float(spec.penche_max_deg)
	var total := 0.0
	for part in ["buste", "cou", "tete"]:
		total += maxf(float((posture.get(part, {}) as Dictionary).get("penche", 0.0)), 0.0)
	var bounded := posture.duplicate(true)
	bounded["accent"] = minf(float(bounded.get("accent", 0.0)), cap)
	if total > cap:
		for part in ["buste", "cou", "tete"]:
			var angles: Dictionary = bounded.get(part, {})
			if float(angles.get("penche", 0.0)) > 0.0:
				angles["penche"] = float(angles.penche) * cap / total
	return bounded


## Vrai si le nom du lieu doit s'effacer avant la première réplique de [param scene_id]
## (section `titre_lieu` : préfixes d'identifiants).
static func clears_title(scene_id: String, settings: Dictionary = shared()) -> bool:
	for prefix: String in (settings.get("titre_lieu", {}) as Dictionary).get("scenes", []):
		if scene_id.begins_with(prefix):
			return true
	return false


## Vrai si [param mood] est filmée en gros plan.
func is_strong(mood: String) -> bool:
	return mood in ((data.get("regles", {}) as Dictionary).get("fortes", []) as Array)


## Plan de la réplique suivante : {"plan", "coupe" (vrai : coupe sèche), "duree" (glissé, s),
## "garde" (vrai : rien ne bouge)}. [param partner] : un interlocuteur est visible.
func next_line(speaker: String, mood: String, partner: bool, forced: String = "") -> Dictionary:
	var kind := _pick(speaker, mood, partner, forced)
	var move := _move(speaker, kind)
	tight_streak = tight_streak + 1 if kind in TIGHT else 0
	previous_speaker = speaker
	previous_kind = kind
	lines += 1
	move["plan"] = kind
	return move


## Plan d'un choix : contrechamp sur le héros [param hero], par-dessus l'épaule de l'autre.
func choice(hero: String, partner: bool, forced: String = "") -> Dictionary:
	if forced.is_empty():
		forced = "epaule" if partner else "rapproche"
	return next_line(hero, NEUTRAL, partner, forced)


func _pick(speaker: String, mood: String, partner: bool, forced: String) -> String:
	if forced == INSERT:
		return INSERT
	if forced in KINDS:
		if forced in ["large", "epaule"] and not partner:
			return "rapproche"
		return forced
	if not partner:
		return "gros_plan" if is_strong(mood) else "rapproche"
	if lines == 0:
		return "large"
	var max_tight := int((data.get("regles", {}) as Dictionary).get("max_serres", 4))
	if tight_streak >= max_tight:
		return "large"
	if is_strong(mood):
		return "gros_plan"
	if speaker == previous_speaker:
		if previous_kind == "gros_plan" or (previous_kind == "rapproche" and tight_streak >= 2):
			return "gros_plan"
		return "rapproche"
	return "epaule"


func _move(speaker: String, kind: String) -> Dictionary:
	var times: Dictionary = data.get("transitions", {})
	if lines == 0:
		return {"coupe": false, "duree": float(times.get("entree", 0.7)), "garde": false}
	if speaker == previous_speaker and kind == previous_kind:
		return {"coupe": false, "duree": 0.0, "garde": true}
	if kind == INSERT or previous_kind == INSERT:
		return {"coupe": true, "duree": 0.0, "garde": false}
	if speaker != previous_speaker:
		return {"coupe": true, "duree": 0.0, "garde": false}
	var key := "large" if kind == "large" else "rapprochement"
	return {"coupe": false, "duree": float(times.get(key, 0.8)), "garde": false}
