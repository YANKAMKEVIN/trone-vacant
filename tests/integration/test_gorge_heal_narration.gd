extends GutTest
## Le premier Soin est vu avant le regard surpris sur les mains ; texte intact en 2D et au passage rapide.
const SCENE := "ch3_04_soin"
var names: Dictionary
var reduced: bool

func before_each() -> void:
 names = HeroNames.flags
 reduced = Settings.values.switch("mouvements_reduits")
 Settings.values.switches["mouvements_reduits"] = false

func after_each() -> void:
 HeroNames.flags = names
 Settings.values.switches["mouvements_reduits"] = reduced

func _director() -> StoryDirector:
 var state := Boot.debug_state("chapitre3_region")
 state.flags["ch3.etape"] = "gorge"
 state.flags["deblocage.voie.soin"] = true
 state.flags["_chapters_done"] = MusicCues.finished_ids(state.flags)
 state.position = Vector3(-98,0,93)
 state.position.y = RoomLayout.load_place(state.place).ground_y(-98,93)
 ChapterCards.mark_seen(state.flags)
 HeroNames.flags = state.flags
 var place := Place.create(state)
 add_child_autofree(place)
 place.shots_enabled = true
 place.story.set_process(false)
 place.story.set_physics_process(false)
 place.player.set_physics_process(false)
 await wait_process_frames(6)
 if place.story.runner != null: place.story._end(false)
 return place.story

func _start(d: StoryDirector, key:String="gorge_soin_contact") -> void:
 ScenePerformance.play(d,"gorge_cueillette" if key=="gorge_dernier_chien" else "gorge_dernier_chien",true)
 var scene := d.catalog.scene(SCENE)
 for i in scene.steps.size():
  if scene.steps[i].get("id","") == key:
   d.host.state.flags[StoryRunner.RESUME_FLAG] = StoryCheckpoint.capture(scene,i,true)
   break
 d.play(SCENE)

func _take(d: StoryDirector, key: String) -> ScenePerformance:
 for node: Node in d.place.get_children():
  if node is ScenePerformance and node.id == key: return node
 return null

func _description(d: StoryDirector, key:String="gorge_soin_contact") -> String:
 var steps := d.catalog.scene(SCENE).steps
 for i in steps.size():
  if steps[i].get("id","") == key: return str(steps[i+1].texte)
 return ""

func test_the_shown_first_heal_goes_to_the_hands_reaction_and_keeps_history() -> void:
 var d := await _director()
 _start(d)
 var take := _take(d,"gorge_soin_contact")
 assert_not_null(take)
 if take == null: return
 take.time = float(take.spec.duree)-.001
 take._process(.002)
 assert_eq(d.runner.current_kind(),"evenement")
 assert_not_null(_take(d,"gorge_premier_soin"))
 assert_false(d.panel.visible,"la plaie fermée n’est pas décrite après coup")
 assert_true(d.log.entries.any(func(entry: Dictionary) -> bool: return str(entry.get("texte","")) == _description(d)))
 d._end(false)

func test_skip_keeps_the_unseen_gesture_description() -> void:
 var d := await _director()
 _start(d)
 _take(d,"gorge_soin_contact").settle()
 assert_eq(d.runner.current_kind(),"dit")
 assert_eq(d.runner.current().texte,_description(d))
 d._end(false)

func test_reduced_motion_keeps_the_description() -> void:
 Settings.values.switches["mouvements_reduits"] = true
 var d := await _director()
 _start(d)
 assert_eq(d.runner.current_kind(),"dit")
 assert_eq(d.runner.current().texte,_description(d))
 d._end(false)

func test_non_3d_keeps_the_description() -> void:
 var d := await _director()
 d.place.shots_enabled = false
 d.line_presented.disconnect(d.staging._on_line)
 var host := StoryHost.new()
 host.state = d.host.state
 d.host = host
 _start(d)
 assert_null(_take(d,"gorge_soin_contact"))
 assert_eq(d.runner.current_kind(),"dit")
 assert_eq(d.runner.current().texte,_description(d))
 d._end(false)


func test_the_shown_fall_goes_directly_to_tanos_urgent_call_and_keeps_history() -> void:
 var d:=await _director();_start(d,"gorge_dernier_chien")
 var take:=_take(d,"gorge_dernier_chien")
 assert_not_null(take)
 if take==null:return
 take.time=float(take.spec.duree)-.001;take._process(.002)
 assert_eq(d.runner.current_kind(),"dit")
 assert_eq(str(d.runner.current().get("dit","")),"tano")
 assert_eq(str(d.runner.current().get("texte","")),"Ndèye ! Ndèye, réponds !")
 assert_true(d.log.entries.any(func(entry:Dictionary)->bool:return str(entry.get("texte",""))==_description(d,"gorge_dernier_chien")))
 d._end(false)

func test_skipped_fall_keeps_its_unseen_description() -> void:
 var d:=await _director();_start(d,"gorge_dernier_chien")
 _take(d,"gorge_dernier_chien").settle()
 assert_eq(d.runner.current_kind(),"dit")
 assert_eq(d.runner.current().texte,_description(d,"gorge_dernier_chien"))
 d._end(false)

func test_reduced_motion_fall_keeps_its_description() -> void:
 Settings.values.switches["mouvements_reduits"]=true
 var d:=await _director();_start(d,"gorge_dernier_chien")
 assert_eq(d.runner.current_kind(),"dit")
 assert_eq(d.runner.current().texte,_description(d,"gorge_dernier_chien"))
 d._end(false)

func test_non_3d_fall_keeps_its_description() -> void:
 var d:=await _director();d.place.shots_enabled=false
 d.line_presented.disconnect(d.staging._on_line)
 var host:=StoryHost.new();host.state=d.host.state;d.host=host
 _start(d,"gorge_dernier_chien")
 assert_null(_take(d,"gorge_dernier_chien"))
 assert_eq(d.runner.current_kind(),"dit")
 assert_eq(d.runner.current().texte,_description(d,"gorge_dernier_chien"))
 d._end(false)


func test_old_resume_on_the_fall_description_keeps_its_caption_without_replaying() -> void:
 var d:=await _director();var scene:=d.catalog.scene(SCENE)
 var text:=_description(d,"gorge_dernier_chien")
 for index in scene.steps.size():
  if str(scene.steps[index].get("texte",""))==text:
   d.host.state.flags[StoryRunner.RESUME_FLAG]=StoryCheckpoint.capture(scene,index,true);break
 d.host.state.flags[ScenePerformance.TABLEAU_FLAG]={"scene":SCENE,"prise":"gorge_dernier_chien"}
 d.play(SCENE)
 assert_eq(d.runner.current_kind(),"dit")
 assert_eq(str(d.runner.current().get("texte","")),text)
 var take:=_take(d,"gorge_dernier_chien")
 assert_not_null(take)
 if take!=null:assert_false(take.playing,"la reprise restaure le tableau sans rejouer la morsure")
 d._end(false)
