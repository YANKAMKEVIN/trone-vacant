extends GutTest
const Legacy=preload("res://core/battle/encounter_legacy_victory.gd")
var names:Dictionary
func before_each():names=HeroNames.flags
func after_each():HeroNames.flags=names
func _entry(place:String)->Dictionary:
 for entry:Dictionary in DataFile.load_dict("res://data/battle/placements/"+place+".json").rencontres:
  if str(entry.get("rencontre",""))=="ch9_silure":return entry
 return {}
func _state()->GameState:
 var state:=Boot.debug_state("chapitre9_region")
 state.flags.merge({"region.fleuve":true,"ch9.etape":"gue","ch9.filets":true,"combat.hippos":true,"combat.silure":true,"issue.silure":"victoire"},true)
 state.bestiary.record_battle({"ennemis":[{"id":"silure","vaincu":true}]})
 state.position=Vector3(-19.6,0,-99.4);state.position.y=RoomLayout.load_place(state.place).ground_y(state.position.x,state.position.z)
 ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
 return state
func test_the_real_river_encounter_remains_available_after_winning_the_lakes_silure():
 var state:=_state();var place:=Place.create(state);add_child_autofree(place)
 place.story.set_process(false);place.story.set_physics_process(false);place.player.set_physics_process(false)
 await wait_process_frames(4)
 var entry:=_entry("fleuve_region");var field:=place.get_node("Rencontres") as EncounterField
 var found:=field.group(str(entry.id))
 assert_false(found.is_empty(),"la victoire de Sika au chapitre 6 ne remplace pas le Grand Silure de Kamé")
 if not found.is_empty():assert_eq(str(found.rencontre),"ch9_silure")
 assert_true(bool(state.flags.get("combat.silure",false)),"aucune victoire ancienne effacée")
 place.queue_free();await wait_process_frames(4)
func test_the_two_dimensional_encounter_keeps_the_same_independence():
 var place:=Place2D.new();place.state=_state()
 var field:=EncounterField2D.new();field.place=place;field._entries.assign([_entry("gue_hippopotames")])
 var found:=field.group(str(_entry("gue_hippopotames").id))
 assert_false(found.is_empty(),"le lieu 2D ne saute pas non plus ce second Silure")
 if not found.is_empty():assert_eq(str(found.rencontre),"ch9_silure")
 field.free();place.free()
func test_an_actual_legacy_grand_silure_victory_is_restored_without_rewards():
 var state:=_state();state.bestiary.record_battle({"ennemis":[{"id":"grand_silure","vaincu":true}]})
 var party:=state.party.to_dict();var book:=state.bestiary.to_dict();var entry:=_entry("fleuve_region")
 assert_ne(EncounterField.flag_of(str(entry.id)),"combat.silure","les deux chapitres ont des victoires distinctes")
 assert_true(Legacy.restore(state,entry),"le vrai Grand Silure ancien ne doit pas être rejoué")
 assert_true(state.flags.get(EncounterField.flag_of(str(entry.id)),false))
 assert_eq(state.party.to_dict(),party);assert_eq(state.bestiary.to_dict(),book)
func test_the_old_lakes_victory_or_a_lost_grand_silure_fight_is_not_a_river_victory():
 var state:=_state();var flags:=state.flags.duplicate(true);var entry:=_entry("fleuve_region")
 assert_false(Legacy.restore(state,entry));assert_eq(state.flags,flags)
 state.bestiary.record_battle({"ennemis":[{"id":"grand_silure","vaincu":true}]})
 for outcome:String in ["defaite","fuite"]:
  state.flags["issue.silure"]=outcome
  assert_false(Legacy.restore(state,entry))
func test_checkpoints_before_and_after_the_original_fight_keep_the_same_step():
 var raw:=DataFile.load_dict("res://data/recit/scenes/ch9_06_silure.json").duplicate(true)
 var current:=StoryScene.from_data(raw.duplicate(true))
 raw.etapes[1].groupe="silure";raw.etapes[1].erase("id")
 var old:=StoryScene.from_data(raw);var state:=_state()
 for at:int in [1,2]:
  var saved:=StoryCheckpoint.capture(old,at,true,at==2)
  assert_eq(StoryCheckpoint.resolve(current,saved,state.flags),at)
func test_both_river_layouts_and_the_full_route_require_the_same_fight():
 var local:=_entry("gue_hippopotames");var regional:=_entry("fleuve_region")
 assert_eq(str(local.id),str(regional.id))
 var scene:=StoryCatalog.shared().scene("ch9_06_silure")
 assert_eq(str(scene.steps[1].groupe),str(regional.id))
 var route:=DataFile.load_dict("res://data/bot/chapitre9_region.json")
 assert_true(route.expect_flags.has(EncounterField.flag_of(str(regional.id))))
