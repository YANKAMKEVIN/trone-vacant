extends GutTest
## Mode histoire (manque 9) : règles de `data/battle/difficulte.json`, réglage du joueur, effet
## sur les dégâts, les fenêtres, l'annonce et la défaite ([BattleDifficulty]).


func before_each() -> void:
	BattleScene.forced_difficulty = ""


func after_each() -> void:
	BattleScene.forced_difficulty = ""


func test_data_offers_story_and_normal_with_normal_by_default() -> void:
	assert_eq(BattleDifficulty.ids(), ["normale", "histoire"] as Array[String])
	assert_eq(BattleDifficulty.default_id(), "normale")
	var options := PlayerSettings.option_ids("difficulte")
	assert_eq(options.size(), BattleDifficulty.ids().size(), "chaque mode a son bouton dans les Réglages")
	for id in options:
		assert_true(id in BattleDifficulty.ids(), "bouton %s sans règle" % id)
	assert_eq(PlayerSettings.defaults().difficulty, "normale", "Normal au premier lancement [D]")


func test_normal_changes_nothing() -> void:
	assert_eq(BattleDifficulty.damage_taken("normale"), 1.0)
	assert_eq(BattleDifficulty.window_scale("normale"), 1.0)
	assert_eq(BattleDifficulty.lead_scale("normale"), 1.0)
	assert_false(BattleDifficulty.resumes("normale"))


func test_story_is_gentler_on_every_rule() -> void:
	assert_lt(BattleDifficulty.damage_taken("histoire"), 1.0, "dégâts reçus réduits")
	assert_gt(BattleDifficulty.window_scale("histoire"), 1.0, "fenêtres élargies")
	assert_gt(BattleDifficulty.lead_scale("histoire"), 1.0, "coups annoncés plus tôt")
	assert_true(BattleDifficulty.resumes("histoire"), "la défaite reprend sur place")
	assert_gt(BattleDifficulty.hp_floor("histoire"), 0.0)


func test_unknown_id_falls_back_to_default() -> void:
	assert_eq(BattleDifficulty.damage_taken("cauchemar"), 1.0)
	assert_eq(BattleDifficulty.damage_taken(""), 1.0)
	assert_false(BattleDifficulty.resumes("cauchemar"))


func test_read_lead_is_longer_in_story_and_keeps_the_minimum() -> void:
	var normal := BattleDifficulty.read_lead("normale", 0.6, 0.45, 2.0)
	assert_almost_eq(normal, 0.45, 0.0001, "×2 : le plancher de defense.json")
	var story := BattleDifficulty.read_lead("histoire", 0.6, 0.45, 2.0)
	assert_almost_eq(story, 0.45 * BattleDifficulty.lead_scale("histoire"), 0.0001)
	assert_almost_eq(BattleDifficulty.read_lead("histoire", 0.6, 0.45, 1.0),
		0.6 * BattleDifficulty.lead_scale("histoire"), 0.0001)


func test_wider_window_turns_a_late_parry_into_a_parry() -> void:
	var windows: Dictionary = BattleDefense.data().get("fenetres_s", {})
	var latency := float(BattleDefense.data().get("latence_s", 0.0))
	var off := float(windows["parade"]) * 1.2 + latency
	assert_eq(BattleDefense.judge("parade", off, BattleDifficulty.window_scale("normale")), "rate")
	assert_eq(BattleDefense.judge("parade", off, BattleDifficulty.window_scale("histoire")), "parade")
	var dodge := float(windows["esquive"]) * 1.2 + latency
	assert_eq(BattleDefense.judge("esquive", dodge, BattleDifficulty.window_scale("histoire")), "esquive")


func test_apply_lowers_enemy_damage_and_keeps_the_id() -> void:
	var catalog := BattleCatalog.shared()
	var normal := Battle.create(catalog, "essai_gardes", 1)
	var story := Battle.create(catalog, "essai_gardes", 1)
	BattleDifficulty.apply(normal, "normale")
	BattleDifficulty.apply(story, "histoire")
	assert_eq(normal.difficulty, "normale")
	assert_eq(story.difficulty, "histoire")
	assert_almost_eq(story.enemy_damage, normal.enemy_damage * BattleDifficulty.damage_taken("histoire"), 0.0001)
	var odd := Battle.create(catalog, "essai_gardes", 1)
	BattleDifficulty.apply(odd, "cauchemar")
	assert_eq(odd.difficulty, "normale", "id inconnu : le mode par défaut")


func test_training_stays_as_written() -> void:
	var drill := Battle.create(BattleCatalog.shared(), "ch1_tidiane_1", 1)
	var before := drill.enemy_damage
	BattleDifficulty.apply(drill, "histoire")
	assert_eq(drill.difficulty, "normale")
	assert_eq(drill.enemy_damage, before)


func test_story_mode_hits_softer_in_a_real_fight() -> void:
	var dealt := {}
	for id in ["normale", "histoire"]:
		var b := Battle.create(BattleCatalog.shared(), "essai_gardes", 7)
		BattleDifficulty.apply(b, id)
		b.start()
		var ai := BattleAI.new(b, 3)
		var total := 0
		var guard := 0
		while b.outcome.is_empty() and guard < 40:
			guard += 1
			b.next_turn()
			if b.current == null:
				break
			var action := BattleAction.make("defendre", b.current.uid) if b.current.is_ally() \
				else ai.choose()
			for e: Dictionary in b.perform(action):
				if e.type == "degats" and b.find(e.uid) != null and b.find(e.uid).is_ally():
					total += int(e.montant)
		dealt[id] = total
	assert_gt(int(dealt["normale"]), 0, "les gardes frappent")
	assert_lt(int(dealt["histoire"]), int(dealt["normale"]), "moins de dégâts reçus en histoire")


func test_results_carry_the_difficulty() -> void:
	var b := Battle.create(BattleCatalog.shared(), "essai_gardes", 1)
	BattleDifficulty.apply(b, "histoire")
	assert_eq(b.results().get("difficulte"), "histoire")


func test_resumes_after_only_real_story_defeats() -> void:
	assert_true(BattleDifficulty.resumes_after({"resultat": "defaite", "difficulte": "histoire"}))
	assert_false(BattleDifficulty.resumes_after({"resultat": "defaite", "difficulte": "normale"}))
	assert_false(BattleDifficulty.resumes_after({"resultat": "victoire", "difficulte": "histoire"}))
	assert_false(BattleDifficulty.resumes_after({"resultat": "defaite", "difficulte": "histoire",
		"entrainement": true}))
	assert_false(BattleDifficulty.resumes_after({"resultat": "defaite"}))


func test_story_defeat_keeps_the_team_and_lifts_low_hp() -> void:
	var party := PartyState.defaults()
	party.set_member_value("kame", "pv", 3)
	BattleHealth.settle(party, {"resultat": "defaite", "difficulte": "histoire",
		"equipe": [{"id": "kame", "pv": 0, "pv_max": 100}]})
	assert_eq(party.member_value("kame", "pv"), ceili(100 * BattleDifficulty.hp_floor("histoire")))
	party.set_member_value("kame", "pv", 90)
	BattleHealth.settle(party, {"resultat": "defaite", "difficulte": "histoire",
		"equipe": [{"id": "kame", "pv": 0, "pv_max": 100}]})
	assert_eq(party.member_value("kame", "pv"), 90, "des PV d'avant le combat plus hauts restent")
	BattleHealth.settle(party, {"resultat": "defaite", "difficulte": "normale",
		"equipe": [{"id": "kame", "pv": 0, "pv_max": 100}]})
	assert_eq(party.member_value("kame", "pv"), 90, "normal : la sauvegarde reviendra, rien n'est écrit")


func test_settings_round_trip_and_wrong_value() -> void:
	var s := PlayerSettings.defaults()
	assert_true(s.set_choice("difficulte", "histoire"))
	assert_false(s.set_choice("difficulte", "cauchemar"))
	var back := PlayerSettings.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	assert_eq(back.difficulty, "histoire")
	assert_eq(PlayerSettings.from_dict({"difficulte": "cauchemar"}).difficulty, "normale")
	assert_eq(PlayerSettings.from_dict({"difficulte": 2}).difficulty, "normale")


func test_scene_uses_settings_for_the_player_and_normal_for_bots() -> void:
	var before := Settings.values.difficulty
	Settings.values.difficulty = "histoire"
	assert_eq(BattleScene.difficulty_for(false), "histoire")
	assert_eq(BattleScene.difficulty_for(true), "normale", "les bots ne lisent pas les Réglages")
	BattleScene.forced_difficulty = "histoire"
	assert_eq(BattleScene.difficulty_for(true), "histoire", "--difficulte= impose le mode")
	Settings.values.difficulty = before


func test_scene_applies_the_mode_before_the_fight() -> void:
	BattleScene.forced_difficulty = "histoire"
	var scene := BattleScene.create("essai_gardes", 3, "normal", true, 60.0)
	assert_eq(scene.battle.difficulty, "histoire")
	scene.stage.free()
	scene.free()


func test_launch_option() -> void:
	assert_eq(LaunchOptions.parse(["--difficulte=histoire"]).difficulty, "histoire")
	var bad := LaunchOptions.parse(["--difficulte=cauchemar"])
	assert_eq(bad.difficulty, "")
	assert_eq(bad.unknown, ["--difficulte=cauchemar"] as Array[String])
	assert_true(LaunchOptions.is_ours("--difficulte=histoire"))
