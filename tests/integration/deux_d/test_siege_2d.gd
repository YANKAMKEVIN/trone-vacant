extends GutTest
## Le siège en 2D (chapitre 14) : le conseil de guerre et la bataille de la plaine ouvrent leurs écrans
## ([ArmyLayer] attaché au lieu 2D) ; le foyer 2D ne les traite pas en événements sans mise en scène.


func _place(id: String, flags: Dictionary) -> Place2D:
	var state := GameState.new()
	state.place = id
	state.flags = flags.duplicate()
	ChapterCards.mark_seen(state.flags)
	var place := Place2D.create(state)
	add_child_autofree(place)
	return place


func test_the_battle_screen_opens_on_the_plain_and_the_story_waits() -> void:
	var place := _place("plaine_siege", {"ch14.etape": "plaine", "ch14.ouvre": "kame", "recit.ch14_01_conseil": true})
	assert_not_null(place.army, "les écrans du siège sont attachés au lieu 2D")
	place.story.play("ch14_02_plaine")
	for _i in 60:
		await wait_frames(2)
		if place.army.is_open():
			break
		if place.story.choices.visible:
			place.story.choices.tap(0)
			place.story.choices.tap(0)
		elif place.story.panel.visible:
			place.story.panel.tap()
			place.story.panel.tap()
	assert_true(place.army.is_open(), "la bataille s'ouvre")
	await wait_frames(30)
	assert_true(place.army.is_open(), "et le foyer 2D ne fait pas reprendre la scène par-dessus")
	assert_true(place.army.screen is SiegeBattleScreen)
	assert_true(place.story.is_playing(), "la scène attend la fin de l'écran")


func test_battle_screen_hides_place_title_and_shows_gauge_figures() -> void:
	# QA 2D du 16/12 : le titre du lieu se mêlait au cadre ; les jauges de terrain n'avaient aucun chiffre.
	var place := _place("plaine_siege", {"ch14.etape": "plaine", "ch14.ouvre": "kame", "recit.ch14_01_conseil": true})
	place.army._on_event("bataille", {"jusqu_a": 5.0})
	await wait_frames(3)
	assert_false(place.story.layer.visible, "le titre du lieu est caché derrière l'écran d'armée")
	var gauge := (place.army.screen as SiegeBattleScreen).gauges["gauche"] as ProgressBar
	assert_true(gauge.show_percentage, "la jauge de terrain montre son chiffre")
	place.army._close()
	assert_true(place.story.layer.visible, "le récit retrouve son affichage à la fermeture")
