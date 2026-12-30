extends GutTest
## Le vrai relevé suit une chute jouée : une pose finale seule ne vérifie pas ce raccord.
var names: Dictionary
var reduced: bool

func before_each() -> void:
	names = HeroNames.flags
	reduced = Settings.values.switch("mouvements_reduits")
	Settings.values.switches["mouvements_reduits"] = false

func after_each() -> void:
	HeroNames.flags = names
	Settings.values.switches["mouvements_reduits"] = reduced

func _take(place: Place, key: String) -> ScenePerformance:
	ScenePerformance.play(place.story, key)
	for node in place.get_children():
		if node is ScenePerformance and node.id == key:
			node.set_process(false)
			return node
	return null

func _exercise(custom_idle: bool) -> void:
	var state := Boot.debug_state("chapitre3_region")
	state.flags["ch3.etape"] = "gorge"
	state.position = Vector3(-98,7,93)
	ChapterCards.mark_seen(state.flags)
	HeroNames.flags = state.flags
	var place := Place.create(state)
	add_child_autofree(place)
	place.shots_enabled = true
	await wait_process_frames(6)
	if place.story.runner != null: place.story._end(false)
	place.story.set_physics_process(false)
	place.player.set_physics_process(false)
	place.story.runner = StoryRunner.new(StoryCatalog.shared().scene("ch3_04_soin"),state.flags)
	var fall := _take(place,"gorge_dernier_chien")
	for i in 43:
		fall._process(.2)
		await wait_physics_frames(2)
	var patient: CharacterModel = fall.actors.ndeye.model
	if custom_idle: patient.combat_idle = str(patient.entry.clips.walk)
	var care := _take(place,"gorge_soin_contact")
	for i in 41:
		care._process(.2)
		await wait_physics_frames(2)
	var pose: PerformancePose = care.actors.ndeye.pose
	var ground := place.layout.ground_y(-97.75,96.95)
	assert_gt((pose.last_points.Head as Vector3).y-ground,.04)
	assert_lt((pose.last_points.Head as Vector3).y-ground,.3,"pas de tête suspendue après une vraie chute")
	assert_lt((pose.last_points.Hips as Vector3).y-ground,.3,"bassin soutenu")
	var model: CharacterModel = care.actors.ndeye.model
	assert_eq(model.player.assigned_animation,str(model.entry.clips.idle),"base neutre, même après un autre clip")
	for side: String in ["Left","Right"]:
		assert_lt(float(care.hero.pose.last_contact_error[side]),.003)
	place.free()

func test_animated_fall_then_contact_restarts_a_neutral_base_without_crossfade() -> void:
	await _exercise(false)

func test_a_custom_combat_idle_cannot_replace_the_authored_neutral_base() -> void:
	await _exercise(true)
