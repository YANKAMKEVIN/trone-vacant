extends GutTest
## Le maître parle aux deux couronnements : sa présence ne dépend pas d'un suiveur recruté.

func test_sekou_is_visible_only_in_the_epilogues_where_he_speaks() -> void:
 var names:=HeroNames.flags
 for row:Dictionary in [
  {"room":"salle_du_trone","scene":"ch14_palais_06_prix_fort","issue":"prix_fort","at":Vector2(0,8)},
  {"room":"grande_cour","scene":"ch14_palais_06_couronnement","issue":"couronnement","at":Vector2(0,9)},
  {"room":"capitale_region","scene":"ch14_palais_06_couronnement","issue":"couronnement","at":Vector2(0,-66)}]:
  var state:=Boot.debug_state("chapitre14_palais_region")
  state.place=row.room
  state.flags["ch14.palais"]="epilogue"
  state.flags["fin.issue"]=row.issue
  state.flags["ch13.sekou"]="revenu"
  var layout:=RoomLayout.load_place(state.place)
  var at:Vector2=row.at
  state.position=Vector3(at.x,layout.ground_y(at.x,at.y),at.y)
  for trigger:Dictionary in StoryCatalog.triggers(state.place):
   if trigger.get("arrivee",false):state.flags[StoryDirector.runner_flag(str(trigger.recit))]=true
  ChapterCards.mark_seen(state.flags)
  var place:=Place.create(state)
  add_child_autofree(place)
  place.story.set_process(false)
  place.story.set_physics_process(false)
  place.player.set_physics_process(false)
  await wait_physics_frames(3)
  place.story.runner=StoryRunner.new(place.story.catalog.scene(row.scene),state.flags)
  place.story.cast.refresh()
  assert_true(place.story.cast.shows("sekou"),row.room+": le maître est présent à sa réplique")
  var found:=StagingCast.find(place,place.story.cast,"sekou")
  assert_false(found.is_empty(),row.room+": la caméra trouve son corps")
  if not found.is_empty():
   var body:Node3D=found.body
   var delta:=state.position-body.global_position
   delta.y=0
   assert_gt(delta.length(),.8,"pas de superposition avec Kamé")
   assert_gt((-body.global_basis.z).dot(delta.normalized()),.7,"regarde Kamé")
  state.flags["fin.issue"]="exil"
  place.story.runner=StoryRunner.new(place.story.catalog.scene("ch14_palais_06_exil"),state.flags)
  place.story.cast.refresh()
  assert_false(place.story.cast.shows("sekou"),"aucun maître ajouté à l'exil")
  place.free()
 HeroNames.flags=names
