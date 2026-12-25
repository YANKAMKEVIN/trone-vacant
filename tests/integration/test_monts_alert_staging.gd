extends GutTest
## L'alerte rassemble les corps présents ; le récit garde le recrutement et le choix.
var previous_flags: Dictionary
var previous_reduced: bool
func before_each() -> void:
 previous_flags = HeroNames.flags
 previous_reduced = Settings.values.switch("mouvements_reduits")
func after_each() -> void:
 HeroNames.flags = previous_flags
 Settings.values.switches["mouvements_reduits"] = previous_reduced

func _place(helped: bool = true, room: String = "monts_region", state: GameState = null) -> Place:
 if state == null:
  state = Boot.debug_state("chapitre2_region")
  state.place = room
  state.flags["ch2.etape"] = "veille"
  state.flags["ch2.lettre"] = true
  state.flags["deblocage.commandement"] = true
  if helped:
   state.flags["ch2.apprentis_aides"] = true
   state.flags["recit.ch2_tidiane_3"] = true
  state.position = Vector3(-4.4, 0, 4.6)
  state.position.y = RoomLayout.load_place(room).ground_y(state.position.x, state.position.z)
  state.moment = "soir"
  for who: String in ["ela", "boue"]: PartyEvents.apply(state.party, "rejoint", {"combattant":who, "niveau_relatif":-3})
 ChapterCards.mark_seen(state.flags)
 HeroNames.flags = state.flags
 var place := Place.create(state)
 add_child_autofree(place)
 place.shots_enabled = true
 place.story.set_process(false)
 place.story.set_physics_process(false)
 await wait_physics_frames(4)
 place.story.runner = StoryRunner.new(StoryCatalog.shared().scene("ch2_07_alerte"), state.flags)
 return place

func _take(place: Place) -> ScenePerformance:
 for node: Node in place.get_children():
  if node is ScenePerformance and node.id == "alerte_ecole_arrivee": return node
 return null

func test_the_arrival_precedes_the_alarm_without_changing_the_two_answers() -> void:
 var steps := StoryCatalog.shared().scene("ch2_07_alerte").steps
 assert_eq(steps[1].id, "alerte_ecole_arrivee")
 assert_eq(steps[2].dit, "tidiane")
 assert_eq(steps[2].plan, "rapproche")
 var choice: Dictionary = steps.filter(func(s: Dictionary) -> bool: return s.has("choix"))[0]
 assert_eq(choice.choix[0].aller, "abri")
 assert_eq(choice.choix[1].aller, "engages")
 assert_eq(steps.filter(func(s: Dictionary) -> bool: return s.get("combattant", "") == "tidiane_guerrier").size(), 1)

func test_tidiane_runs_with_his_adult_body_and_the_hero_then_rejoins_the_conversation() -> void:
 var place := await _place()
 var physics := place.player.is_physics_processing()
 var before := place.state.party.to_dict()
 ScenePerformance.play(place.story, "alerte_ecole_arrivee")
 var take := _take(place)
 take.set_process(false)
 take._apply(2.0)
 await wait_process_frames(4)
 assert_eq(take.actors.tidiane.model.id, "tidiane_adulte")
 assert_eq(take.actors.tidiane.model.player.assigned_animation, "course")
 assert_false(place.player.is_physics_processing())
 take.settle()
 await wait_process_frames(4)
 assert_true(take.hero.is_empty(), "le corps de Kamé revient aux gestes et regards du dialogue")
 assert_false(place.player.model.has_meta("garde_pose"))
 assert_eq(place.player.is_physics_processing(), physics)
 assert_almost_eq(place.player.position, place.state.position, Vector3.ONE * .001)
 assert_eq(place.state.party.to_dict(), before)
 assert_false(place.state.flags.get("deblocage.changer", false))
 place.free()

func test_the_group_is_spaced_whether_or_not_optional_training_was_done() -> void:
 for helped: bool in [true, false]:
  var place := await _place(helped)
  ScenePerformance.play(place.story, "alerte_ecole_arrivee")
  var take := _take(place)
  take.set_process(false)
  for at: float in [1.0, 2.0, 3.0, 4.0, 5.0]:
   take._apply(at)
   await wait_process_frames(3)
   var points: Array[Vector3] = [place.player.global_position]
   for who: String in ["tidiane", "sekou", "ela", "boue"]:
    assert_true(take.actors.has(who), "%s existe dans cet état de quête" % who)
    points.append((take.actors[who].body as Node3D).global_position)
   for i in points.size():
    for j in range(i + 1, points.size()):
     assert_gt(points[i].distance_to(points[j]), .8, "pas de corps superposés à %s s" % at)
  take.settle()
  await wait_process_frames(3)
  for who: String in ["tidiane", "sekou", "ela", "boue"]:
   assert_lt((take.actors[who].body as Node3D).global_position.distance_to(place.player.global_position), 4.5)
  place.free()

func test_resuming_the_alarm_restores_the_group_without_repeating_the_approach_or_joining_tidiane() -> void:
 var place := await _place()
 ScenePerformance.play(place.story, "alerte_ecole_arrivee", true)
 var before := _take(place)
 var positions := {}
 for who: String in before.actors: positions[who] = before.actors[who].body.position
 var envelope := SaveEnvelope.unwrap(SaveEnvelope.wrap(place.state.to_dict(), 8))
 assert_true(bool(envelope.ok))
 var saved := GameState.from_dict(envelope.payload)
 place.free()
 var restored := await _place(true, "monts_region", saved)
 var party_before := saved.party.to_dict()
 ScenePerformance.restore(restored.story, "ch2_07_alerte")
 await wait_process_frames(5)
 var take := _take(restored)
 assert_false(take.playing)
 assert_null(take.camera)
 assert_true(take.hero.is_empty())
 for who: String in positions: assert_almost_eq(take.actors[who].body.position, positions[who], Vector3.ONE * .001)
 assert_eq(saved.party.to_dict(), party_before)
 restored.story.scene_finished.emit("ch2_07_alerte")
 await wait_process_frames(3)
 assert_false(is_instance_valid(take))
 assert_false(restored.player.model.has_meta("garde_pose"))
 restored.free()

func test_reduced_motion_releases_kame_at_the_same_position() -> void:
 Settings.values.switches["mouvements_reduits"] = true
 var place := await _place()
 ScenePerformance.play(place.story, "alerte_ecole_arrivee")
 var take := _take(place)
 assert_false(take.playing)
 assert_null(take.camera)
 assert_true(take.hero.is_empty())
 assert_almost_eq(place.player.position.x, -1.2, .001)
 assert_almost_eq(place.player.position.z, 5.5, .001)
 assert_true(place.player.is_physics_processing())
 place.free()

func test_the_legacy_school_keeps_its_positions_and_has_no_regional_take() -> void:
 var place := await _place(true, "ecole_monts")
 var position := place.player.position
 ScenePerformance.play(place.story, "alerte_ecole_arrivee")
 await wait_process_frames(2)
 assert_null(_take(place))
 assert_almost_eq(place.player.position, position, Vector3.ONE * .001)
 place.free()
