class_name BattleAI
extends RefCounted
## Décisions automatiques : les ennemis, et l'équipe quand le bot ou la simulation
## d'équilibrage jouent à la place du joueur (« équipe moyenne » : des choix sensés, sans
## calcul parfait). Le hasard de l'IA a sa propre graine, pour que rejouer les décisions
## enregistrées ([member Battle.log]) redonne exactement le même combat.

var rng := RandomNumberGenerator.new()
var _battle: Battle


func _init(battle: Battle, seed_: int) -> void:
	_battle = battle
	rng.seed = seed_


## Décision pour le combattant du tour.
func choose() -> BattleAction:
	var c := _battle.current
	if c.is_ally():
		return _ally(c)
	return _enemy(c)


func _enemy(c: Combatant) -> BattleAction:
	var tactic := _battle.tactics.choose(c)
	if tactic != null and _battle.rules.check(tactic).is_empty():
		return tactic
	var prepared := String(c.cycle.get("technique", ""))
	if c.cycle_due() and _battle.rules.technique_reason(c, prepared).is_empty():
		return _attack(c, prepared)
	var usable: Array[String] = []
	for id in c.techniques:
		if id != prepared and _battle.rules.technique_reason(c, id).is_empty():
			usable.append(id)
	var id := c.strike_technique()
	if not usable.is_empty() and rng.randf() < _battle.catalog.rule_f("ia.technique", 0.45):
		id = usable[rng.randi_range(0, usable.size() - 1)]
	return _attack(c, id)


## Équipe moyenne : se soigner ou relever d'abord, retirer une Armure brisée (Trempe), puis la
## technique la plus utile qu'elle peut payer, sinon FRAPPER.
func _ally(c: Combatant) -> BattleAction:
	# Combat « Fuir » : avancer dès que l'équipe le peut.
	if _battle.objective.is_escape() and _battle.objective.advance_reason(c).is_empty():
		return BattleAction.make("avancer", c.uid)
	var allies := _battle.targeting.allies(c, true)
	for t in allies:
		if not t.is_up():
			for id in ["eveil"]:
				if _battle.rules.technique_reason(c, id).is_empty():
					return BattleAction.make("technique", c.uid, id, [t.uid])
			if int(_battle.items.get("sel_de_reveil", 0)) > 0 and not _battle.is_locked("objets"):
				return BattleAction.make("objet", c.uid, "sel_de_reveil", [t.uid])
	var hurt := _most_hurt(allies)
	if hurt != null and hurt.hp_ratio() < 0.45:
		if _battle.rules.technique_reason(c, "soin").is_empty():
			return BattleAction.make("technique", c.uid, "soin", [hurt.uid])
		if hurt.hp_ratio() < 0.35 and _battle.rules.technique_reason(c, "lien_vital").is_empty():
			return _attack(c, "lien_vital")
		if hurt.hp_ratio() < 0.3 and int(_battle.items.get("baume", 0)) > 0 \
				and not _battle.is_locked("objets"):
			return BattleAction.make("objet", c.uid, "baume", [hurt.uid])
	var hidden := _veiled_foe(c)
	if hidden != null and "vision" in c.techniques \
			and _battle.rules.technique_reason(c, "vision").is_empty():
		return BattleAction.make("technique", c.uid, "vision", [hidden.uid])
	var cure := _cure(c, allies)
	if cure != null:
		return cure
	for id in ["aile_de_brume", "pique_aigle", "feu_de_berger", "lance_d_orage", "foudre", "remous",
			"percee", "fracas", "danse_des_lames"]:
		if id == "feu_de_berger" and (not _battle.terrain.is_active() or _battle.terrain.warmed(c)):
			continue  # un feu ne sert que contre l'état du terrain, et pas deux à la fois
		if (id in c.techniques or id == "lance_d_orage") \
				and _battle.rules.technique_reason(c, id).is_empty() and rng.randf() < 0.7:
			return _attack(c, id)
	return _attack(c, c.strike_technique())


## Une technique qui retire un effet (la Trempe d'Abena) pour un allié qui le porte.
func _cure(c: Combatant, allies: Array[Combatant]) -> BattleAction:
	for id in c.techniques:
		var removes: Array = (_battle.catalog.techniques.get(id, {}) as Dictionary).get("retire", [])
		if removes.is_empty() or not _battle.rules.technique_reason(c, id).is_empty():
			continue
		for t in allies:
			if t.is_up() and removes.any(func(e: Variant) -> bool: return t.has_effect(String(e))):
				return BattleAction.make("technique", c.uid, id, [t.uid])
	return null


func _attack(c: Combatant, id: String) -> BattleAction:
	var tech := _battle.resolver.technique_for(c, id)
	var pool := _battle.targeting.choices(c, tech)
	if pool.is_empty() and BattleRules.needs_target(tech):
		# Plus personne à viser (tous Voilés) : la Vision les voit, sinon on se défend.
		for seer in ["vision", "regard_d_ensemble"]:
			if seer != id and _battle.rules.technique_reason(c, seer).is_empty():
				return _attack(c, seer)
		return BattleAction.make("defendre", c.uid)
	if pool.is_empty():
		return BattleAction.make("technique", c.uid, id)
	var target := pool[rng.randi_range(0, pool.size() - 1)]
	if c.focus_weakest:
		target = _weakest(pool)
	elif c.aim == "fragile":
		target = HighlandRules.fragile(pool)
	elif rng.randf() < _battle.catalog.rule_f("ia.cible_blessee", 0.5):
		target = _most_hurt(pool)
	var targets: Array[String] = [target.uid]
	if String(tech.get("cible", "")) == "deux_ennemis":
		for other in pool:
			if other != target:
				targets.append(other.uid)
				break
	return BattleAction.make("technique", c.uid, id, targets)


## Un ennemi Voilé que la Vision atteindrait (Owona dans la brume), ou null.
func _veiled_foe(c: Combatant) -> Combatant:
	for t in _battle.targeting.opponents(c, true, true):
		if t.has_effect("voile"):
			return t
	return null


## Celui qui a le moins de PV (Modou après son changement de garde, dossier 09).
static func _weakest(pool: Array[Combatant]) -> Combatant:
	var best: Combatant = null
	for t in pool:
		if t.is_up() and (best == null or t.hp < best.hp):
			best = t
	return best if best != null else pool[0]


static func _most_hurt(pool: Array[Combatant]) -> Combatant:
	var best: Combatant = null
	for t in pool:
		if t.is_up() and (best == null or t.hp_ratio() < best.hp_ratio()):
			best = t
	return best
