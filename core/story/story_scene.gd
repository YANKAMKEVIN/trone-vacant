class_name StoryScene
extends RefCounted
## Une scène de récit en données (`data/recit/scenes/<id>.json`) : une suite d'étapes que
## [StoryRunner] déroule. Logique pure, sans écran.
##
## Étapes (une clé principale par étape) :
##   {"dit": "<personnage>", "texte": "…", "voix": "<fichier>"}  réplique (voix facultative)
##    facultatifs : "humeur" (posture et cadrage), "plan" (large, epaule, rapproche, gros_plan) :
##    data/recit/mise_en_scene.json, [DialogueCut]
##   {"choix": [{"texte": "…", "engage": "…", "pose": {…}, "aller": "<étiquette>"}],
##    "serment": false}                                          2 ou 3 choix
##   {"pose": {"<drapeau>": <valeur>}}                            drapeaux d'histoire
##   {"ajoute": {"<drapeau>": <nombre>}}                          ajoute au drapeau (0 s'il
##                                                  manque) : l'Allégeance en silence
##   {"aller": "<étiquette>", "si": "<condition>"}                saut (condition facultative)
##   {"etiquette": "<nom>"}                                       cible d'un saut
##   {"objectif": "…"}                                            nouvel objectif (bannière large)
##   {"notification": "…", "ton": "info|progres|perte"}           bannière fine
##   {"attendre": <secondes>}                                     pause
##   {"cinematique": true|false}                                  bandes de cinéma
##   {"evenement": "<nom>", …}                                    crochet pour la mise en scène
##   {"lieu": "<lieu>", "eclairage": "nuit", "moment": "soir", "position": [x, z],
##    "orientation": <rad>}                                      fin de la scène et voyage
##                                                  (moment facultatif : celui de la journée)
##   {"fin": true}                                                fin de la scène
## Condition : "<drapeau>" (vrai si posé et non faux), "!<drapeau>", "<drapeau>=<valeur>", ou
## "<drapeau> >= <nombre>" (un compteur : l'Allégeance en silence) ;
## plusieurs conditions jointes par « & » doivent toutes tenir ; « | » sépare des alternatives
## (il suffit d'une ; « & » lie plus fort).

const KINDS: Array[String] = ["dit", "choix", "pose", "ajoute", "aller", "etiquette", "objectif",
	"notification", "attendre", "cinematique", "evenement", "lieu", "fin"]
const TONES: Array[String] = ["info", "progres", "perte"]
const MIN_CHOICES: int = 2
const MAX_CHOICES: int = 3

var id: String = ""
## Lieu où la scène se joue ("" = n'importe lequel).
var place: String = ""
## Scène vue une seule fois (drapeau `recit.<id>` posé à la fin).
var once: bool = true
var steps: Array[Dictionary] = []
## Cadrage du plan d'avant la première réplique (« ouverture », mise en scène 3D), ou {}.
var opening: Dictionary = {}
## Étiquette → index de l'étape.
var labels: Dictionary = {}


static func from_data(data: Dictionary) -> StoryScene:
	var scene := StoryScene.new()
	scene.id = str(data.get("id", ""))
	scene.place = str(data.get("lieu", ""))
	scene.once = bool(data.get("une_fois", true))
	scene.opening = data.get("ouverture", {})
	for step: Variant in data.get("etapes", []):
		scene.steps.append(step if step is Dictionary else {})
	for i in scene.steps.size():
		if scene.steps[i].has("etiquette"):
			scene.labels[str(scene.steps[i]["etiquette"])] = i
	return scene


## Genre de l'étape [param step] (sa première clé connue), ou "" si aucune.
static func kind_of(step: Dictionary) -> String:
	for kind in KINDS:
		if step.has(kind):
			return kind
	return ""


## Drapeau posé quand la scène est finie.
func done_flag() -> String:
	return "recit." + id


## Erreurs de la scène ; [param characters] = identifiants des personnages connus.
func validate(characters: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	if id.is_empty():
		errors.append("scène sans id")
	if steps.is_empty():
		errors.append("%s : aucune étape" % id)
	for i in steps.size():
		for problem in _check_step(steps[i], characters):
			errors.append("%s, étape %d : %s" % [id, i + 1, problem])
	return errors


func _check_step(step: Dictionary, characters: Dictionary) -> Array[String]:
	var problems: Array[String] = []
	match kind_of(step):
		"":
			problems.append("genre inconnu %s" % str(step.keys()))
		"dit":
			if not characters.has(str(step["dit"])):
				problems.append("personnage inconnu « %s »" % step["dit"])
			if str(step.get("texte", "")).strip_edges().is_empty():
				problems.append("réplique vide")
			if step.has("humeur") and DialogueCut.posture_of(str(step.humeur)).is_empty():
				problems.append("humeur inconnue « %s »" % step.humeur)
			if step.has("plan") and not (str(step.plan) in DialogueCut.KINDS or str(step.plan) == DialogueCut.INSERT):
				problems.append("plan inconnu « %s »" % step.plan)
			if str(step.get("plan", "")) == DialogueCut.INSERT and str(step.get("objet", "")).is_empty() \
					and DialogueInsert.fixed(step.get("cadrage", {}), {}).is_empty():
				problems.append("plan insert sans « objet » ni « cadrage »")
			if step.has("hors_champ") and not step.hors_champ is bool:
				problems.append("hors_champ attend vrai ou faux")
			if step.has("au_sol") and not characters.has(str(step.au_sol)):
				problems.append("au_sol : personnage inconnu « %s »" % step.au_sol)
			if not step.get("ecarter", {}) is Dictionary:
				problems.append("ecarter attend {personnage: mètres}")
			if not step.get("figurants", []) is Array:
				problems.append("figurants attend une liste")
		"choix":
			var options: Variant = step["choix"]
			if not options is Array or (options as Array).size() < MIN_CHOICES \
					or (options as Array).size() > MAX_CHOICES:
				problems.append("il faut de %d à %d choix" % [MIN_CHOICES, MAX_CHOICES])
			else:
				for option: Variant in options:
					if not option is Dictionary or str((option as Dictionary).get("texte", "")).is_empty():
						problems.append("choix sans texte")
					elif (option as Dictionary).has("aller") and not labels.has(str(option["aller"])):
						problems.append("étiquette inconnue « %s »" % option["aller"])
		"aller":
			if not labels.has(str(step["aller"])):
				problems.append("étiquette inconnue « %s »" % step["aller"])
		"pose":
			if not step["pose"] is Dictionary:
				problems.append("pose attend un objet")
		"ajoute":
			if not step["ajoute"] is Dictionary or (step["ajoute"] as Dictionary).values().any(
					func(v: Variant) -> bool: return not (v is int or v is float)):
				problems.append("ajoute attend des nombres")
		"notification":
			if not str(step.get("ton", "info")) in TONES:
				problems.append("ton inconnu « %s »" % step["ton"])
		"lieu":
			if not FileAccess.file_exists(RoomLayout.DIR + str(step["lieu"]) + ".json"):
				problems.append("lieu inconnu « %s »" % step["lieu"])
			var at: Variant = step.get("position", [0, 0])
			if not at is Array or (at as Array).size() != 2:
				problems.append("position attendue [x, z]")
			if step.has("moment") and not str(step["moment"]) in ClimateCatalog.shared().moments:
				problems.append("moment inconnu « %s »" % step["moment"])
		"attendre":
			if not (step["attendre"] is float or step["attendre"] is int) or float(step["attendre"]) < 0.0:
				problems.append("attendre attend un nombre ≥ 0")
	return problems


## Vrai si [param condition] tient avec les drapeaux [param flags] ("" tient toujours).
static func holds(condition: String, flags: Dictionary) -> bool:
	condition = condition.strip_edges()
	if condition.is_empty():
		return true
	if condition.contains("|"):
		for part in condition.split("|"):
			if holds(part, flags):
				return true
		return false
	if condition.contains("&"):
		for part in condition.split("&"):
			if not holds(part, flags):
				return false
		return true
	if condition.begins_with("!"):
		return not holds(condition.substr(1), flags)
	if condition.contains(">="):
		var number_key := condition.get_slice(">=", 0).strip_edges()
		var floor_ := condition.get_slice(">=", 1).strip_edges()
		var have: Variant = flags.get(number_key, 0)
		return (have is int or have is float) and float(have) >= floor_.to_float()
	if condition.contains("="):
		var key := condition.get_slice("=", 0).strip_edges()
		var expected := condition.substr(condition.find("=") + 1).strip_edges()
		return flags.has(key) and _as_text(flags[key]) == expected
	var value: Variant = flags.get(condition, false)
	match typeof(value):
		TYPE_BOOL:
			return value
		TYPE_INT, TYPE_FLOAT:
			return float(value) != 0.0
		TYPE_STRING, TYPE_STRING_NAME:
			return not str(value).is_empty()
		TYPE_NIL:
			return false
	return true


static func _as_text(value: Variant) -> String:
	if value is float and is_equal_approx(value, roundf(value)):
		return str(int(value))
	return str(value)
