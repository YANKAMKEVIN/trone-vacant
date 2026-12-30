extends GutTest
const Surface=preload("res://tests/helpers/skin_contact_probe.gd")
const Cross=preload("res://tests/helpers/skin_intersections.gd")
const Clock=preload("res://game/story/performance_approach_timing.gd")
const Closest=preload("res://tests/helpers/triangle_nearest.gd")
var names:Dictionary
var tier:String
var overrides:Dictionary
var reduced:bool
func before_each():
 names=HeroNames.flags;tier=Graphics.tier;overrides=Graphics.overrides.duplicate(true)
 reduced=Settings.values.switch("mouvements_reduits");Settings.values.set_switch("mouvements_reduits",false)
func after_each():
 HeroNames.flags=names;Graphics.tier=tier;Graphics.overrides=overrides
 Settings.values.set_switch("mouvements_reduits",reduced)
func _bounds(triangles:Array) -> AABB:
 var result:=AABB(triangles[0][0],Vector3.ZERO)
 for triangle:Array in triangles:
  for point:Vector3 in triangle:result=result.expand(point)
 return result
func _near(triangles:Array,box:AABB) -> Node:
 var part:=Surface.new()
 for triangle:Array in triangles:
  if _bounds([triangle]).grow(.003).intersects(box):part.triangles.append(triangle)
 return part
func _fixture(start:Vector2) -> Dictionary:
 Graphics.setup("haut")
 var state:=Boot.debug_state("chapitre4_region");state.flags.merge({"ch4.etape":"fievre_kossa","recit.ch4_03_kossa":true},true)
 state.position=Vector3(start.x,0,start.y);state.position.y=RoomLayout.load_place(state.place).ground_y(state.position.x,state.position.z)
 ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var place:=Place.create(state);place.shots_enabled=true;add_child_autofree(place)
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 await wait_process_frames(12)
 if place.story.runner!=null:place.story._end(false)
 place.story.runner=StoryRunner.new(StoryCatalog.shared().scene("ch4_03_malade_3"),state.flags)
 await ScenePerformance.play(place.story,"kossa_soeur_ecoute",true)
 ScenePerformance.play(place.story,"kossa_soin_soeur")
 var take:ScenePerformance
 for node:Node in place.get_children():
  if node is ScenePerformance and node.id=="kossa_soin_soeur":take=node;break
 assert_not_null(take)
 if take==null:return {}
 take.set_process(false);await wait_process_frames(4)
 return {"place":place,"take":take}
func test_real_bodies_and_palms_remain_credible_from_four_arrivals():
 for start:Vector2 in [Vector2(114.1,66.2),Vector2(110.7,65),Vector2(112.6,63.1),Vector2(112.6,66.9)]:
  var fixture:=await _fixture(start)
  if fixture.is_empty():return
  var place:Place=fixture.place;var take:ScenePerformance=fixture.take
  assert_false(bool(take.spec.get("_contour_indisponible",false)),"un vrai trajet est trouvé, pas une didascalie de secours")
  assert_eq(take.spec.get("_obstacles_contour",[]).size(),3,"le frère et les deux compagnons réels entrent dans le détour")
  var bodies:Dictionary={}
  for who:String in ["sika","soeur_kossa","villageois","ndeye","tano"]:
   var model:Node3D=place.player.model if who=="sika" else take.actors[who].model
   var probe:=Surface.new();probe.model=model;probe.region="Spine";model.skeleton.add_child(probe);bodies[who]=probe
  var head:=Surface.new();head.model=take.actors.soeur_kossa.model;head.region="Head";head.triangle_region="Head";head.model.skeleton.add_child(head)
  var palms:Dictionary={}
  for side:String in ["Left","Right"]:
   var hand:=Surface.new();hand.model=place.player.model;hand.side=side;hand.model.skeleton.add_child(hand);palms[side]=hand
  var props:Dictionary={}
  for key:String in ["coussin_soeur_kossa","tisane_soeur_kossa"]:
   var probe:=Surface.new()
   for mesh:MeshInstance3D in take.objects[key].node.find_children("*","MeshInstance3D",true,false):
    if mesh.mesh==null:continue
    var faces:=mesh.mesh.get_faces()
    for i in range(0,faces.size(),3):probe.triangles.append([mesh.global_transform*faces[i],mesh.global_transform*faces[i+1],mesh.global_transform*faces[i+2]])
   props[key]=probe
  var lower=load("res://tests/helpers/lower_body_surface_probe.gd").new();lower.model=place.player.model;lower.place=place;place.player.model.skeleton.add_child(lower)
  var results:Array=[]
  for cue:float in [.525,1.225,1.925,2.625,3.15,3.7,5.2,5.6,6.,6.4,6.8,8.2,10.,10.4,10.9,11.7,12.,12.1,12.3,12.5,12.8,13.2,13.8,14.7]:
   take._apply(Clock.at(take.spec,cue));await wait_process_frames(4)
   for probe:Node in bodies.values()+palms.values()+[head,lower]:probe.requested=true
   await wait_process_frames(3)
   var boxes:Dictionary={}
   for who:String in bodies:
    assert_false(bodies[who].triangles.is_empty())
    boxes[who]=_bounds(bodies[who].triangles)
   var row:Dictionary={"cue":cue,"crossings":[],"palms":{},"bas_du_corps":lower.result.minimum}
   if cue>=3.7:
    assert_gte(float(lower.result.minimum),-.003,"tissu et chaussures hors du terrain / "+str(start)+" / "+str(cue))
   var names:Array=bodies.keys()
   for i in names.size():
    for j in range(i+1,names.size()):
     var a:String=names[i];var b:String=names[j]
     if not (boxes[a] as AABB).grow(.003).intersects((boxes[b] as AABB).grow(.003)):continue
     for pair:Array in [[a,b],[b,a]]:
      var measured:=Cross.measure(bodies[pair[0]],bodies[pair[1]])
      assert_eq(int(measured.crossings),0,"corps "+str(pair)+" / "+str(cue))
      if int(measured.crossings)>0:row.crossings.append({"paire":pair,"mesure":measured})
   for key:String in props:
    var box:=_bounds(props[key].triangles).grow(.003)
    if not (boxes.sika as AABB).grow(.003).intersects(box):continue
    var near:=_near(bodies.sika.triangles,box)
    if not near.triangles.is_empty():
     assert_eq(int(Cross.measure(near,props[key]).crossings),0,"Sika hors de "+key+" / "+str(start)+" / "+str(cue))
     assert_eq(int(Cross.measure(props[key],near).crossings),0)
    near.free()
   if cue>=6.8 and cue<=10.:
    var tree:=Closest.build(head.triangles)
    for side:String in palms:
     var gap:=INF
     for i in palms[side].points.size():
      if not str(palms[side].groups[i]).ends_with(side+"Hand"):continue
      gap=minf(gap,float(Closest.nearest(palms[side].points[i],tree,head.triangles).distance))
     row.palms[side]=sqrt(gap);assert_between(sqrt(gap),.001,.008,"paume / front "+side+" / "+str(cue))
   results.append(row)
  print("SISTER_CONTACTS ",str(start)," ",JSON.stringify(results))
  for probe:Node in props.values():probe.free()
  take.settle();place.story._end(false);place.free();await wait_process_frames(6)
  if get_fail_count()>0:return
