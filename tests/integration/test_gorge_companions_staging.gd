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

func _place(scene_id: String, room: String = "source_region", saved: GameState = null) -> Place:
 var state := saved if saved != null else Boot.debug_state("chapitre3_region")
 state.place = room
 state.flags["ch3.etape"] = "gorge"
 if saved == null:
  state.position = Vector3(-59,0,-13) if scene_id == "ch3_04_gorge" else Vector3(-98,0,89)
  if room != "source_region": state.position = Vector3(0,0,6)
  state.position.y = RoomLayout.load_place(room).ground_y(state.position.x,state.position.z)
 ChapterCards.mark_seen(state.flags)
 HeroNames.flags = state.flags
 var place := Place.create(state)
 add_child_autofree(place)
 place.shots_enabled = true
 place.story.set_process(false)
 place.story.set_physics_process(false)
 place.player.set_physics_process(false)
 await wait_process_frames(6)
 place.story.runner = StoryRunner.new(StoryCatalog.shared().scene(scene_id),state.flags)
 place.story.cast.refresh()
 return place

func _take(place: Place, key: String) -> ScenePerformance:
 ScenePerformance.play(place.story,key)
 for node: Node in place.get_children():
  if node is ScenePerformance and node.id == key:
   node.set_process(false)
   return node
 return null

func _local_group(place: Place) -> void:
 for who: String in ["ndeye","tano"]:
  var body := StagingCast.find(place,place.story.cast,who)
  assert_false(body.is_empty(),who)
  assert_lt(body.frame.global_position.distance_to(place.player.global_position),5.0,who+" dans la Gorge")
  var count := 0
  for member: Dictionary in place.story.cast.members:
   if member.who == who and member.body.visible: count += 1
  assert_eq(count,1,who+" sans double")
  var point: Vector3 = body.body.position
  assert_almost_eq(point.y,place.layout.ground_y(point.x,point.z),.001)

func test_the_group_is_present_before_the_first_line_at_both_stops() -> void:
 for scene_id: String in ["ch3_04_gorge","ch3_04_soin"]:
  var place := await _place(scene_id)
  var party := place.state.party.to_dict()
  var key := "gorge_groupe_depart" if scene_id == "ch3_04_gorge" else "gorge_groupe_soin"
  var take := _take(place,key)
  assert_not_null(take)
  take.settle()
  _local_group(place)
  assert_true(take.actors.is_empty(),"les regards du dialogue sont libres")
  assert_eq(place.state.party.to_dict(),party)
  assert_false(place.state.flags.get("deblocage.voie.soin",false))
  place.free()

func test_the_real_dialogue_does_not_film_tano_back_in_the_courtyard() -> void:
 var place := await _place("ch3_04_soin")
 _take(place,"gorge_groupe_soin").settle()
 var staging := place.story.staging
 staging._on_started("ch3_04_soin")
 for who: String in ["ndeye","tano"]:
  var line: Dictionary
  for step: Dictionary in place.story.runner.scene.steps:
   if step.get("dit","") == who: line = step; break
  staging._on_line(line)
  staging._process(2)
  await wait_process_frames(3)
  assert_eq(str(staging.shot.qui),who)
  assert_eq(str(staging.shot.plan),"rapproche")
  assert_eq(str(staging._last_other.get(who,"")),"sika")
  assert_lt(staging.camera.global_position.distance_to(place.player.global_position),12.0)
  assert_lt(staging._face(who).distance_to(place.player.global_position),5.0)
 place.free()

func test_a_saved_tableau_restores_the_actual_group_after_reloading_the_region() -> void:
 var place := await _place("ch3_04_soin")
 _take(place,"gorge_groupe_soin").settle()
 var envelope := SaveEnvelope.unwrap(SaveEnvelope.wrap(place.state.to_dict(),8))
 assert_true(envelope.ok)
 var state := GameState.from_dict(envelope.payload)
 var money: int = state.party.cauris
 place.free()
 var restored := await _place("ch3_04_soin","source_region",state)
 for i in 2:
  ScenePerformance.restore(restored.story,"ch3_04_soin")
  await wait_process_frames(3)
  _local_group(restored)
 assert_eq(restored.state.party.cauris,money)
 assert_false(restored.state.flags.get("deblocage.voie.soin",false))
 restored.free()

func test_reduced_motion_settles_without_a_camera_and_legacy_positions_stay_local() -> void:
 Settings.values.switches["mouvements_reduits"] = true
 var place := await _place("ch3_04_soin")
 var take := _take(place,"gorge_groupe_soin")
 assert_false(take.playing)
 assert_null(take.camera)
 _local_group(place)
 place.free()
 var legacy := await _place("ch3_04_soin","gorge_echos")
 var hero := legacy.player.position
 assert_null(_take(legacy,"gorge_groupe_soin"))
 assert_eq(legacy.player.position,hero)
 legacy.free()

func test_the_existing_choices_and_battles_are_unchanged() -> void:
 for choice in 2:
  var flags := {}
  var runner := StoryRunner.new(StoryCatalog.shared().scene("ch3_04_soin"),flags)
  runner.start()
  var groups: Array[String] = []
  for i in 100:
   var step := runner.current()
   if runner.finished: break
   if step.get("evenement","") == "combat": groups.append(str(step.groupe))
   if runner.current_kind() == "choix": runner.choose(choice)
   else: runner.advance()
  assert_true(runner.finished)
  assert_eq(groups,["meute_1","meute_2"])
  assert_true(flags.get("deblocage.voie.soin",false))
  assert_eq(int(flags.get("allegeance.ndeye",0)),3 if choice == 0 else 0)

func test_the_old_save_after_returning_does_not_repeat_the_three_point_bonus() -> void:
 var flags := {"ch3.revenue":true,"deblocage.voie.soin":true,"allegeance.ndeye":3,
  "recit.reprise":{"scene":"ch3_04_soin","index":17,"cinematique":true}}
 var state := GameState.new()
 state.flags = flags
 var saved := GameState.from_dict(SaveEnvelope.unwrap(SaveEnvelope.wrap(state.to_dict(),8)).payload)
 var runner := StoryRunner.new(StoryCatalog.shared().scene("ch3_04_soin"),saved.flags,null,true)
 assert_eq(runner.start().texte,"… Pardon.")
 assert_eq(int(saved.flags["allegeance.ndeye"]),3)

func test_an_old_resume_without_a_tableau_still_has_the_novices_in_the_gorge() -> void:
 var place := await _place("ch3_04_soin")
 place.state.flags.merge({"ch3.revenue":true,"deblocage.voie.soin":true,"allegeance.ndeye":3,
  "recit.reprise":{"scene":"ch3_04_soin","index":17,"cinematique":true}},true)
 place.story.runner = StoryRunner.new(StoryCatalog.shared().scene("ch3_04_soin"),place.state.flags,null,true)
 var first := place.story.runner.start()
 var hero := place.player.position
 ScenePerformance.restore(place.story,"ch3_04_soin")
 await wait_process_frames(3)
 _local_group(place)
 assert_eq(first.texte,"… Pardon.")
 assert_eq(int(place.state.flags["allegeance.ndeye"]),3)
 assert_eq(place.player.position,hero)
 var next := place.story.runner.advance()
 place.story.staging._on_started("ch3_04_soin")
 place.story.staging._on_line(next)
 place.story.staging._process(2)
 assert_eq(str(place.story.staging.shot.qui),"ndeye")
 assert_lt(place.story.staging.camera.global_position.distance_to(place.player.global_position),12.0)
 place.free()

func test_departure_companions_leave_the_descent_path_clear() -> void:
 var place := await _place("ch3_04_gorge")
 _take(place,"gorge_groupe_depart").settle()
 var route: Dictionary = DataFile.load_dict("res://data/bot/chapitre3_region.json")
 var points: Array = route.etapes[0].waypoints
 for who: String in ["ndeye","tano"]:
  var body := StagingCast.find(place,place.story.cast,who)
  var point: Vector3 = body.frame.global_position
  var flat := Vector2(point.x,point.z)
  for i in range(32,37):
   var start := Vector2(points[i][0],points[i][1])
   var finish := Vector2(points[i+1][0],points[i+1][1])
   var nearest := Geometry2D.get_closest_point_to_segment(flat,start,finish)
   assert_gt(flat.distance_to(nearest),.8,who+" laisse la descente libre")
 place.free()
