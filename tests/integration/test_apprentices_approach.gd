extends GutTest
## La convocation rapproche les vrais apprentis ; le courrier garde sa caméra même en second tableau.
var previous_flags: Dictionary
var previous_reduced: bool
func before_each() -> void:
 previous_flags = HeroNames.flags
 previous_reduced = Settings.values.switch("mouvements_reduits")
func after_each() -> void:
 HeroNames.flags = previous_flags
 Settings.values.switches["mouvements_reduits"] = previous_reduced

func _place(room: String = "monts_region", state: GameState = null) -> Place:
 if state == null:
  state = Boot.debug_state("chapitre2_region")
  state.place = room
  state.flags["ch2.etape"] = "commandement"
  state.position = Vector3(0, 0, -51.4 if room == "monts_region" else 6)
  state.position.y = RoomLayout.load_place(room).ground_y(state.position.x, state.position.z)
  state.moment = "soir"
 ChapterCards.mark_seen(state.flags)
 HeroNames.flags = state.flags
 var place := Place.create(state)
 add_child_autofree(place)
 place.shots_enabled = true
 place.story.set_process(false)
 place.story.set_physics_process(false)
 await wait_physics_frames(4)
 place.story.runner = StoryRunner.new(StoryCatalog.shared().scene("ch2_06_cercle"), state.flags)
 return place

func _take(place: Place, key: String) -> ScenePerformance:
 for node: Node in place.get_children():
  if node is ScenePerformance and node.id == key: return node
 return null

func test_the_approach_answers_the_call_before_the_apprentices_reply() -> void:
 var steps := StoryCatalog.shared().scene("ch2_06_cercle").steps
 assert_eq(steps[0].texte, "Éla. Boué. Approchez.")
 assert_eq(steps[0].plan, "rapproche", "le visage du maître reste au-dessus du panneau")
 assert_eq(steps[1].id, "apprentis_cercle_approche")
 assert_eq(steps[2].texte, "Maître ?")
 assert_eq(steps.filter(func(s: Dictionary) -> bool: return s.get("groupe", "") == "exercice").size(), 1)

func test_the_actual_apprentices_walk_in_and_keep_their_spacing() -> void:
 var place := await _place()
 var ela := StagingCast.find(place, place.story.cast, "ela")
 var boue := StagingCast.find(place, place.story.cast, "boue")
 var master := StagingCast.find(place, place.story.cast, "sekou")
 var toward := (place.player.global_position - (master.body as Node3D).global_position).normalized()
 assert_gt((-(master.body as Node3D).global_basis.z).dot(toward), .95, "le maître fait face à Kamé et aux apprentis")
 var first: Vector3 = ela.body.position
 ScenePerformance.play(place.story, "apprentis_cercle_approche")
 var take := _take(place, "apprentis_cercle_approche")
 take.set_process(false)
 take._apply(2.0)
 await wait_process_frames(4)
 assert_eq(take.actors.ela.body, ela.body)
 assert_eq(take.actors.boue.body, boue.body)
 assert_gt(first.distance_to(ela.body.position), .4)
 assert_gt((ela.body.position as Vector3).distance_to(boue.body.position), 1.0)
 take.settle()
 await wait_process_frames(4)
 assert_lt((ela.body.position as Vector3).distance_to(place.player.position), 2.0)
 assert_lt((boue.body.position as Vector3).distance_to(place.player.position), 3.2)
 for who: String in ["ela", "boue"]:
  assert_lt(float(take.actors[who].pose.last_foot_error), .01)
 assert_false(place.state.flags.get("deblocage.commandement", false))
 place.free()

func test_a_saved_letter_restores_the_apprentices_and_finds_the_second_tableaus_insert() -> void:
 var place := await _place()
 ScenePerformance.play(place.story, "apprentis_cercle_approche", true)
 var before := _take(place, "apprentis_cercle_approche")
 var positions := {"ela":before.actors.ela.body.position, "boue":before.actors.boue.body.position}
 ScenePerformance.play(place.story, "sekou_lettre", true)
 var envelope := SaveEnvelope.unwrap(SaveEnvelope.wrap(place.state.to_dict(), 8))
 assert_true(bool(envelope.ok))
 var saved := GameState.from_dict(envelope.payload)
 place.free()
 var restored := await _place("monts_region", saved)
 ScenePerformance.restore(restored.story, "ch2_06_cercle")
 await wait_process_frames(6)
 var approach := _take(restored, "apprentis_cercle_approche")
 var letter := _take(restored, "sekou_lettre")
 assert_not_null(approach)
 assert_not_null(letter)
 for who: String in positions:
  assert_almost_eq(approach.actors[who].body.position, positions[who], Vector3.ONE * .001)
 var marker := letter.get_node("Reperes/lettre") as Marker3D
 var lens := DialogueLens.insert_pose(restored, DialogueCut.shared(), "lettre", Vector3.ZERO)
 assert_almost_eq(lens.oeil, (marker.get_meta("camera_insert") as Dictionary).oeil, Vector3.ONE * .001)
 assert_eq(letter.objects.lettre.node.get_parent().get_parent(), letter.actors.sekou.model.skeleton)
 restored.story.scene_finished.emit("ch2_06_cercle")
 await wait_process_frames(3)
 assert_false(is_instance_valid(approach))
 assert_false(is_instance_valid(letter))
 restored.free()

func test_reduced_motion_settles_without_giving_the_posture_or_creating_a_camera() -> void:
 Settings.values.switches["mouvements_reduits"] = true
 var place := await _place()
 ScenePerformance.play(place.story, "apprentis_cercle_approche")
 var take := _take(place, "apprentis_cercle_approche")
 assert_false(take.playing)
 assert_null(take.camera)
 assert_lt((take.actors.ela.body.position as Vector3).distance_to(place.player.position), 2.0)
 assert_false(place.state.flags.get("deblocage.commandement", false))
 place.free()

func test_legacy_space_keeps_its_original_positions() -> void:
 var place := await _place("cercle_rois")
 var body := StagingCast.find(place, place.story.cast, "ela")
 var position: Vector3 = body.body.position
 ScenePerformance.play(place.story, "apprentis_cercle_approche")
 await wait_process_frames(2)
 assert_null(_take(place, "apprentis_cercle_approche"))
 assert_almost_eq(body.body.position, position, Vector3.ONE * .001)
 place.free()

func test_the_approach_camera_stays_above_the_slope_and_clear_of_the_steles() -> void:
 var place := await _place()
 ScenePerformance.play(place.story, "apprentis_cercle_approche")
 var take := _take(place, "apprentis_cercle_approche")
 take.set_process(false)
 var bodies := {"ela":StagingCast.find(place, place.story.cast, "ela"), "boue":StagingCast.find(place, place.story.cast, "boue")}
 for at: float in [0.0, .5, 1.0, 1.5, 2.0, 2.5, 3.0, 4.0]:
  take._apply(at)
  await wait_process_frames(3)
  var eye := take.camera.global_position
  var local_eye := place.to_local(eye)
  var face := StagingCast.face_of(bodies.ela, 1.48)
  assert_gt(local_eye.y - place.layout.ground_y(local_eye.x, local_eye.z), .5)
  var hit := DialogueLens.ray(place, bodies, DialogueSight.new(), face, eye)
  var obstacle := str((hit.collider as Node).get_path()) if not hit.is_empty() else ""
  assert_true(hit.is_empty(), "vue à %s s : %s ; œil %s, visage %s, impact %s" % [at, obstacle, eye, face, hit.get("position", Vector3.INF)])
 place.free()

func test_recruited_apprentices_keep_their_party_when_the_letter_is_resumed() -> void:
 var state := Boot.debug_state("chapitre2_region")
 state.flags["ch2.etape"] = "commandement"
 state.flags["deblocage.commandement"] = true
 state.position = Vector3(0, RoomLayout.load_place(state.place).ground_y(0, -51.4), -51.4)
 for who: String in ["ela", "boue"]:
  assert_true(PartyEvents.apply(state.party, "rejoint", {"combattant":who, "niveau_relatif":-3}))
 state.flags[ScenePerformance.TABLEAU_FLAG] = {"scene":"ch2_06_cercle", "prise":"sekou_lettre"}
 var envelope := SaveEnvelope.unwrap(SaveEnvelope.wrap(state.to_dict(), 8))
 assert_true(bool(envelope.ok))
 var saved := GameState.from_dict(envelope.payload)
 var place := await _place("monts_region", saved)
 var party_before := saved.party.to_dict()
 ScenePerformance.restore(place.story, "ch2_06_cercle")
 await wait_process_frames(6)
 assert_not_null(_take(place, "sekou_lettre"))
 assert_false(DialogueLens.insert_pose(place, DialogueCut.shared(), "lettre", Vector3.ZERO).is_empty())
 assert_eq(saved.party.to_dict(), party_before, "ni nouveau recrutement ni changement d’équipe à la reprise")
 for who: String in ["ela", "boue"]:
  var matches := 0
  for node: Node in place.find_children("*", "CharacterModel", true, false):
   if (node as CharacterModel).id == CharacterModel.figure_for(who, saved.flags) and (node as Node3D).is_visible_in_tree(): matches += 1
  assert_eq(matches, 1, "un seul corps visible pour %s" % who)
 place.free()
