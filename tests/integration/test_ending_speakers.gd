extends GutTest
## Le maître revenu parle aux deux couronnements sans dépendre d’un suiveur recruté.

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
  HeroNames.flags=state.flags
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
  state.flags["ch13.sekou"]="absent"
  place.story.cast.refresh()
  assert_false(place.story.cast.shows("sekou"),row.room+": le maître absent ne revient pas sans son choix du chapitre 13")
  state.flags["ch13.sekou"]="revenu"
  state.flags["fin.issue"]="exil"
  place.story.runner=StoryRunner.new(place.story.catalog.scene("ch14_palais_06_exil"),state.flags)
  place.story.cast.refresh()
  assert_false(place.story.cast.shows("sekou"),"aucun maître ajouté à l'exil")
  place.free()
 HeroNames.flags=names


func test_the_joined_brothers_have_their_bodies_in_both_coronation_spaces() -> void:
 for room:String in ["grande_cour","capitale_region"]:
  var entries:=StoryCatalog.actors(room)
  for who:String in ["koffi","yao"]:
   var found:=entries.filter(func(a:Dictionary)->bool:return str(a.get("id",""))==who+"_couronnement")
   assert_eq(found.size(),1,room+": un seul corps de "+who)
   if found.is_empty():continue
   var actor:Dictionary=found[0]
   var flags:={"ch14.palais":"epilogue","fin.issue":"couronnement"}
   assert_false(StoryScene.holds(str(actor.si),flags),"aucune apparition sans ralliement")
   flags["ch13."+who]="rejoint"
   assert_true(StoryScene.holds(str(actor.si),flags))
   assert_eq(str(actor.get("pendant","")),"ch14_palais_06_couronnement")
   var p:Vector2=Vector2(actor.position[0],actor.position[1])
   var target:=Vector2(0,9 if room=="grande_cour" else -66)
   var facing:=Vector2(-sin(deg_to_rad(actor.orientation_deg)),-cos(deg_to_rad(actor.orientation_deg)))
   assert_gt(facing.dot((target-p).normalized()),.98,"regarde Kamé au centre")
