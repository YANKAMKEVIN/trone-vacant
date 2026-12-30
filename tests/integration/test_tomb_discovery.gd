extends GutTest
const SCENE="ch4_06_tombeau"
var names:Dictionary
var reduced:bool
var tier:String
var overrides:Dictionary
func before_each():
 names=HeroNames.flags;reduced=Settings.values.switch("mouvements_reduits")
 tier=Graphics.tier;overrides=Graphics.overrides.duplicate(true);Graphics.setup("haut")
 Settings.values.set_switch("mouvements_reduits",false)
func after_each():
 HeroNames.flags=names;Settings.values.set_switch("mouvements_reduits",reduced)
 Graphics.tier=tier;Graphics.overrides=overrides
func _director() -> StoryDirector:
 var state:=Boot.debug_state("chapitre4_region");state.place="portes_veilleuses";state.moment="soir";state.position=Vector3(3.4,0,4.)
 state.flags.merge({"ch4.etape":"tombeau","recit.ch4_06_soir":true},true)
 ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var place:=Place.create(state);place.shots_enabled=true;add_child_autofree(place)
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 await wait_process_frames(6)
 if place.story.runner!=null:place.story._end(false)
 return place.story
func _take(d:StoryDirector,key:String) -> ScenePerformance:
 for node:Node in d.place.get_children():
  if node is ScenePerformance and node.id==key:return node
 return null
func _arrival(d:StoryDirector):
 var scene:=d.catalog.scene(SCENE)
 for i in scene.steps.size():
  if scene.steps[i].get("id","")=="tombeau_aya_arrivee":d.host.state.flags[StoryRunner.RESUME_FLAG]=StoryCheckpoint.capture(scene,i,false);break
 d.play(SCENE)
func test_the_discovery_and_arrival_keep_one_real_cloth_and_no_extra_actor():
 var d:=await _director();d.play(SCENE);var initial:=_take(d,"tombeau_decouverte")
 assert_not_null(initial)
 if initial==null:return
 initial.settle();await wait_process_frames(3)
 assert_true(str(d.runner.current().get("texte","")).begins_with("(La Vision"))
 var item:Node3D=initial.objects.tissu_aube.node;var identity:=item.get_instance_id()
 d._next();assert_true(str(d.runner.current().get("texte","")).begins_with("(Dans la terre"))
 d._next();var lift:=_take(d,"tombeau_tissu_soulever")
 assert_not_null(lift)
 if lift==null:return
 lift.settle();var arrival:=_take(d,"tombeau_aya_arrivee")
 assert_not_null(arrival)
 if arrival==null:return
 arrival.settle();await wait_process_frames(4)
 assert_true(is_instance_valid(item));assert_eq(arrival.objects.tissu_aube.node.get_instance_id(),identity)
 assert_eq(d.place.find_children("Pnj_aya_portes","StaticBody3D",true,false).size(),1)
 assert_true(str(d.runner.current().texte).begins_with("(Elle est venue sans bruit.)"))
 assert_false(bool(d.host.state.flags.get("ch4.tombeau",false)),"aucune conséquence appliquée avant la fin")
func test_skipping_the_arrival_reaches_the_same_line_on_the_same_appuis():
 var d:=await _director();_arrival(d);var arrival:=_take(d,"tombeau_aya_arrivee")
 assert_not_null(arrival)
 if arrival==null:return
 var aya:Node3D=arrival.actors.mere_aya.body
 assert_almost_eq(aya.position,Vector3(-1,0,3.8),Vector3(.01,.01,.01))
 arrival.settle();await wait_process_frames(3)
 assert_almost_eq(aya.position,Vector3(3.08,0,3.35),Vector3(.01,.01,.01))
 assert_true(str(d.runner.current().texte).begins_with("(Elle est venue sans bruit.)"))
 assert_true(d.place.player.position.is_equal_approx(Vector3(3.65,0,3.4)),"la reprise restaure l'appui où Sika tient l'étoffe")
func test_reduced_motion_preserves_the_discovery_text_and_object():
 Settings.values.set_switch("mouvements_reduits",true)
 var d:=await _director();d.play(SCENE);await wait_process_frames(3)
 assert_true(str(d.runner.current().texte).begins_with("(La Vision"))
 assert_not_null(_take(d,"tombeau_decouverte").objects.tissu_aube.node)
func test_2d_preserves_all_discovery_and_identity_lines():
 var d:=await _director();d.place.shots_enabled=false;d.line_presented.disconnect(d.staging._on_line)
 var host:=StoryHost.new();host.state=d.host.state;d.host=host;d.play(SCENE)
 var lines:Array=[]
 while d.runner!=null and d.runner.current_kind()=="dit":
  var text:=str(d.runner.current().texte);lines.append(text)
  if text.begins_with("(Aya reprend"):break
  d._next()
 assert_eq(lines.size(),8);assert_true(str(lines[0]).begins_with("(La Vision"))
 assert_eq(lines[6],"Elle savait le tien. C'était assez pour elle.")
 assert_false("Alma" in " ".join(lines));assert_true(str(lines[7]).begins_with("(Aya reprend"))
 assert_null(_take(d,"tombeau_decouverte"))

func _start(d:StoryDirector,key:String):
 var scene:=d.catalog.scene(SCENE)
 for i in scene.steps.size():
  if scene.steps[i].get("id","")==key:d.host.state.flags[StoryRunner.RESUME_FLAG]=StoryCheckpoint.capture(scene,i,false);break
 d.play(SCENE)
func _prop_surface(root:Node3D) -> Node:
 var result=load("res://tests/helpers/skin_contact_probe.gd").new()
 for mesh:MeshInstance3D in root.find_children("*","MeshInstance3D",true,false):
  var faces:=mesh.mesh.get_faces()
  for i in range(0,faces.size(),3):result.triangles.append([mesh.global_transform*faces[i],mesh.global_transform*faces[i+1],mesh.global_transform*faces[i+2]])
 return result
func _skin(model:Node3D,side:String="") -> Node:
 var result=load("res://tests/helpers/skin_contact_probe.gd").new();result.model=model;result.side=side
 if side.is_empty():result.region="Spine"
 model.skeleton.add_child(result);return result
func _palm_range(hand:Node) -> Dictionary:
 var palm:=PerformanceReach.palm(hand.model.skeleton,hand.side+"Hand",true)
 var low:=INF;var label:=""
 for i in hand.points.size():
  var at:float=(hand.points[i]-(palm.center as Vector3)).dot((palm.basis as Basis).y)
  if at<low:low=at;label=hand.groups[i]
 return {"minimum":low,"os":label,"centre":str(palm.center),"normale":str((palm.basis as Basis).y)}
func test_the_real_pickup_keeps_the_body_out_of_the_stone_and_cloth_above_ground():
 var d:=await _director();_start(d,"tombeau_tissu_soulever");var take:=_take(d,"tombeau_tissu_soulever")
 assert_not_null(take)
 if take==null:return
 take.set_process(false)
 var body:=_skin(d.place.player.model);var hand:=_skin(d.place.player.model,"Right")
 var stone:=_prop_surface(d.place.get_node("Salle/Objets/pierre_sans_nom"))
 var lower=load("res://tests/helpers/lower_body_surface_probe.gd").new();lower.model=d.place.player.model;lower.place=d.place;d.place.player.model.skeleton.add_child(lower)
 var cross=load("res://tests/helpers/skin_intersections.gd");var closest=load("res://tests/helpers/triangle_nearest.gd")
 for at:float in [1.5,2.1,2.7,3.2,3.49,3.5,3.8,4.1,4.5,5.,5.3,5.7,6.1,6.5,7.2,8.]:
  take._apply(at);await wait_process_frames(4)
  take._apply(at);await wait_process_frames(3) # Le tissu au sol reçoit les repères de peau publiés par le squelette.
  body.requested=true;hand.requested=true;lower.requested=true;await wait_process_frames(3)
  assert_gte(float(lower.result.minimum),-.003,"tissu et semelles / "+str(at))
  assert_eq(int(cross.measure(body,stone).crossings),0,"corps hors de la pierre / "+str(at))
  assert_eq(int(cross.measure(stone,body).crossings),0)
  var cloth:=_prop_surface(take.objects.tissu_aube.node)
  var minimum:=INF
  for triangle:Array in cloth.triangles:
   for point:Vector3 in triangle:minimum=minf(minimum,point.y)
  assert_gte(minimum,-.003,"étoffe hors du terrain / "+str(at))
  var into_cloth:Dictionary=cross.measure(body,cloth)
  if int(into_cloth.crossings)>0:print("TOMB_PICKUP_CLOTH ",at," ",JSON.stringify(into_cloth)," PEAU ",JSON.stringify(_palm_range(hand)))
  assert_eq(int(into_cloth.crossings),0,"corps hors de l'étoffe / "+str(at))
  var into_body:Dictionary=cross.measure(cloth,body)
  if int(into_body.crossings)>0:print("TOMB_PICKUP_CLOTH_IN_BODY ",at," ",JSON.stringify(into_body))
  assert_eq(int(into_body.crossings),0,"étoffe / corps / "+str(at))
  if at>=2.7 and at<3.5:
   var tree:Dictionary=closest.build(cloth.triangles);var gap:=INF
   for point:Vector3 in hand.points:gap=minf(gap,float(closest.nearest(point,tree,cloth.triangles).distance))
   assert_lte(sqrt(gap),.01,"peau réelle / lisière avant de soulever / "+str(at))
  cloth.free()
 stone.free();take.settle();d._end(false)
func test_the_exchange_keeps_real_bodies_separate_and_transfers_one_cloth():
 var d:=await _director()
 await ScenePerformance.play(d,"tombeau_tissu_soulever",true)
 await ScenePerformance.play(d,"tombeau_aya_arrivee",true)
 _start(d,"tombeau_aya_depart");var take:=_take(d,"tombeau_aya_depart")
 assert_not_null(take)
 if take==null:return
 take.set_process(false)
 var a:=_skin(d.place.player.model);var b:=_skin(take.actors.mere_aya.model)
 var ah:=_skin(d.place.player.model,"Right");var bh:=_skin(take.actors.mere_aya.model,"Left")
 var cross=load("res://tests/helpers/skin_intersections.gd");var closest=load("res://tests/helpers/triangle_nearest.gd")
 var identity:int=take.objects.tissu_aube.node.get_instance_id()
 for at:float in [.5,1.3,2.,2.79,2.8,3.,3.4,3.8,4.3,4.8,5.8,6.3,9.,12.]:
  take._apply(at);await wait_process_frames(4)
  take._apply(at);await wait_process_frames(3)
  for probe:Node in [a,b,ah,bh]:probe.requested=true
  await wait_process_frames(3)
  assert_eq(int(cross.measure(a,b).crossings),0,"Sika / Aya / "+str(at))
  assert_eq(int(cross.measure(b,a).crossings),0)
  assert_eq(take.objects.tissu_aube.node.get_instance_id(),identity)
  var cloth:=_prop_surface(take.objects.tissu_aube.node);var minimum:=INF
  for triangle:Array in cloth.triangles:
   for point:Vector3 in triangle:minimum=minf(minimum,point.y)
  assert_gte(minimum,-.003)
  for body:Node in [a,b]:
   var into_cloth:Dictionary=cross.measure(body,cloth)
   if int(into_cloth.crossings)>0:print("TOMB_EXCHANGE_CLOTH ",at," ",body.model.name," ",JSON.stringify(into_cloth))
   assert_eq(int(into_cloth.crossings),0,"corps / tissu / "+str(at))
   var into_body:Dictionary=cross.measure(cloth,body)
   if int(into_body.crossings)>0:print("TOMB_EXCHANGE_CLOTH_IN_BODY ",at," ",body.model.name," ",JSON.stringify(into_body))
   assert_eq(int(into_body.crossings),0,"étoffe / "+body.model.name+" / "+str(at))
  if at>=1.3 and at<2.8:
   var tree:Dictionary=closest.build(cloth.triangles)
   for hand:Node in [ah,bh]:
    var gap:=INF
    for point:Vector3 in hand.points:gap=minf(gap,float(closest.nearest(point,tree,cloth.triangles).distance))
    assert_lte(sqrt(gap),.012,"peau réelle / coin de l'étoffe / "+str(at))
  cloth.free()
 take.time=float(take.spec.duree)-.001;take._process(.002);await wait_process_frames(4)
 assert_true(bool(d.host.state.flags.get("ch4.tombeau",false)))
 assert_eq(str(d.host.state.flags.get("ch4.etape","")),"chambre")
func test_authentic_pre_animation_checkpoints_restore_the_right_phase_without_replaying_it():
 var old:=StoryScene.from_data(DataFile.load_dict("res://tests/fixtures/recit/ch4_06_tombeau_954c.json"))
 for index:int in [5,10]:
  var d:=await _director()
  d.host.state.flags[StoryRunner.RESUME_FLAG]=StoryCheckpoint.capture(old,index,false)
  d.play(SCENE);await wait_process_frames(4)
  assert_eq(str(d.runner.current().get("texte","")),str(old.steps[index].texte))
  var key:="tombeau_aya_arrivee" if index==5 else "tombeau_aya_depart"
  var take:=_take(d,key);assert_not_null(take,key)
  if take==null:continue
  assert_false(take.playing,"reprise instantanée du tableau, pas du geste")
  assert_false(bool(d.host.state.flags.get("ch4.tombeau",false)))
  var expected:=Vector3(3.08,0,3.35) if index==5 else Vector3(.5,0,-3.3)
  assert_almost_eq((take.actors.mere_aya.body as Node3D).position,expected,Vector3(.01,.01,.01))
  if index==10:
   d._next();assert_true(bool(d.host.state.flags.get("ch4.tombeau",false)))
  elif d.runner!=null:d._end(false)
func test_a_checkpoint_before_the_departure_restores_the_holding_tableau():
 var d:=await _director();_start(d,"tombeau_aya_depart")
 var take:=_take(d,"tombeau_aya_depart");assert_not_null(take)
 if take==null:return
 assert_almost_eq((take.actors.mere_aya.body as Node3D).position,Vector3(3.08,0,3.35),Vector3(.01,.01,.01))
 assert_almost_eq(d.place.player.position,Vector3(3.65,0,3.4),Vector3(.01,.01,.01))
 take.settle()
 assert_true(str(d.runner.current().get("texte","")).begins_with("(Aya reprend"),"passer ne supprime pas le geste non vu")
 assert_false(bool(d.host.state.flags.get("ch4.tombeau",false)))
 d._next();assert_true(bool(d.host.state.flags.get("ch4.tombeau",false)))
 assert_eq(str(d.host.state.flags.get("ch4.etape","")),"chambre")
func test_a_played_cloth_does_not_change_the_shared_source_mesh():
 var resource:=load("res://assets/decor/recit/lambeau_aube.tscn") as PackedScene
 var reference:=resource.instantiate();var mesh:=reference.find_child("Indigo",true,false) as MeshInstance3D
 var before:PackedVector3Array=mesh.mesh.get_faces().duplicate();reference.free()
 var d:=await _director();_start(d,"tombeau_tissu_soulever");var take:=_take(d,"tombeau_tissu_soulever")
 take._apply(4.5);await wait_process_frames(6)
 var fresh:=resource.instantiate();mesh=fresh.find_child("Indigo",true,false) as MeshInstance3D
 assert_eq(mesh.mesh.get_faces(),before,"les plis d'une instance ne modifient pas le maillage chargé par les autres")
 fresh.free();take.settle();d._end(false)

func test_the_transfer_never_exposes_the_new_bone_attachment_before_its_modifier():
 var d:=await _director()
 await ScenePerformance.play(d,"tombeau_tissu_soulever",true)
 await ScenePerformance.play(d,"tombeau_aya_arrivee",true)
 _start(d,"tombeau_aya_depart");var take:=_take(d,"tombeau_aya_depart")
 assert_not_null(take)
 if take==null:return
 take.set_process(false);take._apply(2.79);await wait_process_frames(6)
 var cloth:Node3D=take.objects.tissu_aube.node
 var marker:=cloth.find_child("PriseReception",true,false) as Marker3D
 var before:=marker.global_position
 take._apply(2.8)
 assert_lt(marker.global_position.distance_to(before),.03,"le transfert conserve le vrai repère avant le premier passage du modificateur")
 for i in 4:
  await wait_process_frames(1)
  assert_lt(marker.global_position.distance_to(before),.03,"aucune image intermédiaire au niveau de la hanche / "+str(i))
 take.settle();d._end(false)
