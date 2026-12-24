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
