extends GutTest
## La scène réelle garde ses mots, mais ne décrit pas après coup un soin pleinement vu.
var previous_flags: Dictionary
var previous_reduced: bool

func before_each() -> void:
 previous_flags = HeroNames.flags
 previous_reduced = Settings.values.switch("mouvements_reduits")
 Settings.values.switches["mouvements_reduits"] = false

func after_each() -> void:
 HeroNames.flags = previous_flags
 Settings.values.switches["mouvements_reduits"] = previous_reduced

func _director() -> StoryDirector:
 var state := Boot.debug_state("chapitre10_region")
 state.flags["ch10.etape"] = "vallee"
 state.flags["recit.ch10_03_tribut"] = true
 state.flags.erase(StoryRunner.RESUME_FLAG)
 state.flags.erase(ScenePerformance.TABLEAU_FLAG)
 state.position = Vector3(112.5,0,50.5)
 state.position.y = RoomLayout.load_place(state.place).ground_y(112.5,50.5)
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

func _take(d: StoryDirector, key: String) -> ScenePerformance:
 for node: Node in d.place.get_children():
  if node is ScenePerformance and node.id == key: return node
 return null

func _aside(d: StoryDirector) -> String:
 return str(d.catalog.scene("ch10_03_tamo").steps[1].texte)

func test_a_fully_seen_care_goes_to_recovery_then_the_original_words() -> void:
 var d := await _director()
 var party := d.host.state.party.to_dict()
 assert_true(d.play("ch10_03_tamo"))
 var take := _take(d,"tamo_soin")
 assert_not_null(take)
 if take == null: return
 take.time = float(take.spec.duree)-.001
 take._process(.002)
 assert_eq(d.runner.current_kind(),"evenement","le panneau ne raconte pas le soin après son exécution")
 assert_false(d.panel.visible)
 assert_true(d.log.entries.any(func(entry: Dictionary) -> bool: return str(entry.get("texte","")) == _aside(d)),"les mots restent dans l’historique")
 var recovery := _take(d,"tamo_relever")
 assert_not_null(recovery)
 if recovery != null:
  recovery.time = float(recovery.spec.duree)-.001
  recovery._process(.002)
  assert_eq(d.runner.current_kind(),"dit")
  assert_eq(d.runner.current().texte,d.catalog.scene("ch10_03_tamo").steps[3].texte,"aucune parole de Tamo perdue")
 assert_eq(d.host.state.party.to_dict(),party)
 d._end(false)

func test_manually_passing_the_care_keeps_its_description() -> void:
 var d := await _director()
 d.play("ch10_03_tamo")
 _take(d,"tamo_soin").settle()
 assert_eq(d.runner.current_kind(),"dit")
 assert_eq(d.runner.current().texte,_aside(d))
 assert_true(d.panel.visible)
 d._end(false)

func test_reduced_motion_keeps_the_complete_care_description() -> void:
 Settings.values.switches["mouvements_reduits"] = true
 var d := await _director()
 d.play("ch10_03_tamo")
 assert_eq(d.runner.current_kind(),"dit")
 assert_eq(d.runner.current().texte,_aside(d))
 assert_true(d.panel.visible)
 d._end(false)

func test_the_non_3d_host_keeps_the_same_canonical_description() -> void:
 var d := await _director()
 d.place.shots_enabled = false
 d.line_presented.disconnect(d.staging._on_line)
 var host := StoryHost.new()
 host.state = d.host.state
 d.host = host
 d.play("ch10_03_tamo")
 assert_false(d.host.casts_3d())
 assert_null(_take(d,"tamo_soin"))
 assert_eq(d.runner.current_kind(),"dit")
 assert_eq(d.runner.current().texte,_aside(d))
 d._end(false)
