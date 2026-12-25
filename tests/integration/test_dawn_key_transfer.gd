extends GutTest
## La relique reste un objet physique distinct, puis survit au voyage et à la sauvegarde.
const HEIRLOOMS = preload("res://game/story/story_heirlooms.gd")
var _names: Dictionary
func before_each() -> void: _names=HeroNames.flags
func after_each() -> void: HeroNames.flags=_names

func _place(owned:bool=false) -> Place:
 var state:=Boot.debug_state("prologue")
 state.flags.merge({"eclairage":"nuit","recit.prologue_04":true,"recit.prologue_06":true},true)
 if owned:state.flags["objet.demi_cle_aube"]=true
 state.position=Vector3(.53,0,-3.6)
 ChapterCards.mark_seen(state.flags)
 HeroNames.flags=state.flags
 var place:=Place.create(state)
 add_child_autofree(place)
 place.shots_enabled=true
 place.story.set_process(false)
 place.story.set_physics_process(false)
 await wait_physics_frames(4)
 place.story.runner=StoryRunner.new(StoryCatalog.shared().scene("prologue_07"),state.flags)
 return place

func test_the_gift_is_shown_before_the_flag_and_notification_without_changing_the_choice() -> void:
 var steps:=StoryCatalog.shared().scene("prologue_07").steps
 var gift:=-1
 var owned:=-1
 var notification:=-1
 for i in steps.size():
  if steps[i].get("id","")=="cles_aube_transmission":gift=i
  if steps[i].get("pose",{}).get("objet.demi_cle_aube",false):owned=i
  if steps[i].get("notification","")=="Demi-clé de l'Aube":notification=i
 assert_gt(gift,0)
 assert_lt(gift,owned)
 assert_lt(owned,notification,"le cadeau acquis est sauvegardé avant d'afficher sa notification")

func test_the_two_halves_pass_from_nales_hands_to_the_children_then_their_necks() -> void:
 var place:=await _place()
 ScenePerformance.play(place.story,"cles_aube_transmission")
 var take:=place.get_node("Interpretation") as ScenePerformance
 take.set_process(false)
 assert_eq(take.hero.model,place.player.model)
 take._apply(1.5)
 await wait_process_frames(6)
 for who:String in ["kame","alma"]:
  var source:Node3D=take.objects[who].node
  assert_eq(source.get_parent().get_parent(),take.actors.nale.model.skeleton,"chaque moitié est d'abord dans une main de Nalé")
  var scale_:Vector3=source.global_basis.get_scale().abs()
  for axis:float in [scale_.x,scale_.y,scale_.z]:
   assert_almost_eq(axis,.8,.01,"la clé garde ses huit centimètres malgré le rig en centimètres")
 take._apply(1.9)
 await wait_process_frames(6)
 for who:String in ["kame","alma"]:
  var body:=StagingCast.find(place,place.story.cast,who)
  assert_eq(take.objects[who].node.get_parent().get_parent(),body.skeleton,"passe à la main du bon enfant")
  var giver:PerformancePose=take.actors.nale.pose if who=="kame" else take.actors.alma.pose
  assert_lt(float(giver.last_contact_error.get("Right" if who=="kame" else "Left",INF)),.04,who+": la transmission ne s'effectue pas à distance")
 take.settle()
 await wait_process_frames(4)
 assert_null(place.get_node_or_null("Interpretation"))
 place.state.flags["objet.demi_cle_aube"]=true
 var relics:=place.get_node("ReliquesDuRecit")
 relics.refresh()
 relics.refresh()
 for who:String in ["kame","alma"]:
  var body:=StagingCast.find(place,place.story.cast,who)
  var holder:=body.skeleton.get_node("MoitieCleAube_"+who) as BoneAttachment3D
  assert_eq(holder.bone_idx,DialoguePose.bone_of(body.skeleton,"Spine2"),"le pendentif suit le torse et ne flotte pas quand la tête se tourne")
  assert_eq(body.skeleton.find_children("MoitieCleAube_*","BoneAttachment3D",false,false).size(),1,"une seule relique, sans duplicata au retrait du geste")
 assert_false(place.state.flags.has(ScenePerformance.TABLEAU_FLAG))
 place.free()

func test_the_flag_restores_both_necklaces_after_recreating_the_place() -> void:
 var place:=await _place(true)
 var relics:=place.get_node("ReliquesDuRecit")
 relics.refresh()
 for who:String in ["kame","alma"]:
  var body:=StagingCast.find(place,place.story.cast,who)
  assert_not_null(body.skeleton.get_node_or_null("MoitieCleAube_"+who))
 place.free()


func test_both_halves_have_outward_faces_instead_of_black_inverted_surfaces() -> void:
 for mirrored:bool in [false,true]:
  var key:=LakeVisionKey.geometry(false,mirrored)
  for mesh:MeshInstance3D in key.get_children():
   for surface in mesh.mesh.get_surface_count():
    var arrays:=mesh.mesh.surface_get_arrays(surface)
    var vertices:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
    var normals:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
    var reversed:=0
    for i in range(0,vertices.size(),3):
     var cross_:=(vertices[i+1]-vertices[i]).cross(vertices[i+2]-vertices[i])
     if cross_.dot(normals[i]+normals[i+1]+normals[i+2])>1e-9:reversed+=1
    assert_eq(reversed,0,"la face horaire garde la normale extérieure sous la lumière")
  key.free()


func test_skipping_or_reducing_motion_puts_both_keys_on_the_chest_without_a_donor_copy() -> void:
 var reduced:=Settings.values.switch("mouvements_reduits")
 for mode:String in ["passe","reduit"]:
  Settings.values.set_switch("mouvements_reduits",mode=="reduit")
  var place:=await _place()
  ScenePerformance.play(place.story,"cles_aube_transmission")
  if mode=="passe":
   var take:=place.get_node("Interpretation") as ScenePerformance
   var touch:=InputEventScreenTouch.new()
   touch.pressed=true
   take._unhandled_input(touch)
  await wait_process_frames(4)
  for who:String in ["kame","alma"]:
   var body:=StagingCast.find(place,place.story.cast,who)
   var holder:=body.skeleton.get_node("MoitieCleAube_"+who) as BoneAttachment3D
   assert_eq(holder.bone_idx,DialoguePose.bone_of(body.skeleton,"Spine2"))
  var donor:=StagingCast.find(place,place.story.cast,"nale")
  assert_eq(donor.skeleton.find_children("MoitieCleAube_*","BoneAttachment3D",false,false).size(),0)
  assert_null(place.get_node_or_null("Interpretation"))
  place.free()
 Settings.values.set_switch("mouvements_reduits",reduced)


func test_the_same_relic_keeps_its_physical_size_on_the_adult_body() -> void:
 for route:String in ["chapitre2_region","chapitre4_region"]:
  var state:=Boot.debug_state(route)
  state.flags["objet.demi_cle_aube"]=true
  if route=="chapitre4_region":state.flags["alma.nommee"]=true # banc de port sur le corps adulte, pas un parcours narratif
  ChapterCards.mark_seen(state.flags)
  HeroNames.flags=state.flags
  var place:=Place.create(state)
  add_child_autofree(place)
  await wait_physics_frames(4)
  place.get_node("ReliquesDuRecit").refresh()
  await wait_process_frames(3)
  var body:=StagingCast.find(place,place.story.cast,place.player.hero)
  var who:="alma" if place.player.hero=="sika" else "kame"
  var holder:=body.skeleton.get_node("MoitieCleAube_"+who) as BoneAttachment3D
  var key:=holder.get_child(0) as Node3D
  var scale_:=key.global_basis.get_scale().abs()
  for axis:float in [scale_.x,scale_.y,scale_.z]:assert_almost_eq(axis,.8,.01,"la clé ne grandit pas avec son porteur")
  var neck:=PerformanceReach.point(body.skeleton,DialoguePose.bone_of(body.skeleton,"Neck"))
  assert_gt(neck.y-key.global_position.y,.08)
  assert_lt(neck.y-key.global_position.y,.24)
  place.free()


func test_sika_does_not_reveal_the_key_before_the_reunion_and_only_she_wears_it_afterward() -> void:
 var place:=await _place(true)
 var relics:=place.get_node("ReliquesDuRecit")
 place.state.flags["prologue.fini"]=true
 relics.refresh()
 var girl:=StagingCast.find(place,place.story.cast,"alma")
 assert_null(girl.skeleton.get_node_or_null("MoitieCleAube_alma"),"la moitié reste sous la tunique")
 place.state.flags["ch11.etape"]="cle"
 relics.refresh()
 var boy:=StagingCast.find(place,place.story.cast,"kame")
 assert_null(boy.skeleton.get_node_or_null("MoitieCleAube_kame"),"les deux cordons sont cassés pendant la révélation")
 place.state.flags["alma.nommee"]=true
 relics.refresh()
 assert_null(girl.skeleton.get_node_or_null("MoitieCleAube_alma"),"la clé reste dans l'eau pendant ce tableau")
 place.state.flags["ch11.etape"]="kouassi"
 relics.refresh()
 var holder:BoneAttachment3D=girl.skeleton.get_node("MoitieCleAube_alma")
 assert_eq(str(holder.get_meta("forme")),"reunie")
 assert_eq(holder.get_child(0).name,"CleReunie")
 assert_null(boy.skeleton.get_node_or_null("MoitieCleAube_kame"),"Kamé ne conserve pas une troisième moitié")
 place.free()


func test_kame_turns_before_walking_from_alma_then_faces_his_mother() -> void:
 var place:=await _place()
 place.player.set_facing(-PI*.5)
 var start:=place.player.position
 ScenePerformance.play(place.story,"cles_aube_transmission")
 var take:=place.get_node("Interpretation") as ScenePerformance
 take.set_process(false)
 take._apply(.15)
 assert_almost_eq(place.player.position.distance_to(start),0.0,.001,"se tourne avant le premier pas")
 take._apply(.65)
 var direction:=(Vector3(-.4,0,-4.62)-start).normalized()
 var forward:=-place.player.model.global_basis.z.normalized()
 assert_gt(forward.dot(direction),.98,"regarde dans le sens de sa marche")
 assert_gt(place.player.position.distance_to(start),.1)
 if place.player.model.life!=null:assert_eq(place.player.model.life.external,0.0,"le repos ambiant ne concurrence pas le geste joué")
 take.settle()
 await wait_process_frames(4)
 assert_almost_eq(place.player.facing,deg_to_rad(-46.5),.01,"se tourne enfin vers Nalé")
 place.free()


func test_battle_bodies_keep_only_the_relic_the_story_actually_allows() -> void:
 var catalog:=BattleCatalog.shared()
 for phase:Dictionary in [{}, {"objet.demi_cle_aube":true}, {"objet.demi_cle_aube":true,"prologue.fini":true}, {"objet.demi_cle_aube":true,"alma.nommee":true}, {"objet.demi_cle_aube":true,"alma.nommee":true,"ch11.etape":"cle"}]:
  HeroNames.flags=phase
  for id:String in ["kame","sika"]:
   var profile:Dictionary=catalog.fighters[id]
   var body:=BattleFigure.make(Combatant.from_profile(id,profile,Combatant.ALLY,0),profile)
   add_child_autofree(body)
   await wait_process_frames(2)
   var skeleton:=BattleEquipment.skeleton_of(body)
   var who:="kame" if id=="kame" else "alma"
   var shape:String=HEIRLOOMS.form(who,phase)
   var holder:=skeleton.get_node_or_null("MoitieCleAube_"+who) as BoneAttachment3D
   assert_eq(holder!=null,not shape.is_empty(),id+": le combat conserve l’état narratif")
   if holder!=null:
    assert_eq(str(holder.get_meta("forme","")),shape)
    assert_eq(holder.bone_idx,DialoguePose.bone_of(skeleton,"Spine2"))
   body.free()

func test_equipping_a_weapon_does_not_remove_or_duplicate_the_necklace() -> void:
 HeroNames.flags={"objet.demi_cle_aube":true,"chapitre1.fini":true}
 var profile:Dictionary=BattleCatalog.shared().fighters.kame
 var body:=BattleFigure.make(Combatant.from_profile("kame",profile,Combatant.ALLY,0),profile)
 add_child_autofree(body)
 await wait_process_frames(2)
 var skeleton:=BattleEquipment.skeleton_of(body)
 var holder:=skeleton.get_node_or_null("MoitieCleAube_kame")
 assert_not_null(holder)
 BattleEquipment.equip(body,"lance","kame")
 BattleEquipment.equip(body,"epee","kame")
 assert_eq(skeleton.get_node_or_null("MoitieCleAube_kame"),holder)
 assert_eq(skeleton.find_children("MoitieCleAube_*","BoneAttachment3D",false,false).size(),1)
 body.free()
