extends GutTest
## Le retour des Monts ne filme pas une place vide avant de poser « revenu ».

func test_the_three_visitors_arrive_before_the_letter_and_leave_the_other_stages_clear() -> void:
 var scene:=StoryCatalog.shared().scene("ch13_06_freres")
 assert_eq(scene.validate(StoryCatalog.shared().characters),[],"Les indications de plans suivent le schéma du récit")
 var names:=HeroNames.flags
 for room:String in ["camp_aube","gue_region"]:
  var state:=Boot.debug_state("chapitre13_region")
  state.place=room
  state.flags["ch13.etape"]="freres"
  state.flags.erase("ch13.sekou")
  var at:=Vector2(92,-72) if room=="gue_region" else Vector2(0,9.5)
  var layout:=RoomLayout.load_place(room)
  state.position=Vector3(at.x,layout.ground_y(at.x,at.y),at.y)
  for trigger:Dictionary in StoryCatalog.triggers(room):
   if trigger.get("arrivee",false):state.flags[StoryDirector.runner_flag(str(trigger.recit))]=true
  ChapterCards.mark_seen(state.flags)
  var place:=Place.create(state)
  add_child_autofree(place)
  place.story.set_process(false)
  place.story.set_physics_process(false)
  place.player.set_physics_process(false)
  await wait_physics_frames(3)
  place.story.runner=StoryRunner.new(place.story.catalog.scene("ch13_06_freres"),state.flags)
  place.story.cast.refresh()
  for who:String in ["sekou","ela","boue"]:
   assert_false(place.story.cast.shows(who),room+": pas d'arrivée avant le carton / "+who)
  state.flags["ch13.etape"]="sekou"
  place.story.cast.refresh()
  for who:String in ["sekou","ela","boue"]:
   assert_true(place.story.cast.shows(who),room+": présent pendant sa réplique / "+who)
   var bodies:Array=place.story.cast.members.filter(func(m:Dictionary)->bool:return m.who==who and m.body.visible)
   if bodies.is_empty():continue
   var body:Node3D=bodies[0].body
   var delta:=state.position-body.global_position
   delta.y=0
   assert_gt(delta.length(),.8,room+": arrivée libre / "+who)
   assert_gt((-body.global_basis.z).dot(delta.normalized()),.7,room+": regarde Kamé / "+who)
  state.flags["ch13.sekou"]="revenu"
  state.flags["ch13.etape"]="fin"
  place.story.runner=null
  place.story.cast.refresh()
  assert_true(place.story.cast.shows("sekou"),room+": Sékou reste au camp")
  for who:String in ["ela","boue"]:
   assert_false(place.story.cast.shows(who),room+": la pose de dialogue finit / "+who)
  place.free()
 HeroNames.flags=names
