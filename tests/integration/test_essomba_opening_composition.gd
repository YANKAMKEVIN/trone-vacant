extends GutTest
## Le premier plan garde la vraie coiffure d’Akissi hors des bandes noires.
const Probe := preload("res://tests/helpers/skin_contact_probe.gd")
var names: Dictionary
var reduced: bool
func before_each() -> void:
 names=HeroNames.flags
 reduced=Settings.values.switch("mouvements_reduits")
 Settings.values.switches["mouvements_reduits"]=false
func after_each() -> void:
 HeroNames.flags=names
 Settings.values.switches["mouvements_reduits"]=reduced

func test_the_opening_keeps_akissis_performed_head_and_the_kings_face_inside_cinema_bars() -> void:
 for size: Vector2i in [Vector2i(1920,1080),Vector2i(2340,1080)]:
  var viewport:=SubViewport.new()
  viewport.size=size
  viewport.own_world_3d=true
  viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
  add_child_autofree(viewport)
  var state:=Boot.debug_state("chapitre14_palais_region")
  state.place="salle_du_trone"
  state.flags["ch14.palais"]="duel"
  state.position=Vector3(0,0,10)
  for trigger: Dictionary in StoryCatalog.triggers(state.place):
   if trigger.get("arrivee",false):state.flags[StoryDirector.runner_flag(str(trigger.recit))]=true
  ChapterCards.mark_seen(state.flags)
  HeroNames.flags=state.flags
  var place:=Place.create(state)
  viewport.add_child(place)
  place.shots_enabled=true
  place.story.set_process(false)
  place.story.set_physics_process(false)
  place.player.set_physics_process(false)
  await wait_physics_frames(6)
  if place.story.runner!=null:place.story._end(false)
  place.story.runner=StoryRunner.new(StoryCatalog.shared().scene("ch14_palais_04_duel"),state.flags)
  ScenePerformance.play(place.story,"essomba_dernier_souffle")
  var take:=place.get_node("Interpretation") as ScenePerformance
  take.set_process(false)
  var akissi:=StagingCast.find(place,place.story.cast,"akissi")
  var probe:=Probe.new()
  probe.model=akissi.model
  probe.region="Head"
  akissi.skeleton.add_child(probe)
  var band:=CinemaBars.bar_height(Vector2(size),UiTokens.size("cinema_rapport"))
  var safe:=Rect2(Vector2(24,band+12),Vector2(size)-Vector2(48,2*(band+12)))
  for at: float in [.05,.6,1.4,3.2]:
   take._apply(at)
   probe.requested=true
   await wait_physics_frames(3)
   assert_gt(probe.points.size(),100,"vraie géométrie de la coiffure et du visage")
   assert_eq(probe.missing_bindings,0)
   assert_lt(probe.rest_error,.001,"repère de déformation vérifié")
   var top:=Vector3.ZERO
   for point: Vector3 in probe.points:
    if point.y>top.y:top=point
   assert_false(take.camera.is_position_behind(top))
   assert_true(safe.has_point(take.camera.unproject_position(top)),"la tête complète reste hors des bandes noires")
   var king: PerformancePose=take.actors.essomba.pose
   assert_true(safe.has_point(take.camera.unproject_position(king.last_face)),"visage du roi dans le cadre utile")
   print("ESSOMBA_OPENING ",size," ",at," ",take.camera.unproject_position(top))
  place.story._end(false)
  viewport.free()
  await wait_process_frames(2)
