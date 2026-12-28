extends GutTest
## La seconde confrontation ne doit pas disparaître après la victoire obligatoire du chapitre 11.
var places: Array[Node]=[]
var names: Dictionary
func before_each():names=HeroNames.flags
func after_each():
 for place in places:
  if is_instance_valid(place):place.queue_free()
 await wait_process_frames(6)
 places.clear()
 HeroNames.flags=names
func _state(place_id: String) -> GameState:
 var state:=Boot.debug_state("chapitre14_region")
 state.place=place_id
 state.position=Vector3(92,0,-12.4) if place_id=="capitale_region" else Vector3.ZERO
 state.flags["ch14.etape"]="porte"
 state.flags["ch14.bakary"]="rallie"
 state.flags["combat.kouassi"]=true
 state.flags["issue.kouassi"]="victoire"
 ChapterCards.mark_seen(state.flags)
 for trigger: Dictionary in StoryCatalog.triggers(place_id):
  if trigger.get("arrivee",false):state.flags[StoryDirector.runner_flag(str(trigger.recit))]=true
 HeroNames.flags=state.flags
 return state
func test_the_real_region_still_has_the_siege_fight_after_chapter11() -> void:
 var state:=_state("capitale_region")
 var party:=state.party.to_dict()
 var place:=Place.create(state)
 add_child_autofree(place)
 places.append(place)
 place.shots_enabled=false
 await wait_physics_frames(5)
 var field:=place.get_node("Rencontres") as EncounterField
 assert_false(field.group("kouassi_siege").is_empty(),"combat distinct du chapitre 11")
 assert_true(state.flags.get("combat.kouassi",false),"victoire historique conservée")
 assert_true(state.party.to_dict()==party,"aucune récompense à la simple recherche du groupe")
func test_the_2d_gate_has_the_same_distinct_siege_fight() -> void:
 var state:=_state("porte_fleuve")
 var place:=Place2D.create(state)
 add_child_autofree(place)
 places.append(place)
 await wait_process_frames(5)
 var field:=place.get_node("Rencontres") as EncounterField2D
 assert_false(field.group("kouassi_siege").is_empty(),"même correction dans la campagne 2D")

func test_an_old_2d_siege_victory_is_not_rewarded_twice() -> void:
 var state:=_state("porte_fleuve")
 state.bestiary.record_battle({"ennemis":[{"id":"kouassi_siege","vaincu":true}]})
 var party:=state.party.to_dict()
 var place:=Place2D.create(state)
 add_child_autofree(place)
 places.append(place)
 await wait_process_frames(5)
 var field:=place.get_node("Rencontres") as EncounterField2D
 assert_true(field.group("kouassi_siege").is_empty())
 assert_true(state.flags.get("combat.kouassi_siege",false))
 assert_true(state.party.to_dict()==party)
