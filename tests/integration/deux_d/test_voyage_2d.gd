extends GutTest
## La carte du camp en 2D (chapitre 12) : l'écran de voyage s'ouvre et la scène l'attend.


func test_the_story_waits_behind_the_journey_map() -> void:
	var state := GameState.new()
	state.place = "camp_aube"
	ChapterCards.mark_seen(state.flags)
	var place := Place2D.create(state)
	add_child_autofree(place)
	await wait_frames(3)
	place.story.play("ch12_carte")
	for _i in 60:
		await wait_frames(2)
		if place.journey.is_open():
			break
	assert_true(place.journey.is_open(), "la carte s'ouvre")
	await wait_frames(30)
	assert_true(place.journey.is_open(), "la carte reste ouverte")
	assert_true(place.story.is_playing(), "le foyer 2D ne fait pas reprendre la scène sous la carte")
	place.journey.screen.back_requested.emit()
	await wait_frames(3)
	assert_false(place.story.is_playing(), "RETOUR rend la main au récit")
