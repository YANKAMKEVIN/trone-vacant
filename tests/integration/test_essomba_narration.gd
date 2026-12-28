extends GutTest
## Le silence du roi est joué, sans être décrit une seconde fois après la main d’Akissi.
const SCENE := "ch14_palais_04_duel"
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
 var state := Boot.debug_state("chapitre14_palais_region")
 state.place = "salle_du_trone"
 state.flags["ch14.palais"] = "duel"
 state.flags.erase(StoryRunner.RESUME_FLAG)
 state.flags.erase(ScenePerformance.TABLEAU_FLAG)
 for trigger: Dictionary in StoryCatalog.triggers(state.place):
  if trigger.get("arrivee",false): state.flags[StoryDirector.runner_flag(str(trigger.recit))] = true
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

func _start(d: StoryDirector) -> void:
 var scene := d.catalog.scene(SCENE)
 for i in scene.steps.size():
  if scene.steps[i].get("id","") == "essomba_yeux_fermes":
   d.host.state.flags[StoryRunner.RESUME_FLAG] = StoryCheckpoint.capture(scene,i,true)
   break
 d.play(SCENE)

func _take(d: StoryDirector, key: String) -> ScenePerformance:
 for node: Node in d.place.get_children():
  if node is ScenePerformance and node.id == key: return node
 return null

func _description(d: StoryDirector) -> String:
 var steps := d.catalog.scene(SCENE).steps
 for i in steps.size():
  if steps[i].get("id","") == "essomba_yeux_fermes": return str(steps[i+1].texte)
 return ""

func test_natural_eye_closing_goes_to_quiet_withdrawal_and_keeps_history() -> void:
 var d := await _director()
 _start(d)
 var take := _take(d,"essomba_yeux_fermes")
 assert_not_null(take)
 if take == null: return
 take.time = float(take.spec.duree)-.001
 take._process(.002)
 assert_eq(d.runner.current_kind(),"evenement")
 assert_not_null(_take(d,"essomba_recueillement"))
 assert_false(d.panel.visible,"le silence ne devient pas une réplique du roi mort")
 assert_true(d.log.entries.any(func(entry: Dictionary) -> bool: return str(entry.get("texte","")) == _description(d)))
 d._end(false)

func test_skip_keeps_the_unseen_gesture_description() -> void:
 var d := await _director()
 _start(d)
 _take(d,"essomba_yeux_fermes").settle()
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
 assert_null(_take(d,"essomba_yeux_fermes"))
 assert_eq(d.runner.current_kind(),"dit")
 assert_eq(d.runner.current().texte,_description(d))
 d._end(false)
