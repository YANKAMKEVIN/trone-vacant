extends GutTest
## Foyer, récolte et trouvailles du jeu 2D : défaut trouvé le 14/12, SE REPOSER au foyer du Refuge ne
## faisait rien et aucune herbe ne se ramassait.

var _aides_before: bool = true


func before_each() -> void:
	_aides_before = Settings.values.switch("aides")


func after_each() -> void:
	Settings.values.switches["aides"] = _aides_before
	Audio.stop_music()
	Audio.current_music = ""


func _place(id: String, flags: Dictionary = {}) -> Place2D:
	var state := GameState.new()
	state.place = id
	state.flags = flags.duplicate()
	ChapterCards.mark_seen(state.flags)
	var place := Place2D.create(state)
	add_child_autofree(place)
	return place


func _action(place: Place2D, id: String) -> Dictionary:
	for trigger in place.story.triggers:
		if str(trigger.id) == id:
			return trigger
	return {}


func test_the_hearth_opens_rests_the_team_and_the_story_goes_on() -> void:
	var place := _place("refuge_maitres", {"recit.ch1_02_foyer": true})
	place.state.harvested["foret_brumes"] = ["herbes_1"]
	place.story.play("ch1_foyer")
	await wait_frames(5)
	assert_true(place.camp.is_open(), "l'écran du foyer s'ouvre")
	var screen := place.camp.screen as FoyerScreen
	assert_false(screen.place_name.is_empty())
	screen.rest_button.pressed.emit()
	assert_true(place.state.harvested.is_empty(), "la récolte revient")
	screen.closed.emit("")
	await wait_frames(5)
	assert_false(place.camp.is_open())
	assert_false(place.story.is_playing(), "la scène reprend et se termine")


func test_waiting_at_the_hearth_rebuilds_the_place() -> void:
	var place := _place("refuge_maitres", {"recit.ch1_02_foyer": true})
	watch_signals(place)
	place.story.play("ch1_foyer")
	await wait_frames(5)
	(place.camp.screen as FoyerScreen).closed.emit("attendre")
	await wait_seconds(1.2)
	assert_signal_emitted(place, "travel_requested")


func test_harvest_goes_to_the_bag_once() -> void:
	var place := _place("foret_brumes")
	var id := "recolte.herbes_2"
	var action := _action(place, id)
	assert_true(place.pickups.glints.has(id), "ça scintille")
	(action.action as Callable).call()
	assert_eq(place.state.party.count("herbes_altitude"), 1)
	assert_false(place.pickups.glints.has(id), "puis ça s'éteint")
	(action.action as Callable).call()
	assert_eq(place.state.party.count("herbes_altitude"), 1, "une seule fois")


func test_a_find_sets_its_flag_and_stays_taken() -> void:
	var place := _place("sentier_brumes")
	(_action(place, "trouvaille_belvedere").action as Callable).call()
	assert_true(bool(place.state.flags.get(Finds.flag("sentier_brumes", "belvedere"), false)))
	var again := _place("sentier_brumes", place.state.flags)
	assert_false(again.pickups.glints.has("trouvaille_belvedere"))
