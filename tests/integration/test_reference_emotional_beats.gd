extends GutTest
## Le soulagement vient après le contact ; le mort ne continue pas à respirer sous la main.
var names: Dictionary
var reduced: bool

func before_each() -> void:
 names=HeroNames.flags
 reduced=Settings.values.switch("mouvements_reduits")
 Settings.values.switches["mouvements_reduits"]=false

func after_each() -> void:
 HeroNames.flags=names
 Settings.values.switches["mouvements_reduits"]=reduced

func _place(chapter: String, scene: String) -> Place:
 var state:=Boot.debug_state(chapter)
 if chapter=="chapitre10_region":
  state.flags["ch10.etape"]="vallee"
  state.position=Vector3(112.5,0,50.5)
 else:
  state.place="salle_du_trone"
  state.flags["ch14.palais"]="duel"
  state.position=Vector3(-1.55,0,.1)
 for trigger: Dictionary in StoryCatalog.triggers(state.place):
  if trigger.get("arrivee",false):state.flags[StoryDirector.runner_flag(str(trigger.recit))]=true
 ChapterCards.mark_seen(state.flags)
 HeroNames.flags=state.flags
 var place:=Place.create(state)
 add_child_autofree(place)
 place.shots_enabled=true
 place.story.set_process(false)
 place.story.set_physics_process(false)
 await wait_physics_frames(3)
 if place.story.runner!=null:place.story._end(false)
 place.story.runner=StoryRunner.new(StoryCatalog.shared().scene(scene),state.flags)
 return place

func _take(place: Place, id: String) -> ScenePerformance:
 for child: Node in place.get_children():
  if child is ScenePerformance and child.id==id:return child
 return null

func test_relief_follows_the_care_and_stays_restrained() -> void:
 var place:=await _place("chapitre10_region","ch10_03_tamo")
 await ScenePerformance.play(place.story,"tamo_soin",true)
 var care:=_take(place,"tamo_soin")
 var patient:=FaceLife.of(care.actors.tamo.model)
 var healer:=FaceLife.of(place.player.model)
 assert_lt(float(patient._mood.get("sourire",0.)),-.2,"douleur pendant le soin")
 assert_false(healer._mood.is_empty(),"Sika est concentrée, pas un visage de repos")
 ScenePerformance.play(place.story,"tamo_relever")
 var recovery:=_take(place,"tamo_relever")
 recovery.set_process(false)
 recovery._apply(0.)
 assert_lt(float(patient._mood.get("sourire",0.)),-.2,"pas de soulagement avant le retrait")
 recovery._apply(3.6)
 assert_gt(float(patient._mood.get("sourire",0.)),0.,"relâchement après le relevé")
 assert_lt(float(patient._mood.get("sourire",1.)),.2,"pas de célébration")
 assert_gt(float(healer._mood.get("sourire",0.)),0.,"réponse douce de Sika")
 recovery.settle()
 place.free()

func test_the_last_breath_stops_before_the_closed_eyes_are_held() -> void:
 for mode: String in ["skip","reduced","restore"]:
  Settings.values.switches["mouvements_reduits"]=mode=="reduced"
  var place:=await _place("chapitre14_palais_region","ch14_palais_04_duel")
  await ScenePerformance.play(place.story,"essomba_dernier_souffle",true)
  var king:=StagingCast.find(place,place.story.cast,"essomba")
  assert_gt((king.skeleton.get_node("JeuCorps") as PerformancePose).breath,0.,"il vit pendant ses derniers mots")
  if mode=="restore":
   place.state.flags[ScenePerformance.TABLEAU_FLAG]={"scene":place.story.runner.scene.id,"prise":"essomba_yeux_fermes"}
   ScenePerformance.restore(place.story,place.story.runner.scene.id)
  else:await ScenePerformance.play(place.story,"essomba_yeux_fermes",true)
  await wait_physics_frames(3)
  var pose:=king.skeleton.get_node("JeuCorps") as PerformancePose
  assert_eq(pose.breath,0.,mode+": immobilité finale, pas une respiration perpétuelle")
  var face:=FaceLife.of(king.frame)
  assert_eq(face.closed_lids,1.)
  assert_almost_eq(float(face._mood.get("sourire",0.)),0.,.001,"mâchoire détendue au repos final")
  place.free()
