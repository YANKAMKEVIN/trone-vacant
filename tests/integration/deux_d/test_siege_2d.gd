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


func test_battle_screen_hides_place_title_and_shows_goal_and_time() -> void:
	# QA 2D du 16/12 : titre du lieu mêlé au cadre ; ni objectif ni compteur.
	var place := _place("plaine_siege", {"ch14.etape": "plaine", "ch14.ouvre": "kame", "recit.ch14_01_conseil": true})
	place.army._on_event("bataille", {"jusqu_a": 5.0})
	await wait_frames(3)
	assert_false(place.story.layer.visible, "le titre du lieu est caché derrière l'écran d'armée")
	var screen := place.army.screen as SiegeBattleScreen
	assert_ne((screen.find_child("Objectif", true, false) as Label).text, "", "l'objectif est affiché")
	var time := (screen.find_child("Temps", true, false) as Label).text
	assert_false(time.is_empty() or time.contains("{"), "le temps restant est chiffré")
	assert_false((screen.gauges["gauche"] as ProgressBar).show_percentage, "le joueur ne voit pas les chiffres du terrain (dossier 11)")
	place.army._close()
	assert_true(place.story.layer.visible, "le récit retrouve son affichage à la fermeture")
