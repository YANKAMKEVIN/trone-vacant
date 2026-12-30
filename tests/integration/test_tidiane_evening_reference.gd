extends GutTest
## La question sur la mère se lit dans le visage, sans changement de corps entre les indices.
const Surface=preload("res://tests/helpers/skin_contact_probe.gd")
var previous_names: Dictionary
var previous_reduced: bool
var previous_tier: String
var previous_overrides: Dictionary
func before_each():
 previous_names=HeroNames.flags;previous_reduced=Settings.values.switch("mouvements_reduits")
 previous_tier=Graphics.tier;previous_overrides=Graphics.overrides.duplicate(true)
 var requested:=OS.get_environment("TV_QA_TIER")
 if not requested.is_empty():Graphics.setup(requested)
func after_each():
 HeroNames.flags=previous_names;Settings.values.switches["mouvements_reduits"]=previous_reduced
 Graphics.tier=previous_tier;Graphics.overrides=previous_overrides
func _place(size: Vector2i, choice: String, resume_id: String="") -> Place:
 var state:=Boot.debug_state("chapitre2_region")
 state.moment="soir";state.position=Vector3(-8.2,0,14)
 state.flags.merge({"ch2.etape":"veille","ch2.lettre":true,"recit.ch2_06_cercle":true,"prologue.main":choice},true)
 if not resume_id.is_empty():
  if resume_id=="ch2_tidiane_3":state.flags.merge({"recit.ch2_tidiane_1":true,"recit.ch2_tidiane_2":true},true)
  var scene:=StoryCatalog.shared().scene(resume_id)
  for index in scene.steps.size():
   if str(scene.steps[index].get("texte","")).begins_with("Moi"):
    state.flags[StoryRunner.RESUME_FLAG]=StoryCheckpoint.capture(scene,index,true);break
  var result:=SaveEnvelope.unwrap(SaveEnvelope.wrap(state.to_dict(),8));assert_true(bool(result.ok))
  state=GameState.from_dict(result.payload)
 ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var viewport:=SubViewport.new();viewport.size=size;viewport.own_world_3d=true;add_child_autofree(viewport)
 var place:=Place.create(state);place.shots_enabled=false;viewport.add_child(place)
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 await wait_process_frames(6);place.shots_enabled=true
 return place
func _head(place: Place, size: Vector2i) -> void:
 var body:=StagingCast.find(place,place.story.cast,"tidiane")
 assert_false(body.is_empty())
 if body.is_empty():return
 var forward: Vector3=-(body.body as Node3D).global_basis.z
 var toward:=place.player.global_position-(body.body as Node3D).global_position;toward.y=0
 assert_gt(forward.dot(toward.normalized()),.9,"le buste s’adresse à Kamé, sans torsion extrême du cou")
 place.story.staging._process(1.)
 var skin:=Surface.new();skin.model=body.frame;skin.region="Head";body.skeleton.add_child(skin)
 skin.requested=true;await wait_process_frames(4)
 var camera:=place.get_viewport().get_camera_3d()
 var low:=Vector2(INF,INF);var high:=Vector2(-INF,-INF);var behind:=false
 for point: Vector3 in skin.points:
  behind=behind or camera.is_position_behind(point)
  var screen:=camera.unproject_position(point);low=low.min(screen);high=high.max(screen)
 assert_gt(skin.points.size(),30);assert_false(behind)
 var top:=CinemaBars.bar_height(Vector2(size),UiTokens.size("cinema_rapport"))+12.
 var bottom:=place.story.panel.box.get_global_rect().position.y-12.
 assert_between(low.x,24.,float(size.x)-24.);assert_between(high.x,24.,float(size.x)-24.)
 assert_between(low.y,top,bottom);assert_between(high.y,top,bottom)
 print("TIDIANE_HEAD ",size," ",low," ",high," panel ",bottom)
 skin.queue_free()
func _finish(place: Place) -> void:
 for i in 12:
  if place.story.runner==null:return
  place.story.panel.tap();place.story.panel.tap();await wait_process_frames(3)
 assert_null(place.story.runner,"la conversation se termine normalement")
func test_both_memories_keep_tidiane_and_his_whole_head_readable() -> void:
 for size: Vector2i in [Vector2i(1920,1080),Vector2i(2340,1080)]:
  for choice: String in ["nale","alma"]:
   var place:=await _place(size,choice)
   var party_before:=place.state.party.to_dict()
   place.story.play("ch2_tidiane_1");await wait_process_frames(12)
   await _head(place,size)
   place.story.panel.tap();place.story.panel.tap();await wait_process_frames(6)
   var reply:=str(place.story.runner.current().get("texte",""))
   assert_true(reply.contains("Sa main.") if choice=="nale" else reply.contains("protéger Alma"),"le souvenir conserve le choix du prologue")
   await _finish(place)
   assert_true(place.state.flags.get("indice.tidiane_1",false))
   place.story.play("ch2_tidiane_2");await wait_process_frames(3);await _finish(place)
   assert_true(place.state.flags.get("indice.tidiane_2",false))
   place.story.play("ch2_tidiane_3");await wait_process_frames(12)
   var start: Vector3=StagingCast.find(place,place.story.cast,"tidiane").body.global_position
   await _head(place,size)
   place.story.panel.tap();place.story.panel.tap();await wait_process_frames(6)
   await _head(place,size);await _finish(place);await wait_process_frames(4)
   assert_true(place.state.flags.get("indice.tidiane_3",false))
   var ended:=StagingCast.find(place,place.story.cast,"tidiane")
   assert_false(ended.is_empty(),"Tidiane reste dans le lieu après sa confidence")
   if not ended.is_empty():assert_lt(start.distance_to(ended.body.global_position),.01,"pas de saut entre l’acteur de dialogue et celui de veille")
   assert_eq(place.state.party.to_dict(),party_before,"les trois indices ne changent ni équipe ni récompenses")
   place.free();await wait_process_frames(3)

func test_saved_confidences_keep_their_body_in_reduced_motion() -> void:
 Settings.values.switches["mouvements_reduits"]=true
 for scene_id: String in ["ch2_tidiane_1","ch2_tidiane_3"]:
  for size: Vector2i in [Vector2i(1920,1080),Vector2i(2340,1080)]:
   var place:=await _place(size,"alma",scene_id)
   place.story.play(scene_id);await wait_process_frames(8)
   assert_true(str(place.story.runner.current().get("texte","")).begins_with("Moi"))
   await _head(place,size)
   assert_eq(place.player.hero,"kame")
   await _finish(place);place.free();await wait_process_frames(3)
