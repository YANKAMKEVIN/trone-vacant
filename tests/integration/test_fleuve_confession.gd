extends GutTest
var previous_flags:Dictionary
var previous_reduced:bool
var previous_tier:String
var previous_overrides:Dictionary
const TAKES:=["aveu_couteau","aveu_interposition","aveu_renoncement"]
func before_each():
 previous_flags=HeroNames.flags;previous_reduced=Settings.values.switch("mouvements_reduits")
 previous_tier=Graphics.tier;previous_overrides=Graphics.overrides.duplicate(true)
 var tier:=OS.get_environment("TV_QA_TIER")
 if not tier.is_empty():Graphics.setup(tier)
 Settings.values.switches["mouvements_reduits"]=false
func after_each():
 HeroNames.flags=previous_flags;Settings.values.switches["mouvements_reduits"]=previous_reduced
 Graphics.tier=previous_tier;Graphics.overrides=previous_overrides
func _place()->Place:
 var state:=Boot.debug_state("chapitre9_region");state.flags["ch9.etape"]="aveu"
 state.position=Vector3(66,0,29.6);ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var place:=Place.create(state);place.shots_enabled=true;add_child_autofree(place)
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 await wait_process_frames(12)
 if place.story.runner!=null:place.story._end(false)
 place.story.runner=StoryRunner.new(place.story.catalog.scene("ch9_09_aveu"),state.flags);place.story.cast.refresh()
 return place
func _take(place:Place,id:String,instant:bool=false)->ScenePerformance:
 ScenePerformance.play(place.story,id,instant)
 for node:Node in place.get_children():
  if node is ScenePerformance and node.id==id:return node
 return null
func test_real_hand_and_body_do_not_intersect_the_same_knife_during_the_three_tableaux():
 var place:=await _place();var rows:Array=[];var identity:=-1
 for id:String in TAKES:
  var take:=_take(place,id);assert_not_null(take)
  if take==null:continue
  take.set_process(false)
  var actor:Dictionary=take.actors.ekwalla;var skel:Skeleton3D=actor.model.skeleton
  var knife:Node3D=take.objects.couteau_ekwalla.node;var mesh:=knife.get_child(0) as MeshInstance3D
  if identity<0:identity=knife.get_instance_id()
  assert_eq(knife.get_instance_id(),identity,"le même couteau traverse les trois prises")
  var hand=load("res://tests/helpers/skin_contact_probe.gd").new();hand.model=actor.model;hand.side="Right";skel.add_child(hand)
  var body=load("res://tests/helpers/skin_contact_probe.gd").new();body.model=actor.model;body.triangle_exclude=PackedStringArray(["Hand"]);skel.add_child(body)
  var grip=load("res://tests/helpers/rigid_weapon_grip_probe.gd").new();grip.weapon=knife;grip.sides.assign(["Right"]);skel.add_child(grip)
  var weapon=load("res://tests/helpers/skin_contact_probe.gd").new();add_child_autofree(weapon)
  for at:float in [0.,.9,1.5,1.8,2.1,2.4,2.8,2.86,3.,float(take.spec.duree)]:
   take._apply(at);await wait_process_frames(2)
   hand.requested=true;body.requested=true;grip.requested=true
   for i in 4:
    await wait_process_frames(1)
    if not hand.requested and not body.requested and not grip.requested:break
   assert_false(hand.requested);assert_false(body.requested);assert_false(grip.requested)
   assert_eq(hand.frame,int(grip.report.frame));assert_eq(body.frame,hand.frame)
   var rendered:Transform3D=grip.report.mesh_transform;var faces:=mesh.mesh.get_faces();weapon.triangles=[]
   for i in range(0,faces.size()-2,3):weapon.triangles.append([rendered*faces[i],rendered*faces[i+1],rendered*faces[i+2]])
   var near=load("res://tests/helpers/triangle_nearest.gd");var search=near.build(weapon.triangles);var gap:=INF
   for point:Vector3 in hand.points:gap=minf(gap,sqrt(float(near.nearest(point,search,weapon.triangles).distance)))
   var x=load("res://tests/helpers/skin_intersections.gd");var fingers:Dictionary=x.measure(hand,weapon);var own:Dictionary=x.measure(weapon,body)
   assert_eq(int(fingers.crossings),0,"la vraie main ne traverse pas le couteau")
   assert_eq(int(own.crossings),0,"la lame ne coupe pas le vêtement")
   assert_lte(float(grip.report.erreur_os),.0001,"longueurs anatomiques conservées")
   if id!="aveu_renoncement" or at<2.85:assert_lt(gap,.008,"prise sur la vraie peau")
   rows.append({"prise":id,"temps":at,"ecart_peau_lame":gap,"croisements_main":fingers,"croisements_corps":own})
  take.settle()
 _report("TV_QA_AVEU_CONTACTS",rows)
 place.story._end(false);place.free();await wait_process_frames(4)
func test_belt_handoff_keeps_the_knife_in_place_without_stretching():
 var place:=await _place();var take:=_take(place,"aveu_renoncement");assert_not_null(take)
 if take==null:return
 take.set_process(false)
 var knife:Node3D=take.objects.couteau_ekwalla.node;var identity:=knife.get_instance_id()
 var before:=Transform3D.IDENTITY;var rows:Array=[]
 for at:float in [2.8,2.84,2.86,3.,3.2,3.6]:
  take._apply(at);await wait_process_frames(3)
  if at==2.84:before=knife.global_transform
  if at==2.86:
   assert_lt(knife.global_position.distance_to(before.origin),.01,"pas de saut à la ceinture")
   assert_lt(knife.global_basis.orthonormalized().get_rotation_quaternion().angle_to(before.basis.orthonormalized().get_rotation_quaternion()),deg_to_rad(3.),"pas de coup de rotation au transfert")
  assert_eq(knife.get_instance_id(),identity)
  assert_true(knife.global_basis.get_scale().is_equal_approx(Vector3.ONE),"aucune lame étirée")
  rows.append({"temps":at,"position":str(knife.global_position)})
 var holder:BoneAttachment3D=knife.get_parent();assert_eq(holder.bone_idx,DialoguePose.bone_of(holder.get_skeleton(),"Hips"))
 _report("TV_QA_AVEU_BELT",rows)
 take.settle();place.story._end(false);place.free();await wait_process_frames(4)
func test_kame_really_blocks_the_line_to_etonde_and_faces_remain_above_the_dialogue():
 var place:=await _place()
 for id:String in TAKES:
  var take:=_take(place,id);assert_not_null(take)
  if take==null:continue
  take.set_process(false);take._apply(float(take.spec.duree));await wait_process_frames(3)
  var ids:Array=[]
  for actor:Dictionary in take.actors.values():
   assert_false(ids.has(actor.body.get_instance_id()),"aucun compagnon dirigé deux fois sous ses alias")
   ids.append(actor.body.get_instance_id())
  var faces:Array[Vector3]=[take.actors.etonde.pose.last_face,take.actors.ekwalla.pose.last_face]
  if id!="aveu_couteau":
   var a:=take.actors.etonde.body.global_position as Vector3;var b:=take.actors.ekwalla.body.global_position as Vector3;var h:=place.player.global_position
   var line:=Vector2(b.x-a.x,b.z-a.z);var relative:=Vector2(h.x-a.x,h.z-a.z)
   var ratio:=relative.dot(line)/line.length_squared()
   assert_gt(ratio,.2);assert_lt(ratio,.8)
   assert_lt((relative-line*ratio).length(),.35,"Kamé se trouve réellement entre eux")
   faces.append(take.hero.pose.last_face)
  var lens:=take.camera;assert_not_null(lens)
  if lens!=null:
   var size:=place.get_viewport().get_visible_rect().size
   assert_true(preload("res://game/story/performance_group_frame.gd").contains(lens.global_position,lens.global_position-lens.global_basis.z,lens.fov,size.x/size.y,faces),"les vrais visages restent dans la zone supérieure")
  take.settle()
 place.story._end(false);place.free();await wait_process_frames(4)
func test_legacy_reduced_and_saved_lines_restore_the_right_tableau_without_rewards():
 var scene:=StoryCatalog.shared().scene("ch9_09_aveu")
 for reduced:bool in [false,true]:
  Settings.values.switches["mouvements_reduits"]=reduced
  for id:String in TAKES:
   var index:=-1
   for i in scene.steps.size():
    if scene.steps[i].get("evenement","")=="jeu_scene" and scene.steps[i].get("id","")==id:index=i+1
   assert_gt(index,0)
   var place:=await _place();place.story.runner=null
   var flags:=place.state.flags;flags[StoryRunner.RESUME_FLAG]=StoryCheckpoint.capture(scene,index,true)
   var party:=place.state.party.to_dict();HeroNames.flags=flags
   place.story.play(scene.id);await wait_process_frames(5)
   var found:ScenePerformance
   for node:Node in place.get_children():
    if node is ScenePerformance and node.id==id:found=node
   assert_not_null(found,"une ancienne ligne sans tableau retrouve son geste final")
   if found!=null:
    assert_false(found.playing,"aucun rejeu du geste au chargement")
    assert_true(is_instance_valid(found.objects.couteau_ekwalla.node))
   assert_eq(place.state.party.to_dict(),party,"ni dépense, ni gain au chargement")
   assert_eq(place.story.runner.index,index,"la réplique canonique est conservée")
   place.story._end(false);place.free();await wait_process_frames(4)
func _report(variable:String,rows:Array):
 var path:=OS.get_environment(variable)
 if not path.is_empty():FileAccess.open(path,FileAccess.WRITE).store_string(JSON.stringify(rows,"  "))

func test_index_only_legacy_saves_keep_the_three_canonical_lines():
 var scene:=StoryCatalog.shared().scene("ch9_09_aveu")
 var data:=DataFile.load_dict(ScenePerformance.STORY_PATH)
 var versions:Array=DataFile.load_dict(StoryCheckpoint.LEGACY).scenes[scene.id]
 var original:Dictionary
 for version:Dictionary in versions:
  if str(version.source)=="143ef044":original=version
 assert_false(original.is_empty())
 if original.is_empty():return
 for id:String in TAKES:
  var index:=-1
  for i in scene.steps.size():
   if scene.steps[i].get("evenement","")=="jeu_scene" and scene.steps[i].get("id","")==id:index=i+1
  assert_gt(index,0)
  var old_index:int=original.ancres.find(scene.checkpoints[index])
  assert_gte(old_index,0,"la réplique existait dans la version publiée")
  var saved:={"scene":scene.id,"index":old_index,"cinematique":true}
  assert_eq(StoryCheckpoint.resolve(scene,saved,{}),index,"l’ancien index retrouve sa réplique, pas une nouvelle action")
  var flags:={StoryRunner.RESUME_FLAG:saved}
  var runner:=StoryRunner.new(scene,flags,null,true);runner.start()
  assert_eq(runner.index,index)
  assert_eq(preload("res://game/story/performance_resume_phase.gd").choose("",data.reprises_phases,runner),id,"le tableau est rétabli sans rejouer le geste")
  assert_false(flags.has("fleuve.choix"),"aucun choix anticipé au chargement")
