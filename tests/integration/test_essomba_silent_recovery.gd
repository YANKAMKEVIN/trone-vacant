extends GutTest
## Le silence final se joue aussi chez les vivants : retrait, redressement et cadre commun.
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

func _place(parent: Node) -> Place:
 var state:=Boot.debug_state("chapitre14_palais_region")
 state.place="salle_du_trone"
 state.flags["ch14.palais"]="duel"
 state.position=Vector3(-1.55,0,.1)
 for trigger: Dictionary in StoryCatalog.triggers(state.place):
  if trigger.get("arrivee",false):state.flags[StoryDirector.runner_flag(str(trigger.recit))]=true
 ChapterCards.mark_seen(state.flags)
 HeroNames.flags=state.flags
 var place:=Place.create(state)
 parent.add_child(place)
 place.shots_enabled=true
 place.story.set_process(false)
 place.story.set_physics_process(false)
 await wait_physics_frames(3)
 if place.story.runner!=null:place.story._end(false)
 place.story.runner=StoryRunner.new(StoryCatalog.shared().scene("ch14_palais_04_duel"),state.flags)
 await ScenePerformance.play(place.story,"essomba_dernier_souffle",true)
 await ScenePerformance.play(place.story,"essomba_yeux_fermes",true)
 await wait_physics_frames(3)
 return place

func _take(place: Place) -> ScenePerformance:
 for child: Node in place.get_children():
  if child is ScenePerformance and child.id=="essomba_recueillement":return child
 return null

func test_recovery_keeps_the_same_dead_king_and_releases_the_hand_in_all_resume_modes() -> void:
 for mode: String in ["skip","reduced","restore"]:
  var place:=await _place(self)
  Settings.values.switches["mouvements_reduits"]=mode=="reduced"
  var king:=StagingCast.find(place,place.story.cast,"essomba")
  var identity: int=king.model.get_instance_id()
  var king_pose:=king.skeleton.get_node("JeuCorps") as PerformancePose
  var king_face:=king_pose.last_face
  var akissi:=StagingCast.find(place,place.story.cast,"akissi")
  var previous:=akissi.skeleton.get_node("JeuCorps") as PerformancePose
  var before: float=(previous.last_points.Spine2 as Vector3).direction_to(previous.last_points.Hips).angle_to(Vector3.DOWN)
  if mode=="restore":
   place.state.flags[ScenePerformance.TABLEAU_FLAG]={"scene":place.story.runner.scene.id,"prise":"essomba_recueillement"}
   ScenePerformance.restore(place.story,place.story.runner.scene.id)
  else:await ScenePerformance.play(place.story,"essomba_recueillement",true)
  await wait_physics_frames(4)
  var take:=_take(place)
  assert_not_null(take)
  var actor: PerformancePose=take.actors.akissi.pose
  var tilt: float=(actor.last_points.Spine2 as Vector3).direction_to(actor.last_points.Hips).angle_to(Vector3.DOWN)
  assert_lt(tilt,before*.8,"le vrai buste se redresse après le retrait, sans se lever")
  print("ESSOMBA_RECOVERY_TORSO ",mode," ",before," -> ",tilt)
  assert_eq(actor.contact_weight,0.,"la main ne reste pas accrochée au visage")
  assert_lt(actor.last_foot_error,.01,"les appuis sont conservés")
  assert_eq((StagingCast.find(place,place.story.cast,"essomba").model as Node).get_instance_id(),identity)
  king_pose=king.skeleton.get_node("JeuCorps") as PerformancePose
  assert_lt(king_pose.last_face.distance_to(king_face),.001,"aucun sursaut du corps pendant le retrait")
  assert_eq(king_pose.breath,0.)
  assert_eq(FaceLife.of(king.frame).closed_lids,1.)
  assert_almost_eq(absf(float((take.hero.pose as PerformancePose).angles.LeftForeArm[0])),10.,.01,"bras de Kamé détendus après son dernier geste")
  place.story._end(false)
  await wait_process_frames(3)
  assert_true(place.player.is_physics_processing())
  place.free()
  Settings.values.switches["mouvements_reduits"]=false

func test_the_final_shared_frame_keeps_both_witnesses_heads_and_the_kings_face_visible() -> void:
 for size: Vector2i in [Vector2i(1920,1080),Vector2i(2340,1080)]:
  var viewport:=SubViewport.new()
  viewport.size=size
  viewport.own_world_3d=true
  add_child_autofree(viewport)
  var place:=await _place(viewport)
  ScenePerformance.play(place.story,"essomba_recueillement")
  var take:=_take(place)
  take.set_process(false)
  var akissi:=StagingCast.find(place,place.story.cast,"akissi")
  var probes: Array=[]
  for body: Node3D in [akissi.model,place.player.model]:
   var probe:=Probe.new()
   probe.model=body
   probe.region="Head"
   body.skeleton.add_child(probe)
   probes.append(probe)
  var band:=CinemaBars.bar_height(Vector2(size),UiTokens.size("cinema_rapport"))
  var safe:=Rect2(Vector2(24,band+12),Vector2(size)-Vector2(48,2*(band+12)))
  for at: float in [.6,1.3,3.2]:
   take._apply(at)
   for probe: Node in probes:probe.requested=true
   await wait_physics_frames(3)
   for probe: Node in probes:
    assert_gt(probe.points.size(),100)
    assert_eq(probe.missing_bindings,0)
    assert_lt(probe.rest_error,.001)
    var framed:=true
    for point: Vector3 in probe.points:
     if take.camera.is_position_behind(point) or not safe.has_point(take.camera.unproject_position(point)):framed=false
    assert_true(framed,"vraie tête complète dans le plan de recueillement, "+str(size)+" à "+str(at))
   var king:=StagingCast.find(place,place.story.cast,"essomba")
   var pose:=king.skeleton.get_node("JeuCorps") as PerformancePose
   assert_true(safe.has_point(take.camera.unproject_position(pose.last_face)))
  take.settle()
  place.story._end(false)
  viewport.free()
  await wait_process_frames(2)
