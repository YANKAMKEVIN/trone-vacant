class_name HighlandRules
extends RefCounted
## Règles des Hautes Terres (dossier 10, section 6) [D] :
## - la meute (`meute` du profil : les lycaons des neiges) : tant qu'au moins `seuil` bêtes du
##   même profil sont debout dans son camp, chacune frappe à `degats` (×1,25) ;
## - la rafale (`rafale` de la rencontre : la capitaine Ngambi en haut de la tour) : tous les
##   `tous` tours de table, le vent pousse un allié debout en arrière dans la file (`recul`),
##   comme s'il était renvoyé au second rang ;
## - les aigles noirs (`vise: "fragile"` du profil) visent l'allié à la plus faible Défense : en
##   combat, l'équipe n'a pas de rangs visibles, l'« arrière » du dossier est celui qui se protège
##   le moins (Sika, Ndèye).

## Lien faible vers le combat (pas de cycle de références : le combat se libère seul).
var _ref: WeakRef
var _battle: Battle:
	get:
		return _ref.get_ref()
## La rafale de la rencontre (vide = pas de vent qui pousse).
var gust: Dictionary = {}
var _turns: int = 0
var _round: int = 0


func _init(battle: Battle, encounter: Dictionary) -> void:
	_ref = weakref(battle)
	gust = encounter.get("rafale", {})


## Début du tour de [param c] : compte les tours ; tous les N tours de table, la rafale.
func on_turn(c: Combatant, events: Array[Dictionary]) -> void:
	if gust.is_empty():
		return
	if _round == 0:
		_round = maxi(1, _battle.fighters.filter(func(f: Combatant) -> bool: return f.is_fighting()).size())
	_turns += 1
	if _turns % (int(gust.get("tous", 3)) * _round) != 0:
		return
	var pool := _battle.side_of(Combatant.ALLY).filter(
		func(f: Combatant) -> bool: return f.is_fighting() and f != c)
	if pool.is_empty():
		return
	var target: Combatant = pool[_battle.rng.randi_range(0, pool.size() - 1)]
	_battle.queue.push_back(target, float(gust.get("recul", 1.0)))
	events.append({"type": "rafale", "uid": target.uid, "nom": String(gust.get("nom", I18n.t("La rafale")))})


## Multiplicateur des coups de [param actor] : la meute, quand elle est assez nombreuse.
func damage_mult(actor: Combatant) -> float:
	if actor.pack.is_empty():
		return 1.0
	var standing := 0
	for f in _battle.side_of(actor.side):
		if f.base_id == actor.base_id and f.is_fighting():
			standing += 1
	return float(actor.pack.get("degats", 1.25)) if standing >= int(actor.pack.get("seuil", 3)) else 1.0


## La cible d'un aigle noir parmi [param pool] : la plus faible Défense (null si personne).
static func fragile(pool: Array[Combatant]) -> Combatant:
	var best: Combatant = null
	for t in pool:
		if t.is_up() and (best == null or t.stats.get("defense", 0) < best.stats.get("defense", 0)):
			best = t
	return best
