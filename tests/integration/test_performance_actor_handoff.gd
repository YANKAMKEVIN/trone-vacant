extends GutTest
var previous_flags: Dictionary

func before_each() -> void:
 previous_flags = HeroNames.flags

func after_each() -> void:
 HeroNames.flags = previous_flags

func _place(stage: String) -> Place:
 var state := Boot.debug_state("chapitre3_region")
 state.flags["ch3.etape"] = stage
 state.flags["quete.eau"] = "jarre" if stage == "soins" else ""
 state.position = Vector3(-35.4, 26, -40) if stage == "soins" else Vector3(-45, 26, -44)
 ChapterCards.mark_seen(state.flags)
 HeroNames.flags = state.flags
 var place := Place.create(state)
 add_child_autofree(place)
 place.shots_enabled = true
 place.story.set_process(false)
 place.story.set_physics_process(false)
 await wait_process_frames(6)
 place.story.runner = StoryRunner.new(StoryCatalog.shared().scene("ch3_q_eau_2" if stage == "soins" else "ch3_03_exercice"), state.flags)
 return place

func _takes(place: Place, key: String) -> Array[ScenePerformance]:
 var found: Array[ScenePerformance] = []
 for child: Node in place.get_children():
  if child is ScenePerformance and child.id == key: found.append(child)
 return found

func test_repeated_take_replaces_the_real_porters_pose_instead_of_stacking_it() -> void:
 var place := await _place("soins")
 var body := StagingCast.find(place, place.story.cast, "porteur_eau")
 var life_before: float = body.model.life.external
 ScenePerformance.play(place.story, "sika_jarre_rendre", true)
 var first := _takes(place, "sika_jarre_rendre")[0]
 var old: PerformancePose = first.actors.porteur_eau.pose
 ScenePerformance.play(place.story, "sika_jarre_rendre", true)
 await wait_process_frames(3)
 var all := _takes(place, "sika_jarre_rendre")
 var second := all.back() as ScenePerformance
 assert_false(is_instance_valid(old))
 assert_true(first.actors.is_empty())
 assert_eq(body.skeleton.find_children("JeuCorps*", "", false, false).size(), 1)
 assert_almost_eq(float(second.actors.porteur_eau.life), life_before, .001)
 first.free()
 assert_true(body.model.has_meta("garde_pose"), "l'ancien tableau ne libère pas la nouvelle prise")
 second.free()
 await wait_process_frames(3)
 assert_false(body.model.has_meta("garde_pose"))
 assert_almost_eq(body.model.life.external, life_before, .001)
 assert_eq(place.state.flags["quete.eau"], "jarre")
 place.free()

func test_a_saved_tableau_restored_twice_keeps_one_body_pose_and_no_new_reward() -> void:
 var place := await _place("soins")
 ScenePerformance.play(place.story, "sika_jarre_rendre", true)
 var saved := SaveEnvelope.unwrap(SaveEnvelope.wrap(place.state.to_dict(), 8))
 assert_true(saved.ok)
 place.state.flags = GameState.from_dict(saved.payload).flags
 var money: int = place.state.party.cauris
 ScenePerformance.restore(place.story, "ch3_q_eau_2")
 ScenePerformance.restore(place.story, "ch3_q_eau_2")
 await wait_process_frames(3)
 var body := StagingCast.find(place, place.story.cast, "porteur_eau")
 assert_eq(body.skeleton.find_children("JeuCorps*", "", false, false).size(), 1)
 assert_eq(place.state.party.cauris, money)
 place.free()

func test_ahou_and_the_novices_are_free_to_talk_after_the_gathering() -> void:
 var place := await _place("exercice")
 ScenePerformance.play(place.story, "ahou_appel_exercice", true)
 var take := _takes(place, "ahou_appel_exercice")[0]
 assert_true(take.actors.is_empty())
 for who: String in ["ahou", "ndeye", "tano"]:
  var body := StagingCast.find(place, place.story.cast, who)
  assert_false(body.model.has_meta("garde_pose"))
  assert_eq(body.skeleton.find_children("JeuCorps*", "", false, false).size(), 0)
  var dialogue := DialoguePose.attach(body.skeleton, body.frame)
  dialogue.look_at_point(place.player.global_position + Vector3.UP)
  assert_true(dialogue.is_engaged(), "le dialogue reprend ses regards après l'approche")
 assert_false(place.player.model.has_meta("garde_pose"))
 place.free()
