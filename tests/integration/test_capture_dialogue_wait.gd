extends GutTest
## L'outil de capture des dialogues ne reste pas bloqué : la capture de `ch2_02_maitrise` est
## restée 45 minutes après sa première image, la réplique suivante attendant un combat que
## personne ne jouait.

const Witnesses := preload("res://tools/capture/dialogue_witnesses.gd")


func test_waiting_for_a_line_stops_when_the_scene_starts_a_fight() -> void:
	var witness := {"scene": "ch2_02_maitrise", "lieu": "cour_armes", "position": [0.0, 7.0],
		"moment": "jour", "drapeaux": {"chapitre1.fini": true, "ch2.etape": "maitrise"}}
	var place := Place.create(Witnesses.state_for(witness))
	add_child_autofree(place)
	await wait_physics_frames(3)
	if not place.story.is_playing():
		place.story.play("ch2_02_maitrise")
	assert_eq(await Witnesses.settle(get_tree(), place.story), "replique", "la première réplique")
	place.story.panel.tap()
	assert_eq(await Witnesses.settle(get_tree(), place.story), "combat", "le combat rend la main")
	assert_true(RenderingServer.render_loop_enabled, "le dessin reprend après l'attente")


## Joué trop tôt, le récit recevait le nom du lieu au milieu des répliques.
func test_the_arrival_scene_starts_by_itself_with_the_place_name_already_up() -> void:
	var witness := {"scene": "ch1_02_foyer", "lieu": "refuge_maitres", "position": [1.8, 2.2],
		"moment": "nuit", "drapeaux": {"prologue.fini": true, "ch1.etape": "foyer"}}
	var place := Place.create(Witnesses.state_for(witness))
	add_child_autofree(place)
	await wait_physics_frames(3)
	await Witnesses.arrive(get_tree(), place.story)
	assert_true(place.story.is_playing(), "la scène d'arrivée joue")
	assert_eq(place.story.runner.scene.id, "ch1_02_foyer")
	assert_true(place.story.title.is_showing(), "le nom du lieu est déjà posé")
