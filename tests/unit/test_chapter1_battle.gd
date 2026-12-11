extends GutTest
## Combats du chapitre 1 (dossier 01) : systèmes fermés tant que l'histoire ne les a pas
## ouverts, combats d'entraînement, l'épreuve de la brume (tenir jusqu'à l'aube, un léopard qu'on
## ne tue pas, la torche et sa faiblesse au feu), alliés tombés, miséricorde.

const AFTER_PROLOGUE: Dictionary = {"prologue.fini": true}


func _battle(id: String, locked: Array[String] = [], seed_: int = 3) -> Battle:
	var b := Battle.create(BattleCatalog.shared(), id, seed_)
	b.locked = locked
	b.start()
	b.next_turn()
	while b.current != null and not b.current.is_ally():
		b.perform(BattleAI.new(b, 1).choose())
		b.next_turn()
	return b


func test_nothing_is_locked_before_the_end_of_the_prologue() -> void:
	assert_eq(Unlocks.locked({}), ["technique.garde_lointaine", "technique.etreinte",
		"technique.pique_aigle", "technique.lien_vital", "technique.dernier_mur",
		"technique.grele_de_pierres", "technique.veille_de_la_source", "technique.brume_du_lac",
		"technique.lame_du_fourneau", "technique.crue_montante", "technique.racines_du_couvert",
		"technique.charge_du_berger"] as Array[String],
		"le combat du prologue reste tel quel (seuls les secrets du roi, les Appels de Sika et les techniques de fin restent à apprendre)")


func test_everything_is_locked_after_the_prologue_until_the_story_opens_it() -> void:
	var locked := Unlocks.locked(AFTER_PROLOGUE)
	for key in ["defendre", "objets", "arme.lance", "posture.assaut", "arme.sabre", "changer"]:
		assert_has(locked, key)
	var opened := AFTER_PROLOGUE.duplicate()
	opened[Unlocks.flag_of("defendre")] = true
	opened[Unlocks.flag_of("posture.assaut")] = true
	locked = Unlocks.locked(opened)
	assert_does_not_have(locked, "defendre")
	assert_does_not_have(locked, "posture.assaut")
	assert_has(locked, "objets")


func test_locked_systems_are_refused_and_hidden() -> void:
	var b := _battle("ch1_tidiane_2", Unlocks.locked(AFTER_PROLOGUE))
	var kame := b.current
	assert_eq(kame.base_id, "kame")
	var refused := b.perform(BattleAction.make("defendre", kame.uid))
	assert_eq(refused[0]["type"], "refus")
	assert_eq(refused[0]["raison"], "Pas encore appris.")
	assert_eq(b.perform(BattleAction.make("posture", kame.uid, "assaut"))[0]["type"], "refus")
	assert_eq(b.perform(BattleAction.make("objet", kame.uid, "baume", [kame.uid]))[0]["type"], "refus")
	var menu := BattleMenu.new(b)
	var ids := menu.commands(kame).map(func(c: Dictionary) -> String: return c["id"])
	assert_does_not_have(ids, "objets", "le sac n'existe pas encore pour le joueur")
	assert_eq(menu.entries(kame, "posture").filter(func(e: Dictionary) -> bool:
		return e["id"] in ["assaut", "commandement", "sabre", "masse"]).size(), 0)


func test_opened_systems_are_offered() -> void:
	var flags := AFTER_PROLOGUE.duplicate()
	for key in ["defendre", "objets", "arme.lance", "posture.assaut"]:
		flags[Unlocks.flag_of(key)] = true
	var b := _battle("ch1_tidiane_2", Unlocks.locked(flags))
	var menu := BattleMenu.new(b)
	var ids := menu.commands(b.current).map(func(c: Dictionary) -> String: return c["id"])
	assert_has(ids, "objets")
	assert_has(menu.entries(b.current, "posture").map(func(e: Dictionary) -> String: return e["id"]), "assaut")
	assert_eq(b.perform(BattleAction.make("defendre", b.current.uid))[0]["type"], "defendre")


func test_ally_ai_never_uses_a_locked_bag() -> void:
	var locked := Unlocks.locked(AFTER_PROLOGUE)
	locked.erase("defendre")
	var b := Battle.create(BattleCatalog.shared(), "ch1_eclaireurs_3", 4)
	b.locked = locked
	b.start()
	var ai := BattleAI.new(b, 9)
	while b.outcome.is_empty() and b.turn_count < 200:
		b.next_turn()
		if b.current != null:
			var events := b.perform(ai.choose())
			assert_ne(events[0]["type"], "refus", "l'IA respecte les systèmes fermés")
	assert_false(b.log.any(func(d: Dictionary) -> bool: return d["kind"] == "objet"))


func test_the_first_duel_is_a_training_loss_without_consequence() -> void:
	var b := BattleSim.play(BattleCatalog.shared(), "ch1_tidiane_1", 1)
	assert_eq(b.outcome, "defaite", "Tidiane bat Kamé une fois")
	var results := b.results()
	assert_true(results["entrainement"])
	assert_has(results["tombes"], "kame")
	assert_gt(b.find("tidiane_eleve").hp, 0, "Tidiane ne tombe pas au premier duel")


func test_the_leopard_cannot_be_killed() -> void:
	var b := Battle.create(BattleCatalog.shared(), "ch1_leopard", 2)
	b.start()
	var leopard := b.find("leopard_brumes")
	b.resolver.hurt(leopard, 99999, b.find("kame"), [] as Array[Dictionary])
	assert_eq(leopard.hp, 1, "il recule, il ne meurt pas")
	assert_true(leopard.is_up())
	for seed_ in 30:
		var fight := BattleSim.play(BattleCatalog.shared(), "ch1_leopard", seed_ + 1)
		assert_true(fight.find("leopard_brumes").is_up())


func test_holding_until_dawn_wins_the_trial() -> void:
	var b := BattleSim.play(BattleCatalog.shared(), "ch1_leopard", 1)
	assert_eq(b.outcome, "victoire")
	assert_eq(b.turn_count, b.moments.hold_turns, "l'aube arrive au dernier tour à tenir")
	assert_eq(HoldCounter.text_for("Jusqu'à l'aube", 3, 16), "JUSQU'À L'AUBE · 3 / 16")


func test_the_torch_is_lent_and_burns_the_beasts() -> void:
	var b := _battle("ch1_leopard")
	var kame := b.find("kame")
	assert_eq(kame.weapon, "torche")
	assert_has(kame.weapons, "torche", "on peut reprendre la torche après la lance")
	var leopard := b.find("leopard_brumes")
	var events := b.perform(BattleAction.make("technique", kame.uid, "frapper_torche", [leopard.uid]))
	assert_true(events.any(func(e: Dictionary) -> bool: return e["type"] == "faiblesse"),
		"la faiblesse au feu se révèle")
	assert_true(events.any(func(e: Dictionary) -> bool: return e["type"] == "recul"),
		"la flamme le fait reculer dans la file")


func test_mercy_is_only_kept_without_the_spear() -> void:
	var gentle: Array = [{"kind": "technique", "id": "frapper_torche"}, {"kind": "objet", "id": "baume"}]
	var harsh: Array = gentle + [{"kind": "technique", "id": "percee"}]
	var spear := ["frapper_lance", "percee", "balayage"]
	assert_false(BattleScript.used_any(gentle, spear))
	assert_true(BattleScript.used_any(harsh, spear))


func test_every_chapter_one_fight_is_won_by_the_bot_seed() -> void:
	# Le bot joue chaque combat avec la graine 1 (EncounterField.autoplay), lancé par la scène
	# (ouverture normale) ou de face sur le sentier : il doit le gagner, sauf le premier duel,
	# perdu par l'histoire. Une embuscade peut se perdre (on reprend à la dernière sauvegarde).
	for id: String in BattleCatalog.shared().encounters:
		if not id.begins_with("ch1_"):
			continue
		for opening in ["normal", "avantage"]:
			var b := BattleSim.play(BattleCatalog.shared(), id, 1, opening)
			assert_eq(b.outcome, "defaite" if id == "ch1_tidiane_1" else "victoire", "%s (%s)" % [id, opening])
