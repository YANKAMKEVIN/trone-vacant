extends GutTest
var previous_flags: Dictionary
var previous_reduced: bool

func before_each() -> void:
 previous_flags = HeroNames.flags
 previous_reduced = Settings.values.switch("mouvements_reduits")
 Settings.values.switches["mouvements_reduits"] = false

func after_each() -> void:
 HeroNames.flags = previous_flags
 Settings.values.switches["mouvements_reduits"] = previous_reduced

func _place(room: String = "source_region", saved: GameState = null) -> Place:
 var state := saved if saved != null else Boot.debug_state("chapitre3_region")
 state.place = room
 state.flags["ch3.etape"] = "exercice"
 state.flags["recit.ch3_01_reve"] = true
 state.flags["recit.ch3_02_cle"] = true
 if saved == null: state.position = Vector3(-45, 0, -44) if room == "source_region" else Vector3(0, 0, -4)
 state.position.y = RoomLayout.load_place(room).ground_y(state.position.x, state.position.z)
 ChapterCards.mark_seen(state.flags)
 HeroNames.flags = state.flags
 var place := Place.create(state)
 add_child_autofree(place)
 place.shots_enabled = true
 place.story.set_process(false)
 place.story.set_physics_process(false)
 await wait_process_frames(6)
 place.player.set_physics_process(false)
 place.story.runner = StoryRunner.new(StoryCatalog.shared().scene("ch3_03_exercice"), state.flags)
 return place

func _take(place: Place) -> ScenePerformance:
 for node: Node in place.get_children():
  if node is ScenePerformance and node.id == "ahou_appel_exercice": return node
 return null

func test_the_lesson_waits_until_sika_is_close_to_the_teacher_in_the_region() -> void:
 var data := DataFile.load_dict("res://data/recit/declencheurs/source_region.json")
 var found: Dictionary = {}
 for trigger: Dictionary in data.declencheurs:
  if trigger.id == "exercice": found = trigger
 assert_false(found.is_empty())
 assert_lt(float(found.rayon), 2.0)
 var center := Vector2(found.position[0], found.position[1])
 assert_lt(center.distance_to(Vector2(-43, -40.6)), 3.1)
 assert_lt(center.distance_to(Vector2(-45, -44)), float(found.rayon), "le trajet existant atteint encore le déclencheur")

func test_the_real_group_gathers_without_overlap_and_the_hero_is_released() -> void:
 var place := await _place()
 var originals := {}
 for who: String in ["ahou", "ndeye", "tano"]: originals[who] = StagingCast.find(place, place.story.cast, who).body
 ScenePerformance.play(place.story, "ahou_appel_exercice")
 var take := _take(place)
 take.set_process(false)
 for at: float in [0, 1, 2, 3.2, 4.7]:
  take._apply(at)
  await wait_process_frames(3)
  var points: Array[Vector3] = [place.player.position]
  for who: String in originals:
   assert_eq(take.actors[who].body, originals[who])
   points.append(originals[who].position)
   assert_lt(take.actors[who].pose.last_foot_error, .01)
  for i in points.size():
   for j in range(i + 1, points.size()): assert_gt(points[i].distance_to(points[j]), .8)
 take.settle()
 await wait_process_frames(4)
 assert_lt(place.player.position.distance_to(originals.ahou.position), 3.0)
 assert_false(place.player.model.has_meta("garde_pose"))
 assert_false(place.state.flags.has("issue.ndeye"))
 place.free()

func test_the_new_tableau_survives_an_envelope_without_replaying_or_winning_a_duel() -> void:
 var place := await _place()
 ScenePerformance.play(place.story, "ahou_appel_exercice", true)
 var envelope := SaveEnvelope.unwrap(SaveEnvelope.wrap(place.state.to_dict(), 8))
 assert_true(envelope.ok)
 var saved := GameState.from_dict(envelope.payload)
 var expected := place.player.position
 place.free()
 var restored := await _place("source_region", saved)
 ScenePerformance.restore(restored.story, "ch3_03_exercice")
 await wait_process_frames(6)
 var take := _take(restored)
 assert_not_null(take)
 assert_false(take.playing)
 assert_null(take.camera)
 assert_almost_eq(restored.player.position, expected, Vector3.ONE * .001)
 assert_false(restored.player.model.has_meta("garde_pose"))
 assert_false(saved.flags.has("issue.ndeye"))
 restored.story.scene_finished.emit("ch3_03_exercice")
 await wait_process_frames(3)
 assert_false(is_instance_valid(take))
 restored.free()

func test_the_cameras_are_above_the_ground_and_include_the_teacher() -> void:
 var place := await _place()
 ScenePerformance.play(place.story, "ahou_appel_exercice")
 var take := _take(place)
 take.set_process(false)
 for at: float in [.2, 1.5, 3.1, 3.5, 4.7]:
  take._apply(at)
  await wait_process_frames(3)
  var eye := place.to_local(take.camera.global_position)
  assert_gt(eye.y - place.layout.ground_y(eye.x, eye.z), .6)
  var body := StagingCast.find(place, place.story.cast, "ahou")
  var face := StagingCast.face_of(body, 1.5)
  assert_false(take.camera.is_position_behind(face))
  var projected := take.camera.unproject_position(face)
  assert_gt(projected.x, 0.0)
  assert_lt(projected.x, float(get_viewport().get_visible_rect().size.x))
  var hit := DialogueLens.ray(place, {"ahou":body}, DialogueSight.new(), face, take.camera.global_position)
  assert_true(hit.is_empty(), "aucun décor ne coupe la vue de la maîtresse à %s s" % at)
 place.free()

func test_reduced_motion_and_legacy_room_keep_control_and_original_duels() -> void:
 Settings.values.switches["mouvements_reduits"] = true
 var place := await _place()
 ScenePerformance.play(place.story, "ahou_appel_exercice")
 var take := _take(place)
 assert_false(take.playing)
 assert_null(take.camera)
 assert_false(place.player.model.has_meta("garde_pose"))
 place.free()
 var legacy := await _place("cour_novices")
 var before := legacy.player.position
 ScenePerformance.play(legacy.story, "ahou_appel_exercice")
 assert_null(_take(legacy))
 assert_almost_eq(legacy.player.position, before, Vector3.ONE * .001)
 legacy.free()

func test_the_original_three_fights_and_instruction_are_preserved() -> void:
 var steps := StoryCatalog.shared().scene("ch3_03_exercice").steps
 assert_eq(steps[1].id, "ahou_appel_exercice")
 assert_eq(steps[2].texte, "Le bâton. Deux mains, les pieds écartés. On ne frappe pas avec les bras : on frappe avec le sol.")
 assert_eq(steps[2].plan, "rapproche")
 var fights: Array[String] = []
 for step: Dictionary in steps:
  if step.get("evenement", "") == "combat": fights.append(step.groupe)
 assert_eq(fights, ["ndeye", "tano", "ahou"] as Array[String])
 assert_false(bool(steps[4].cinematique), "la leçon rend la main avant le premier duel")
