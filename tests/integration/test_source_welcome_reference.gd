extends GutTest
## À l’arrivée de Sika, Ndèye s’adresse à l’enfant sans lui tourner le dos.
const Surface=preload("res://tests/helpers/skin_contact_probe.gd")
var previous_names: Dictionary
var previous_tier: String
var previous_overrides: Dictionary
func before_each():
 previous_names=HeroNames.flags;previous_tier=Graphics.tier;previous_overrides=Graphics.overrides.duplicate(true)
 var requested:=OS.get_environment("TV_QA_TIER")
 if not requested.is_empty():Graphics.setup(requested)
func after_each():
 HeroNames.flags=previous_names;Graphics.tier=previous_tier;Graphics.overrides=previous_overrides
func test_ndeye_faces_the_child_and_keeps_her_portrait_clear_of_the_real_panel() -> void:
 for size: Vector2i in [Vector2i(1920,1080),Vector2i(2340,1080)]:
  var state:=Boot.debug_state("chapitre3_region")
  state.moment="matin";state.position=Vector3(-57,0,-30)
  state.flags.merge({"ch3.etape":"reve","recit.ch3_01_reve":true},true)
  var scene:=StoryCatalog.shared().scene("ch3_01_reve")
  for index in scene.steps.size():
   if str(scene.steps[index].get("texte","")).begins_with("Encore ce rêve"):
    state.flags[StoryRunner.RESUME_FLAG]=StoryCheckpoint.capture(scene,index,true);break
  ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
  var viewport:=SubViewport.new();viewport.size=size;viewport.own_world_3d=true;add_child_autofree(viewport)
  var place:=Place.create(state);place.shots_enabled=false;viewport.add_child(place)
  place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
  await wait_process_frames(6);place.shots_enabled=true
  place.state.flags.erase("recit.ch3_01_reve");place.story.play(scene.id);await wait_process_frames(6)
  place.story.panel.tap();place.story.panel.tap();await wait_process_frames(6)
  assert_true(str(place.story.runner.current().get("texte","")).begins_with("Bon. Je parlerai"))
  assert_eq(place.player.hero,"sika")
  var body:=StagingCast.find(place,place.story.cast,"ndeye")
  assert_false(body.is_empty())
  if body.is_empty():place.free();continue
  var toward:=place.player.global_position-(body.body as Node3D).global_position;toward.y=0
  assert_gt((-(body.body as Node3D).global_basis.z).dot(toward.normalized()),.98,"le buste doit suivre l’intention du dialogue")
  place.story.staging._process(1.)
  var skin:=Surface.new();skin.model=body.frame;skin.region="Head";body.skeleton.add_child(skin)
  skin.requested=true;await wait_process_frames(4)
  var camera:=place.get_viewport().get_camera_3d();var low:=Vector2(INF,INF);var high:=Vector2(-INF,-INF);var behind:=false
  for point: Vector3 in skin.points:
   behind=behind or camera.is_position_behind(point)
   var screen:=camera.unproject_position(point);low=low.min(screen);high=high.max(screen)
  var top:=CinemaBars.bar_height(Vector2(size),UiTokens.size("cinema_rapport"))+12.
  var bottom:=place.story.panel.box.get_global_rect().position.y-12.
  assert_gt(skin.points.size(),30);assert_false(behind)
  assert_between(low.x,24.,float(size.x)-24.);assert_between(high.x,24.,float(size.x)-24.)
  assert_between(low.y,top,bottom);assert_between(high.y,top,bottom)
  assert_false(place.state.flags.get("chapitre3.fini",false),"le début n’anticipe pas l’ellipse adulte")
  place.story._end(false);place.free();await wait_process_frames(3)
