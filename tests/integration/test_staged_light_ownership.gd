extends GutTest
## Le remplissage de la prise est celui reconnu par la charte ; jamais deux lampes cumulées.
var names: Dictionary
func before_each() -> void:names = HeroNames.flags
func after_each() -> void:HeroNames.flags = names

func test_skin_sync_does_not_add_a_second_fill_to_the_real_performance_camera() -> void:
 var state := Boot.debug_state("chapitre10_region")
 state.flags["ch10.etape"] = "vallee"
 state.flags["_chapters_done"] = MusicCues.finished_ids(state.flags)
 state.position = Vector3(112.5,0,50.5)
 state.position.y = RoomLayout.load_place(state.place).ground_y(112.5,50.5)
 for trigger: Dictionary in StoryCatalog.triggers(state.place):
  if trigger.get("arrivee",false):state.flags[StoryDirector.runner_flag(str(trigger.recit))] = true
 ChapterCards.mark_seen(state.flags)
 HeroNames.flags = state.flags
 var place := Place.create(state)
 add_child_autofree(place)
 place.shots_enabled = true
 place.story.set_process(false)
 place.story.set_physics_process(false)
 place.player.set_physics_process(false)
 await wait_process_frames(8)
 if place.story.runner != null:place.story._end(false)
 ScenePerformance.play(place.story,"tamo_soin")
 var take: ScenePerformance
 for child in place.get_children():
  if child is ScenePerformance and child.id == "tamo_soin":take = child
 assert_not_null(take)
 if take == null:return
 take.set_process(false)
 assert_not_null(take.camera)
 if take.camera == null:return
 var expected := float(take.spec.appoint)
 for repeat in 2:
  SkinLook.ensure_rig(take.camera)
  var lights := take.camera.get_children().filter(func(n: Node) -> bool:return n is OmniLight3D)
  assert_eq(lights.size(),1,"une seule source d’appoint après synchronisation de la peau")
  var energy := 0.
  for light: OmniLight3D in lights:energy += light.light_energy
  assert_almost_eq(energy,expected,.001,"l’énergie voulue par la prise n’est pas doublée")
 take.settle()
 take.free()
 await wait_process_frames(3)
 SkinLook.ensure_rig(place.camera_rig.camera)
 assert_eq(place.camera_rig.camera.get_children().filter(func(n: Node) -> bool:return n is OmniLight3D).size(),1,"retour au remplissage d’exploration normal")
