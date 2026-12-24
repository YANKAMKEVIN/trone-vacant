class_name BattleScript
extends RefCounted
## Les moments écrits d'avance d'un combat de l'histoire (`rencontres.json` → `script`,
## `imperdable`), demandés par le prologue (dossier 00, combat de Kamé et Fatou) :
## - un moment se déclenche au début du tour global [code]tour[/code], ou, avec
##   [code]avant_defaite[/code], dès que l'équipe tombe (plus tôt que prévu) ;
## - il émet un événement « scripte » (la présentation y joue une réplique) puis son effet,
##   posé par une source hors équipe (l'étincelle d'Alma) : il ignore l'immunité et le hasard ;
## - un combat **imperdable** ne finit jamais en défaite : l'équipe se relève
##   ([code]regles.imperdable_releve[/code] de ses PV) et le combat continue.
## - un combat **à tenir** ([code]tenir[/code] : nombre de tours globaux, [code]tenir_nom[/code])
##   se gagne quand l'équipe est encore debout après ce tour-là (l'épreuve de la brume) ;
## - un combat **d'entraînement** ([code]entrainement[/code]) peut se perdre sans conséquence :
##   le monde ne revient pas à la dernière sauvegarde, l'histoire continue.
## - un moment [code]tombe[/code] (identifiant d'ennemi) se joue quand cet ennemi tombe (Bilé
##   abattu coupe la commande du Colosse, dossier 07) ;
## - un moment [code]a_terre[/code] se joue quand cet ennemi (inabattable) est à 1 PV ; avec
##   [code]fin: "victoire"[/code], le combat s'arrête gagné (la demi-clé de Kamé, dossier 07).
## - un moment de [code]tour[/code] avec [code]fin: "defaite"[/code] arrête le combat perdu (le
##   roi qui garde le trône, fin de l'exil, chapitre 14) : à jouer avec [code]entrainement[/code].
## - un moment [code]ko_ennemis[/code] met tous les ennemis K.O. (l'éclair involontaire d'Alma, prologue) :
##   avec [code]avant_defaite[/code], l'équipe qui allait perdre est relevée et le combat se gagne.
## - un moment [code]pv_equipe_sous[/code] (part des PV de l'équipe, 0,3 = 30 %) se joue dès que l'équipe
##   est descendue sous ce seuil (juste avant sa défaite) ; avec [code]ko_ennemis[/code], il gagne.
## Chaque moment ne se joue qu'une fois.

var _ref: WeakRef
var _battle: Battle:
	get:
		return _ref.get_ref()
var moments: Array[Dictionary] = []
var unlosable: bool = false
var training: bool = false
## Le maître arrête explicitement cet exercice ; ce marqueur ne vaut pas pour les autres défaites.
var training_stopped: bool = false
## Tours globaux à tenir (0 = combat ordinaire) et ce qu'on attend (« Jusqu'à l'aube »).
var hold_turns: int = 0
var hold_label: String = ""
## Identifiants déjà joués.
var played: Array[String] = []
## Un moment « fin: defaite » s'est joué : le combat s'arrête perdu.
var lost: bool = false


func _init(battle: Battle, data: Dictionary) -> void:
	_ref = weakref(battle)
	unlosable = bool(data.get("imperdable", false))
	training = bool(data.get("entrainement", false))
	hold_turns = int(data.get("tenir", 0))
	hold_label = String(data.get("tenir_nom", ""))
	for m: Dictionary in data.get("script", []):
		moments.append(m)


## Au début du tour global [param turn] (le combattant du tour est déjà choisi).
func on_turn(turn: int, events: Array[Dictionary]) -> void:
	for m in moments:
		if int(m.get("tour", -1)) == turn:
			_play(m, events)
			lost = lost or String(m.get("fin", "")) == "defaite"


## Vrai quand un combat à tenir a duré ses [member hold_turns] tours.
func held(turn: int) -> bool:
	return hold_turns > 0 and turn >= hold_turns


## Vrai si l'une des [param decisions] (bilan, « decisions ») a lancé une technique de [param ids].
static func used_any(decisions: Array, ids: Array) -> bool:
	for d: Variant in decisions:
		if d is Dictionary and String((d as Dictionary).get("kind", "")) == "technique" \
				and String((d as Dictionary).get("id", "")) in ids:
			return true
	return false


## Après chaque action : les moments [code]tombe[/code] et [code]a_terre[/code] dont l'ennemi est
## dans l'état voulu. Rend vrai si l'un d'eux finit le combat gagné.
func on_state(events: Array[Dictionary]) -> bool:
	var won := false
	for m in moments:
		if String(m.get("id", "")) in played:
			continue
		if m.has("pv_equipe_sous") and _team_share() < float(m["pv_equipe_sous"]):
			_play(m, events)
			won = won or bool(m.get("ko_ennemis", false))
			continue
		var fallen_id := String(m.get("tombe", ""))
		var down_id := String(m.get("a_terre", ""))
		if not fallen_id.is_empty() and _enemy_state(fallen_id, "tombe"):
			_play(m, events)
		elif not down_id.is_empty() and _enemy_state(down_id, "a_terre"):
			_play(m, events)
			won = won or String(m.get("fin", "")) == "victoire"
	return won


## Part des PV qui restent à l'équipe (0 à 1).
func _team_share() -> float:
	var hp := 0
	var total := 0
	for c in _battle.side_of(Combatant.ALLY):
		hp += maxi(c.hp, 0)
		total += c.max_hp
	return float(hp) / maxf(float(total), 1.0)


## Vrai si un ennemi [param base_id] est tombé ([param state] « tombe ») ou à terre, tenu à
## son minimum de PV par « inabattable » (« a_terre »).
func _enemy_state(base_id: String, state: String) -> bool:
	for c in _battle.side_of(Combatant.ENEMY, true):
		if c.base_id != base_id:
			continue
		if state == "tombe" and not c.is_up():
			return true
		if state == "a_terre" and c.min_hp > 0 and c.hp <= c.min_hp:
			return true
	return false


## L'équipe vient de tomber. Rend vrai si le combat continue (imperdable).
func before_defeat(events: Array[Dictionary]) -> bool:
	for m in moments:
		if bool(m.get("avant_defaite", false)):
			_play(m, events)
	if not unlosable:
		return false
	var share := float(_battle.catalog.rule("imperdable_releve", 0.3))
	for c in _battle.side_of(Combatant.ALLY):
		if not c.is_up():
			c.hp = maxi(1, roundi(c.max_hp * share))
			c.ready_at = _battle.queue.now + _battle.queue.delay(c)
			events.append({"type": "releve", "uid": c.uid, "pv": c.hp})
	# Un moment qui a mis tous les ennemis K.O. (éclair d'Alma) gagne le combat.
	if _battle.side_of(Combatant.ENEMY).all(func(c: Combatant) -> bool: return not c.is_up()):
		_battle.outcome = "victoire"
	return true


func _play(m: Dictionary, events: Array[Dictionary]) -> void:
	var id := String(m.get("id", ""))
	if id in played:
		return
	played.append(id)
	training_stopped = training_stopped or (training and bool(m.get("arrete_entrainement", false)))
	var rule := String(m.get("cible", "ennemi_premier"))
	var target := _target(rule)
	events.append({"type": "scripte", "id": id, "nom": String(m.get("nom", id)),
		"uid": target.uid if target != null and rule != "tous" else ""})
	if bool(m.get("ko_ennemis", false)):
		for c in _battle.side_of(Combatant.ENEMY):
			if c.is_up():
				_battle.resolver.knock_out(c, events)
		return
	var effect := String(m.get("effet", ""))
	if rule == "tous" and not effect.is_empty():
		# Tout le monde, des deux camps (la fumée du sel dans la salle du péage, dossier 09).
		for c in _battle.fighters:
			if c.is_fighting():
				_battle.status.apply(null, c, effect, 1.0, events)
		return
	if target == null or effect.is_empty():
		return
	target.turns_since_paralysis = 99
	_battle.status.apply(null, target, effect, 1.0, events)


## Cible d'un moment : un uid, « ennemi_premier » (le premier debout), « ennemi_plus_fort »
## (le plus de PV), « prochain_ennemi » (le prochain ennemi à agir) ; « tous » (dans [method _play])
## pose l'effet sur tous ceux qui se battent, des deux camps.
func _target(rule: String) -> Combatant:
	var b := _battle
	var standing := b.side_of(Combatant.ENEMY).filter(func(c: Combatant) -> bool: return c.is_up())
	if standing.is_empty():
		return null
	match rule:
		"ennemi_premier":
			return standing[0]
		"ennemi_plus_fort":
			var best: Combatant = standing[0]
			for c: Combatant in standing:
				if c.hp > best.hp:
					best = c
			return best
		"prochain_ennemi":
			for uid in b.turn_order(b.fighters.size() * 2):
				var c := b.find(uid)
				if c != null and c.side == Combatant.ENEMY and c.is_up():
					return c
			return standing[0]
	return b.find(rule)
