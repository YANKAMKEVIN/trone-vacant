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

func _place(room: String = "source_region") -> Place:
 var state := Boot.debug_state("chapitre3_region")
 state.place = room
 state.flags["ch3.etape"] = "fouille"
 state.flags["ch3.cour_traversee"] = true
 state.flags["deblocage.voie.vision"] = true
 state.position = Vector3(-42.4, 0, -47) if room == "source_region" else Vector3(-9, 0, -9)
 state.position.y = RoomLayout.load_place(room).ground_y(state.position.x, state.position.z)
 ChapterCards.mark_seen(state.flags)
 HeroNames.flags = state.flags
 var place := Place.create(state)
 add_child_autofree(place)
 place.shots_enabled = true
 place.story.set_process(false)
 place.story.set_physics_process(false)
 place.player.set_physics_process(false)
 await wait_process_frames(6)
 place.story.runner = StoryRunner.new(StoryCatalog.shared().scene("ch3_06_autel"), state.flags)
 place.story.cast.refresh()
 return place

func _take(place: Place, key: String) -> ScenePerformance:
 ScenePerformance.play(place.story, key)
 for node: Node in place.get_children():
  if node is ScenePerformance and node.id == key:
   node.set_process(false)
   return node
 return null

func _clearance(place: Place, point: Vector3) -> float:
 var altar := place.get_node("Salle/Batisses/autel")
 for value: Node in altar.find_children("*", "CollisionShape3D", true, false):
  var shape := value as CollisionShape3D
  if not shape.shape is BoxShape3D: continue
  var local := shape.to_local(point)
  var half := (shape.shape as BoxShape3D).size * .5
  return Vector2(maxf(absf(local.x)-half.x, 0), maxf(absf(local.z)-half.z, 0)).length() * shape.global_basis.get_scale().x
 return -1

func _environment_hits(place: Place, point: Vector3, child: bool = false) -> Array[Dictionary]:
 var capsule := CapsuleShape3D.new()
 capsule.radius = .24
 capsule.height = 1.0 if child else 1.4
 var query := PhysicsShapeQueryParameters3D.new()
 query.shape = capsule
 query.transform = Transform3D(Basis(), point+Vector3.UP*(.6 if child else .8))
 query.collision_mask = 1
 var skip: Array[RID] = [place.player.get_rid()]
 for member: Dictionary in place.story.cast.members: skip.append(member.body.get_rid())
 query.exclude = skip
 return place.get_world_3d().direct_space_state.intersect_shape(query, 8)

func test_the_novices_have_one_real_body_during_the_altar_scene_only() -> void:
 var place := await _place()
 for who: String in ["ndeye", "tano", "ahou"]:
  var found := StagingCast.find(place, place.story.cast, who)
  assert_false(found.is_empty(), who)
  var count := 0
  for member: Dictionary in place.story.cast.members:
   if member.who == who and member.body.visible: count += 1
  assert_eq(count, 1, who)
  assert_ne(found.frame, place.player.model)
 place.story.runner = null
 place.story.cast.refresh()
 for id: String in ["ndeye_autel", "tano_autel", "ahou_autel"]:
  assert_false(place.story.cast.member(id).visible)
 place.free()

func test_hiding_keeps_the_hero_outside_the_real_altar_from_several_entry_points() -> void:
 var place := await _place()
 for start: Vector2 in [Vector2(-42.4,-47), Vector2(-44.4,-46.4), Vector2(-40.4,-48.5), Vector2(-39.5,-46.4), Vector2(-42.4,-48.4), Vector2(-42.4,-44.4)]:
  place.player.position = Vector3(start.x, place.layout.ground_y(start.x,start.y), start.y)
  assert_true(_environment_hits(place, place.player.global_position, true).is_empty(), "arrivée praticable : " + str(start))
  var take := _take(place, "autel_cachette")
  assert_not_null(take)
  for i in int(float(take.spec.duree)*10)+1:
   take._apply(float(i)*.1)
   assert_gt(_clearance(place, place.player.global_position), .27, str(start)+" à "+str(i))
   assert_true(_environment_hits(place, place.player.global_position, true).is_empty(), "cachette : décor autour de Sika")
   var owona := StagingCast.find(place, place.story.cast, "owona")
   var hits := _environment_hits(place, owona.body.global_position)
   assert_true(hits.is_empty(), "approche Owona : " + str(i) + " " + str(hits))
  take.free()
 place.free()

func test_both_exits_go_around_the_stone_and_leave_the_two_people_separate() -> void:
 for key: String in ["autel_sika_se_montre", "autel_owona_contourne"]:
  var place := await _place()
  var first := _take(place, "autel_cachette")
  first.settle()
  var take := _take(place, key)
  var owona := StagingCast.find(place, place.story.cast, "owona")
  for i in int(float(take.spec.duree)*10)+1:
   take._apply(float(i)*.1)
   assert_gt(_clearance(place, place.player.global_position), .27, key+" Sika "+str(i))
   assert_gt(_clearance(place, owona.body.global_position), .27, key+" Owona "+str(i))
   assert_gt(place.player.global_position.distance_to(owona.body.global_position), .75)
   assert_true(_environment_hits(place, place.player.global_position, true).is_empty(), key+" Sika")
   var hits := _environment_hits(place, owona.body.global_position)
   assert_true(hits.is_empty(), key+" Owona "+str(i)+" "+str(hits))
  take.settle()
  assert_true(take.hero.is_empty())
  assert_true(take.actors.is_empty())
  place.free()

func test_each_choice_keeps_its_original_reward_and_battle() -> void:
 for choice in 2:
  var flags := {}
  var runner := StoryRunner.new(StoryCatalog.shared().scene("ch3_06_autel"), flags, null, true)
  runner.start()
  for i in 60:
   if runner.current_kind() == "choix": break
   runner.advance()
  runner.choose(choice)
  var staging := ""
  var battle := ""
  for i in 30:
   var step := runner.current()
   if step.get("evenement", "") == "jeu_scene": staging = str(step.id)
   if step.get("evenement", "") == "combat": battle = str(step.groupe); break
   runner.advance()
  assert_eq(staging, "autel_sika_se_montre" if choice == 0 else "autel_owona_contourne")
  assert_eq(battle, "owona_montree" if choice == 0 else "owona")
  assert_eq(int(flags.get("allegeance.ndeye", 0)), 4 if choice == 0 else 0)

func test_a_saved_vision_restores_the_hidden_hero_and_unique_cast_without_a_reward() -> void:
 var place := await _place()
 _take(place, "autel_cachette").settle()
 _take(place, "autel_vision").settle()
 var saved := GameState.from_dict(SaveEnvelope.unwrap(SaveEnvelope.wrap(place.state.to_dict(),8)).payload)
 place.state.flags = saved.flags
 for i in 2:
  ScenePerformance.restore(place.story, "ch3_06_autel")
  await wait_process_frames(3)
  assert_almost_eq(place.player.position.x, -40.4, .001)
  assert_almost_eq(place.player.position.z, -51.8, .001)
  var glyphs := 0
  for node: Node in place.get_children():
   if node is ScenePerformance and node.id == "autel_vision": glyphs += 1
  assert_eq(glyphs, 1)
  assert_false(place.state.flags.has("allegeance.ndeye"))
  assert_false(StagingCast.find(place, place.story.cast, "ndeye").is_empty())
 place.free()

func test_reduced_motion_settles_and_the_legacy_cour_keeps_its_coordinates() -> void:
 Settings.values.switches["mouvements_reduits"] = true
 var place := await _place()
 var take := _take(place, "autel_cachette")
 assert_false(take.playing)
 assert_null(take.camera)
 assert_gt(_clearance(place, place.player.global_position), .27)
 place.free()
 var legacy := await _place("cour_novices")
 var position := legacy.player.position
 for key: String in ["autel_cachette", "autel_sika_se_montre", "autel_owona_contourne"]:
  assert_null(_take(legacy,key))
 assert_eq(legacy.player.position, position)
 legacy.free()

func test_the_first_turn_follows_the_real_approach_and_the_camera_is_above_ground() -> void:
 var place := await _place()
 place.player.position = Vector3(-44.4, place.layout.ground_y(-44.4,-46.4), -46.4)
 var take := _take(place, "autel_cachette")
 take._apply(.3)
 var forward := Vector2(-sin(place.player.facing), -cos(place.player.facing))
 var direction := (Vector2(-42.1,-46.4)-Vector2(-44.4,-46.4)).normalized()
 assert_gt(forward.dot(direction), .99)
 for i in int(float(take.spec.duree)*10)+1:
  take._apply(float(i)*.1)
  assert_gt(take.camera.position.y-place.layout.ground_y(take.camera.position.x,take.camera.position.z), .5)
 var insert := DialogueLens.insert_pose(place, DialogueCut.shared(), "autel", place.player.position)
 assert_false(insert.is_empty())
 assert_lt(insert.vise.distance_to(place.player.global_position+Vector3.UP), 2)
 place.free()

func test_the_bot_is_ready_for_the_same_place_travel_when_the_altar_starts() -> void:
 var journey := BotJourney.load_journey("chapitre3_region")
 journey.index = 6
 var route := journey.current()
 var trigger: Dictionary
 for row: Dictionary in StoryCatalog.triggers("source_region"):
  if row.get("recit", "") == "ch3_06_autel": trigger = row
 assert_false(trigger.is_empty())
 var center := Vector2(trigger.position[0], trigger.position[1])
 var first_segment := -1
 for i in range(1, route.waypoints.size()):
  var closest := Geometry2D.get_closest_point_to_segment(center, route.waypoints[i-1], route.waypoints[i])
  if closest.distance_to(center) < float(trigger.rayon): first_segment = i; break
 assert_eq(first_segment, route.waypoints.size()-1, "le déplacement joué ne doit pas laisser un ancien point derrière lui")
 route.index = first_segment
 assert_true(route.await_travel and route.at_end())
 assert_true(journey.arrive_next("source_region"))
 assert_true(journey.is_last())
 assert_eq(journey.current().waypoints[0], Vector2(-57,-30))

func test_owonas_eyes_remain_clear_of_rendered_scenery_when_he_answers_sika() -> void:
 var place := await _place()
 _take(place, "autel_cachette").settle()
 _take(place, "autel_sika_se_montre").settle()
 var staging := place.story.staging
 staging._on_started("ch3_06_autel")
 var line: Dictionary
 for step: Dictionary in StoryCatalog.shared().scene("ch3_06_autel").steps:
  if str(step.get("texte", "")).begins_with("(Glacé, soudain.)"): line = step
 staging._on_line(line)
 staging._process(2)
 await wait_process_frames(6)
 assert_not_null(staging.camera)
 var face := staging._face("owona")
 for offset: Vector3 in [Vector3.ZERO, Vector3.UP*.08, staging.camera.global_basis.x*.08, -staging.camera.global_basis.x*.08]:
  var hit := staging._ray(face+offset, staging.camera.global_position)
  assert_true(hit.is_empty(), "aucun décor devant les yeux : " + str(offset) + " " + str(hit))
 assert_gt(staging.camera.global_position.distance_to(face), .6)
 place.free()
