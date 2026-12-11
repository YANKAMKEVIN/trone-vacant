class_name BattleDefense
extends RefCounted
## Esquive et parade pendant le tour ennemi (`data/battle/defense.json`). Logique pure : le joueur
## touche ESQUIVE ou PARADE ; l'écran mesure l'écart avec l'impact et [method judge] en tire un
## résultat, que [method Battle.perform] reçoit avec la décision de l'ennemi. Sur un coup qui vise
## l'équipe :
##   esquive           aucun dégât ni effet ;
##   parade            aucun dégât ni effet, + Énergie ;
##   parade_parfaite   comme la parade (plus d'Énergie), puis le défenseur contre-attaque ;
##   "" ou rate        le coup porte normalement (les chapitres sont équilibrés ainsi).
## Le résultat est noté dans le journal du combat : même graine + mêmes décisions = même combat.

const PATH: String = "res://data/battle/defense.json"
const RESULTS: Array[String] = ["esquive", "parade", "parade_parfaite"]

static var _data: Dictionary = {}

## Résultat de l'action en cours (posé par [method Battle.perform], vidé après).
var pending: String = ""
## Défenseurs qui ont déjà paré ou esquivé pendant l'action (un seul retour par défenseur).
var _blocked: Array[String] = []
var _ref: WeakRef
var _battle: Battle:
	get:
		return _ref.get_ref()


func _init(battle: Battle) -> void:
	_ref = weakref(battle)


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


## Mode du joueur (`modes` : normale, large, tres_large, auto), ou {} s'il est inconnu.
static func mode(id: String) -> Dictionary:
	for m: Dictionary in data().get("modes", []):
		if String(m.get("id", "")) == id:
			return m
	return {}


static func mode_ids() -> Array[String]:
	var out: Array[String] = []
	for m: Dictionary in data().get("modes", []):
		out.append(String(m.get("id", "")))
	return out


## Résultat d'un toucher [param kind] (« esquive » ou « parade ») arrivé [param offset_s]
## secondes après l'impact (négatif : avant), fenêtres multipliées par [param scale].
## Sans toucher ([param kind] vide) : « rate ».
static func judge(kind: String, offset_s: float, scale: float = 1.0) -> String:
	var windows: Dictionary = data().get("fenetres_s", {})
	var off := absf(offset_s - float(data().get("latence_s", 0.0)))
	match kind:
		"esquive":
			if off <= float(windows.get("esquive", 0.0)) * scale:
				return "esquive"
		"parade":
			if off <= float(windows.get("parade_parfaite", 0.0)) * scale:
				return "parade_parfaite"
			if off <= float(windows.get("parade", 0.0)) * scale:
				return "parade"
	return "rate"


## Dernier instant (secondes après l'impact) où un toucher compte encore.
static func late_limit(scale: float = 1.0) -> float:
	var windows: Dictionary = data().get("fenetres_s", {})
	var widest := 0.0
	for k: String in windows:
		widest = maxf(widest, float(windows[k]))
	return widest * scale + float(data().get("latence_s", 0.0))


## Événement « action » que [param action] produira, sans rien résoudre ni tirer au hasard
## (la mise en scène choisit son plan avec), ou {} si ce n'est pas une technique.
static func preview(battle: Battle, action: BattleAction) -> Dictionary:
	var actor := battle.find(action.actor)
	if action.kind != "technique" or actor == null:
		return {}
	var tech := battle.resolver.technique_for(actor, action.id)
	var targets := battle.targeting.resolve(actor, tech, action.targets)
	if String(tech.get("cible", "")) == "ennemi_hasard":
		targets = battle.targeting.opponents(actor, true)
	return {"type": "action", "uid": actor.uid, "technique": action.id,
		"nom": tech.get("nom", action.id), "categorie": tech.get("categorie", ""),
		"cibles": targets.map(func(c: Combatant) -> String: return c.uid),
		"defendable": _defendable(actor, tech, targets)}


static func _defendable(actor: Combatant, tech: Dictionary, targets: Array[Combatant]) -> bool:
	if actor.side != Combatant.ENEMY or not tech.has("puissance") \
			or bool(tech.get("indefendable", false)):
		return false
	return targets.any(func(c: Combatant) -> bool: return c.is_ally() and c.is_up())


## Avant l'action : [param result] vient de l'écran (ou de l'IA, ou de la simulation).
func begin(result: String) -> void:
	pending = result if result in RESULTS else ""
	_blocked.clear()


## Un coup de [param actor] sur [param target] : vrai s'il est esquivé ou paré (aucun dégât).
func stops(actor: Combatant, target: Combatant, events: Array[Dictionary]) -> bool:
	if pending.is_empty() or actor.side != Combatant.ENEMY or not target.is_ally() \
			or not target.is_up():
		return false
	if not target.uid in _blocked:
		_blocked.append(target.uid)
		events.append({"type": pending, "uid": target.uid, "par": actor.uid})
		var gain := int((data().get("energie", {}) as Dictionary).get(pending, 0))
		if gain > 0:
			_battle.gain_energy(target, gain, events)
	return true


## Après l'action : une parade parfaite ouvre la contre-attaque du premier défenseur debout.
func finish(actor: Combatant, events: Array[Dictionary]) -> void:
	if pending == "parade_parfaite" and actor.is_up():
		for uid in _blocked:
			var defender := _battle.find(uid)
			if defender != null and defender.is_up():
				_counter(defender, actor, events)
				break
	pending = ""
	_blocked.clear()


func _counter(defender: Combatant, actor: Combatant, events: Array[Dictionary]) -> void:
	var spec: Dictionary = data().get("contre", {})
	var tech := {"puissance": int(spec.get("puissance", 60)), "stat": String(spec.get("stat", "force")),
		"arme": defender.weapon}
	var hit := BattleFormula.damage(_battle.catalog, defender, actor, tech, _battle.rng)
	events.append({"type": "contre", "uid": defender.uid, "cibles": [actor.uid]})
	_battle.resolver.hurt(actor, int(hit["amount"]), defender, events, {"cause": "contre",
		"critique": hit["crit"], "faiblesse": hit["weakness"], "element": hit["element"]})
