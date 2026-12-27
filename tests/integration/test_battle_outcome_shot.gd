extends GutTest
## Point 82 : plan de fin selon l'issue, sur les bons corps.


func _stage() -> Array:
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(battle)
	return [stage, battle]


func test_victory_frames_the_standing_winners_and_defeat_the_fallen_team() -> void:
	var made := _stage()
	var stage: BattleStage = made[0]
	var battle: Battle = made[1]
	var allies := battle.side_of(Combatant.ALLY)
	var win := BattleOutcomeShot.plan(stage, battle, "victoire")
	assert_eq(String(win.plan), "victoire")
	if allies.size() > 1:
		allies[1].hp = 0
		var alone := BattleOutcomeShot.plan(stage, battle, "victoire")
		assert_almost_eq((alone.foyer as Vector3).distance_to(stage.home_of(allies[0].uid).origin), 0.0, 0.01,
			"un allié à terre ne compte pas parmi les vainqueurs")
	var loss := BattleOutcomeShot.plan(stage, battle, "defaite")
	assert_eq(String(loss.plan), "chute")
	assert_true(BattleOutcomeShot.plan(stage, battle, "fuite").is_empty())


func test_a_stopped_lesson_does_not_frame_a_fall_or_claim_the_hero_is_down() -> void:
	var made := _stage()
	var stage: BattleStage = made[0]
	var battle: Battle = made[1]
	battle.moments.training = true
	battle.moments.training_stopped = true
	battle.outcome = "defaite"
	assert_true(BattleOutcomeShot.plan(stage, battle, "defaite").is_empty())
	var panel := ResultsPanel.create(battle.results(), battle.catalog, [])
	add_child_autofree(panel)
	var words := panel.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
	assert_has(words, I18n.t("EXERCICE TERMINÉ"))
	assert_does_not_have(words, I18n.t("À TERRE"))
	assert_does_not_have(words, I18n.t("DÉFAITE"))
	battle.moments.training_stopped = false
	assert_eq(BattleOutcomeShot.plan(stage, battle, "defaite").get("plan"), "chute",
		"les autres défaites, même scénarisées, gardent leur présentation")


func test_palace_conclusions_skip_celebration_but_keep_real_defeats() -> void:
	for encounter:String in ["ch14_essomba_1", "ch14_essomba_2", "ch14_essomba_couronnement", "ch14_essomba_prix_fort", "ch14_essomba_exil"]:
		var battle:=Battle.create(BattleCatalog.shared(),encounter,17)
		assert_true(BattleOutcomeShot.quiet(battle,"victoire"),encounter)
		assert_eq(BattleOutcomeShot.quiet(battle,"defaite"),encounter=="ch14_essomba_exil",encounter+": une vraie défaite reste visible")
		assert_false(BattleOutcomeShot.quiet(battle,"fuite"))
	var ordinary:=Battle.create(BattleCatalog.shared(),"essai_gardes",17)
	assert_false(BattleOutcomeShot.quiet(ordinary,"victoire"))
	assert_false(BattleOutcomeShot.quiet(ordinary,"defaite"))


func test_written_conclusion_finishes_without_interactive_results_and_keeps_rewards() -> void:
	var party:=Boot.debug_state("chapitre14_palais_region").party
	var scene:=BattleScene.create("ch14_essomba_prix_fort",17,"normal",false,60.0,party,14)
	scene.teach=false
	scene.battle.outcome="victoire"
	add_child_autofree(scene)
	watch_signals(scene)
	for i in 900:
		if get_signal_emit_count(scene,"finished")>0:break
		await wait_physics_frames(1)
	assert_signal_emitted(scene,"finished","le récit reprend sans toucher au bilan")
	if get_signal_emit_count(scene,"finished")>0:
		var result:Dictionary=get_signal_parameters(scene,"finished")[0]
		assert_has(result,"progression","les récompenses restent attribuées")
		assert_has(result,"sac_utilise","le sac reste réglé")
	assert_eq(scene.hud.find_children("*","ResultsPanel",true,false).size(),0)
	for ally:Combatant in scene.battle.side_of(Combatant.ALLY):
		var model:=scene.stage.figure(ally.uid) as CharacterModel
		if model!=null:
			assert_false(model.player.assigned_animation.ends_with("/"+CombatClips.clip_of("victoire")),"aucune pose triomphante")


func test_the_last_dog_follows_the_first_pack_without_celebration_or_lost_rewards() -> void:
	var entry: Dictionary = BattleCatalog.shared().encounters.ch3_meute_1
	var original: Dictionary = entry.duplicate(true)
	var outputs: Array[Dictionary] = []
	for quiet: bool in [false,true]:
		entry.sortie_recit = quiet
		for player: AudioStreamPlayer in Audio._pool:
			player.stop()
			player.stream = null
		var state := Boot.debug_state("chapitre3_region")
		HeroSwitch.sync(state)
		var party := state.party
		party.add_member("ndeye")
		party.add_member("tano")
		assert_eq(party.chief,"sika")
		var scene := BattleScene.create("ch3_meute_1",17,"normal",not quiet,60.,party,3)
		scene.teach = false
		scene.battle.outcome = "victoire"
		add_child(scene)
		watch_signals(scene)
		for frame in 900:
			if get_signal_emit_count(scene,"finished")>0: break
			await wait_physics_frames(1)
		assert_signal_emitted(scene,"finished","la scène de récit reprend automatiquement")
		if get_signal_emit_count(scene,"finished")>0:
			var result: Dictionary = get_signal_parameters(scene,"finished")[0]
			outputs.append({"result":result.duplicate(true),"party":party.to_dict()})
			if quiet:
				assert_eq(scene.hud.find_children("*","ResultsPanel",true,false).size(),0)
				var fanfare := str(Audio.catalog.music(Audio.catalog.battle_ending("victoire")).get("fichier",""))
				for player: AudioStreamPlayer in Audio._pool:
					assert_false(player.playing and player.stream != null and player.stream.resource_path == fanfare,"pas de jingle triomphant avant la morsure")
				for ally: Combatant in scene.battle.side_of(Combatant.ALLY):
					var model := scene.stage.figure(ally.uid) as CharacterModel
					if model != null: assert_false(model.player.assigned_animation.ends_with("/"+CombatClips.clip_of("victoire")))
		scene.free()
	entry.clear()
	entry.merge(original,true)
	assert_eq(outputs.size(),2)
	if outputs.size()==2:
		for field: String in ["experience","progression","sac_utilise"]:
			assert_true(JSON.stringify(outputs[0].result[field]) == JSON.stringify(outputs[1].result[field]),field+": gains identiques avec ou sans célébration")
		assert_true(JSON.stringify(outputs[0].party) == JSON.stringify(outputs[1].party),"aucun coût caché à la reprise directe du récit")
