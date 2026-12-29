extends GutTest
## Le même axe garde Sika à gauche, Tamo à droite, du soin aux premières paroles.
var names: Dictionary
var reduced: bool
func before_each() -> void:
 names = HeroNames.flags
 reduced = Settings.values.switch("mouvements_reduits")
 Settings.values.switches["mouvements_reduits"] = false
func after_each() -> void:
 HeroNames.flags = names
 Settings.values.switches["mouvements_reduits"] = reduced

func _director(size: Vector2i) -> StoryDirector:
 var state := Boot.debug_state("chapitre10_region")
 state.flags["ch10.etape"] = "vallee"
 state.flags["recit.ch10_03_tribut"] = true
 state.flags["_chapters_done"] = MusicCues.finished_ids(state.flags)
 state.position = Vector3(112.5,0,50.5)
 state.position.y = RoomLayout.load_place(state.place).ground_y(112.5,50.5)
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
 return place.story

func _take(d: StoryDirector, key: String) -> ScenePerformance:
 for node in d.place.get_children():
  if node is ScenePerformance and node.id == key:return node
 return null

func _frame(take: ScenePerformance, camera: Camera3D, panel: Rect2 = Rect2()) -> void:
 var view := take.get_viewport().get_visible_rect()
 var band := CinemaBars.bar_height(view.size,UiTokens.size("cinema_rapport"))
 var safe := Rect2(Vector2(24,band+12),view.size-Vector2(48,2*(band+12)))
 var sika := StagingCast.face_of(StagingCast.find(take.place,take.place.story.cast,"sika"),1.48)
 var tamo := StagingCast.face_of(StagingCast.find(take.place,take.place.story.cast,"tamo"),1.48)
 var a := camera.unproject_position(sika)
 var b := camera.unproject_position(tamo)
 assert_lt(a.x,b.x-20.,"les personnages ne s’inversent pas à la coupe")
 for point: Vector3 in [sika,tamo]:
  assert_false(camera.is_position_behind(point))
  var screen := camera.unproject_position(point)
  assert_true(safe.has_point(screen),"visage entier dans le cadre utile")
  if panel.has_area():assert_false(panel.has_point(screen),"vrai panneau hors des visages")

func test_care_recovery_and_first_words_keep_the_same_axis_and_readable_faces() -> void:
 for size: Vector2i in [Vector2i(1920,1080),Vector2i(2340,1080)]:
  var d := await _director(size)
  d.play("ch10_03_tamo")
  var care := _take(d,"tamo_soin")
  assert_not_null(care)
  if care == null:return
  care.set_process(false)
  for at: float in [.2,1.2,2.1,4.0]:
   care._apply(at)
   await wait_physics_frames(2)
   _frame(care,care.camera)
  care.time = float(care.spec.duree)-.001
  care._process(.002)
  var recovery := _take(d,"tamo_relever")
  assert_not_null(recovery)
  if recovery == null:return
  recovery.set_process(false)
  for at: float in [.1,.8,1.5,3.3]:
   recovery._apply(at)
   await wait_physics_frames(2)
   _frame(recovery,recovery.camera)
  recovery.time = float(recovery.spec.duree)-.001
  recovery._process(.002)
  await wait_process_frames(4)
  d.staging._process(1.0)
  assert_true(d.panel.visible)
  _frame(recovery,d.place.get_viewport().get_camera_3d(),d.panel.box.get_global_rect())
  d._end(false)
  await wait_process_frames(3)
