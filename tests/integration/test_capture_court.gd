extends GutTest
## Le décor du banc reste visible : aucun carton de chapitre figé devant le combat.

func test_court_capture_hides_every_world_overlay_and_uses_morning() -> void:
	var helper := load("res://tools/capture/capture_mouvements_impl.gd").new() as RefCounted
	var court := helper.call("make_court", get_tree()) as Place
	autofree(court)
	await wait_process_frames(3)  # l'arrivée du récit crée ses calques en différé
	assert_null(court.story.motion, "aucun carton ne démarre derrière le banc figé")
	assert_eq(court.state.moment, "matin")
	assert_eq(court.climate.moment, "matin")
	assert_false(court.player.visible)
	var layers := court.find_children("*", "CanvasLayer", true, false)
	assert_gt(layers.size(), 1, "dialogue et cinématique ont des calques distincts")
	for layer: CanvasLayer in layers:
		assert_false(layer.visible, str(layer.get_path()) + " ne masque pas le banc")
