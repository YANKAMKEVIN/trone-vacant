extends GutTest
## Le premier Soin montre à la fois l’intention de Sika et le vrai contact sur l’avant-bras.
var names: Dictionary
var reduced: bool
func before_each() -> void:
 names = HeroNames.flags
 reduced = Settings.values.switch("mouvements_reduits")
 Settings.values.switches["mouvements_reduits"] = false
func after_each() -> void:
 HeroNames.flags = names
 Settings.values.switches["mouvements_reduits"] = reduced

func _care(size: Vector2i) -> ScenePerformance:
 var state := Boot.debug_state("chapitre3_region")
 state.flags["ch3.etape"] = "gorge"
 state.flags["deblocage.voie.soin"] = true
 state.flags["_chapters_done"] = MusicCues.finished_ids(state.flags)
 state.position = Vector3(-98,0,93)
 state.position.y = RoomLayout.load_place(state.place).ground_y(-98,93)
 ChapterCards.mark_seen(state.flags)
 HeroNames.flags = state.flags
 var viewport := SubViewport.new()
 viewport.size = size
 viewport.own_world_3d = true
 viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
 add_child_autofree(viewport)
 var place := Place.create(state)
 viewport.add_child(place)
 place.shots_enabled = true
 place.story.set_process(false)
 place.story.set_physics_process(false)
 place.player.set_physics_process(false)
 await wait_process_frames(6)
 if place.story.runner != null:place.story._end(false)
 place.story.runner = StoryRunner.new(StoryCatalog.shared().scene("ch3_04_soin"),state.flags)
 place.story._chapters_done = MusicCues.finished_ids(state.flags)
 ScenePerformance.play(place.story,"gorge_dernier_chien",true)
 ScenePerformance.play(place.story,"gorge_soin_contact")
 for child: Node in place.get_children():
  if child is ScenePerformance and child.id == "gorge_soin_contact":return child
 return null

func test_the_contact_shots_keep_sikas_face_and_both_real_palms_in_frame() -> void:
 for size: Vector2i in [Vector2i(1920,1080),Vector2i(2340,1080)]:
  var take := await _care(size)
  assert_not_null(take)
  if take == null:return
  take.set_process(false)
  var view := take.get_viewport().get_visible_rect()
  var band := CinemaBars.bar_height(view.size,UiTokens.size("cinema_rapport"))
  var safe := Rect2(Vector2(24,band+12),view.size-Vector2(48,2*(band+12)))
  for at: float in [5.3,6.2,7.8]:
   take._apply(at)
   await wait_physics_frames(3)
   var pose: PerformancePose = take.hero.pose
   var points: Array[Vector3] = [pose.last_face,pose.last_face+Vector3.UP*.1]
   for side: String in ["Left","Right"]:
    var palm := PerformanceReach.palm(take.hero.model.skeleton,side+"Hand")
    points.append(palm.center)
    assert_lt(float(pose.last_contact_error.get(side,INF)),.025,"le cadrage ne triche pas avec le contact")
   for point: Vector3 in points:
    assert_false(take.camera.is_position_behind(point))
    assert_true(safe.has_point(take.camera.unproject_position(point)),"visage et contact dans le cadre utile")
  take.settle()
  take.place.story._end(false)
  await wait_process_frames(2)

func test_the_next_real_dialogue_keeps_the_three_faces_above_its_panel() -> void:
 for size: Vector2i in [Vector2i(1920,1080),Vector2i(2340,1080)]:
  var care:=await _care(size);care.settle()
  var place:=care.place
  await ScenePerformance.play(place.story,"gorge_premier_soin",true)
  var scene:=StoryCatalog.shared().scene("ch3_04_soin")
  for index in scene.steps.size():
   if str(scene.steps[index].get("texte","")).begins_with("Sika…"):
    place.state.flags[StoryRunner.RESUME_FLAG]=StoryCheckpoint.capture(scene,index,true);break
  place.story.runner=null;place.story.play(scene.id)
  await wait_process_frames(6)
  assert_true(place.story.panel.visible)
  assert_eq(str(place.story.runner.current().get("objet","")),"mains")
  var camera:=place.get_viewport().get_camera_3d()
  var band:=CinemaBars.bar_height(Vector2(size),UiTokens.size("cinema_rapport"))
  var bottom:=place.story.panel.box.get_global_rect().position.y-12.
  for who: String in ["sika","ndeye","tano"]:
   var body:=StagingCast.find(place,place.story.cast,who)
   var face:=StagingCast.face_of(body,1.48)
   for point: Vector3 in [face,face+Vector3.UP*.1]:
    var screen:=camera.unproject_position(point)
    assert_false(camera.is_position_behind(point))
    assert_between(screen.x,24.,float(size.x)-24.,who+" dans le cadre")
    assert_between(screen.y,band+12.,bottom,who+" visage complet entre bande et panneau")
  place.story._end(false);place.free();await wait_process_frames(3)
