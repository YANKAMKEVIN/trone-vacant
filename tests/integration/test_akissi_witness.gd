extends GutTest
## Akissi est au bout de la nef avec sa garde, pas entre les corps des jumeaux.

func test_akissi_waits_for_the_alarm_intro_and_stays_outside_the_guard_formation() -> void:
 var names:=HeroNames.flags
 var state:=Boot.debug_state("chapitre13_region")
 state.place="salle_du_trone"
 state.position=Vector3(0,0,1)
 state.flags["ch13.etape"]="alarme"
 state.flags.erase("recit.ch13_05_alarme")
 for trigger:Dictionary in StoryCatalog.triggers(state.place):
  if trigger.get("arrivee",false):state.flags[StoryDirector.runner_flag(str(trigger.recit))]=true
 ChapterCards.mark_seen(state.flags)
 var place:=Place.create(state)
 add_child_autofree(place)
 place.story.set_process(false)
 place.story.set_physics_process(false)
 place.player.set_physics_process(false)
 var field:=place.get_node("Rencontres") as EncounterField
 field.set_physics_process(false)
 await wait_physics_frames(3)
 state.flags.erase("recit.ch13_05_alarme")
 place.story.cast.refresh()
 assert_false(place.story.cast.shows("akissi"),"la nef est vide pendant le souvenir de Kamé")
 state.flags["recit.ch13_05_alarme"]=true
 place.story.cast.refresh()
 assert_true(place.story.cast.shows("akissi"),"elle est présente pour fermer la porte")
 var witness:=place.story.cast.member("akissi")
 field.engage(field.group("garde_akissi"),"normal")
 assert_true(witness.visible,"elle demeure témoin de son combat de garde")
 var stage:=field.battle_scene.stage
 for fighter:Combatant in field.battle_scene.battle.fighters:
  if not fighter.active:continue
  var gap:=stage.figure(fighter.uid).global_position-witness.global_position
  assert_gt(Vector2(gap.x,gap.z).length(),1.4,"Akissi hors de la formation de "+fighter.uid)
 place.free()
 HeroNames.flags=names
