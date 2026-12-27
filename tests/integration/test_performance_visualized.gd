extends GutTest
## Une didascalie entièrement jouée n'est pas répétée après le geste ; les replis restent lisibles.
var reduced: bool
var names: Dictionary
const TEXT := "(Sika recule. Elle regarde ses mains, puis s'enfuit dans les fougères.)"

func before_each() -> void:
	reduced = Settings.values.switch("mouvements_reduits")
	names = HeroNames.flags
	Settings.values.switches["mouvements_reduits"] = false

func after_each() -> void:
	Settings.values.switches["mouvements_reduits"] = reduced
	HeroNames.flags = names

func _director() -> StoryDirector:
	var state := Boot.debug_state("chapitre3_region")
	state.flags["ch3.etape"] = "gorge"
	ChapterCards.mark_seen(state.flags)
	HeroNames.flags = state.flags
	var place := Place.create(state)
	add_child_autofree(place)
	place.shots_enabled = true
	await wait_process_frames(6)
	place.story.catalog = StoryCatalog.new()
	place.story.catalog._scenes["essai_fuite"] = StoryScene.from_data({
		"id":"essai_fuite", "etapes":[
			{"evenement":"jeu_scene", "id":"gorge_sika_fuit", "didascalie_montree":true},
			{"dit":"sika", "texte":TEXT},
			{"choix":[{"texte":"Revenir"}, {"texte":"Attendre"}]}]})
	return place.story

func _take(d: StoryDirector) -> ScenePerformance:
	for node in d.place.get_children():
		if node is ScenePerformance and node.id == "gorge_sika_fuit": return node
	return null

func test_natural_take_goes_to_choice_and_keeps_history() -> void:
	var d := await _director()
	d.play("essai_fuite")
	var take := _take(d)
	assert_not_null(take)
	# Tester le raccord de fin ; la crédibilité du mouvement reste une revue native séparée.
	take.time = float(take.spec.duree) - 0.001
	take._process(0.002)
	assert_eq(d.runner.current_kind(), "choix")
	assert_true(d.choices.visible)
	assert_eq(d.log.entries.back().texte, TEXT)

func test_manual_skip_keeps_the_unseen_description() -> void:
	var d := await _director()
	d.play("essai_fuite")
	_take(d).settle()
	assert_eq(d.runner.current_kind(), "dit")
	assert_true(d.panel.visible)
	assert_eq(d.runner.current().texte, TEXT)

func test_reduced_motion_keeps_description_and_choice() -> void:
	var d := await _director()
	Settings.values.switches["mouvements_reduits"] = true
	d.play("essai_fuite")
	assert_eq(d.runner.current_kind(), "dit")
	d.panel.tap()
	d.panel.tap()
	assert_eq(d.runner.current_kind(), "choix")

func test_2d_keeps_description_without_performance() -> void:
	var d := await _director()
	var host := StoryHost.new()
	host.state = d.host.state
	d.host = host
	d.play("essai_fuite")
	assert_eq(d.runner.current_kind(), "dit")
	assert_true(d.panel.visible)
	assert_null(_take(d))

func test_missing_take_does_not_consume_description() -> void:
	var d := await _director()
	d.catalog._scenes.essai_fuite.steps[0].id = "prise_absente"
	d.play("essai_fuite")
	assert_eq(d.runner.current_kind(), "dit")
	assert_true(d.panel.visible)

func test_real_choice_uses_the_cache_camera_without_a_stale_spoken_line() -> void:
	var d := await _director()
	var original := StoryCatalog.shared().scene("ch3_04_soin")
	var choice: Dictionary = original.steps.filter(func(step: Dictionary) -> bool: return step.has("choix"))[0]
	d.catalog._scenes.essai_fuite.steps[2] = choice.duplicate(true)
	d.play("essai_fuite")
	var take := _take(d)
	take.time = float(take.spec.duree) - 0.001
	take._process(0.002)
	assert_eq(d.runner.current_kind(), "choix")
	assert_false(d.panel.visible, "pas de réplique de Ndèye répétée sous le choix")
	assert_true(d.choices.visible)
	assert_eq(d.staging.shot.get("plan"), "insert")
	assert_eq(d.staging.shot.get("objet"), "cachette")
	var eye: Vector3 = d.staging.shot.oeil
	assert_almost_eq(eye.x, -96.6, .001)
	assert_almost_eq(eye.z, 102.8, .001)
