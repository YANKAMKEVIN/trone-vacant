extends GutTest
## Le roi et Akissi ont leurs corps entre les phases, sans double pendant le combat.

func test_essomba_returns_between_all_duel_phases_and_akissi_has_her_own_epilogue_shot() -> void:
 var names:=HeroNames.flags
 var state:=Boot.debug_state("chapitre14_palais_exil")
 state.place="salle_du_trone"
 state.flags["ch14.palais"]="duel"
 state.position=Vector3(0,0,10)
 for trigger:Dictionary in StoryCatalog.triggers(state.place):
  if trigger.get("arrivee",false):state.flags[StoryDirector.runner_flag(str(trigger.recit))]=true
 ChapterCards.mark_seen(state.flags)
 HeroNames.flags=state.flags
 var place:=Place.create(state)
 add_child_autofree(place)
 place.story.set_process(false)
 place.story.set_physics_process(false)
 place.player.set_physics_process(false)
 await wait_physics_frames(3)
 var story:=place.story
 story.runner=StoryRunner.new(story.catalog.scene("ch14_palais_04_duel"),state.flags)
 story.cast.refresh()
 assert_true(story.cast.shows("essomba"),"un corps de récit avant et entre les phases")
 assert_true(story.cast.shows("akissi"),"Akissi est témoin et répond après le duel")
 for id:String in ["ch14_essomba_1","ch14_essomba_2","ch14_essomba_couronnement","ch14_essomba_prix_fort","ch14_essomba_exil"]:
  story.cast.suspend_for_battle({"id":id,"rencontre":id})
  assert_false(story.cast.shows("essomba"),id+": le corps de récit cède au combattant")
  story.cast.restore_after_battle()
  assert_true(story.cast.shows("essomba"),id+": revient pour les répliques")
  story.cast.suspend_for_battle({"id":id,"rencontre":id},Battle.create(BattleCatalog.shared(),id,3))
  assert_false(story.cast.shows("essomba"),id+": pas de double avec les vrais combattants")
  story.cast.restore_after_battle()
  assert_true(story.cast.shows("essomba"),id+": retour après le bilan réel")
 state.flags["ch14.essomba"]="mort"
 story.cast.refresh()
 assert_false(story.cast.shows("essomba"),"aucun roi debout après sa mort")
 state.flags.erase("ch14.essomba")
 state.flags["ch14.palais"]="epilogue"
 story.runner=StoryRunner.new(story.catalog.scene("ch14_palais_06_exil"),state.flags)
 story.cast.refresh()
 assert_true(story.cast.shows("akissi"),"Akissi est là après le départ des jumeaux")
 for who:String in ["akissi","essomba"]:
  var body:=StagingCast.find(place,story.cast,who)
  assert_false(body.is_empty(),"la caméra trouve "+who)
  story.staging._on_started(story.runner.scene.id)
  story.staging.reduced_motion=true
  story.staging._on_line({"dit":who,"texte":"Ils sont partis.","interlocuteur":"essomba" if who=="akissi" else "akissi","plan":"rapproche"})
  assert_eq(str(story.staging.shot.get("qui","")),who,"ne filme pas Kamé à sa place")
 story.runner=null
 story.cast.refresh()
 assert_false(story.cast.shows("akissi"),"la pose d'épilogue ne déborde pas hors de sa scène")
 place.free()
 HeroNames.flags=names
