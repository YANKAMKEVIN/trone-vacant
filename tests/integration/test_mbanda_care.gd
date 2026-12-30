extends GutTest
const SCENE="ch6_03_soins"
const CARE="mbanda_soin_bras"
const CLOTH="mbanda_linge_tendu"
const CAPTION="(Elle pose les mains sur un bras brûlé. La lumière passe, douce.)"
var flags:Dictionary
var reduced:bool
func before_each():
 flags=HeroNames.flags;reduced=Settings.values.switch("mouvements_reduits")
 Settings.values.set_switch("mouvements_reduits",false)
func after_each():
 HeroNames.flags=flags;Settings.values.set_switch("mouvements_reduits",reduced)
func _director(start:Vector2=Vector2(9,8.4))->StoryDirector:return await preload("res://tests/helpers/mbanda_fixture.gd").create(self,start)
func _take(d:StoryDirector,key:String)->ScenePerformance:return preload("res://tests/helpers/mbanda_fixture.gd").find(d,key)
func _finish(take:ScenePerformance):
 take.time=float(take.spec.duree)-.001;take._process(.002)
func test_shown_care_and_cloth_keep_words_and_do_not_change_party():
 var d:=await _director();var party:=d.host.state.party.to_dict();d.play(SCENE)
 var care:=_take(d,CARE);assert_not_null(care)
 if care==null:return
 _finish(care);var cloth:=_take(d,CLOTH);assert_not_null(cloth)
 if cloth==null:return
 _finish(cloth)
 assert_eq(d.runner.current().dit,"bintou")
 assert_eq(d.staging.shot.get("plan",""),"insert","le plan régional est réellement appliqué")
 assert_true(d.log.entries.any(func(e:Dictionary)->bool:return e.get("texte","")==CAPTION))
 for who:String in ["bintou","ndeye"]:
  var model:Node3D=StagingCast.find(d.place,d.cast,who).frame
  assert_false(model.has_meta("garde_pose"),"le dialogue reprend les regards de "+who)
 assert_true(_take(d,CARE).actors.has("patient_mbanda"),"le patient reste couché pendant l'échange")
 assert_eq(d.host.state.party.to_dict(),party)
 assert_false(bool(d.host.state.flags.get("recit.ch6_03_soins",false)),"aucune conséquence anticipée")
 d._end(false);await wait_process_frames(4)
 assert_false(d.place.player.model.has_meta("garde_pose"),"pose libérée au retour du contrôle")
func test_skip_and_reduced_keep_unseen_descriptions():
 for mode in ["skip","reduced"]:
  Settings.values.set_switch("mouvements_reduits",mode=="reduced")
  var d:=await _director();d.play(SCENE)
  if mode=="skip":_take(d,CARE).settle()
  assert_eq(d.runner.current().texte,CAPTION)
  d._next()
  if mode=="skip":_take(d,CLOTH).settle()
  assert_true(str(d.runner.current().texte).begins_with("(Une femme lui tend un linge mouillé"))
  d._end(false)
func test_2d_keeps_both_descriptions_without_3d_takes():
 var d:=await _director();d.place.shots_enabled=false;d.line_presented.disconnect(d.staging._on_line)
 var host:=StoryHost.new();host.state=d.host.state;d.host=host;d.play(SCENE)
 assert_null(_take(d,CARE));assert_eq(d.runner.current().texte,CAPTION)
 d._next();assert_null(_take(d,CLOTH));assert_eq(d.runner.current().dit,"bintou");d._end(false)
func test_old_caption_resume_restores_patient_without_replaying_care():
 var d:=await _director();d.host.state.flags[StoryRunner.RESUME_FLAG]={"scene":SCENE,"index":0,"cinematique":false}
 d.play(SCENE)
 assert_eq(d.runner.current().texte,CAPTION)
 assert_not_null(StagingCast.find(d.place,d.cast,"patient_mbanda").get("model"))
 assert_false(_take(d,CARE)!=null and _take(d,CARE).playing)
 d._end(false)
func test_saved_cloth_restores_same_tableau_without_repeating_a_reward():
 var d:=await _director();d.play(SCENE);_take(d,CARE).settle();d._next();_take(d,CLOTH).settle()
 var state:=GameState.from_dict(SaveEnvelope.unwrap(SaveEnvelope.wrap(d.host.state.to_dict(),8)).payload)
 var party:=state.party.to_dict();d._end(false)
 var restored:=await _director();restored.host.state.flags=state.flags;restored.play(SCENE)
 await wait_process_frames(8)
 var cloth:=_take(restored,CLOTH);assert_not_null(cloth)
 if cloth!=null:
  assert_false(cloth.playing)
  assert_eq(str(cloth.objects.linge_mbanda.node.get_meta("tissu_main",{}).get("hand","")),"LeftHand")
 assert_eq(restored.host.state.party.to_dict(),party);restored._end(false)
func test_patient_remains_lying_after_scene_and_reload_without_duplicate_cloth():
 var d:StoryDirector=await preload("res://tests/helpers/mbanda_fixture.gd").create(self,Vector2(9,8.4),{"recit.ch6_03_soins":true,"ch6.etape":"sadio"})
 await wait_process_frames(6)
 var rest:=_take(d,"mbanda_patient_repos");assert_not_null(rest)
 if rest==null:return
 assert_lt((rest.actors.patient_mbanda.pose.last_points.Head as Vector3).y-rest.actors.patient_mbanda.body.global_position.y,.65,"le patient ne se remet pas debout")
 assert_false(rest.objects.has("linge_mbanda"),"aucun linge tenu par un propriétaire absent")
 assert_false(bool(d.host.state.flags.get("patient_mbanda.compagnon",false)))
func test_legacy_place_keeps_caption_and_its_original_camera_without_missing_insert():
 var state:=Boot.debug_state("chapitre6_region");state.place="mbanda";state.flags["ch6.etape"]="soins"
 state.position=RoomLayout.load_place(state.place).spawn;ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 var place:=Place.create(state);place.shots_enabled=true;add_child_autofree(place)
 place.story.set_process(false);place.story.set_physics_process(false);await wait_process_frames(12)
 if place.story.runner!=null:place.story._end(false)
 place.story.play(SCENE)
 assert_null(_take(place.story,CARE));assert_eq(place.story.runner.current().texte,CAPTION)
 assert_ne(place.story.staging.shot.get("plan",""),"insert","pas de repère régional dans l'ancien dispensaire")
 place.story._end(false)
func test_real_scene_completion_keeps_patient_lying_before_control_returns():
 var d:=await _director();d.play(SCENE);_take(d,CARE).settle();d._next();_take(d,CLOTH).settle()
 for i in 16:
  if d.runner==null:break
  d._next()
 assert_null(d.runner)
 assert_true(bool(d.host.state.flags.get("recit.ch6_03_soins",false)))
 var patient:CharacterModel=StagingCast.find(d.place,d.cast,"patient_mbanda").model
 for i in 8:
  await wait_process_frames(1)
  var pose:=patient.skeleton.get_node_or_null("JeuCorps") as PerformancePose
  assert_not_null(pose,"le tableau garde un modificateur actif")
  if pose!=null:assert_lt((pose.last_points.get("Head",Vector3.INF) as Vector3).y-patient.global_position.y,.7,"la pose réellement publiée reste couchée")
 assert_not_null(_take(d,"mbanda_patient_repos"))
