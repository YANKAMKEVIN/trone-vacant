extends RefCounted
func run(tree: SceneTree) -> void:
 Engine.set_meta("qa",true)
 Graphics.setup("haut")
 var state:=Boot.debug_state("chapitre10_region")
 state.flags["ch10.etape"]="vallee"
 state.flags["recit.ch10_03_tribut"]=true
 state.flags["deblocage.voie.soin"]=true
 state.position=Vector3(112.5,0,50.5)
 state.position.y=RoomLayout.load_place(state.place).ground_y(112.5,50.5)
 ChapterCards.mark_seen(state.flags)
 HeroNames.flags=state.flags
 var place:=Place.create(state)
 tree.root.add_child(place)
 place.shots_enabled=true
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 for i in 8:await tree.process_frame
 if place.story.runner!=null:place.story._end(false)
 place.story.runner=StoryRunner.new(StoryCatalog.shared().scene("ch10_03_tamo"),state.flags)
 ScenePerformance.play(place.story,"tamo_soin")
 var take:=place.get_node("Interpretation") as ScenePerformance
 take.set_process(false)
 var probe:=load("res://tools/animation/robe_tamo/capture_probe.gd").new() as SkeletonModifier3D
 probe.model=place.player.model;probe.place=place;probe.floor_y=place.player.global_position.y;probe.requested=false
 place.player.model.skeleton.add_child(probe)
 var samples: Array=[]
 for index in range(1,17):
  var value:=float(index)/16.
  samples.append({"name":"d%02d"%index,"time":.65+.85*_inverse(value),"a":value,"b":0.})
 for sample: Dictionary in samples:await _dump(tree,take,probe,sample)
 take.settle()
 ScenePerformance.play(place.story,"tamo_relever")
 for child: Node in place.get_children():
  if child is ScenePerformance and child.id=="tamo_relever":take=child
 take.set_process(false)
 probe.get_parent().move_child(probe,probe.get_parent().get_child_count()-1)
 samples=[]
 for index in range(1,9):
  var value:=float(index)/8.
  samples.append({"name":"b%02d"%index,"time":1.3+.7*_inverse(value),"a":1.-value,"b":value})
 for index in range(1,9):
  var value:=float(index)/8.
  samples.append({"name":"u%02d"%index,"time":2.+1.2*_inverse(value),"a":0.,"b":1.-value})
 for sample: Dictionary in samples:await _dump(tree,take,probe,sample)
 take.settle();place.story._end(false);place.queue_free()
 for i in 24:await tree.process_frame
 tree.quit()

func _inverse(value: float) -> float:
 var low:=0.;var high:=1.
 for i in 24:
  var mid:=(low+high)*.5
  if smoothstep(0.,1.,mid)<value:low=mid
  else:high=mid
 return (low+high)*.5

func _dump(tree: SceneTree,take: ScenePerformance,probe: Node,sample: Dictionary) -> void:
 take._apply(float(sample.time))
 probe.performance=take.hero.pose
 for i in 8:await tree.physics_frame
 probe.destination="/private/tmp/sika-cloth-"+str(sample.name)+".json";probe.done=false;probe.requested=true
 for i in 8:
  await tree.physics_frame
  if probe.done:break
 print("CLOTH_SAMPLE ",JSON.stringify(sample))
