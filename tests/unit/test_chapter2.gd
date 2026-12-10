extends GutTest
## Chapitre 2 (dossier 01, « le guerrier des Monts »), sans écran : chaque système s'ouvre à son
## étape et dans l'ordre du dossier ; l'Allégeance de Tidiane reste silencieuse, entre +10 et
## +22, et le serment ne vient qu'à +20 ; Tchami est gagnable au niveau 10 ; les pièges ; l'équipe
## qui change par le récit ; le climat suit le chapitre de l'histoire.


func _steps(id: String) -> Array[Dictionary]:
	return StoryCatalog.shared().scene(id).steps


func _index(id: String, test: Callable) -> int:
	var steps := _steps(id)
	for i in steps.size():
		if test.call(steps[i]):
			return i
	return -1


func _pose_index(id: String, flag: String) -> int:
	return _index(id, func(s: Dictionary) -> bool:
		return s.has("pose") and (s["pose"] as Dictionary).has(flag))


func _combat_index(id: String, group: String) -> int:
	return _index(id, func(s: Dictionary) -> bool:
		return str(s.get("evenement", "")) == "combat" and str(s.get("groupe", "")) == group)


func test_each_system_opens_in_its_scene_and_step() -> void:
	var expected := {"maitrise": "ch2_02_maitrise", "sabre": "ch2_03_ramata", "masse": "ch2_04_forge",
		"feu": "ch2_05_feu", "commandement": "ch2_06_cercle", "changer": "ch2_07_alerte"}
	for key: String in expected:
		assert_gt(_pose_index(expected[key], "deblocage." + key), -1, "%s ouvre %s" % [expected[key], key])
		for id in StoryCatalog.scene_ids():
			if id.begins_with("ch2_") and id != expected[key]:
				assert_eq(_pose_index(id, "deblocage." + key), -1, "%s n'ouvre pas %s" % [id, key])
	assert_gt(_pose_index("ch2_02_maitrise", "deblocage.maitrise"), _combat_index("ch2_02_maitrise", "maitrise"),
		"« Montre-moi » avant la Maîtrise")
	assert_lt(_pose_index("ch2_05_feu", "deblocage.feu"), _combat_index("ch2_05_feu", "feu"),
		"le Feu avant les mannequins")


func test_every_new_system_has_its_unlock_flag() -> void:
	for key in ["arme.sabre", "arme.masse", "impregnation.feu", "posture.commandement", "changer"]:
		assert_has(Unlocks.locked({"prologue.fini": true, "chapitre1.fini": true}), key)


func test_tidiane_allegiance_is_silent_and_bounded() -> void:
	var gains := 0
	for id in StoryCatalog.scene_ids():
		if not id.begins_with("ch1_") and not id.begins_with("ch2_"):
			continue
		for step in _steps(id):
			if step.has("ajoute"):
				gains += int((step["ajoute"] as Dictionary).get("allegeance.tidiane", 0))
			if id.begins_with("ch2_"):
				for key in ["dit", "notification", "objectif"]:
					assert_false(str(step.get(key, "")).to_lower().contains("allégeance"), id)
	assert_between(10 + gains, 20, 22, "+10 au départ, +22 au plus à la Passe (dossier 01, section 8)")


func test_the_oath_needs_twenty() -> void:
	assert_false(StoryScene.holds("allegeance.tidiane>=20", {"allegeance.tidiane": 18}))
	assert_true(StoryScene.holds("allegeance.tidiane>=20", {"allegeance.tidiane": 20}))
	assert_true(StoryScene.holds("allegeance.tidiane >= 20", {"allegeance.tidiane": 22}))
	assert_false(StoryScene.holds("allegeance.tidiane>=20", {}), "absent = 0")
	assert_true(StoryScene.holds("!allegeance.tidiane>=20", {"allegeance.tidiane": 14}))
	var jump := _index("ch2_fin", func(s: Dictionary) -> bool: return s.get("aller", "") == "ami")
	var oath := _pose_index("ch2_fin", "serment.tidiane")
	assert_eq(str(_steps("ch2_fin")[jump].get("si", "")), "!allegeance.tidiane>=20")
	assert_gt(oath, jump, "le serment seulement après le saut des moins de +20")


func test_the_end_closes_the_chapter() -> void:
	assert_gt(_pose_index("ch2_fin", "chapitre2.fini"), -1)
	assert_eq(str(Chapters.current({"chapitre1.fini": true}).get("id", "")), "chapitre2")


func test_tchami_can_be_beaten_at_level_ten() -> void:
	# Un joueur qui a tout fui arrive au moins au niveau 10 : le combat reste gagnable.
	for id in ["ch2_tchami_engages", "ch2_tchami_abri"]:
		var levels := {"kame": 10, "tidiane_guerrier": 10, "ela": 10, "boue": 10, "eleve_allie": 10}
		var wins := 0
		for seed_ in range(1, 41):
			var b := Battle.create(BattleCatalog.shared(), id, seed_, "normal", {}, levels)
			var ai := BattleAI.new(b, seed_ * 7919 + 1)
			b.start()
			while b.outcome.is_empty() and b.turn_count < BattleSim.MAX_TURNS:
				b.next_turn()
				if b.current != null:
					b.perform(ai.choose())
			wins += 1 if b.outcome == "victoire" else 0
		assert_gt(wins, 4, "%s au niveau 10 : %d victoires sur 40" % [id, wins])


func test_every_chapter_two_fight_is_won_by_the_bot_seed() -> void:
	for id: String in BattleCatalog.shared().encounters:
		if not id.begins_with("ch2_") or id.ends_with("_engages"):
			continue
		var b := BattleSim.play(BattleCatalog.shared(), id, 1, "normal")
		assert_eq(b.outcome, "victoire", id)


func test_a_trap_springs_on_a_close_blow_but_not_from_afar() -> void:
	var b := Battle.create(BattleCatalog.shared(), "ch2_chasseurs_1_abri", 1)
	b.start()
	var kame: Combatant = b.side_of(Combatant.ALLY)[0]
	var foe: Combatant = b.side_of(Combatant.ENEMY)[0]
	var events: Array[Dictionary] = []
	b.status.apply(foe, kame, "piege", 1.0, events)
	var before := kame.hp
	b.resolver.use(kame, "frapper_lance", [foe.uid] as Array[String], events)
	assert_eq(kame.hp, before, "la lance frappe de loin")
	assert_true(kame.has_effect("piege"))
	kame.weapons.append("sabre")
	b.resolver.use(kame, "frapper_sabre", [foe.uid] as Array[String], events)
	assert_eq(kame.hp, before - roundi(kame.max_hp * 0.12), "le sabre déclenche le piège")
	assert_false(kame.has_effect("piege"), "un piège ne sert qu'une fois")


func test_party_events_join_leave_and_teach() -> void:
	var party := PartyState.defaults()
	var progress := PartyProgress.new()
	party.set_member_value("kame", "xp", progress.rules.xp_for(10))
	assert_true(PartyEvents.apply(party, "rejoint", {"combattant": "ela", "niveau_relatif": -3}, progress))
	assert_true(party.has_member("ela"))
	assert_eq(progress.level(party, "ela"), 7)
	assert_false(PartyEvents.apply(party, "rejoint", {"combattant": "ela"}, progress), "déjà là")
	assert_false(PartyEvents.apply(party, "rejoint", {"combattant": "inconnu"}, progress))
	var xp := progress.xp(party, "ela")
	assert_true(PartyEvents.apply(party, "experience", {"combattants": ["ela", "boue"], "xp": 400}, progress))
	assert_eq(progress.xp(party, "ela"), xp + 400)
	assert_true(PartyEvents.apply(party, "quitte", {"combattant": "ela"}, progress))
	assert_false(party.has_member("ela"))
	assert_false(PartyEvents.apply(party, "quitte", {"combattant": "kame"}, progress), "jamais le chef")


func test_the_mountains_change_season_with_the_story() -> void:
	var catalog := ClimateCatalog.shared()
	var block := {"region": "monts_voiles", "chapitre": 1}
	assert_eq(PlaceClimate.chapter_of(catalog, "monts_voiles", block, {"prologue.fini": true}), 1)
	assert_eq(PlaceClimate.chapter_of(catalog, "monts_voiles", block,
		{"prologue.fini": true, "chapitre1.fini": true}), 2, "saison sèche au chapitre 2")
	assert_eq(PlaceClimate.chapter_of(catalog, "capitale", {"region": "capitale", "chapitre": 0},
		{"prologue.fini": true, "chapitre1.fini": true}), 0, "une région sans ce chapitre garde le sien")
