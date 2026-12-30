extends GutTest
const SCENE="ch4_03_malade_2"
const TAKE="kossa_soin_adjo"
const CAPTION="(Sika la soigne quand même. La vieille rit, surprise d'avoir chaud au cœur.)"
var names:Dictionary
var reduced:bool
func before_each():
 names=HeroNames.flags;reduced=Settings.values.switch("mouvements_reduits")
 Settings.values.set_switch("mouvements_reduits",false)
func after_each():
 HeroNames.flags=names;Settings.values.set_switch("mouvements_reduits",reduced)
func _director() -> StoryDirector:
 var state:=Boot.debug_state("chapitre4_region")
 state.flags.merge({"ch4.etape":"fievre_kossa","recit.ch4_03_kossa":true,"deblocage.voie.soin":true,"kossa.soignes":2,"kossa.malade_1":true,"kossa.malade_3":true,"allegeance.ndeye":0},true)
 state.position=Vector3(109.8,0,78.8);state.position.y=RoomLayout.load_place(state.place).ground_y(state.position.x,state.position.z)
 ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var place:=Place.create(state);place.shots_enabled=true;add_child_autofree(place)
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
 assert_true(bool(d.host.state.flags.get("kossa.malade_2",false)))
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
 assert_eq(str(take.spec.acteurs.ndeye.back().regard),"tano")
 var models:Array=take.actors.values().map(func(actor:Dictionary)->Node:return actor.model)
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
 assert_true(bool(d.host.state.flags["kossa.malade_2"]))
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
