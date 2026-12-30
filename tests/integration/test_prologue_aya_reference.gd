extends GutTest
## Aux Portes, la femme qui donne son nom à Sika existe et partage réellement son cadre.
const Surface:=preload("res://tests/helpers/skin_contact_probe.gd")
var names: Dictionary
var old_tier: String
var old_overrides: Dictionary
func before_each() -> void:
 names=HeroNames.flags;old_tier=Graphics.tier;old_overrides=Graphics.overrides.duplicate(true)
 var requested:=OS.get_environment("TV_QA_TIER")
 if not requested.is_empty():Graphics.setup(requested)
func after_each() -> void:
 HeroNames.flags=names;Graphics.tier=old_tier;Graphics.overrides=old_overrides
func _place(size: Vector2i) -> Place:
 var state:=Boot.debug_state("prologue")
 state.place="portes_veilleuses";state.position=Vector3(0,0,-5.5)
 state.flags.merge({"eclairage":"aube","heros":"sika","prologue.alma_jouee":true,"recit.prologue_09_arrivee":true},true)
 ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var viewport:=SubViewport.new();viewport.size=size;viewport.own_world_3d=true;add_child_autofree(viewport)
 var place:=Place.create(state);place.shots_enabled=false;viewport.add_child(place)
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 await wait_process_frames(6);place.shots_enabled=true
 return place
func test_aya_is_an_exclusively_3d_actor_for_this_prologue_scene() -> void:
 assert_false(StoryCatalog.actors("portes_veilleuses").any(func(a: Dictionary) -> bool:return a.get("id","")=="aya_accueil_prologue"),"aucun nouveau corps dans les données communes 2D")
 var place:=await _place(Vector2i(1920,1080))
 assert_true(StagingCast.find(place,place.story.cast,"mere_aya").is_empty(),"elle ne bloque pas la marche avant la scène")
 place.story.play("prologue_09");await wait_process_frames(3)
 assert_true(StagingCast.find(place,place.story.cast,"mere_aya").is_empty(),"elle ne se tient pas déjà dehors quand Fatou supplie d’ouvrir")
 place.story.panel.tap();place.story.panel.tap();await wait_process_frames(3)
 place.story._process(2.1);await wait_process_frames(4)
 assert_eq(str(place.story.runner.current().get("dit","")),"mere_aya")
 var actor:=StagingCast.find(place,place.story.cast,"mere_aya")
 assert_false(actor.is_empty(),"Mère Aya existe quand sa scène commence")
 assert_eq(place.player.hero,"sika","on reste dans le point de vue de la sœur")
 place.story._end(false);place.free();await wait_process_frames(3)
func test_the_named_speaker_has_her_real_face_above_the_panel_in_both_formats() -> void:
 for size: Vector2i in [Vector2i(1920,1080),Vector2i(2340,1080)]:
  for phrase: String in ["Comment t'appelles-tu", "tu t'appelleras Sika"]:
   var place:=await _place(size);var scene:=StoryCatalog.shared().scene("prologue_09")
   for index in scene.steps.size():
    if str(scene.steps[index].get("texte","")).contains(phrase):
     place.state.flags[StoryRunner.RESUME_FLAG]=StoryCheckpoint.capture(scene,index,true);break
   place.story.play(scene.id);await wait_process_frames(6);place.story.staging._process(1.0)
   var actor:=StagingCast.find(place,place.story.cast,"mere_aya")
   assert_false(actor.is_empty(),"la voix n’est pas remplacée par une caméra sur l’enfant")
   if actor.is_empty():place.story._end(false);place.free();continue
   assert_eq(str(place.story.staging.shot.get("qui","")),"mere_aya")
   var head:=Surface.new();head.model=actor.model;head.region="Head";head.model.skeleton.add_child(head)
   var child:=Surface.new();child.model=place.player.model;child.region="Head";child.model.skeleton.add_child(child)
   head.requested=true;child.requested=true;await wait_process_frames(3)
   var camera:=place.get_viewport().get_camera_3d()
   var top:=CinemaBars.bar_height(Vector2(size),UiTokens.size("cinema_rapport"))+12.
   var bottom:=place.story.panel.box.get_global_rect().position.y-12.
   for skin: Node in [head,child]:
    var low:=Vector2(INF,INF);var high:=Vector2(-INF,-INF);var behind:=false
    for point: Vector3 in skin.points:
     behind=behind or camera.is_position_behind(point)
     var screen:=camera.unproject_position(point);low=low.min(screen);high=high.max(screen)
    assert_gt(skin.points.size(),30)
    assert_false(behind)
    print("AYA_CHILD_HEAD ",size," ",phrase," ",low," ",high," panel ",bottom)
    assert_between(low.x,24.,float(size.x)-24.)
    assert_between(high.x,24.,float(size.x)-24.)
    assert_between(low.y,top,bottom)
    assert_between(high.y,top,bottom)
   place.story._end(false);place.free();await wait_process_frames(3)
