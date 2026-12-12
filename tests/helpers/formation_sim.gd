extends RefCounted
## Politiques simples de revue : aucune défense active ni bonus de timing.


static func play(strategy: String, seed_: int) -> Battle:
	var b := Battle.create(PracticeCatalog.make("formation"), "pratique", seed_)
	b.momentum.configure()
	var ai := BattleAI.new(b, seed_ * 7919 + 1)
	b.start()
	for i in 200:
		b.next_turn()
		if b.current == null:
			break
		var action := ai.choose() if not b.current.is_ally() else choose(b, ai, strategy)
		var events := b.perform(action)
		assert(events[0].type != "refus", "politique refusée")
	return b


static func choose(b: Battle, ai: BattleAI, strategy: String) -> BattleAction:
	var c := b.current
	var care := ai.choose()
	if care.kind == "objet" or care.id in ["soin", "eveil", "lien_vital"]:
		return care
	if strategy == "zone":
		var area := "cercle_de_lance" if c.base_id == "kame" else "foudre_en_chaine"
		if b.rules.technique_reason(c, area).is_empty():
			var targets: Array[String] = []
			if area == "foudre_en_chaine":
				targets.append(b.targeting.choices(c, b.catalog.technique(area))[0].uid)
			return BattleAction.make("technique", c.uid, area, targets)
	if strategy == "meneur" and b.tactics.prepared.has("pratique_meneur"):
		for id in ["lance_d_orage", "cercle_de_lance", "foudre_en_chaine"]:
			if b.rules.technique_reason(c, id).is_empty():
				var pool := b.targeting.choices(c, b.catalog.technique(id))
				var targets: Array[String] = []
				if not pool.is_empty():
					targets.append("pratique_meneur")
				return BattleAction.make("technique", c.uid, id, targets)
	var order: Array[String] = ["pratique_gardien", "pratique_tireur", "pratique_meneur"]
	if strategy == "meneur":
		order = ["pratique_meneur", "pratique_tireur", "pratique_gardien"]
	for uid in order:
		var enemy := b.find(uid)
		if not enemy.is_fighting():
			continue
		for id in (["foudre", c.strike_technique()] if c.base_id == "alma" else
				[c.strike_technique()]):
			var a := BattleAction.make("technique", c.uid, id, [uid])
			if b.rules.check(a).is_empty():
				return a
	return care
