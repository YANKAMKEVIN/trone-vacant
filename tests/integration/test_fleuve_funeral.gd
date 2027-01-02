extends GutTest
const IDS:=["fleuve_funerailles_depart","fleuve_funerailles_chant","fleuve_funerailles_retour","fleuve_funerailles_larmes"]
var previous_flags:Dictionary
var previous_reduced:bool
var previous_tier:String
var previous_overrides:Dictionary
func before_each():
 previous_flags=HeroNames.flags;previous_reduced=Settings.values.switch("mouvements_reduits")
 previous_tier=Graphics.tier;previous_overrides=Graphics.overrides.duplicate(true)
 var tier:=OS.get_environment("TV_QA_TIER")
 if not tier.is_empty():Graphics.setup(tier)
 Settings.values.switches["mouvements_reduits"]=false
func after_each():
 HeroNames.flags=previous_flags;Settings.values.switches["mouvements_reduits"]=previous_reduced
 Graphics.tier=previous_tier;Graphics.overrides=previous_overrides
func _place(reclaimed:bool=true)->Place:
 var state:=Boot.debug_state("chapitre9_region");state.flags["ch9.etape"]="serment"
 state.flags.erase("recit.ch9_12_funerailles");state.flags["fleuve.vannes"]="reprises" if reclaimed else "laissees"
 state.position=Vector3(0,0,15);ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var place:=Place.create(state);place.shots_enabled=true;add_child_autofree(place)
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 await wait_process_frames(12)
 if place.story.runner!=null:place.story._end(false)
 place.story.runner=StoryRunner.new(place.story.catalog.scene("ch9_12_funerailles"),state.flags);place.story.cast.refresh()
 return place
func _take(place:Place,id:String,instant:bool=false)->ScenePerformance:
 ScenePerformance.play(place.story,id,instant)
 for node:Node in place.get_children():
  if node is ScenePerformance and node.id==id:return node
 return null
func _end(place:Place):
 place.story._end(false);place.free();await wait_process_frames(4)
func test_same_funeral_boat_keeps_its_dressing_and_linear_motion_then_restores_its_home():
 var place:=await _place();var boat:=place.get_node("Salle/Batisses/pirogue_13") as Node3D
 var home:=boat.transform;var identity:=boat.get_instance_id();var party:=place.state.party.to_dict()
 var take:=_take(place,IDS[0]);assert_not_null(take)
 if take==null:return
 take.set_process(false);var drift:=boat.get_node("DeriveInterpretation");drift.set_process(false)
 var dressed:=boat.get_node("HabillageInterpretation");assert_eq(dressed.get_child_count(),26)
 var box:=PropPlacer.bounds(dressed)
 assert_gt(box.position.y,.20,"les fleurs ne passent pas sous le fond")
 assert_lt(box.end.y,1.,"pas de fleurs à taille d'arbre")
 assert_lt(absf(box.position.z),.59);assert_lt(absf(box.end.z),.59,"les fleurs restent dans la coque")
 var start:=Vector3(42,.06,-28);var finish:=Vector3(40.5,.06,-36.8)
 for at:float in [0.,1.,2.,4.,6.,8.]:
  take._apply(at);assert_lt(boat.position.distance_to(start.lerp(finish,at/8.)),.0001)
  assert_eq(boat.get_instance_id(),identity);assert_eq(boat.get_node("HabillageInterpretation"),dressed)
 take.settle();var before:=boat.position
 drift.advance(.5);assert_lt(boat.position.distance_to(before+Vector3(-.09,0,-.525)),.0001)
 assert_eq(place.state.party.to_dict(),party)
 take.free();await wait_process_frames(2)
 assert_true(boat.transform.is_equal_approx(home));assert_false(boat.has_node("HabillageInterpretation"));assert_false(boat.has_node("DeriveInterpretation"))
 await _end(place)
func test_actual_return_boats_carry_their_eight_real_passengers_without_accumulating_offsets():
 var place:=await _place();var take:=_take(place,IDS[2]);assert_not_null(take)
 if take==null:return
 take.set_process(false);assert_eq(take.actors.size(),8)
 var bodies:Array=[]
 for actor:Dictionary in take.actors.values():
  assert_false(bodies.has(actor.body.get_instance_id()));bodies.append(actor.body.get_instance_id())
 for at:float in [0.,2.,4.,6.,8.]:
  take._apply(at);await wait_process_frames(2)
  for key:String in ["coque_retour_0","coque_retour_1"]:
   var phase:Dictionary=take.spec.objets[key][0]
   var boat:=place.get_node("Salle/Batisses/"+str(phase.id)) as Node3D
   for who:String in phase.passagers_locaux:
    var p:Array=phase.passagers_locaux[who].position
    var body:=take.actors[who].body as Node3D
    assert_lt(boat.to_local(body.global_position).distance_to(Vector3(p[0],p[1],p[2])),.0001,"corps au même repère de la vraie coque")
    assert_true(body.global_basis.get_scale().is_equal_approx(Vector3.ONE),"aucun adulte réduit ou corps étiré")
   take._apply(at)
   for who:String in phase.passagers_locaux:
    var p:Array=phase.passagers_locaux[who].position
    assert_lt(boat.to_local(take.actors[who].body.global_position).distance_to(Vector3(p[0],p[1],p[2])),.0001,"pas de cumul entre deux applications")
 await _end(place)
func test_children_return_only_when_the_existing_vannes_choice_allows_it():
 for reclaimed:bool in [false,true]:
  var place:=await _place(reclaimed);var found:=0
  for member:Dictionary in place.story.cast.members:
   if str(member.id).begins_with("retour_") and member.body.visible:found+=1
  assert_eq(found,8 if reclaimed else 0)
  var scene:=place.story.catalog.scene("ch9_12_funerailles")
  var runner:=StoryRunner.new(scene,place.state.flags);runner.start();var events:Array=[]
  while not runner.finished:
   var step:=runner.current()
   if step.get("evenement","")=="jeu_scene":events.append(step.id)
   runner.advance()
  assert_eq(events.has(IDS[2]),reclaimed,"la branche peur ne montre pas de retour inventé")
  await _end(place)
func test_reduced_motion_and_completed_reload_do_not_replay_the_departure_or_rewards():
 Settings.values.switches["mouvements_reduits"]=true
 var place:=await _place();var party:=place.state.party.to_dict();var take:=_take(place,IDS[0]);assert_false(take.playing)
 var boat:=place.get_node("Salle/Batisses/pirogue_13") as Node3D;var position:=boat.position
 await wait_process_frames(8);assert_true(boat.position.is_equal_approx(position),"pas de dérive animée en mouvements réduits")
 take.free();place.state.flags["recit.ch9_12_funerailles"]=true
 take=_take(place,IDS[0],true);await wait_process_frames(3)
 assert_lt(boat.position.distance_to(Vector3(34.2,.06,-73.55)),.001,"une reprise après les funérailles retrouve la coque éloignée")
 assert_false(take.playing);assert_eq(place.state.party.to_dict(),party)
 await _end(place)
func test_old_canonical_lines_keep_their_anchors_and_restore_the_correct_tableau():
 var scene:=StoryCatalog.shared().scene("ch9_12_funerailles");var data:=DataFile.load_dict(ScenePerformance.STORY_PATH)
 var versions:Array=DataFile.load_dict(StoryCheckpoint.LEGACY).scenes[scene.id];var original:Dictionary
 for version:Dictionary in versions:
  if str(version.source)=="143ef044":original=version
 assert_false(original.is_empty())
 if original.is_empty():return
 for id:String in IDS:
  var index:=-1
  for i in scene.steps.size():
   if scene.steps[i].get("evenement","")=="jeu_scene" and scene.steps[i].get("id","")==id:index=i+1
  assert_gt(index,0)
  var old_index:int=original.ancres.find(scene.checkpoints[index]);assert_gte(old_index,0)
  var saved:={"scene":scene.id,"index":old_index,"cinematique":true}
  assert_eq(StoryCheckpoint.resolve(scene,saved,{}),index)
  var flags:={StoryRunner.RESUME_FLAG:saved};var runner:=StoryRunner.new(scene,flags,null,true);runner.start()
  assert_eq(runner.index,index)
  assert_eq(preload("res://game/story/performance_resume_phase.gd").choose("",data.reprises_phases,runner),id)
func test_rowers_hold_their_paddles_rigidly_and_reach_the_water_without_crossing_the_hull():
 var place:=await _place();var take:=_take(place,IDS[2]);take.set_process(false)
 var measurements:Array=[]
 for who:String in ["retour_0_3","retour_1_3"]:
  var item:Node3D=take.objects["pagaie_"+who].node
  var model:CharacterModel=take.actors[who].model
  var probe=load("res://tests/helpers/rigid_weapon_grip_probe.gd").new();probe.weapon=item;model.skeleton.add_child(probe)
  var grip:=item.find_child("Prise",true,false) as Node3D;var local_grip:=item.to_local(grip.global_position)
  var blade:=item.find_child("Pale",true,false) as MeshInstance3D;var local_tip:=item.to_local(blade.to_global(Vector3(0,.33,0)))
  var local_blade:=item.global_transform.affine_inverse()*blade.global_transform
  var wet:=0;var dry:=0
  var hull:=place.get_node("Salle/Batisses/pirogue_"+str(5 if who=="retour_0_3" else 6)) as Node3D
  for n in 17:
   var at:=float(n)*.5;take._apply(at);await wait_process_frames(2);probe.requested=true
   for i in 4:
    await wait_process_frames(1)
    if not probe.requested:break
   assert_false(probe.requested)
   for side:String in ["Left","Right"]:
    assert_almost_eq(float(probe.report.paumes[side]),.022,.003,"la vraie paume touche la hampe")
    var skel:=model.skeleton;var indices:Array=[]
    for suffix:String in ["Arm","ForeArm","Hand"]:indices.append(DialoguePose.bone_of(skel,side+suffix))
    var rest:Array[Vector3]=[]
    for bone:int in indices:rest.append(skel.global_transform*skel.get_bone_global_rest(bone).origin)
    var sample:=take._sample(take.spec.acteurs[who],at);var base:Array=take.spec.portage_mains[who][side];var shift:Array=sample.pose.get("_offset_portage_"+side,[0,0,0])
    var wanted:=model.to_global(Vector3(base[0]+shift[0],base[1]+shift[1],base[2]+shift[2]))
    var shoulder:Vector3=take.actors[who].pose.last_points[side+"Arm"]
    assert_lt(shoulder.distance_to(wanted),rest[0].distance_to(rest[1])+rest[1].distance_to(rest[2])-.008,"cible dans la vraie portée du bras, sans butée IK")
   assert_lt(float(probe.report.erreur_os),.0001,"longueurs des bras conservées")
   var actual:Transform3D=probe.report.transform;var tip:Vector3=actual*local_tip
   assert_gt(tip.y,place.layout.ground_y(tip.x,tip.z)+.02,"la pale ne racle pas le fond")
   if tip.y<=.025 and tip.y>-.65:wet+=1
   if tip.y>.06:dry+=1
   var floor_gap:=INF
   for vertex:Vector3 in blade.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
    var point:Vector3=actual*local_blade*vertex;floor_gap=minf(floor_gap,point.y-place.layout.ground_y(point.x,point.z))
   assert_gt(floor_gap,.005,"la vraie pale ne traverse pas le fond")
   var origin:=actual*local_grip;var along:=actual.basis.y.normalized();var intersections:=0
   for mesh:MeshInstance3D in hull.find_children("*","MeshInstance3D",true,false):
    var faces:=mesh.mesh.get_faces()
    for i in range(0,faces.size()-2,3):
     if Geometry3D.segment_intersects_triangle(origin,origin+along*1.65,mesh.global_transform*faces[i],mesh.global_transform*faces[i+1],mesh.global_transform*faces[i+2])!=null:intersections+=1
   assert_eq(intersections,0,"la pagaie sort par-dessus le bord")
   measurements.append({"acteur":who,"temps":at,"pale_y":tip.y,"fond_y":place.layout.ground_y(tip.x,tip.z),"marge_pale_fond":floor_gap,"croisements_coque":intersections,"paumes":probe.report.paumes,"erreur_os":probe.report.erreur_os})
  assert_gte(wet,3,"la pale touche réellement l'eau au cours de plusieurs coups")
  assert_gte(dry,2,"la pale ressort avant la récupération, au lieu de repousser sous l'eau")
 var out:=OS.get_environment("TV_QA_FUNERAL_PADDLES")
 if not out.is_empty():FileAccess.open(out,FileAccess.WRITE).store_string(JSON.stringify(measurements,"  "))
 await _end(place)
func test_mourning_faces_remain_above_the_real_dialogue_panel():
 var place:=await _place()
 for id:String in [IDS[1],IDS[3]]:
  var take:=_take(place,id);take.set_process(false);take._apply(float(take.spec.duree));await wait_process_frames(3)
  var who:="ekwalla" if id==IDS[1] else "etonde";var face:Vector3=take.actors[who].pose.last_face
  var camera:=take.camera;var size:=place.get_viewport().get_visible_rect().size
  assert_true(preload("res://game/story/performance_group_frame.gd").contains(camera.global_position,camera.global_position-camera.global_basis.z,camera.fov,size.x/size.y,[face]))
  take.settle()
 await _end(place)
func test_rower_grips_touch_real_skin_without_cutting_the_fingers():
 var place:=await _place();var take:=_take(place,IDS[2]);take.set_process(false);var rows:Array=[]
 for who:String in ["retour_0_3","retour_1_3"]:
  var item:Node3D=take.objects["pagaie_"+who].node;var model:CharacterModel=take.actors[who].model
  var shaft:=item.find_child("Hampe",true,false) as MeshInstance3D
  var meshes:Array=[]
  for mesh:MeshInstance3D in item.find_children("*","MeshInstance3D",true,false):
   if mesh.visible:meshes.append({"mesh":mesh.mesh,"local":item.global_transform.affine_inverse()*mesh.global_transform})
  var rigid=load("res://tests/helpers/rigid_weapon_grip_probe.gd").new();rigid.weapon=item;model.skeleton.add_child(rigid)
  for side:String in ["Left","Right"]:
   var hand=load("res://tests/helpers/skin_contact_probe.gd").new();hand.model=model;hand.side=side;model.skeleton.add_child(hand)
   var wood=load("res://tests/helpers/skin_contact_probe.gd").new();add_child_autofree(wood)
   for at:float in [0.,1.25,4.,8.]:
    take._apply(at);await wait_process_frames(2);hand.requested=true;rigid.requested=true
    for i in 4:
     await wait_process_frames(1)
     if not hand.requested and not rigid.requested:break
    assert_false(hand.requested);assert_false(rigid.requested);assert_eq(hand.frame,int(rigid.report.frame))
    wood.triangles=[]
    for geometry:Dictionary in meshes:
     var rendered:Transform3D=(rigid.report.transform as Transform3D)*(geometry.local as Transform3D)
     var faces:PackedVector3Array=(geometry.mesh as Mesh).get_faces()
     for i in range(0,faces.size()-2,3):wood.triangles.append([rendered*faces[i],rendered*faces[i+1],rendered*faces[i+2]])
    var cross:Dictionary=load("res://tests/helpers/skin_intersections.gd").measure(hand,wood)
    var near=load("res://tests/helpers/triangle_nearest.gd");var search=near.build(wood.triangles);var gap:=INF
    for point:Vector3 in hand.points:gap=minf(gap,sqrt(float(near.nearest(point,search,wood.triangles).distance)))
    assert_eq(int(cross.crossings),0,"la vraie peau ne coupe pas la hampe")
    assert_lt(gap,.006,"la prise atteint la peau, pas seulement le repère de paume")
    rows.append({"acteur":who,"main":side,"temps":at,"ecart_peau_bois":gap,"croisements":cross})
 var out:=OS.get_environment("TV_QA_FUNERAL_SKIN")
 if not out.is_empty():FileAccess.open(out,FileAccess.WRITE).store_string(JSON.stringify(rows,"  "))
 await _end(place)

func test_ekwallas_feet_do_not_pivot_without_a_step_while_he_watches_the_departure():
 var place:=await _place();var take:=_take(place,IDS[1]);take.set_process(false)
 var actor:Dictionary=take.actors.ekwalla;var before:Dictionary={}
 for at:float in [0.,.75,1.5,2.25,3.]:
  take._apply(at);await wait_process_frames(3)
  assert_almost_eq((actor.body as Node3D).rotation.y,0.,.001,"seul le regard accompagne le bateau, pas une rotation des pieds plantés")
  for side:String in ["LeftFoot","RightFoot"]:
   var point:Vector3=actor.pose.last_points[side]
   if not before.has(side):before[side]=point
   assert_lt(point.distance_to(before[side]),.001,"le pied reste sur son appui")
 await _end(place)

func test_grips_restore_the_same_real_skin_pose_without_sampling_the_animation_start():
 var baseline:Dictionary={}
 for restored:bool in [false,true]:
  var place:=await _place();var take:=_take(place,IDS[2],restored);take.set_process(false)
  if not restored:take._apply(0.);await wait_process_frames(3)
  take._apply(8.);await wait_process_frames(3)
  for who:String in ["retour_0_3","retour_1_3"]:
   var model:CharacterModel=take.actors[who].model;var item:Node3D=take.objects["pagaie_"+who].node
   var rigid=load("res://tests/helpers/rigid_weapon_grip_probe.gd").new();rigid.weapon=item;model.skeleton.add_child(rigid)
   for side:String in ["Left","Right"]:
    var hand=load("res://tests/helpers/skin_contact_probe.gd").new();hand.model=model;hand.side=side;model.skeleton.add_child(hand)
    hand.requested=true;rigid.requested=true
    for i in 4:
     await wait_process_frames(1)
     if not hand.requested and not rigid.requested:break
    assert_false(hand.requested);assert_false(rigid.requested);assert_eq(hand.frame,int(rigid.report.frame))
    var inverse:Transform3D=(rigid.report.transform as Transform3D).affine_inverse();var local:Array=[]
    for point:Vector3 in hand.points:local.append(inverse*point)
    var key:=who+side
    if not restored:baseline[key]=local
    else:
     assert_eq(local.size(),baseline[key].size());var maximum:=0.
     for i in mini(local.size(),baseline[key].size()):maximum=maxf(maximum,(local[i] as Vector3).distance_to(baseline[key][i]))
     assert_lt(maximum,.001,"même vraie peau autour du même objet en reprise et en lecture complète")
  await _end(place)
