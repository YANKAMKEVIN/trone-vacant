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
		"entrainement": battle.moments.training, "experience": battle.experience(),
		"rendus": battle.surrendered()}
	if battle.tactics.active():
		out["tactique"] = battle.tactics.report()
	return out
