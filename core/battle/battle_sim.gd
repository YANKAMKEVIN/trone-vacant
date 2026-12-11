class_name BattleSim
extends RefCounted
## Simulation d'équilibrage (dossier des systèmes v0, « Données et tests ») : joue des combats
## entiers, IA des deux côtés, et compte les victoires. Sert aux tests (chaque rencontre dans sa
## fourchette de victoire visée) et à l'outil `tools/sim_combat.gd`.

const MAX_TURNS: int = 400


## Joue la rencontre [param id] avec la graine [param seed_] ; renvoie le combat fini.
## [param terrain] : état de terrain du climat (data/climat/etats.json), "" = celui de la
## rencontre s'il y en a un. [param player] : joueur type de `defense.json` → `simulation`
## (esquive et parade à chaque coup ennemi) ; "" = aucune défense, comme l'équilibrage.
static func play(catalog: BattleCatalog, id: String, seed_: int,
		opening: String = "normal", terrain: String = "", player: String = "") -> Battle:
	var battle := Battle.create(catalog, id, seed_, opening)
	# Voies encore fermées à ce moment de l'histoire (en jeu : data/recit/deblocages.json).
	battle.locked.assign(catalog.encounters[id].get("verrous", []))
	# Les techniques des secrets du roi sont facultatives : l'équilibrage se fait sans elles.
	for key: String in (Unlocks.data().get("systemes", {}) as Dictionary):
		if key.begins_with("technique.") and not key in battle.locked:
			battle.locked.append(key)
	if not terrain.is_empty():
		battle.set_terrain(BattleTerrain.make(ClimateCatalog.shared(), terrain))
	var ai := BattleAI.new(battle, seed_ * 7919 + 1)
	var reflexes := RandomNumberGenerator.new()
	reflexes.seed = seed_ * 104729 + 3
	var odds: Dictionary = (BattleDefense.data().get("simulation", {}) as Dictionary).get(player, {})
	battle.start()
	while battle.outcome.is_empty() and battle.turn_count < MAX_TURNS:
		battle.next_turn()
		if battle.current != null:
			var action := ai.choose()
			var events := battle.perform(action, _defend(battle, action, odds, reflexes))
			if not events.is_empty() and events[0]["type"] == "refus":
				push_error("IA refusée : %s" % events[0]["raison"])
				break
	return battle


## Résultat tiré pour un joueur type ([param odds] : résultat → chance), "" sans défense.
static func _defend(battle: Battle, action: BattleAction, odds: Dictionary,
		reflexes: RandomNumberGenerator) -> String:
	if odds.is_empty() or not bool(BattleDefense.preview(battle, action).get("defendable", false)):
		return ""
	var roll := reflexes.randf()
	for result: String in BattleDefense.RESULTS:
		roll -= float(odds.get(result, 0.0))
		if roll < 0.0:
			return result
	return ""


## Part de victoires sur [param runs] combats (graines 1…runs), et durée moyenne en tours.
static func win_rate(catalog: BattleCatalog, id: String, runs: int,
		terrain: String = "", player: String = "") -> Dictionary:
	var wins := 0
	var turns := 0
	for i in runs:
		var battle := play(catalog, id, i + 1, "normal", terrain, player)
		wins += 1 if battle.outcome == "victoire" else 0
		turns += battle.turn_count
	return {"victoires": float(wins) / runs, "tours_moyens": float(turns) / runs}
