extends GutTest
const SCENE="ch4_03_malade_3"
const TAKE="kossa_soin_soeur"
const CAPTION="(Une tisane de nim, les mains sur le front. La sœur ouvre les yeux.)"
var names:Dictionary
var reduced:bool
func before_each():
 names=HeroNames.flags;reduced=Settings.values.switch("mouvements_reduits")
 Settings.values.set_switch("mouvements_reduits",false)
func after_each():
 HeroNames.flags=names;Settings.values.set_switch("mouvements_reduits",reduced)
func _director(size:Vector2i=Vector2i.ZERO,start:Vector2=Vector2(114.1,66.2)) -> StoryDirector:
 var state:=Boot.debug_state("chapitre4_region")
 state.flags.merge({"ch4.etape":"fievre_kossa","recit.ch4_03_kossa":true,"deblocage.voie.soin":true,"kossa.soignes":2,"kossa.malade_1":true,"kossa.malade_2":true,"allegeance.ndeye":0},true)
 state.position=Vector3(start.x,0,start.y);state.position.y=RoomLayout.load_place(state.place).ground_y(state.position.x,state.position.z)
 ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var place:=Place.create(state);place.shots_enabled=true
 if size==Vector2i.ZERO:add_child_autofree(place)
 else:
  var view:=SubViewport.new();view.size=size*2;view.own_world_3d=true;add_child_autofree(view);view.add_child(place)
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 await wait_process_frames(6)
 if place.story.runner!=null:place.story._end(false)
 return place.story
func _start(d:StoryDirector):
 var scene:=d.catalog.scene(SCENE)
 for i in scene.steps.size():
  if scene.steps[i].get("id","")==TAKE:d.host.state.flags[StoryRunner.RESUME_FLAG]=StoryCheckpoint.capture(scene,i,false);break
 d.play(SCENE)
func _take(d:StoryDirector) -> ScenePerformance:
 for node:Node in d.place.get_children():
  if node is ScenePerformance and node.id==TAKE:return node
 return null
func _outcome(d:StoryDirector):
 assert_eq(int(d.host.state.flags.get("kossa.soignes",0)),3)
 assert_true(bool(d.host.state.flags.get("kossa.malade_3",false)))
 assert_true(bool(d.host.state.flags.get("kossa.tous_soignes",false)))
 assert_eq(int(d.host.state.flags.get("allegeance.ndeye",0)),3)
 assert_eq(str(d.runner.current().get("dit","")),"ndeye")
func test_the_shown_heal_keeps_history_and_reaches_the_same_reward_and_witness_line():
 var d:=await _director();_start(d);var take:=_take(d)
 assert_not_null(take)
 if take==null:return
 take.time=float(take.spec.duree)-.001;take._process(.002)
 _outcome(d)
 assert_true(d.log.entries.any(func(entry:Dictionary)->bool:return str(entry.get("texte",""))==CAPTION))
 assert_true(take.hero.is_empty(),"le héros est rendu au contrôle de la scène")
 assert_true(take.actors.has("ndeye"),"le souvenir conserve son regard pendant sa réplique")
 var models:Array=take.actors.keys().filter(func(who:String)->bool:return who!="soeur_kossa").map(func(who:String)->Node:return take.actors[who].model)
 d._end(false);await wait_process_frames(4)
 assert_false(is_instance_valid(take),"la prise est libérée après la fin différée de la scène")
 for model:Node in models:
  if is_instance_valid(model):assert_false(model.has_meta("garde_pose"),"témoins et malade libérés")
func test_skipping_keeps_the_unseen_caption_then_applies_rewards_once():
 var d:=await _director();_start(d);_take(d).settle()
 assert_eq(d.runner.current().texte,CAPTION);assert_eq(int(d.host.state.flags["kossa.soignes"]),2)
 d._next();_outcome(d);d._end(false)
func test_reduced_motion_preserves_the_caption_and_canonical_outcome():
 Settings.values.set_switch("mouvements_reduits",true)
 var d:=await _director();_start(d)
 assert_eq(d.runner.current().texte,CAPTION)
 d._next();_outcome(d);d._end(false)
func test_non_3d_keeps_the_existing_caption_and_quest():
 var d:=await _director();d.place.shots_enabled=false;d.line_presented.disconnect(d.staging._on_line)
 var host:=StoryHost.new();host.state=d.host.state;d.host=host;_start(d)
 assert_null(_take(d));assert_eq(d.runner.current().texte,CAPTION)
 d._next();_outcome(d);d._end(false)
func test_old_index_only_resume_does_not_replay_the_new_heal():
 var d:=await _director()
 d.host.state.flags[StoryRunner.RESUME_FLAG]={"scene":SCENE,"index":1,"cinematique":false}
 d.play(SCENE)
 assert_eq(d.runner.current().texte,CAPTION);assert_null(_take(d))
 d._next();_outcome(d);d._end(false)
func test_a_heal_before_the_third_patient_keeps_its_original_consequences():
 var d:=await _director();d.host.state.flags["kossa.soignes"]=0;_start(d);_take(d).settle();d._next()
 assert_null(d.runner);assert_eq(int(d.host.state.flags["kossa.soignes"]),1)
 assert_true(bool(d.host.state.flags["kossa.malade_3"]))
 assert_false(bool(d.host.state.flags.get("kossa.tous_soignes",false)))
 assert_eq(int(d.host.state.flags["allegeance.ndeye"]),0)
func test_canonical_witnesses_are_visible_without_recruitment_or_stat_changes():
 var d:=await _director();var party:=d.host.state.party.to_dict().duplicate(true);_start(d)
 var take:=_take(d);assert_not_null(take)
 if take==null:return
 for who:String in ["ndeye","tano"]:
  assert_true(take.actors.has(who),"le témoin prévu par le récit est présent")
  assert_false(StagingCast.find(d.place,d.cast,who).is_empty())
 take.time=float(take.spec.duree)-.001;take._process(.002)
 assert_false(StagingCast.find(d.place,d.cast,"ndeye").is_empty(),"la réplique suivante a un vrai corps")
 assert_eq(d.host.state.party.to_dict(),party,"les témoins ne rejoignent pas l’équipe de combat")
 d._end(false)
func test_source_guests_leave_before_the_existing_rempart_cast():
 var state:=Boot.debug_state("chapitre4_region")
 for phase:String in ["kossa","fievre_kossa","digue"]:
  state.flags["ch4.etape"]=phase
  assert_eq(PartyFollowers.with_guests(state,[]),["ndeye","tano"])
 for phase:String in ["retour","maitrise","rempart","siege","fin"]:
  state.flags["ch4.etape"]=phase
  assert_true(PartyFollowers.with_guests(state,[]).is_empty(),"pas de doublon avec les postes fixes "+phase)
func test_resume_after_the_shown_heal_does_not_repeat_the_gesture_or_reward():
 var first:=await _director();_start(first);var take:=_take(first)
 take.time=float(take.spec.duree)-.001;take._process(.002)
 var flags:=first.host.state.flags.duplicate(true)
 flags[StoryRunner.RESUME_FLAG]=StoryCheckpoint.capture(first.runner.scene,first.runner.index,false)
 first._end(false)
 var d:=await _director();d.host.state.flags.merge(flags,true);d.play(SCENE)
 _outcome(d)
 var restored:=_take(d);assert_not_null(restored)
 if restored!=null:assert_false(restored.playing,"le tableau est rétabli, le soin n’est pas rejoué")
 d._end(false)

func test_ndeyes_real_face_stays_visible_above_the_dialogue_panel_in_both_formats():
 for size:Vector2i in [Vector2i(1170,540),Vector2i(960,540)]:
  var d:=await _director(size);_start(d);var take:=_take(d)
  take.time=float(take.spec.duree)-.001;take._process(.002);await wait_process_frames(8)
  _outcome(d)
  assert_eq(str(d.staging.shot.get("qui","")),"ndeye");assert_eq(str(d.staging.shot.get("plan","")),"rapproche")
  var camera:=d.place.get_viewport().get_camera_3d()
  var face:=d.staging._face("ndeye");var pixel:=camera.unproject_position(face)*.5
  assert_false(camera.is_position_behind(face));assert_between(pixel.x,12.,size.x-12.)
  assert_between(pixel.y,12.,d.panel.box.get_global_rect().position.y*.5-12.,"le vrai visage du locuteur passe au-dessus du vrai panneau")
  d._end(false);d.place.free();await wait_process_frames(4)

func test_the_entry_insert_keeps_real_faces_inside_from_different_arrivals():
 for size:Vector2i in [Vector2i(1170,540),Vector2i(960,540)]:
  for start:Vector2 in [Vector2(114.1,66.2),Vector2(115.7,67.2),Vector2(111,66),Vector2(116,66),Vector2(112,66),Vector2(114,68),Vector2(114,64)]:
   var d:=await _director(size,start);d.play(SCENE)
   var entry:ScenePerformance
   for child:Node in d.place.get_children():
    if child is ScenePerformance and child.id=="kossa_soeur_ecoute":entry=child;break
   assert_not_null(entry)
   if entry==null:return
   entry.settle();await wait_process_frames(8)
   assert_eq(str(d.runner.current().get("dit","")),"villageois")
   var camera:=d.place.get_viewport().get_camera_3d()
   for who:String in ["sika","villageois","soeur_kossa"]:
    var face:=d.staging._face(who)
    for offset:Vector3 in [Vector3.ZERO,Vector3.UP*.15,Vector3.DOWN*.15,Vector3.RIGHT*.15,Vector3.LEFT*.15]:
     var point:=face+offset;var pixel:=camera.unproject_position(point)*.5
     assert_false(camera.is_position_behind(point));assert_between(pixel.x,8.,size.x-8.,"visage entier : "+who+" depuis "+str(start))
     assert_between(pixel.y,8.,minf(d.panel.box.get_global_rect().position.y,d.panel.history_button.get_global_rect().position.y)*.5-8.)
   d._end(false);d.place.free();await wait_process_frames(4)
func test_the_bed_cushion_and_infusion_return_once_after_the_dialogue():
 var d:=await _director();var party:=d.host.state.party.to_dict();_start(d)
 var take:=_take(d)
 for key:String in ["natte_soeur_kossa","coussin_soeur_kossa","tisane_soeur_kossa"]:assert_true(take.objects.has(key))
 take.time=float(take.spec.duree)-.001;take._process(.002);_outcome(d)
 d._end(false);await wait_process_frames(12)
 for key:String in ["natte_soeur_kossa","coussin_soeur_kossa","tisane_soeur_kossa"]:
  var copies:=0
  for node:Node in d.place.get_children():
   if node is ScenePerformance and not node.is_queued_for_deletion() and node.objects.has(key) and is_instance_valid(node.objects[key].node):copies+=1
  assert_eq(copies,1,"un seul accessoire après retour au contrôle : "+key)
 assert_true(d.host.state.party.to_dict()==party)
func test_tano_yields_only_when_close_to_the_care_and_walks_backwards_without_a_quest_effect():
 for near:bool in [false,true]:
  var d:=await _director(Vector2i.ZERO,Vector2(112.6,63.1) if near else Vector2(114.1,66.2))
  var party:=d.host.state.party.to_dict();d.play(SCENE)
  var entry:ScenePerformance
  for node:Node in d.place.get_children():
   if node is ScenePerformance and node.id=="kossa_soeur_ecoute":entry=node;break
  assert_not_null(entry)
  if entry==null:return
  entry.set_process(false);assert_eq(entry.actors.has("tano"),near)
  if near:
   entry._apply(.8);await wait_process_frames(4)
   assert_lt(float(entry.actors.tano.model.player.speed_scale),0.,"le clip accompagne le recul au lieu d’une marche à l’envers du corps")
  entry.settle();await wait_process_frames(4)
  assert_eq(int(d.host.state.flags["kossa.soignes"]),2);assert_false(bool(d.host.state.flags.get("kossa.malade_3",false)));assert_eq(d.host.state.party.to_dict(),party)
  if near:
   var position:Vector3=entry.actors.tano.body.position
   assert_gt(Vector2(position.x,position.z).distance_to(Vector2(112,65.5)),1.5)
   var restored:Dictionary=DataFile.load_dict(ScenePerformance.STORY_PATH).scenes.kossa_soeur_ecoute.duplicate(true);var before:=restored.duplicate(true)
   preload("res://game/story/performance_witness_clearance.gd").prepare(restored,d.place)
   assert_eq(restored,before,"aucun recul supplémentaire après restauration du bon emplacement")
  d._end(false);d.place.free();await wait_process_frames(4)
