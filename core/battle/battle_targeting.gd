class_name BattleTargeting
extends RefCounted
## Qui peut être visé, et qui est réellement touché. Règles [D] :
## - un ennemi Voilé ne peut pas être ciblé, même par une attaque de zone ;
## - le second rang n'est atteint que par une technique à portée, tant qu'un ennemi du premier
##   rang est debout ;
## - un coup ciblé sur un allié Protégé est pris par le combattant en Garde.

const SINGLE: Array[String] = ["ennemi", "ennemi_adjacent", "deux_ennemis"]

## Lien faible vers le combat (pas de cycle de références : le combat se libère seul).
var _ref: WeakRef
var _battle: Battle:
	get:
		return _ref.get_ref()


func _init(battle: Battle) -> void:
	_ref = weakref(battle)


## Adversaires debout et visables de [param actor], dans l'ordre du camp.
func opponents(actor: Combatant, ignore_rows: bool = false, sees_veiled: bool = false) -> Array[Combatant]:
	var out: Array[Combatant] = []
	for c in _battle.fighters:
		if c.side != actor.side and c.is_fighting() and (sees_veiled or not c.has_effect("voile")):
			out.append(c)
	return out


## Alliés sur le terrain (debout, ou aussi tombés si [param fallen]).
func allies(actor: Combatant, fallen: bool) -> Array[Combatant]:
	var out: Array[Combatant] = []
	for c in _battle.fighters:
		if c.side == actor.side and c.active and (c.is_up() or fallen):
			out.append(c)
	return out


## Tous les alliés debout ; une technique qui réveille (« reveil ») prend aussi les tombés, au
## plus « reveil_max » d'entre eux (Source des Veilleuses : « réveille un tombé »).
func _allies_reviving(actor: Combatant, tech: Dictionary) -> Array[Combatant]:
	var out := allies(actor, false)
	if not tech.has("reveil"):
		return out
	var left := int(tech.get("reveil_max", 99))
	for c in allies(actor, true):
		if not c.is_up() and left > 0:
			out.append(c)
			left -= 1
	return out


## Cibles que le joueur peut toucher pour [param tech] (vide = la technique ne demande pas de
## cible : soi, tous les alliés, tous les ennemis).
func choices(actor: Combatant, tech: Dictionary) -> Array[Combatant]:
	match String(tech.get("cible", "")):
		"ennemi", "ennemi_adjacent", "deux_ennemis", "ennemis_rebond":
			return reachable(actor, tech)
		"allie":
			return allies(actor, false)
		"allie_tombe":
			return _typed(allies(actor, true).filter(func(c: Combatant) -> bool: return not c.is_up()))
	return _typed([])


## Ennemis visables en tenant compte des rangs.
func reachable(actor: Combatant, tech: Dictionary) -> Array[Combatant]:
	var pool := _typed(opponents(actor, false, bool(tech.get("revele", false))).filter(
		func(c: Combatant) -> bool: return _battle.terrain.can_shoot(_battle, tech, c)))
	if bool(tech.get("portee", false)):
		return pool
	var front := pool.filter(func(c: Combatant) -> bool: return c.row != "arriere")
	return _typed(front) if not front.is_empty() else pool


## Combattants réellement touchés pour le choix [param chosen] (identifiants).
func resolve(actor: Combatant, tech: Dictionary, chosen: Array[String]) -> Array[Combatant]:
	var first := _battle.find(chosen[0]) if not chosen.is_empty() else null
	match String(tech.get("cible", "")):
		"soi":
			return _typed([actor])
		"allies":
			return _allies_reviving(actor, tech)
		"ennemis":
			return opponents(actor, false, bool(tech.get("revele", false)))
		"ennemis_arriere":
			# Le piqué du Grand Aigle : tout le rang arrière ; s'il est vide, le rang avant [D].
			var foes := opponents(actor)
			var back := _typed(foes.filter(func(c: Combatant) -> bool: return c.row == "arriere"))
			return back if not back.is_empty() else foes
		"ennemi_hasard":
			return _typed([])
		"ennemi_adjacent":
			return _with_neighbour(actor, first)
		"deux_ennemis":
			var out: Array[Combatant] = []
			for uid in chosen.slice(0, 2):
				var c := _battle.find(uid)
				if c != null and not out.has(c):
					out.append(c)
			return out
		"ennemis_rebond":
			return _bounces(actor, first, maxi(1, int(tech.get("coups", 1))))
	return _typed([first] if first != null else [])


## Le combattant en Garde qui prend le coup à la place de [param target], ou null.
func protector_for(actor: Combatant, target: Combatant, tech: Dictionary) -> Combatant:
	if not target.has_effect("protege") or actor.side == target.side \
			or not String(tech.get("cible", "")) in SINGLE:
		return null
	var guard := _battle.guard_of(target.side)
	return guard if guard != null and guard != target and guard.is_fighting() else null


func _with_neighbour(actor: Combatant, first: Combatant) -> Array[Combatant]:
	if first == null:
		return _typed([])
	var out: Array[Combatant] = [first]
	var best: Combatant = null
	for c in opponents(actor):
		if c != first and c.row == first.row \
				and (best == null or absi(c.slot - first.slot) < absi(best.slot - first.slot)):
			best = c
	if best != null:
		out.append(best)
	return out


## Rebonds : la cible choisie, puis d'autres ennemis différents (au hasard du combat), sans
## revenir sur un ennemi déjà touché tant qu'il en reste d'autres.
func _bounces(actor: Combatant, first: Combatant, count: int) -> Array[Combatant]:
	var out: Array[Combatant] = []
	if first != null:
		out.append(first)
	var rest := _typed(opponents(actor, true).filter(func(c: Combatant) -> bool: return c != first))
	while out.size() < count and not rest.is_empty():
		out.append(rest.pop_at(_battle.rng.randi_range(0, rest.size() - 1)))
	return out


static func _typed(items: Array) -> Array[Combatant]:
	var out: Array[Combatant] = []
	out.assign(items)
	return out
