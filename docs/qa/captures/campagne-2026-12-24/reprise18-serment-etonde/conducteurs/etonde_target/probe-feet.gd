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
 var probe=load("res://build/etonde_target/feet.gd").new();probe.model=model;probe.place=place;model.skeleton.add_child(probe)
 var rows:Array=[]
 for index in 13:
  var at:float=index*.3;take.time=at;take._apply(at);await wait_process_frames(3);for side:String in ["Left","Right"]:
   probe.side=side;probe.requested=true;await wait_process_frames(2)
   rows.append({"time":at,"side":side,"model":model.model_path,"result":probe.result.duplicate(true)})
 FileAccess.open("/private/tmp/etonde-feet-points.json",FileAccess.WRITE).store_string(JSON.stringify(rows,"  "))
 take.settle();place.free();await wait_process_frames(4)
