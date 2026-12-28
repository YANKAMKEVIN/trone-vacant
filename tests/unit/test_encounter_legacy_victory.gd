extends GutTest
const Legacy=preload("res://core/battle/encounter_legacy_victory.gd")
func _entry() -> Dictionary:
 return {"id":"kouassi_siege","victoire_legacy":{"drapeau":"combat.kouassi","issue":"issue.kouassi","ennemi":"kouassi_siege","si":"ch14.bakary=rallie"}}
func _state() -> GameState:
 var state:=GameState.new()
 state.flags={"combat.kouassi":true,"issue.kouassi":"victoire","ch14.bakary":"rallie"}
 return state
func test_chapter11_alone_is_never_a_siege_victory() -> void:
 var state:=_state()
 state.bestiary.record_battle({"ennemis":[{"id":"kouassi","vaincu":true}]})
 assert_false(Legacy.restore(state,_entry()))
 assert_false(state.flags.has("combat.kouassi_siege"))
 assert_true(state.flags.get("combat.kouassi",false))
func test_an_actual_legacy_siege_victory_keeps_its_rewards_and_does_not_repeat() -> void:
 var state:=_state()
 state.bestiary.record_battle({"ennemis":[{"id":"kouassi_siege","vaincu":true}]})
 var party:=state.party.to_dict()
 var book:=state.bestiary.to_dict()
 assert_true(Legacy.restore(state,_entry()))
 assert_true(state.flags.get("combat.kouassi_siege",false))
 assert_eq(state.flags.get("issue.kouassi_siege"),"victoire")
 assert_true(state.flags.get("combat.kouassi",false))
 assert_true(state.party.to_dict()==party)
 assert_true(state.bestiary.to_dict()==book)
 assert_false(Legacy.restore(state,_entry()))
 var opened:=SaveEnvelope.unwrap(SaveEnvelope.wrap(state.to_dict(),SaveMigrations.CURRENT))
 assert_true(opened.ok)
 var restored:=GameState.from_dict(opened.payload)
 assert_false(Legacy.restore(restored,_entry()))
 assert_true(restored.party.to_dict()==party)
func test_seen_and_solo_victories_do_not_skip_bakarys_branch() -> void:
 var state:=_state()
 state.bestiary.record_battle({"ennemis":[{"id":"kouassi_siege","vaincu":false}]})
 assert_false(Legacy.restore(state,_entry()))
 state.bestiary.record_battle({"ennemis":[{"id":"kouassi_siege","vaincu":true}]})
 state.flags["ch14.bakary"]="tue"
 assert_false(Legacy.restore(state,_entry()))
func test_unrelated_entries_and_new_outcomes_stay_unchanged() -> void:
 var state:=_state()
 var flags:=state.flags.duplicate(true)
 assert_false(Legacy.restore(state,{"id":"another"}))
 assert_eq(state.flags,flags)
 state.flags["combat.kouassi_siege"]=true
 state.flags["issue.kouassi_siege"]="victoire"
 assert_false(Legacy.restore(state,_entry()))
func test_old_checkpoints_before_and_after_the_boss_keep_their_position() -> void:
 var raw:=DataFile.load_dict("res://data/recit/scenes/ch14_04_porte.json").duplicate(true)
 var current:=StoryScene.from_data(raw.duplicate(true))
 var at:=-1
 for i in raw.etapes.size():
  if raw.etapes[i].get("groupe","")=="kouassi_siege":
   at=i
   raw.etapes[i].groupe="kouassi"
   raw.etapes[i].erase("id")
 assert_gt(at,0)
 if at<0:return
 var old:=StoryScene.from_data(raw)
 var flags:=_state().flags
 var before:=StoryCheckpoint.capture(old,at,true)
 var after:=StoryCheckpoint.capture(old,at+1,true,true)
 assert_eq(StoryCheckpoint.resolve(current,before,flags),at,"même combat, nouvelle identité technique")
 assert_eq(StoryCheckpoint.resolve(current,after,flags),at+1,"réponse suivante, sans rejouer la récompense")
 flags[StoryRunner.RESUME_FLAG]=before
 var runner:=StoryRunner.new(current,flags,null,true)
 assert_eq(str(runner.start().get("groupe","")),"kouassi_siege")
 flags[StoryRunner.RESUME_FLAG]=after
 runner=StoryRunner.new(current,flags,null,true)
 assert_true(runner.start().get("cinematique",false))
 assert_eq(str(runner.advance().get("dit","")),"bakary")

func test_killing_the_boss_in_a_lost_or_fled_fight_is_not_a_legacy_victory() -> void:
 var state:=_state()
 state.bestiary.record_battle({"ennemis":[{"id":"kouassi_siege","vaincu":true}]})
 for outcome in ["defaite","fuite"]:
  state.flags["issue.kouassi"]=outcome
  assert_false(Legacy.restore(state,_entry()))
 state.flags["issue.kouassi"]="victoire"
 assert_true(Legacy.restore(state,_entry()))
