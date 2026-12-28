extends GutTest
## Un participant ne reste pas aussi dans le décor pendant que son corps de combat agit.

var _flags: Dictionary


func before_each() -> void:
	_flags = HeroNames.flags


func after_each() -> void:
	HeroNames.flags = _flags


func _place(id: String, flags: Dictionary) -> Place:
	var state := GameState.new()
	state.place = id
	state.position = Vector3(0, 0, 10)
	state.flags = flags
	ChapterCards.mark_seen(state.flags)
	HeroNames.flags = state.flags
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(5)
	return place


func test_tidiane_yields_to_his_training_body_while_sekou_keeps_watching() -> void:
	var place := await _place("cour_armes", {"prologue.fini": true, "ch1.etape": "cour", "recit.ch1_03_cour": true})
	var field := place.get_node("Rencontres") as EncounterField
	field.autoplay = true
	assert_true(place.story.cast.shows("tidiane"))
	field.engage(field.group("tidiane_1"), "normal")
	assert_false(place.story.cast.shows("tidiane"), "aucun second Tidiane au bord du duel")
	assert_true(place.story.cast.shows("sekou"), "le maître reste témoin")
	var enemy := field.battle_scene.battle.find("tidiane_eleve")
	assert_not_null(field.battle_scene.stage.figure(enemy.uid), "le vrai corps du duel est présent")
	place.story.cast.restore_after_battle()
	assert_true(place.story.cast.shows("tidiane"), "son corps narratif revient après le bilan")


func test_fatou_yields_to_her_ally_body_while_alma_remains_at_the_gate() -> void:
	var place := await _place("jardins_fleuve", {"eclairage": "nuit", "prologue.en_cours": true})
	var field := place.get_node("Rencontres") as EncounterField
	field.autoplay = true
	assert_true(place.story.cast.shows("fatou"))
	field.engage(field.guards[0], "normal")
	assert_false(place.story.cast.shows("fatou"), "les alliés ne sont pas dupliqués non plus")
	assert_true(place.story.cast.shows("alma"), "Alma reste témoin de son éclair involontaire")
	var ally := field.battle_scene.battle.find("fatou")
	assert_not_null(field.battle_scene.stage.figure(ally.uid))


func _yields(place: Place, group_id: String, people: Array[String]) -> void:
	var field := place.get_node("Rencontres") as EncounterField
	var group := field.group(group_id)
	assert_false(group.is_empty(), group_id + " : rencontre réelle")
	if group.is_empty(): return
	for who in people:
		assert_true(place.story.cast.shows(who), who + " présent avant le combat")
	place.story.cast.suspend_for_battle(group)
	for who in people:
		assert_false(place.story.cast.shows(who), who + " ne doit pas rester en double")
	place.story.cast.restore_after_battle()
	for who in people:
		assert_true(place.story.cast.shows(who), who + " revient pour la suite du récit")


func test_source_training_profiles_yield_their_actual_story_bodies() -> void:
	var place := await _place("source_region", {"heros": "sika", "ch3.etape": "exercice"})
	for who in ["ndeye", "tano", "ahou"]:
		_yields(place, who, [who] as Array[String])


func test_adult_tidiane_yields_during_the_commandment_exercise() -> void:
	var place := await _place("monts_region", {"prologue.fini": true, "chapitre1.fini": true,
		"ch2.etape": "commandement"})
	_yields(place, "exercice", ["tidiane"] as Array[String])


func test_both_perspectives_of_the_twins_duel_have_one_body_per_opponent() -> void:
	for hero in ["kame", "sika"]:
		var place := await _place("gue_region", {"heros": hero, "chapitre1.fini": true,
			"chapitre3.fini": true, "ch11.etape": "duel_" + hero})
		var people: Array[String] = []
		people.assign(["sika", "ndeye"] if hero == "kame" else ["kame", "tidiane"])
		_yields(place, "jumeaux_" + hero, people)


func test_yande_yields_to_the_scout_encounter() -> void:
	var place := await _place("foret_region", {"heros": "sika", "chapitre3.fini": true,
		"ch8.etape": "nuit"})
	_yields(place, "yande", ["yande"] as Array[String])


func test_capital_commanders_yield_to_their_siege_profiles() -> void:
	for commander in ["modou", "kouassi"]:
		var phase := "plaine" if commander == "modou" else "porte"
		var place := await _place("capitale_region", {"heros": "kame", "chapitre1.fini": true,
			"ch14.etape": phase})
		_yields(place, "kouassi_siege" if commander=="kouassi" else commander, [commander] as Array[String])


func test_yande_has_a_body_for_her_meeting_and_bakary_replies() -> void:
	for row: Array in [["foret_region", "couvert", "ch8_04_yande"],
			["couvert", "couvert", "ch8_04_yande"],
			["foret_region", "bakary", "ch8_12_bakary"],
			["lisiere_brulee", "bakary", "ch8_12_bakary"]]:
		var place := await _place(str(row[0]), {"heros": "sika", "chapitre3.fini": true,
			"ch8.etape": str(row[1])})
		place.story.set_process(false)
		place.story.set_physics_process(false)
		place.story.runner = null
		place.story.cast.refresh()
		assert_false(place.story.cast.shows("yande"), "pas de pose de scène pendant l’exploration")
		place.story.runner = StoryRunner.new(place.story.catalog.scene(str(row[2])), place.state.flags)
		place.story.cast.refresh()
		assert_true(place.story.cast.shows("yande"), "%s : Yandé parle avec son propre corps" % row[0])
		var visible := 0
		for member: Dictionary in place.story.cast.members:
			if member.who == "yande" and member.body.visible: visible += 1
		assert_eq(visible, 1, "une seule Yandé dans le récit")
		place.story.runner = null
		place.story.cast.refresh()
		assert_false(place.story.cast.shows("yande"), "la pose ne reste pas dans le passage")
		place.free()


func test_fleuve_confession_and_assault_have_their_speaking_bodies() -> void:
	for row: Array in [["fleuve_region", "aveu", "ch9_09_aveu", ["etonde", "ndjock", "pecheur"]],
			["salines", "aveu", "ch9_09_aveu", ["etonde", "ndjock", "pecheur"]],
			["fleuve_region", "peage", "ch9_10_assaut", ["pecheur"]],
			["peage_pointe", "peage", "ch9_10_assaut", ["pecheur"]]]:
		var place := await _place(str(row[0]), {"heros":"kame", "chapitre1.fini":true,
			"ch9.etape":str(row[1]), "fleuve.choix":"briser_chaine"})
		place.story.set_process(false)
		place.story.set_physics_process(false)
		place.story.runner = StoryRunner.new(place.story.catalog.scene(str(row[2])), place.state.flags)
		place.story.cast.refresh()
		for who: String in row[3]:
			var actors := place.story.cast.members.filter(func(m: Dictionary) -> bool:
				return m.who == who and m.body.visible)
			assert_eq(actors.size(), 1, "%s : un seul corps pour %s" % [row[0], who])
			assert_false(StagingCast.find(place, place.story.cast, who).is_empty(), "la caméra peut filmer %s" % who)
		place.free()


func test_the_chapter12_messenger_is_present_only_for_his_report() -> void:
	for id in ["gue_region", "camp_aube"]:
		var place := await _place(id, {"heros":"kame", "chapitre1.fini":true, "ch12.etape":"rallier"})
		place.story.set_process(false)
		place.story.set_physics_process(false)
		place.story.runner = null
		place.story.cast.refresh()
		assert_false(place.story.cast.shows("messager"), "pas de messager figé dans le passage")
		place.story.runner = StoryRunner.new(place.story.catalog.scene("ch12_fin"), place.state.flags)
		place.story.cast.refresh()
		assert_true(place.story.cast.shows("messager"), "%s : le messager annonce lui-même la fermeture d’Ekondo" % id)
		assert_false(StagingCast.find(place, place.story.cast, "messager").is_empty())
		place.story.runner = null
		place.story.cast.refresh()
		assert_false(place.story.cast.shows("messager"), "il cède le passage après la scène")
		place.free()


func test_aya_is_present_for_the_pardon_but_absent_from_the_chapter4_chamber() -> void:
	var place := await _place("chambre_aya", {"heros":"sika", "chapitre1.fini":true,
		"ch4.etape":"chambre"})
	place.story.set_process(false)
	place.story.set_physics_process(false)
	place.story.runner = StoryRunner.new(place.story.catalog.scene("ch4_06_porte_aya"), place.state.flags)
	place.story.cast.refresh()
	assert_false(place.story.cast.shows("mere_aya"), "au chapitre 4, Aya veille au Bassin")
	place.state.flags["ch12.aya"] = "chambre"
	place.story.runner = StoryRunner.new(place.story.catalog.scene("ch12_aya_02_chambre"), place.state.flags)
	place.story.cast.refresh()
	assert_true(place.story.cast.shows("mere_aya"), "Aya reçoit Alma en personne pour le pardon")
	assert_false(StagingCast.find(place, place.story.cast, "mere_aya").is_empty())
	place.story.staging._on_started("ch12_aya_02_chambre")
	place.story.staging._on_line({"dit":"mere_aya", "texte":"Tu as grandi depuis hier.", "plan":"rapproche"})
	assert_eq(place.story.staging.shot.get("qui", ""), "mere_aya", "le dialogue ne filme plus le héros à sa place")
	place.story.staging._on_finished("ch12_aya_02_chambre")
	place.story.runner = null
	place.story.cast.refresh()
	assert_false(place.story.cast.shows("mere_aya"), "la pose de scène ne bloque pas le coffre")
	place.free()
