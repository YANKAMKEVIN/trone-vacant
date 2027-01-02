extends GutTest
func test_export_actual_kneel():
 Graphics.setup("haut")
 var state:=Boot.debug_state("chapitre9_region");state.flags["ch9.etape"]="serment";state.flags["recit.ch9_12_funerailles"]=true;state.position=Vector3(-5,0,2);ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var place:=Place.create(state);place.shots_enabled=true;add_child_autofree(place)
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 await wait_process_frames(12)
 if place.story.runner!=null:place.story._end(false)
 place.story.runner=StoryRunner.new(place.story.catalog.scene("ch9_12_serment"),state.flags);place.story.cast.refresh()
 ScenePerformance.play(place.story,"fleuve_serment_etonde")
 var take:ScenePerformance
 for child:Node in place.get_children():
  if child is ScenePerformance and child.id=="fleuve_serment_etonde":take=child
 assert_not_null(take)
 if take==null:return
 take.set_process(false)
 var model:CharacterModel=take.actors.etonde.model
 var probe=load("res://tools/animation/robe_tamo/capture_probe.gd").new();probe.model=model;probe.place=place;probe.performance=take.actors.etonde.pose;probe.floor_y=model.global_position.y;probe.requested=false;model.skeleton.add_child(probe)
 DirAccess.make_dir_recursive_absolute("/private/tmp/etonde-cloth-a")
 for index in range(1,17):
  var value:=float(index)/16.;var low:=0.;var high:=1.
  for i in 24:
   var mid:=(low+high)*.5
   if smoothstep(0.,1.,mid)<value:low=mid
   else:high=mid
  var at:=.7+2.2*(low+high)*.5;take.time=at;take._apply(at);await wait_process_frames(3)
  probe.destination="/private/tmp/etonde-cloth-a/etonde-d%02d.json"%index;probe.done=false;probe.requested=true
  await wait_process_frames(2)
  assert_true(probe.done)
 take.settle();place.free();await wait_process_frames(4)
