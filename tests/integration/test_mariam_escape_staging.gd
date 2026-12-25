extends GutTest
## Mariam reste visible et filmable jusqu'à sa dernière réplique au fleuve.

func test_mariam_faces_her_rescuer_and_is_present_through_the_escape_flags() -> void:
 var names:=HeroNames.flags
 for row:Dictionary in [
  {"room":"geoles_palais","scene":"ch12_mariam_06_liberee","step":"cellule","at":Vector2(0,-6.4)},
  {"room":"jardins_fleuve","scene":"ch12_mariam_07_fleuve","step":"fleuve","at":Vector2(0,8)},
  {"room":"capitale_region","scene":"ch12_mariam_07_fleuve","step":"fleuve","at":Vector2(56,-96)}]:
  var state:=Boot.debug_state("chapitre12_capitale")
  state.place=row.room
  state.flags["ch12.mariam"]=row.step
  var at:Vector2=row.at
  var layout:=RoomLayout.load_place(state.place)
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
  var body:=StagingCast.find(place,place.story.cast,"mariam")
  assert_false(body.is_empty(),row.room+": le corps de la locutrice existe")
  if not body.is_empty():
   var actor:Node3D=body.body
   var delta:=state.position-actor.global_position
   delta.y=0
   assert_gt(delta.length(),.8,"elle ne se superpose pas au héros")
   assert_gt((-actor.global_basis.z).dot(delta.normalized()),.7,"regarde son interlocuteur")
  if row.room=="geoles_palais" and not body.is_empty():
   var staging:=place.story.staging
   staging._on_started(row.scene)
   staging.reduced_motion=true
   staging._on_line({"dit":"mariam","texte":"Nous sortons.","plan":"rapproche","interlocuteur":"kame"})
   staging._process(0.0)
   var eye:=staging.camera.global_position
   var face:=staging._face("mariam")
   var chest:=place.player.global_position+Vector3.UP*.95
   var nearest:=Geometry3D.get_closest_point_to_segment(chest,eye,face)
   assert_gt(chest.distance_to(nearest),.42,"le buste de Kamé ne masque pas la petite locutrice")
  if row.step=="fleuve":
   state.flags["ch12.mariam"]="faite"
   state.flags["mariam.liberee"]=true
   place.story.cast.refresh()
   assert_true(place.story.cast.shows("mariam"),"reste visible après sa libération, avant sa dernière phrase")
   place.story.runner=null
   place.story.cast.refresh()
   assert_false(place.story.cast.shows("mariam"),"la pose d'évasion ne reste pas dans les autres scènes")
  place.free()
 HeroNames.flags=names
