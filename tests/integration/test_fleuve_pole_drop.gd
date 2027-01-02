extends GutTest
var previous_flags:Dictionary
var previous_reduced:bool
var previous_tier:String
var previous_overrides:Dictionary
func before_each():
 previous_tier=Graphics.tier;previous_overrides=Graphics.overrides.duplicate(true)
 var tier:=OS.get_environment("TV_QA_TIER")
 if not tier.is_empty():Graphics.setup(tier)
 previous_flags=HeroNames.flags;previous_reduced=Settings.values.switch("mouvements_reduits")
 Settings.values.switches["mouvements_reduits"]=false
func after_each():
 Graphics.tier=previous_tier;Graphics.overrides=previous_overrides
 HeroNames.flags=previous_flags;Settings.values.switches["mouvements_reduits"]=previous_reduced
func _place()->Place:
 var state:=Boot.debug_state("chapitre9_region")
 state.flags["ch9.etape"]="embuscade";state.moment="nuit"
 state.position=Vector3(-97.4,1.4,73.9);ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var place:=Place.create(state);place.shots_enabled=true;add_child_autofree(place)
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 await wait_process_frames(12)
 if place.story.runner!=null:place.story._end(false)
 place.story.runner=StoryRunner.new(place.story.catalog.scene("ch9_08_embuscade"),state.flags)
 place.story.cast.refresh()
 return place
func test_released_pole_falls_from_the_hand_without_teleporting():
 var place:=await _place();ScenePerformance.play(place.story,"rive_perche")
 var take:ScenePerformance
 for node:Node in place.get_children():
  if node is ScenePerformance and node.id=="rive_perche":take=node
 assert_not_null(take)
 if take==null:return
 take.set_process(false)
 var pole:Node3D=take.objects.perche.node
 var same:=pole.get_instance_id();var scale_before:=pole.global_basis.get_scale()
 var mesh:=pole.get_child(0) as MeshInstance3D
 var tip:=Vector3(0,mesh.mesh.get_aabb().end.y,0)
 var grip=load("res://tests/helpers/rigid_weapon_grip_probe.gd").new();grip.weapon=pole;grip.sides.assign(["Right"]);take.actors.pa_eboa.model.skeleton.add_child(grip)
 var previous:=Vector3.INF;var previous_tip:=Vector3.INF;var rows:Array=[]
 var moving:=0
 for frame in 79:
  var at:float=frame/24.
  take._apply(at);grip.requested=true
  for i in 4:
   await wait_process_frames(1)
   if not grip.requested:break
  assert_false(grip.requested)
  var point:Vector3=(grip.report.transform as Transform3D).origin;var end:Vector3=(grip.report.mesh_transform as Transform3D)*tip
  if at>=2.45 and previous!=Vector3.INF:
   assert_lt(point.distance_to(previous),.25,"origine continue à la libération")
   assert_lt(end.distance_to(previous_tip),.4,"pointe continue à la libération")
   if point.distance_to(previous)>.005:moving+=1
   rows.append({"temps":at,"position":str(point),"pointe":str(end),"distance":point.distance_to(previous),"distance_pointe":end.distance_to(previous_tip)})
  if at>=2.5:
   assert_eq(pole.get_parent(),take,"le même objet quitte sa main")
   assert_eq(pole.get_instance_id(),same)
   assert_true(pole.global_basis.get_scale().is_equal_approx(scale_before),"pas d’étirement")
  previous=point;previous_tip=end
 assert_gte(moving,9,"la chute occupe plusieurs images avant le tableau final")
 assert_true(pole.basis.is_equal_approx(Basis.from_euler(Vector3(0,deg_to_rad(35),PI/2.))),"rotation finale déclarée respectée après le détachement")
 var final:=pole.global_transform
 var path:=OS.get_environment("TV_QA_POLE_FALL")
 if not path.is_empty():FileAccess.open(path,FileAccess.WRITE).store_string(JSON.stringify(rows,"  "))
 take.settle();await wait_process_frames(2)
 assert_true(pole.global_transform.is_equal_approx(final),"le passage rapide garde le point final")
 place.story._end(false);place.free();await wait_process_frames(4)

func test_restore_and_reduced_motion_put_the_pole_at_the_final_water_point():
 for mode:String in ["restore","reduit"]:
  Settings.values.switches["mouvements_reduits"]=mode=="reduit"
  var place:=await _place();ScenePerformance.play(place.story,"rive_perche",mode=="restore")
  var take:ScenePerformance
  for node:Node in place.get_children():
   if node is ScenePerformance and node.id=="rive_perche":take=node
  assert_not_null(take)
  if take==null:continue
  await wait_process_frames(3)
  var pole:Node3D=take.objects.perche.node
  var target:=Vector3(-94.2,place.layout.ground_y(-94.2,46.6)+.264,46.6)
  assert_lt(pole.position.distance_to(target),.001,"reprise directe au tableau final")
  assert_almost_eq(pole.global_position.y,float(place.layout.data.nappes[0].y),.005,"le bois retrouve la surface du lac, pas le fond")
  assert_false(take.objects.perche.has("chute"),"aucune chute différée au chargement")
  var before:=pole.global_transform;await wait_process_frames(4)
  assert_true(pole.global_transform.is_equal_approx(before))
  place.story._end(false);place.free();await wait_process_frames(4)

func test_the_dropped_pole_does_not_cut_through_the_real_body():
 var place:=await _place();ScenePerformance.play(place.story,"rive_perche")
 var take:ScenePerformance
 for node:Node in place.get_children():
  if node is ScenePerformance and node.id=="rive_perche":take=node
 assert_not_null(take)
 if take==null:return
 take.set_process(false)
 var pole:Node3D=take.objects.perche.node;var mesh:=pole.get_child(0) as MeshInstance3D
 var body=load("res://tests/helpers/skin_contact_probe.gd").new();body.model=take.actors.pa_eboa.model
 body.triangle_exclude=PackedStringArray(["Hand"]);body.model.skeleton.add_child(body)
 var shaft=load("res://tests/helpers/skin_contact_probe.gd").new();add_child_autofree(shaft)
 var grip=load("res://tests/helpers/rigid_weapon_grip_probe.gd").new();grip.weapon=pole;grip.sides.assign(["Right"]);body.model.skeleton.add_child(grip)
 var faces:=mesh.mesh.get_faces();var rows:Array=[]
 for frame in 84:
  var at:float=frame/24.;take._apply(at);body.requested=at>=2.5;grip.requested=true
  for i in 4:
   await wait_process_frames(1)
   if not body.requested and not grip.requested:break
  assert_false(grip.requested)
  assert_lte(float(grip.report.erreur_os),.0001,"longueurs du bras conservées pendant tout le raccord")
  if at>=1.8 and at<2.5:
   assert_false(grip.report.is_empty())
   assert_lte(float(grip.report.erreur_os),.0001,"longueurs des bras conservées")
  if at<2.5:continue
  assert_false(body.requested);assert_eq(body.frame,int(grip.report.frame),"peau et bois mesurés dans la même image")
  shaft.triangles=[]
  var rendered:Transform3D=grip.report.mesh_transform
  for i in range(0,faces.size()-2,3):shaft.triangles.append([rendered*faces[i],rendered*faces[i+1],rendered*faces[i+2]])
  var report:=preload("res://tests/helpers/skin_intersections.gd").measure(shaft,body)
  report.temps=at;rows.append(report)
  assert_eq(int(report.crossings),0,"la vraie perche ne traverse pas le corps hors doigts à "+str(at))
 var path:=OS.get_environment("TV_QA_POLE_BODY")
 if not path.is_empty():FileAccess.open(path,FileAccess.WRITE).store_string(JSON.stringify(rows,"  "))
 take.settle();place.story._end(false);place.free();await wait_process_frames(4)

func test_real_finger_skin_holds_the_actual_wood_without_penetration():
 var place:=await _place();ScenePerformance.play(place.story,"rive_perche")
 var take:ScenePerformance
 for node:Node in place.get_children():
  if node is ScenePerformance and node.id=="rive_perche":take=node
 assert_not_null(take)
 if take==null:return
 take.set_process(false)
 var pole:Node3D=take.objects.perche.node;var mesh:=pole.get_child(0) as MeshInstance3D
 var hand=load("res://tests/helpers/skin_contact_probe.gd").new();hand.model=take.actors.pa_eboa.model;hand.side="Right";hand.model.skeleton.add_child(hand)
 var grip=load("res://tests/helpers/rigid_weapon_grip_probe.gd").new();grip.weapon=pole;grip.sides.assign(["Right"]);hand.model.skeleton.add_child(grip)
 var shaft=load("res://tests/helpers/skin_contact_probe.gd").new();add_child_autofree(shaft)
 var faces:=mesh.mesh.get_faces();var rows:Array=[]
 for at:float in [1.8,2.1,2.4]:
  take._apply(at);hand.requested=true;grip.requested=true
  for i in 4:
   await wait_process_frames(1)
   if not hand.requested and not grip.requested:break
  assert_false(hand.requested);assert_eq(hand.frame,int(grip.report.frame))
  var rendered:Transform3D=grip.report.mesh_transform;var root:Transform3D=grip.report.transform
  shaft.triangles=[]
  for i in range(0,faces.size()-2,3):shaft.triangles.append([rendered*faces[i],rendered*faces[i+1],rendered*faces[i+2]])
  var near=load("res://tests/helpers/triangle_nearest.gd");var search=near.build(shaft.triangles)
  var gap:=INF;var radial:=INF;var axis:=root.basis.y.normalized()
  for point:Vector3 in hand.points:
   gap=minf(gap,sqrt(float(near.nearest(point,search,shaft.triangles).distance)))
   var delta:=point-root.origin;radial=minf(radial,(delta-axis*delta.dot(axis)).length())
  var crossing:=preload("res://tests/helpers/skin_intersections.gd").measure(hand,shaft)
  assert_lt(gap,.006,"la vraie peau touche le vrai bois")
  assert_eq(int(crossing.crossings),0,"pas d’arête des doigts dans le bois")
  assert_gte(radial,float(ArmamentMesh.data().armes.perche.rayon)*1.08-.003,"pas de doigt enfoui dans la poignée")
  rows.append({"temps":at,"ecart_peau_bois":gap,"minimum_radial":radial,"intersections":crossing})
 var path:=OS.get_environment("TV_QA_POLE_FINGERS")
 if not path.is_empty():FileAccess.open(path,FileAccess.WRITE).store_string(JSON.stringify(rows,"  "))
 take.settle();place.story._end(false);place.free();await wait_process_frames(4)
