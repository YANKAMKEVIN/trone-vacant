class_name TutorialCoach
extends RefCounted
## Les premières minutes (`data/tutoriel/aides.json`, docs/tech/premieres_minutes.md) : quelle
## aide courte montrer, sur quelle commande, et quand elle est acquise. Logique pure, sans écran.
##
## Le jeu lui donne ce que fait le joueur ([method observe] : mètres marchés, secondes de course,
## caméra tournée, bouton touché, menu ouvert, cachette) et l'état du moment ([method step] :
## occupé, bouton offert, gardes en ronde, sauvegarde toute fraîche). Une aide ne s'affiche que
## si le geste n'est pas déjà fait au bout de son délai ; elle s'efface dès qu'il l'est. Acquise,
## elle pose `aide.<id>` dans les drapeaux de la partie et ne revient plus.

const DATA_PATH: String = "res://data/tutoriel/aides.json"
const FLAG_PREFIX: String = "aide."
const READ_PREFIX: String = "aide.lecture."
const ANCHORS: Array[String] = ["joystick", "camera", "action", "menu", "sceau"]
const GESTURES: Array[String] = ["glisser_haut", "glisser_loin", "glisser_cote", "toucher", "aucun"]
const LEARNED_BY: Array[String] = ["marche", "course", "camera", "action", "menu", "cache", "serments",
	"vu", "carte", "bestiaire", "chroniques", "photo"]
## Écrans du menu qui s'apprennent en les ouvrant (id de l'entrée = acquis).
const SCREENS: Array[String] = ["serments", "carte", "bestiaire", "chroniques", "photo"]
const MOMENTS: Array[String] = ["", "bouton", "discretion", "sauvegarde"]

## Aides dans l'ordre des données (le premier a la priorité).
var hints: Array[Dictionary] = []
## Réglages communs : duree, rappel, rappels, pause_entre.
var tuning: Dictionary = {}
## Drapeaux de la partie (partagés : l'acquis y est écrit et sauvegardé avec elle).
var flags: Dictionary = {}
## Faux : Réglages → Aides à l'écran coupé ; plus rien ne s'affiche (l'acquis compte toujours).
var enabled: bool = true
## Aide affichée ("" = aucune).
var current: String = ""
## Ce que le joueur a fait depuis l'ouverture du lieu : acquis → quantité.
var progress: Dictionary = {}
var _shown_for: float = 0.0
var _gap: float = 0.0
var _eligible_for: Dictionary = {}
var _times_shown: Dictionary = {}
var _cooldown: Dictionary = {}


static func load_default(game_flags: Dictionary) -> TutorialCoach:
	return from_data(DataFile.load_dict(DATA_PATH), game_flags)


static func from_data(data: Dictionary, game_flags: Dictionary) -> TutorialCoach:
	var coach := TutorialCoach.new()
	coach.flags = game_flags
	coach.tuning = {"duree": 7.0, "rappel": 25.0, "rappels": 2, "pause_entre": 1.5}
	var raw_tuning: Variant = data.get("reglages", {})
	if raw_tuning is Dictionary:
		coach.tuning.merge(raw_tuning, true)
	for hint: Variant in data.get("aides", []):
		if hint is Dictionary:
			coach.hints.append(hint)
	return coach


## Retire les aides d'une commande que ce jeu n'a pas ([param anchor] : la caméra, en 2D) ; celles
## qui venaient « apres » elles reprennent l'aide d'avant.
func drop_anchor(anchor: String) -> void:
	for gone in hints.filter(func(h: Dictionary) -> bool: return str(h.get("ancre", "")) == anchor):
		hints.erase(gone)
		for i in hints.size():
			if str(hints[i].get("apres", "")) == str(gone.get("id", "")):
				hints[i] = hints[i].duplicate()
				hints[i]["apres"] = str(gone.get("apres", ""))


## Problèmes des données (vide = tout va bien) : ids, ancres, gestes, acquis, ordre.
func validate() -> Array[String]:
	var problems: Array[String] = []
	var seen: Array[String] = []
	for hint in hints:
		var id := str(hint.get("id", ""))
		if id.is_empty() or seen.has(id):
			problems.append("aide sans id ou en double : « %s »" % id)
		seen.append(id)
		if str(hint.get("texte", "")).strip_edges().is_empty():
			problems.append("%s : texte vide" % id)
		if not ANCHORS.has(str(hint.get("ancre", ""))):
			problems.append("%s : ancre inconnue « %s »" % [id, hint.get("ancre", "")])
		if not GESTURES.has(str(hint.get("geste", "aucun"))):
			problems.append("%s : geste inconnu « %s »" % [id, hint.get("geste", "")])
		if not LEARNED_BY.has(str(hint.get("acquis", ""))):
			problems.append("%s : acquis inconnu « %s »" % [id, hint.get("acquis", "")])
		if not MOMENTS.has(str(hint.get("quand", ""))):
			problems.append("%s : moment inconnu « %s »" % [id, hint.get("quand", "")])
		var after := str(hint.get("apres", ""))
		if not after.is_empty() and not seen.has(after):
			problems.append("%s : « apres » doit nommer une aide plus haut (%s)" % [id, after])
		if (hint.has("verbe") or hint.has("offert")) and str(hint.get("quand", "")) != "bouton":
			problems.append("%s : « verbe » et « offert » vont avec « quand » : bouton" % id)
		if float(hint.get("seuil", 1.0)) <= 0.0 or float(hint.get("delai", 0.0)) < 0.0:
			problems.append("%s : seuil ou délai faux" % id)
	return problems


func hint(id: String) -> Dictionary:
	for h in hints:
		if str(h.get("id", "")) == id:
			return h
	return {}


func is_learned(id: String) -> bool:
	return bool(flags.get(FLAG_PREFIX + id, false))


## Le joueur a fait [param amount] de [param kind] (marche en mètres, course en secondes,
## caméra en radians, action, menu, cache : une fois). Pour une action, [param offered] dit ce
## que le bouton offrait (`verbe`, `offert`) : seule une aide qui vise ce verbe ou ce déclencheur
## la compte (prendre une herbe n'apprend pas le foyer).
func observe(kind: String, amount: float = 1.0, offered: Dictionary = {}) -> void:
	if amount <= 0.0:
		return
	progress[kind] = float(progress.get(kind, 0.0)) + amount
	for h in hints:
		if _targeted(h) and str(h.get("acquis", "")) == kind and _matches(h, offered):
			var key := kind + "@" + str(h.get("id", ""))
			progress[key] = float(progress.get(key, 0.0)) + amount


## Avance de [param delta] secondes. [param context] : `occupe` (scène, menu, combat, voyage),
## `bouton`, `discretion`, `sauvegarde` (vrais quand ce moment est là), `verbe` et `offert`
## (verbe et id du déclencheur que le bouton offre). Rend ce qui change :
## {"montre": id} quand une aide paraît, {"acquis": id} quand celle à l'écran est acquise,
## {"cache": id} quand elle s'efface sans l'être ; {} sinon.
func step(delta: float, context: Dictionary) -> Dictionary:
	for id: String in _cooldown.keys():
		_cooldown[id] = maxf(0.0, float(_cooldown[id]) - delta)
	_gap = maxf(0.0, _gap - delta)
	var learned_now := _learn_done()
	if not current.is_empty():
		if learned_now.has(current):
			return _end(true)
		var shown := hint(current)
		# Une aide à lire (la sauvegarde) reste jusqu'au bout une fois montrée, même si son moment passe.
		if not enabled or not _eligible(shown, context, str(shown.get("acquis", "")) != "vu"):
			return _end(false)
		_shown_for += delta
		# Une courte exploration entre deux scènes ne doit pas recommencer toute l'aide
		# de sauvegarde. Conserver seulement le temps réellement visible, même après voyage.
		if str(shown.get("acquis", "")) == "vu":
			flags[READ_PREFIX + current] = _shown_for
		if _shown_for >= float(shown.get("duree", tuning.duree)):
			if str(shown.get("acquis", "")) == "vu":
				_learn(current)
				return _end(true)
			_cooldown[current] = float(tuning.rappel)
			return _end(false)
		return {}
	for h in hints:
		var id := str(h.get("id", ""))
		if is_learned(id) or not _eligible(h, context):
			_eligible_for[id] = 0.0
			continue
		_eligible_for[id] = float(_eligible_for.get(id, 0.0)) + delta
		if not enabled or _gap > 0.0 or float(_cooldown.get(id, 0.0)) > 0.0:
			continue
		if int(_times_shown.get(id, 0)) > int(tuning.rappels):
			continue
		if float(_eligible_for[id]) >= float(h.get("delai", 0.0)):
			current = id
			_shown_for = float(flags.get(READ_PREFIX + id, 0.0)) if str(h.get("acquis", "")) == "vu" else 0.0
			_times_shown[id] = int(_times_shown.get(id, 0)) + 1
			return {"montre": id}
	return {}


## Aide à l'écran ({} = aucune).
func shown() -> Dictionary:
	return hint(current) if not current.is_empty() else {}


func _eligible(h: Dictionary, context: Dictionary, check_moment: bool = true) -> bool:
	if h.is_empty() or bool(context.get("occupe", false)):
		return false
	if not StoryScene.holds(str(h.get("si", "")), flags):
		return false
	var after := str(h.get("apres", ""))
	if not after.is_empty() and not is_learned(after):
		return false
	if not check_moment:
		return true
	var moment := str(h.get("quand", ""))
	if not moment.is_empty() and not bool(context.get(moment, false)):
		return false
	return _matches(h, context)


## Vrai si l'aide [param h] vise un verbe ou un déclencheur précis.
static func _targeted(h: Dictionary) -> bool:
	return h.has("verbe") or h.has("offert")


## Vrai si ce que le bouton offre ([param offered] : `verbe`, `offert`) est ce que vise [param h].
static func _matches(h: Dictionary, offered: Dictionary) -> bool:
	if h.has("verbe") and str(offered.get("verbe", "")) != str(h.verbe):
		return false
	return not h.has("offert") or str(offered.get("offert", "")).begins_with(str(h.offert))


## Pose l'acquis de chaque aide dont le geste est fait ; rend leurs ids.
func _learn_done() -> Array[String]:
	var done: Array[String] = []
	for h in hints:
		var id := str(h.get("id", ""))
		var kind := str(h.get("acquis", ""))
		if kind == "vu" or is_learned(id):
			continue
		var key := kind + "@" + id if _targeted(h) else kind
		if float(progress.get(key, 0.0)) >= float(h.get("seuil", 1.0)):
			_learn(id)
			done.append(id)
	return done


func _learn(id: String) -> void:
	flags[FLAG_PREFIX + id] = true
	flags.erase(READ_PREFIX + id)


func _end(learned: bool) -> Dictionary:
	var id := current
	current = ""
	_shown_for = 0.0
	_eligible_for[id] = 0.0
	_gap = float(tuning.pause_entre)
	return {"acquis": id} if learned else {"cache": id}
