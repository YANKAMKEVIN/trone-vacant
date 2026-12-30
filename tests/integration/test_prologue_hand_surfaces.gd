extends GutTest
## Le contact choisi garde la vraie peau et un poignet naturel, y compris pendant le retrait.
const Surface:=preload("res://tests/helpers/skin_contact_probe.gd")
var names: Dictionary
var tier: String
var overrides: Dictionary
func before_each() -> void:
 names=HeroNames.flags;tier=Graphics.tier;overrides=Graphics.overrides.duplicate(true)
 var requested:=OS.get_environment("TV_QA_TIER")
 if not requested.is_empty():Graphics.setup(requested)
func after_each() -> void:
 HeroNames.flags=names;Graphics.tier=tier;Graphics.overrides=overrides
func test_both_choices_touch_real_skin_and_clear_it_through_approach_and_release() -> void:
 var rows: Array=[]
 for who: String in ["nale","alma"]:
  var state:=Boot.debug_state("prologue")
  state.flags.merge({"eclairage":"nuit","recit.prologue_04":true,"recit.prologue_06":true},true)
  state.position=Vector3(0,0,-3);ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
  var place:=Place.create(state);place.shots_enabled=false;add_child(place)
  place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
  await wait_process_frames(6)
  if place.story.runner!=null:place.story._end(false)
  place.story.runner=StoryRunner.new(StoryCatalog.shared().scene("prologue_07"),state.flags)
  place.shots_enabled=true
  ScenePerformance.play(place.story,"kame_main_"+who)
  var take: ScenePerformance
  for node in place.get_children():
   if node is ScenePerformance and node.id=="kame_main_"+who:take=node
  assert_not_null(take)
  if take==null:place.free();continue
  take.set_process(false)
  var own:=Surface.new();own.model=take.actors[who].model;own.side="Right" if who=="nale" else "Left";own.model.skeleton.add_child(own)
  var child:=Surface.new();child.model=place.player.model;child.side="Right";child.model.skeleton.add_child(child)
  for index in 33:
   var at:=.85+.05*index
   take._apply(at);await wait_process_frames(4)
   own.requested=true;child.requested=true;await wait_process_frames(3)
   var forward:=preload("res://tests/helpers/skin_intersections.gd").measure(own,child)
   var reverse:=preload("res://tests/helpers/skin_intersections.gd").measure(child,own)
   assert_eq(int(forward.crossings),0,"arêtes de la main vers Kamé : "+who+" / "+str(at))
   assert_eq(int(reverse.crossings),0,"arêtes de Kamé vers la main : "+who+" / "+str(at))
   assert_eq(own.missing_bindings+child.missing_bindings,0)
   assert_lt(maxf(own.rest_error,child.rest_error),.001)
   if at>=1.399 and at<=1.851:
    var gap:=preload("res://tests/helpers/skin_surface_gap.gd").measure(own,child,take.hero.pose.last_points.RightHand,Vector3.UP)
    assert_lt(float(gap.palm_minimum),.012,"contact de vraie peau pendant le maintien")
    assert_gte(int(gap.palm_contacts),2,"plusieurs points de peau proches, pas un seul os")
    var palm:=PerformanceReach.palm(own.model.skeleton,own.side+"Hand")
    var pose: PerformancePose=take.actors[who].pose
    var wrist: Vector3=(pose.last_points[own.side+"Hand"] as Vector3)-(pose.last_points[own.side+"ForeArm"] as Vector3)
    assert_gt(wrist.normalized().dot((palm.basis as Basis).z),.3,"poignet dans le prolongement de l’avant-bras")
    rows.append({"qui":who,"temps":at,"ecart_paume":gap.palm_minimum,"points":gap.palm_contacts})
  place.story._end(false);place.free();await wait_process_frames(3)
 print("PROLOGUE_HAND_SKIN ",JSON.stringify(rows))
 assert_eq(rows.size(),20)
func test_after_either_choice_nales_real_face_keeps_priority_over_the_witness() -> void:
 for who: String in ["nale","alma"]:
  for size: Vector2i in [Vector2i(1920,1080),Vector2i(2340,1080)]:
   var state:=Boot.debug_state("prologue")
   state.flags.merge({"eclairage":"nuit","recit.prologue_04":true,"recit.prologue_06":true,"prologue.main":who},true)
   state.position=Vector3(-.4,0,-4.62) if who=="nale" else Vector3(.53,0,-3.6)
   ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
   var scene:=StoryCatalog.shared().scene("prologue_07")
   for index in scene.steps.size():
    if str(scene.steps[index].get("texte","")).begins_with("Une moitié"):
     state.flags[StoryRunner.RESUME_FLAG]=StoryCheckpoint.capture(scene,index,true);break
   var viewport:=SubViewport.new();viewport.size=size;viewport.own_world_3d=true;add_child_autofree(viewport)
   var place:=Place.create(state);place.shots_enabled=false;viewport.add_child(place)
   place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
   await wait_process_frames(6);place.shots_enabled=true
   place.story.play(scene.id);await wait_process_frames(6);place.story.staging._process(1.0)
   var actor:=StagingCast.find(place,place.story.cast,"nale")
   assert_false(actor.is_empty())
   var head:=Surface.new();head.model=actor.model;head.region="Head";head.model.skeleton.add_child(head)
   head.requested=true;await wait_process_frames(3)
   var camera:=place.get_viewport().get_camera_3d();var low:=Vector2(INF,INF);var high:=Vector2(-INF,-INF);var behind:=false
   for point: Vector3 in head.points:
    behind=behind or camera.is_position_behind(point)
    var screen:=camera.unproject_position(point);low=low.min(screen);high=high.max(screen)
   var top:=CinemaBars.bar_height(Vector2(size),UiTokens.size("cinema_rapport"))+12.
   var bottom:=place.story.panel.box.get_global_rect().position.y-12.
   print("NALE_AFTER_HAND_HEAD ",who," ",size," ",low," ",high)
   assert_gt(head.points.size(),30);assert_false(behind)
   assert_between(low.x,24.,float(size.x)-24.);assert_between(high.x,24.,float(size.x)-24.)
   assert_between(low.y,top,bottom);assert_between(high.y,top,bottom)
   assert_gt(high.y-low.y,float(size.y)*.18,"celle qui confie la clé n’est pas une petite figure derrière Fatou")
   place.story._end(false);place.free();await wait_process_frames(3)
