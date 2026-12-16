class_name BattleReport
extends RefCounted
## Bilan sans effet sur la partie : la présentation choisit de le conserver.


static func results(battle: Battle) -> Dictionary:
	var party: Array[Dictionary] = []
	var fallen: Array[String] = []
	for c in battle.side_of(Combatant.ALLY, true):
		var hp := maxi(1, c.hp) if battle.outcome == "victoire" else c.hp
		party.append({"id": c.base_id, "pv": hp, "pv_max": c.max_hp})
		if c.fell and not fallen.has(c.base_id):
			fallen.append(c.base_id)
	var out := {"resultat": battle.outcome, "tours": battle.turn_count, "equipe": party,
		"objets": battle.items,
		"bestiaire": battle.bestiary, "tombes": fallen, "decisions": battle.log,
		"entrainement": battle.moments.training, "difficulte": battle.difficulty,
		"experience": battle.experience(),
		"rendus": battle.surrendered(), "ennemis": enemies(battle)}
	# Tenir face à un adversaire encore debout n'annonce pas sa défaite dans le récit.
	var held := battle.outcome == "victoire" and battle.moments.held(battle.turn_count) \
		and not battle.objective.won() and battle.side_of(Combatant.ENEMY).any(
			func(c: Combatant) -> bool: return c.is_up())
	if held:
		out["objectif_tenu"] = true
		out["objectif_nom"] = battle.moments.hold_label
	if battle.tactics.active():
		out["tactique"] = battle.tactics.report()
	return out


## Ennemis venus sur le terrain (un renfort jamais appelé n'y est pas) : `{id, vaincu}`. Vaincu :
## tombé, rendu, ou tenu jusqu'au bout d'une épreuve gagnée (« tenir », inabattable) ; pas
## après une fuite vers la sortie ni quand seule une chaîne d'ennemis gagnait le combat.
static func enemies(battle: Battle) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var held := battle.outcome == "victoire" and not battle.objective.escaped \
		and battle.objective.chain.is_empty()
	for c in battle.side_of(Combatant.ENEMY):
		out.append({"id": c.base_id, "vaincu": not c.is_up() or c.surrendered or held})
	return out
