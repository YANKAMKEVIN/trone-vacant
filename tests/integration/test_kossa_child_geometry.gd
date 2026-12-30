extends GutTest
const Surface=preload("res://tests/helpers/skin_contact_probe.gd")
const Cross=preload("res://tests/helpers/skin_intersections.gd")
const Clock=preload("res://game/story/performance_approach_timing.gd")
var names:Dictionary
var tier:String
var overrides:Dictionary
func before_each():
 names=HeroNames.flags;tier=Graphics.tier;overrides=Graphics.overrides.duplicate(true);Graphics.setup("haut")
func after_each():
 HeroNames.flags=names;Graphics.tier=tier;Graphics.overrides=overrides
func _place(start:Vector2) -> Place:
 var state:=Boot.debug_state("chapitre4_region");state.flags.merge({"ch4.etape":"fievre_kossa","recit.ch4_03_kossa":true,"deblocage.voie.soin":true},true)
 state.position=Vector3(start.x,0,start.y);state.position.y=RoomLayout.load_place(state.place).ground_y(start.x,start.y)
 ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var place:=Place.create(state);place.shots_enabled=true;add_child_autofree(place)
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 await wait_process_frames(6)
 if place.story.runner!=null:place.story._end(false)
 place.story.runner=StoryRunner.new(StoryCatalog.shared().scene("ch4_03_malade_1"),state.flags)
 await ScenePerformance.play(place.story,"kossa_mere_ecoute",true)
 return place
func _take(place:Place) -> ScenePerformance:
 ScenePerformance.play(place.story,"kossa_soin_enfant")
 for child:Node in place.get_children():
  if child is ScenePerformance and child.id=="kossa_soin_enfant":child.set_process(false);return child
 return null
func test_real_bodies_remain_separate_during_the_approach_channel_and_recovery():
 for start:Vector2 in [Vector2(84.6,71.8),Vector2(81,70),Vector2(83,68),Vector2(83,73)]:
  var place:=await _place(start);var take:=_take(place);assert_not_null(take)
  if take==null:return
  var bodies:Dictionary={}
  for who:String in ["fils_kossa","mere_kossa","sika"]:
   var model:Node3D=place.player.model if who=="sika" else take.actors[who].model
   var probe:=Surface.new();probe.model=model;probe.region="Spine";model.skeleton.add_child(probe);bodies[who]=probe
  for cue:float in [0.,.525,1.225,1.925,2.625,3.15,5.2,6.8,8.2,10.,11.5,13.2]:
   take._apply(Clock.at(take.spec,cue));await wait_process_frames(4)
   for probe:Node in bodies.values():probe.requested=true
   await wait_process_frames(3)
   for who:String in ["fils_kossa","mere_kossa"]:
    assert_gt(bodies[who].points.size(),100);assert_lt(float(bodies[who].rest_error),.001)
    assert_eq(int(Cross.measure(bodies.sika,bodies[who]).crossings),0,"Sika / "+who+" depuis "+str(start)+" au temps "+str(cue))
    assert_eq(int(Cross.measure(bodies[who],bodies.sika).crossings),0)
  take.settle();place.story._end(false);place.free();await wait_process_frames(4)
func test_walking_faces_its_actual_motion_and_respects_the_authored_speed():
 for start:Vector2 in [Vector2(84.6,71.8),Vector2(81,70),Vector2(83,68),Vector2(83,73)]:
  var place:=await _place(start);var take:=_take(place)
  for cue:float in [.525,1.225,1.925,2.625]:
   var at:=Clock.at(take.spec,cue);take._apply(at-.01);var before:=place.player.position
   take._apply(at+.01);var motion:Vector3=place.player.position-before;motion.y=0;take._apply(at)
   if motion.length()>.001:
    var forward:=Vector3(-sin(place.player.facing),0,-cos(place.player.facing))
    assert_gt(forward.dot(motion.normalized()),.98);assert_lte(motion.length()/.02,1.43)
  take.settle();place.story._end(false);place.free();await wait_process_frames(4)

func test_the_real_back_of_the_head_rests_above_the_ground_on_the_mat():
 var place:=await _place(Vector2(84.6,71.8));var take:=_take(place)
 var model:CharacterModel=take.actors.fils_kossa.model
 var head:=Surface.new();head.model=model;head.region="Head";model.skeleton.add_child(head)
 for cue:float in [0.,8.2,11.5,13.2]:
  take._apply(Clock.at(take.spec,cue));await wait_process_frames(4)
  head.requested=true;await wait_process_frames(3)
  assert_gt(head.points.size(),30);assert_lt(float(head.rest_error),.001)
  var minimum:=INF
  for point:Vector3 in head.points:
   var local:=place.to_local(point)
   minimum=minf(minimum,local.y-place.layout.ground_y(local.x,local.z))
  print("CHILD_HEAD_MAT ",cue," ",minimum)
  assert_between(minimum,.018,.045,"la tête réelle repose au niveau de la natte, sans passer sous le terrain")
 take.settle();place.story._end(false);place.free();await wait_process_frames(4)
