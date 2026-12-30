extends GutTest
## Le contact d’un repère ne suffit pas : la peau des doigts ne traverse pas le terrain.
var names: Dictionary
var reduced: bool
func before_each() -> void:
 names = HeroNames.flags
 reduced = Settings.values.switch("mouvements_reduits")
 Settings.values.switches["mouvements_reduits"] = false
func after_each() -> void:
 HeroNames.flags = names
 Settings.values.switches["mouvements_reduits"] = reduced

func _place() -> Place:
 var state := Boot.debug_state("chapitre3_region")
 state.flags["ch3.etape"] = "gorge"
 state.flags["deblocage.voie.soin"] = true
 state.flags["_chapters_done"] = MusicCues.finished_ids(state.flags)
 state.position = Vector3(-98,0,93)
 state.position.y = RoomLayout.load_place(state.place).ground_y(-98,93)
 HeroNames.flags = state.flags
 ChapterCards.mark_seen(state.flags)
 var place := Place.create(state)
 add_child_autofree(place)
 place.shots_enabled = true
 place.story.set_process(false)
 place.story.set_physics_process(false)
 place.player.set_physics_process(false)
 await wait_process_frames(6)
 if place.story.runner != null:place.story._end(false)
 place.story.runner = StoryRunner.new(StoryCatalog.shared().scene("ch3_04_soin"),state.flags)
 place.story._chapters_done = MusicCues.finished_ids(state.flags)
 return place

func _take(place: Place, key: String) -> ScenePerformance:
 ScenePerformance.play(place.story,key)
 for child: Node in place.get_children():
  if child is ScenePerformance and child.id == key:
   child.set_process(false)
   return child
 return null

func _supported(probe: SkeletonModifier3D, on_ground:bool=true) -> void:
 assert_gt(probe.vertices,100,"une vraie surface de main mesurée")
 assert_lt(probe.rest_error,.001,"skinning étalonné au repos")
 assert_gte(probe.minimum,-.002,"aucun doigt ne s’enfonce dans le sol")
 if on_ground:assert_between(probe.palm_minimum,-.002,.025,"la peau de la paume appuie réellement")

func test_ndeyes_supporting_palm_and_fingers_rest_above_the_real_ground() -> void:
 for mode in [false,true]:
  Settings.values.switches["mouvements_reduits"] = mode
  var place := await _place()
  _take(place,"gorge_dernier_chien").settle()
  var care := _take(place,"gorge_soin_contact")
  var model: CharacterModel = care.actors.ndeye.model
  var probe := preload("res://tests/helpers/skin_ground_probe.gd").new()
  probe.model = model
  probe.place = place
  model.skeleton.add_child(probe)
  if mode:
   await wait_physics_frames(4)
   _supported(probe,false)
  else:
   for at: float in [5.3,7.8]:
    care._apply(at)
    await wait_physics_frames(4)
    _supported(probe,false)
  care.settle()
  var recovery := _take(place,"gorge_premier_soin")
  model.skeleton.move_child(probe,model.skeleton.get_child_count()-1)
  if not mode:
   for at: float in [1.2,2.4]:
    recovery._apply(at)
    await wait_physics_frames(4)
    _supported(probe)
  recovery.settle()
  place.story._end(false)
  await wait_physics_frames(3)
  assert_false(model.has_meta("garde_pose"),"le pouce ne conserve pas de prise après la scène")
  assert_null(model.skeleton.get_node_or_null("JeuCorps"))
  place.free()
  await wait_process_frames(2)
