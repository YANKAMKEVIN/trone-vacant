extends GutTest
## Poids, main tenue et paupières sous la narration, dans les vrais corps du palais.
var names: Dictionary
var reduced: bool
const WORDS := "(Elle ne demande pas pardon. Elle ferme les yeux.)"

func before_each() -> void:
	names = HeroNames.flags
	reduced = Settings.values.switch("mouvements_reduits")
	Settings.values.switches["mouvements_reduits"] = false

func after_each() -> void:
	HeroNames.flags = names
	Settings.values.switches["mouvements_reduits"] = reduced

func _place(saved: GameState = null) -> Place:
	var state := saved if saved != null else Boot.debug_state("chapitre14_palais_region")
	state.place = "antichambre_trone"
	state.flags["ch14.palais"] = "antichambre"
	state.position = Vector3(0,0,9)
	for trigger: Dictionary in StoryCatalog.triggers(state.place):
		if trigger.get("arrivee",false): state.flags[StoryDirector.runner_flag(str(trigger.recit))] = true
	ChapterCards.mark_seen(state.flags)
	HeroNames.flags = state.flags
	var place := Place.create(state)
	add_child_autofree(place)
	place.shots_enabled = false
	await wait_process_frames(6)
	place.story.set_physics_process(false)
	place.player.set_physics_process(false)
	place.story.catalog = StoryCatalog.new()
	place.story.catalog._scenes["essai_ngono"] = StoryScene.from_data({"id":"essai_ngono","etapes":[
		{"evenement":"jeu_scene","id":"antichambre_fils"},
		{"dit":"ngono","texte":WORDS,"ferme_yeux":["ngono"],"plan":"insert","objet":"ngono"},
		{"dit":"essomba","texte":"…"}]})
	return place

func _face(place: Place) -> FaceLife:
	return FaceLife.of(StagingCast.find(place,place.story.cast,"ngono").get("frame"))

func test_the_real_bodies_hold_the_hand_above_the_carpet_during_reading() -> void:
	var place := await _place()
	place.story.play("essai_ngono")
	var take: ScenePerformance
	for node in place.get_children():
		if node is ScenePerformance and node.id == "antichambre_fils": take = node
	assert_not_null(take)
	if take == null: return
	for frame in 90:
		await wait_physics_frames(1)
		var pose: PerformancePose = take.actors.ngono.pose
		assert_gt((pose.last_points.Head as Vector3).y,.1,"épaisseur de crâne au-dessus du tapis")
		assert_lt((pose.last_points.Head as Vector3).y,.3,"pas de tête flottante")
		assert_lt(float(take.actors.essomba.pose.last_contact_error.get("Right",INF)),.02,"les paumes restent liées pendant la lecture")

func test_lids_close_while_the_canonical_words_are_still_visible() -> void:
	var place := await _place()
	place.story.play("essai_ngono")
	var face := _face(place)
	assert_true(place.story.panel.visible)
	assert_eq(place.story.runner.current().texte,WORDS)
	assert_lt(face.closed_lids,.1,"la phrase n'attend pas la fin du geste")
	await wait_seconds(.65)
	assert_gt(face.closed_lids,.2)
	assert_lt(face.closed_lids,.95)
	assert_true(place.story.panel.visible)
	await wait_seconds(.7)
	assert_almost_eq(face.closed_lids,1.,.001)
	place.story._end(false)
	assert_almost_eq(face.closed_lids,0.,.001,"la scène libère son expression")

func test_reduced_motion_and_reload_restore_the_final_lids_without_replaying() -> void:
	var place := await _place()
	Settings.values.switches["mouvements_reduits"] = true
	place.story.play("essai_ngono")
	assert_almost_eq(_face(place).closed_lids,1.,.001)
	var saved := GameState.from_dict(SaveEnvelope.unwrap(SaveEnvelope.wrap(place.state.to_dict(),8)).payload)
	place.free()
	Settings.values.switches["mouvements_reduits"] = false
	var restored := await _place(saved)
	restored.story.play("essai_ngono")
	assert_eq(restored.story.runner.current().texte,WORDS)
	assert_almost_eq(_face(restored).closed_lids,1.,.001,"reprise directement dans le dernier regard")
	assert_true(restored.story.panel.visible)

func test_fast_end_cancels_the_tween_without_touching_a_reused_face() -> void:
	var place := await _place()
	place.story.play("essai_ngono")
	var face := _face(place)
	place.story._end(false)
	face.closed_lids = .35
	await wait_seconds(1.3)
	assert_almost_eq(face.closed_lids,.35,.001,"aucun ancien tween après la fin")

func test_the_2d_story_keeps_the_same_words_without_a_3d_cue() -> void:
	var director := StoryDirector.new()
	var host := StoryHost.new()
	host.state = GameState.new()
	director.setup_host(host,[])
	add_child_autofree(director)
	director.catalog = StoryCatalog.new()
	director.catalog._scenes["essai_2d"] = StoryScene.from_data({"id":"essai_2d","etapes":[
		{"dit":"ngono","texte":WORDS,"ferme_yeux":["ngono"]}]})
	director.play("essai_2d")
	assert_eq(director.runner.current().texte,WORDS)
	assert_true(director.panel.visible)
	assert_null(director.place)

func test_both_fallen_bodies_remain_above_the_floor_after_the_stroke() -> void:
	var place := await _place()
	place.story.runner = StoryRunner.new(StoryCatalog.shared().scene("ch14_palais_02_antichambre"),place.state.flags)
	ScenePerformance.play(place.story,"antichambre_coup",true)
	await wait_physics_frames(6)
	var take: ScenePerformance
	for node in place.get_children():
		if node is ScenePerformance and node.id == "antichambre_coup": take = node
	assert_not_null(take)
	if take == null: return
	for who: String in ["ngono","ebongue"]:
		var pose: PerformancePose = take.actors[who].pose
		assert_gt((pose.last_points.Head as Vector3).y,.09,who+" : crâne hors du tapis")
		assert_lt((pose.last_points.Head as Vector3).y,.3,who+" : pas de corps flottant")

func test_a_checkpoint_from_another_scene_does_not_skip_the_eye_motion() -> void:
	var place := await _place()
	place.state.flags[StoryRunner.RESUME_FLAG] = {"scene":"ailleurs","index":0}
	place.story.play("essai_ngono")
	assert_lt(_face(place).closed_lids,.1,"seule la reprise de cette scène est instantanée")

func test_a_played_fall_reaches_the_last_clip_frame_before_the_next_line() -> void:
	var place := await _place()
	place.shots_enabled = true
	place.story.runner = StoryRunner.new(StoryCatalog.shared().scene("ch14_palais_02_antichambre"),place.state.flags)
	ScenePerformance.play(place.story,"antichambre_ngono")
	var take: ScenePerformance
	for node in place.get_children():
		if node is ScenePerformance and node.id == "antichambre_ngono": take = node
	assert_not_null(take)
	if take == null: return
	take.time = float(take.spec.duree)-.01
	take._process(.02)
	await wait_physics_frames(3)
	var player: AnimationPlayer = take.actors.ngono.model.player
	assert_false(player.is_playing())
	assert_almost_eq(player.current_animation_position,player.get_animation(player.assigned_animation).length,.001)
	assert_between((take.actors.ngono.pose.last_points.Head as Vector3).y,.15,.18,"le test de peau indépendant contrôle le contact au tapis")

func test_akissi_and_essomba_stay_in_the_shot_during_the_complete_crossing() -> void:
	var place := await _place()
	place.shots_enabled = true
	ScenePerformance.play(place.story,"antichambre_range")
	var take: ScenePerformance
	for node in place.get_children():
		if node is ScenePerformance and node.id == "antichambre_range": take = node
	assert_not_null(take)
	if take == null: return
	take.playing = false
	for at: float in [0.,.6,1.3,2.,2.6,3.2]:
		take._apply(at)
		await wait_process_frames(2)
		for who: String in ["akissi","essomba"]:
			var head: Vector3 = take.actors[who].pose.last_points.Head
			assert_false(take.camera.is_position_behind(head),who+" derrière la caméra à "+str(at))
			var uv := take.camera.unproject_position(head) / take.get_viewport().get_visible_rect().size
			assert_between(uv.x,.04,.96,who+" horizontal à "+str(at))
			assert_between(uv.y,.04,.96,who+" vertical à "+str(at))

func test_the_threat_keeps_the_blade_up_and_away_from_ebongues_face() -> void:
	var place := await _place()
	ScenePerformance.play(place.story,"antichambre_poignard",true)
	await wait_physics_frames(6)
	var take: ScenePerformance
	for node in place.get_children():
		if node is ScenePerformance and node.id == "antichambre_poignard": take = node
	assert_not_null(take)
	if take == null: return
	var points: Dictionary = take.actors.ebongue.pose.last_points
	assert_lt((points.RightHand as Vector3).y,(points.Head as Vector3).y-.1,"la menace peut tenir sous la lecture")
	var knife: Node3D = take.objects.poignard.node
	assert_gt(knife.global_basis.y.normalized().dot(Vector3.UP),.6,"la lame se présente vers le haut, pas dans son visage")
