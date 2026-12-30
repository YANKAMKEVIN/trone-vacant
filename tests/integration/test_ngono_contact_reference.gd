extends GutTest
## Maillages réels : contact de lame, drapé, souffle et raccord du fils à sa mère.
const Surface:=preload("res://tests/helpers/skin_contact_probe.gd")
const Closest:=preload("res://tests/helpers/triangle_nearest.gd")
var flags: Dictionary
var reduced: bool
var old_max_fps: int
var old_tier: String
var old_overrides: Dictionary
func before_each() -> void:
 old_max_fps=Engine.max_fps
 old_tier=Graphics.tier;old_overrides=Graphics.overrides.duplicate(true)
 var tier:=OS.get_environment("TV_QA_TIER")
 if not tier.is_empty():Graphics.setup(tier)
 flags=HeroNames.flags;reduced=Settings.values.switch("mouvements_reduits")
 Settings.values.switches["mouvements_reduits"]=false
func after_each() -> void:
 Engine.max_fps=old_max_fps
 Graphics.tier=old_tier;Graphics.overrides=old_overrides
 HeroNames.flags=flags;Settings.values.switches["mouvements_reduits"]=reduced
func _place(size: Vector2i=Vector2i.ZERO,saved: GameState=null) -> Place:
 var state:=saved if saved!=null else Boot.debug_state("chapitre14_palais_region")
 state.place="antichambre_trone";state.flags["ch14.palais"]="antichambre";state.position=Vector3(0,0,9)
 for trigger: Dictionary in StoryCatalog.triggers(state.place):
  if trigger.get("arrivee",false):state.flags[StoryDirector.runner_flag(str(trigger.recit))]=true
 ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var place:=Place.create(state);place.shots_enabled=false
 if size!=Vector2i.ZERO:
  var viewport:=SubViewport.new();viewport.size=size;viewport.own_world_3d=true
  add_child_autofree(viewport);viewport.add_child(place)
 else:add_child_autofree(place)
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 await wait_process_frames(6)
 place.shots_enabled=true
 if saved!=null:return place
 if place.story.runner!=null:place.story._end(false)
 place.story.runner=StoryRunner.new(StoryCatalog.shared().scene("ch14_palais_02_antichambre"),state.flags)
 if saved==null:await ScenePerformance.play(place.story,"antichambre_entree",true)
 return place
func _take(place: Place,id: String) -> ScenePerformance:
 ScenePerformance.play(place.story,id)
 for node: Node in place.get_children():
  if node is ScenePerformance and node.id==id:node.set_process(false);return node
 return null
func test_the_real_blade_reaches_the_upper_torso_below_the_shoulder() -> void:
 var place:=await _place();var take:=_take(place,"antichambre_ngono")
 var skin:=Surface.new();skin.model=take.actors.ngono.model;skin.region="Spine";skin.triangle_exclude=PackedStringArray(["Head","Arm","Hand"])
 skin.model.skeleton.add_child(skin)
 for at: float in [1.25,1.42,1.65]:
  take._apply(at);await wait_process_frames(6);skin.requested=true;await wait_process_frames(3)
  var knife: MeshInstance3D=take.objects.poignard.node.get_child(0)
  var tip:=knife.to_global(Vector3(0,knife.mesh.get_aabb().end.y,0))
  var nearest:=Closest.nearest(tip,Closest.build(skin.triangles),skin.triangles)
  var pose: PerformancePose=take.actors.ngono.pose
  var gap:=sqrt(float(nearest.distance))
  print("NGONO_BLADE_SKIN ",at," ",gap," tip ",tip," closest ",nearest.point," upper ",pose.last_points.LeftArm)
  assert_gt(skin.triangles.size(),100)
  var faces:=PackedVector3Array()
  for triangle: Array in skin.triangles:
   for point: Vector3 in triangle:faces.append(point)
  var receiver:=TriangleMesh.new();assert_true(receiver.create_from_faces(faces))
  var hilt:=knife.to_global(Vector3(0,knife.mesh.get_aabb().position.y,0))
  var hit:=receiver.intersect_segment(hilt,tip)
  if hit.is_empty():hit=receiver.intersect_segment(tip,hilt)
  assert_false(hit.is_empty(),"la lame coupe réellement la surface du thorax")
  if not hit.is_empty():
   var blade:=float(DataFile.load_dict("res://data/personnages/armes_combat.json").armes.couteau.lame)
   assert_lt(tip.distance_to(hit.position),blade*.65,"la garde et une partie de la lame restent hors du corps")
  assert_lt(gap,.05,"pointe proche de la peau, pas profondément dans le corps")
  assert_between(tip.y,(pose.last_points.Spine2 as Vector3).y-.01,(pose.last_points.LeftArm as Vector3).y+.04,"haut du torse, pas abdomen")
 take.settle();place.story._end(false);place.free();await wait_process_frames(3)
func test_the_shawl_follows_the_real_chest_standing_and_during_the_last_words() -> void:
 var place:=await _place()
 for id: String in ["antichambre_entree","antichambre_fils"]:
  await ScenePerformance.play(place.story,id,true);await wait_process_frames(6)
  var take: ScenePerformance
  for node in place.get_children():
   if node is ScenePerformance and node.id==id:take=node
  var model: CharacterModel=take.actors.ngono.model
  var body:=Surface.new();body.model=model;body.region="Spine";model.skeleton.add_child(body)
  body.requested=true;await wait_process_frames(3)
  var cloth: MeshInstance3D
  for mesh: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
   if mesh.mesh!=null and mesh.find_blend_shape_by_name("ChaleNgono_couche")>=0:cloth=mesh
  assert_not_null(cloth,"pièce dédiée à Ngono, pas le châle partagé rigide")
  if cloth==null:continue
  var surface:=preload("res://tests/helpers/rigid_cloth_surface.gd").read(cloth)
  var tree:=Closest.build(body.triangles);var total:=0.;var maximum:=0.
  for point: Vector3 in surface.points:
   var gap:=sqrt(float(Closest.nearest(point,tree,body.triangles).distance));total+=gap;maximum=maxf(maximum,gap)
  var average:=total/float(surface.cloth_vertices)
  print("NGONO_CLOTH_SKIN ",id," ",average," ",maximum)
  assert_eq(int(surface.cloth_vertices),240)
  assert_lt(average,.02,"le châle épouse le thorax")
  assert_lt(maximum,.045,"aucun grand pan de tissu flottant")
  assert_almost_eq(cloth.get_blend_shape_value(0),0. if id=="antichambre_entree" else 1.,.001)
  body.free()
 place.story._end(false);place.free();await wait_process_frames(3)
func test_the_sons_approach_has_no_position_jump_and_breath_stops_after_the_eyes_close() -> void:
 var place:=await _place();var impact:=_take(place,"antichambre_ngono");impact.settle();await wait_process_frames(3)
 var before: Transform3D=impact.actors.essomba.body.transform
 var take:=_take(place,"antichambre_fils");take._apply(0.);await wait_process_frames(3)
 assert_lt((take.actors.essomba.body as Node3D).position.distance_to(before.origin),.001,"même point au raccord")
 assert_almost_eq((take.actors.essomba.body as Node3D).rotation.y,before.basis.get_euler().y,.001)
 take.settle();await wait_process_frames(3)
 assert_gt(float(take.actors.ngono.pose.breath),0.,"vivante pendant l’aveu")
 await ScenePerformance.play(place.story,"antichambre_retrait_main",true);await wait_process_frames(3)
 for node in place.get_children():
  if node is ScenePerformance and node.id=="antichambre_retrait_main":assert_eq(float(node.actors.ngono.pose.breath),0.,"immobile après la fermeture des yeux")
 for key: String in ["antichambre_coup","antichambre_akissi","antichambre_range"]:
  await ScenePerformance.play(place.story,key,true);await wait_process_frames(3)
  for node in place.get_children():
   if node is ScenePerformance and node.id==key:
    assert_eq(float(node.actors.ngono.pose.breath),0.,"Ngono reste immobile dans la suite")
    assert_eq(float(node.actors.ebongue.pose.breath),0.,"Ebongué reste immobile après le coup")
 place.story._end(false);place.free();await wait_process_frames(3)
func test_the_real_face_stays_visible_during_confession_and_eyes_closure_with_the_panel() -> void:
 for size: Vector2i in [Vector2i(1920,1080),Vector2i(2340,1080)]:
  for phrase: String in ["sage-femme", "Elle ne demande pas pardon"]:
   var place:=await _place(size)
   await ScenePerformance.play(place.story,"antichambre_fils",true)
   var scene:=StoryCatalog.shared().scene("ch14_palais_02_antichambre")
   var found:=false
   for index in scene.steps.size():
    if str(scene.steps[index].get("texte","")).contains(phrase):
     place.state.flags[StoryRunner.RESUME_FLAG]=StoryCheckpoint.capture(scene,index,true);found=true;break
   assert_true(found,"réplique canonique existante")
   if not found:place.free();continue
   place.story.runner=null;place.story.play(scene.id);await wait_process_frames(6)
   place.story.staging._process(1.0) # cadrage final après le glissé d’entrée de la reprise
   assert_true(place.story.panel.visible)
   var body:=StagingCast.find(place,place.story.cast,"ngono")
   var skin:=Surface.new();skin.model=body.model;skin.region="Head";body.model.skeleton.add_child(skin)
   skin.requested=true;await wait_process_frames(3)
   var camera:=place.get_viewport().get_camera_3d()
   var band:=CinemaBars.bar_height(Vector2(size),UiTokens.size("cinema_rapport"))
   var bottom:=place.story.panel.box.get_global_rect().position.y-12.
   assert_gt(skin.points.size(),30)
   var low:=Vector2(INF,INF);var high:=Vector2(-INF,-INF);var behind:=false
   for point: Vector3 in skin.points:
    var screen:=camera.unproject_position(point);low=low.min(screen);high=high.max(screen)
    behind=behind or camera.is_position_behind(point)
   print("NGONO_FACE_BOUNDS ",size," ",phrase," ",low," ",high," panel ",bottom)
   assert_false(behind)
   assert_between(low.x,24.,float(size.x)-24.,"vrai crâne dans le cadre")
   assert_between(high.x,24.,float(size.x)-24.,"vrai crâne dans le cadre")
   assert_between(low.y,band+12.,bottom,"vrai visage entre bande et panneau")
   assert_between(high.y,band+12.,bottom,"vrai visage entre bande et panneau")
   place.story._end(false);place.free();await wait_process_frames(3)
func test_the_real_held_palms_connect_and_the_skull_and_robe_rest_above_the_carpet() -> void:
 var place:=await _place();await ScenePerformance.play(place.story,"antichambre_fils",true);await wait_process_frames(6)
 var take: ScenePerformance
 for node in place.get_children():
  if node is ScenePerformance and node.id=="antichambre_fils":take=node
 var own:=Surface.new();own.model=take.actors.essomba.model;own.side="Right";own.model.skeleton.add_child(own)
 var other:=Surface.new();other.model=take.actors.ngono.model;other.side="Right";other.model.skeleton.add_child(other)
 var head:=Surface.new();head.model=other.model;head.region="Head";head.model.skeleton.add_child(head)
 var legs:=preload("res://tests/helpers/lower_body_surface_probe.gd").new();legs.model=other.model;legs.place=place;legs.model.skeleton.add_child(legs)
 var free_hand:=Surface.new();free_hand.model=other.model;free_hand.side="Left";free_hand.model.skeleton.add_child(free_hand)
 own.requested=true;other.requested=true;head.requested=true;legs.requested=true;free_hand.requested=true;await wait_process_frames(3)
 var gap:=preload("res://tests/helpers/skin_surface_gap.gd").measure(own,other,take.actors.ngono.pose.last_points.RightHand,Vector3.UP)
 var low:=INF
 for point: Vector3 in head.points:low=minf(low,point.y-place.layout.ground_y(point.x,point.z))
 print("NGONO_HAND_AND_SUPPORT ",JSON.stringify({"hands":gap,"skull_minimum":low,"legs":legs.result}))
 assert_lt(float(gap.palm_minimum),.02,"vraies peaux des paumes jointes")
 var crossings:=preload("res://tests/helpers/skin_intersections.gd").measure(own,other)
 assert_eq(int(crossings.crossings),0,"doigts et paumes sans traversées réelles")
 assert_gte(int(gap.palm_contacts),3,"plusieurs vrais points de peau se touchent")
 var pose: PerformancePose=take.actors.essomba.pose
 var palm:=PerformanceReach.palm(own.model.skeleton,"RightHand",true)
 var forward: Vector3=(pose.last_points.RightHand as Vector3)-(pose.last_points.RightForeArm as Vector3)
 assert_gt(forward.normalized().dot((palm.basis as Basis).z),.3,"poignet dans le prolongement naturel de l’avant-bras")
 assert_between(low,-.003,.04,"arrière de tête posé sur le tapis")
 var free_low:=INF;var free_palm:=INF
 for i in free_hand.points.size():
  var point: Vector3=free_hand.points[i];var height:=point.y-place.layout.ground_y(point.x,point.z)
  free_low=minf(free_low,height)
  if str(free_hand.groups[i]).ends_with("LeftHand"):free_palm=minf(free_palm,height)
 print("NGONO_FREE_HAND ",free_low," palm ",free_palm)
 assert_between(free_low,-.003,.015,"doigts libres posés sans traverser le tapis")
 assert_between(free_palm,-.003,.04,"paume libre légèrement creuse, près du tapis")
 assert_gte(float(legs.result.minimum),-.003,"tissu et jambes hors du tapis")
 for side: String in ["Left","Right"]:
  var minimum:=INF
  for key: String in legs.result.group_minima:
   if key.contains(side+"Foot") or key.contains(side+"Toe"):minimum=minf(minimum,float(legs.result.group_minima[key]))
  print("NGONO_REAL_FOOT ",side," ",minimum)
  assert_between(minimum,-.003,.025,"chaque vrai pied rejoint le tapis")
 place.story._end(false);place.free();await wait_process_frames(3)
func _shawl(take: ScenePerformance) -> MeshInstance3D:
 for mesh: MeshInstance3D in take.actors.ngono.model.find_children("*","MeshInstance3D",true,false):
  if mesh.mesh!=null and mesh.find_blend_shape_by_name("ChaleNgono_couche")>=0:return mesh
 return null
func test_skip_reduced_motion_and_reload_keep_the_fallen_shawl_without_changing_rewards() -> void:
 var place:=await _place();var party:=place.state.party.to_dict()
 Settings.values.switches["mouvements_reduits"]=true
 ScenePerformance.play(place.story,"antichambre_fils")
 var take: ScenePerformance
 for node in place.get_children():
  if node is ScenePerformance and node.id=="antichambre_fils":take=node
 await wait_process_frames(4)
 assert_not_null(take);assert_null(take.camera)
 assert_almost_eq(_shawl(take).get_blend_shape_value(0),1.,.001)
 var scene:=StoryCatalog.shared().scene("ch14_palais_02_antichambre")
 for index in scene.steps.size():
  if str(scene.steps[index].get("texte","")).contains("sage-femme"):
   place.state.flags[StoryRunner.RESUME_FLAG]=StoryCheckpoint.capture(scene,index,true);break
 assert_eq(str(place.state.flags[ScenePerformance.TABLEAU_FLAG].prise),"antichambre_fils")
 var saved:=GameState.from_dict(SaveEnvelope.unwrap(SaveEnvelope.wrap(place.state.to_dict(),8)).payload)
 place.free();Settings.values.switches["mouvements_reduits"]=false
 var restored:=await _place(Vector2i.ZERO,saved)
 ScenePerformance.restore(restored.story,"ch14_palais_02_antichambre");await wait_process_frames(4)
 var held: ScenePerformance
 for node in restored.get_children():
  if node is ScenePerformance and node.id=="antichambre_fils":held=node
 assert_not_null(held)
 if held!=null:
  assert_null(held.camera);assert_almost_eq(_shawl(held).get_blend_shape_value(0),1.,.001)
  assert_eq(restored.state.party.to_dict(),party)
  var next:=_take(restored,"antichambre_retrait_main");next.settle();await wait_process_frames(4)
  assert_almost_eq(_shawl(next).get_blend_shape_value(0),1.,.001,"la libération de l’ancien propriétaire ne défait pas le nouveau tableau")
 restored.story._end(false);restored.free();await wait_process_frames(3)
func test_ngono_rushes_between_the_blade_and_her_son_then_stops_before_impact() -> void:
 var place:=await _place();var take:=_take(place,"antichambre_ngono")
 take._apply(.4);await wait_process_frames(3)
 var model: CharacterModel=take.actors.ngono.model
 assert_eq(model.player.assigned_animation,str(model.entry.clips.run),"une courte course, pas une marche accélérée")
 take._apply(.8);await wait_process_frames(3)
 var arrival: Vector3=take.actors.ngono.body.position
 take._apply(1.0);await wait_process_frames(3)
 assert_lt((take.actors.ngono.body as Node3D).position.distance_to(arrival),.001,"elle s’interpose avant le contact")
 take.settle();place.story._end(false);place.free();await wait_process_frames(3)
func test_kame_takes_the_canonical_late_step_and_stays_too_far_to_catch_her() -> void:
 var place:=await _place();var take:=_take(place,"antichambre_ngono")
 take._apply(1.0);await wait_process_frames(3)
 var before:=place.player.position
 take._apply(2.0);await wait_process_frames(3)
 assert_between(before.distance_to(place.player.position),.3,.5,"Kamé fait le pas décrit dans sa réplique")
 assert_lt(place.player.position.z,before.z,"le pas est dirigé vers Ngono")
 assert_gt(place.player.position.distance_to(take.actors.ngono.body.position),5.,"il arrive trop tard, il ne peut pas la saisir")
 var after:=place.player.position;take.settle()
 var next:=_take(place,"antichambre_fils");next._apply(0.);await wait_process_frames(3)
 assert_lt(place.player.position.distance_to(after),.001,"aucun recul au raccord")
 next.settle();place.story._end(false);place.free();await wait_process_frames(3)
func test_the_fall_finishes_without_skin_or_cloth_passing_through_the_carpet() -> void:
 var place:=await _place();var take:=_take(place,"antichambre_ngono")
 var legs:=preload("res://tests/helpers/lower_body_surface_probe.gd").new();legs.model=take.actors.ngono.model;legs.place=place;legs.model.skeleton.add_child(legs)
 var head:=Surface.new();head.model=legs.model;head.region="Head";head.model.skeleton.add_child(head)
 for at: float in [2.2,2.7,3.,3.3,3.6]:
  take._apply(at);await wait_process_frames(3);legs.requested=true;head.requested=true;await wait_process_frames(3)
  var lowest:=INF
  for point: Vector3 in head.points:lowest=minf(lowest,point.y-place.layout.ground_y(point.x,point.z))
  print("NGONO_FALL_SUPPORT ",at," ",lowest," ",legs.result.minimum)
  assert_gte(lowest,-.003,"crâne hors du tapis pendant la chute")
  assert_gte(float(legs.result.minimum),-.003,"jambes et tissu hors du tapis pendant la chute")
 take.settle();place.story._end(false);place.free();await wait_process_frames(3)
func test_a_linked_palm_pose_offset_moves_the_actual_skin() -> void:
 var place:=await _place();var take:=_take(place,"antichambre_fils");take._apply(3.);await wait_process_frames(6)
 var skin:=Surface.new();skin.model=take.actors.essomba.model;skin.side="Right";skin.model.skeleton.add_child(skin)
 skin.requested=true;await wait_process_frames(3)
 var before:=Vector3.ZERO
 for point: Vector3 in skin.points:before+=point
 before/=float(skin.points.size())
 var old: Array=take.spec.poses.aupres.get("_offset_contact_Right",[0,0,0])
 take.spec.poses.aupres._offset_contact_Right=[old[0],float(old[1])+.01,old[2]]
 take._apply(3.);await wait_process_frames(3);skin.requested=true;await wait_process_frames(3)
 var after:=Vector3.ZERO
 for point: Vector3 in skin.points:after+=point
 after/=float(skin.points.size())
 assert_lt((after-before).distance_to(Vector3.UP*.01),.003,"le vrai maillage suit le décalage d’une prise liée")
 take.settle();place.story._end(false);place.free();await wait_process_frames(3)
func test_the_real_hands_stay_clear_during_approach_and_held_reading() -> void:
 var place:=await _place();var take:=_take(place,"antichambre_fils")
 var own:=Surface.new();own.model=take.actors.essomba.model;own.side="Right";own.model.skeleton.add_child(own)
 var other:=Surface.new();other.model=take.actors.ngono.model;other.side="Right";other.model.skeleton.add_child(other)
 for at: float in [1.8,2.1,2.3,2.5,2.6,3.]:
  take._apply(at);await wait_process_frames(3);own.requested=true;other.requested=true;await wait_process_frames(3)
  var crossings:=preload("res://tests/helpers/skin_intersections.gd").measure(own,other)
  print("NGONO_HAND_APPROACH ",at," ",crossings.crossings)
  assert_eq(int(crossings.crossings),0,"mains dégagées pendant l’approche et la fermeture du contact")
 take.settle()
 for reading in 3:
  await wait_physics_frames(30);own.requested=true;other.requested=true;await wait_process_frames(3)
  var crossings:=preload("res://tests/helpers/skin_intersections.gd").measure(own,other)
  assert_eq(int(crossings.crossings),0,"aucune traversée pendant les mots de Ngono")
 place.story._end(false);place.free();await wait_process_frames(3)
func test_ebongue_steps_back_with_a_reversed_stride_and_is_still_after_his_death() -> void:
 var place:=await _place();var take:=_take(place,"antichambre_ngono")
 take._apply(2.1);await wait_process_frames(3)
 var before: Vector3=take.actors.ebongue.body.position
 take._apply(2.2);await wait_process_frames(3)
 var body: Node3D=take.actors.ebongue.body
 assert_lt((body.position-before).normalized().dot(-body.global_basis.z),-.7,"il recule en gardant le roi en face")
 var player: AnimationPlayer=take.actors.ebongue.model.player
 var clip:=player.get_animation(player.assigned_animation);player.seek(clip.length*.5,true)
 var first:=player.current_animation_position;await wait_process_frames(6)
 assert_lt(player.current_animation_position,first,"les pieds jouent le vrai pas en arrière")
 take.settle();await ScenePerformance.play(place.story,"antichambre_coup",true);await wait_process_frames(3)
 for node in place.get_children():
  if node is ScenePerformance and node.id=="antichambre_coup":assert_eq(float(node.actors.ebongue.pose.breath),0.,"aucun souffle animé après la mort")
 place.story._end(false);place.free();await wait_process_frames(3)
