class_name ForestFire
extends RefCounted
## Le bois sacré en feu (dossier 08, section 6.3, combat de Zoa au Bois sacré) [D] : tant qu'un
## porteur de torche est debout, un fromager du cercle prend feu à chaque tour de table sur
## `tous` ; quand `arbres` fromagers brûlent, la Grande Couleuvre se réveille d'elle-même et
## frappe tout le monde, alliés compris (`frappe` : part des PV max), une seule fois. Abattre
## les porteurs d'abord arrête le feu. Rencontre : `incendie` {tous, porteurs, arbres, frappe}.
## Les annonces passent par l'événement « scripte » (la présentation les dit déjà).

var _ref: WeakRef
var _battle: Battle:
	get:
		return _ref.get_ref()
## Tours de table entre deux fromagers, porteurs (identifiant d'ennemi), arbres avant le réveil.
var every: int = 0
var bearers: String = ""
var trees: int = 3
var strike: float = 0.25
## Fromagers en feu ; vrai quand la Couleuvre a frappé.
var burning: int = 0
var awoken: bool = false
var _turns: int = 0
var _round: int = 1


func _init(battle: Battle, spec: Dictionary) -> void:
	_ref = weakref(battle)
	every = int(spec.get("tous", 0))
	bearers = String(spec.get("porteurs", ""))
	trees = maxi(1, int(spec.get("arbres", 3)))
	strike = float(spec.get("frappe", 0.25))


func is_active() -> bool:
	return every > 0 and not bearers.is_empty()


## Fin d'un tour, quel qu'il soit : compte les tours de table et allume le fromager suivant.
func on_turn_end(events: Array[Dictionary]) -> void:
	if not is_active() or awoken:
		return
	if _turns == 0:
		_round = maxi(1, _battle.fighters.filter(func(c: Combatant) -> bool: return c.active and c.is_up()).size())
	_turns += 1
	if _turns % (every * _round) != 0 or not _bearer_up():
		return
	burning += 1
	events.append({"type": "scripte", "id": "fromager_feu_%d" % burning, "uid": "",
		"nom": I18n.t("Un fromager prend feu (%d sur %d).") % [burning, trees]})
	if burning >= trees:
		_wake(events)


func _bearer_up() -> bool:
	for c: Combatant in _battle.side_of(Combatant.ENEMY):
		if c.base_id == bearers and c.is_up():
			return true
	return false


## La Couleuvre frappe chaque combattant debout, des deux camps.
func _wake(events: Array[Dictionary]) -> void:
	awoken = true
	events.append({"type": "scripte", "id": "couleuvre_reveil", "uid": "",
		"nom": I18n.t("La Grande Couleuvre se réveille dans le feu et frappe tout le monde.")})
	for c: Combatant in _battle.fighters.duplicate():
		if c.active and c.is_up():
			_battle.resolver.hurt(c, maxi(1, roundi(c.max_hp * strike)), null, events, {"couleuvre": true})
