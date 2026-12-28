extends GutTest
## Un freinage d’exploration ne reprend pas sous le dialogue après un soin mis en scène.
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
 var state := Boot.debug_state("chapitre10_region")
 state.flags["ch10.etape"] = "vallee"
 state.flags["recit.ch10_03_tribut"] = true
 ChapterCards.mark_seen(state.flags)
 state.position = Vector3(112.5,0,50.5)
 state.position.y = RoomLayout.load_place(state.place).ground_y(112.5,50.5)
 HeroNames.flags = state.flags
 var place := Place.create(state)
 add_child_autofree(place)
 place.shots_enabled = true
 place.story.set_process(false)
 place.story.set_physics_process(false)
 await wait_process_frames(6)
 if place.story.runner != null: place.story._end(false)
 place.story.runner = StoryRunner.new(StoryCatalog.shared().scene("ch10_03_tamo"),state.flags)
 place.story._chapters_done = MusicCues.finished_ids(state.flags)
 return place

func _take(place: Place, key: String) -> ScenePerformance:
 for node: Node in place.get_children():
  if node is ScenePerformance and node.id == key: return node
 return null

func test_a_staged_care_cancels_the_old_braking_clip_and_speed_in_every_mode() -> void:
 for mode in ["normal","passe","reduit"]:
  var place := await _place()
  var player := place.player
  player.set_physics_process(false)
  player.forced_input = Vector2.ZERO
  player.velocity = Vector3(0,0,4)
  assert_true(player.moves.start("arret",player.model,player.facing,player.facing),"vrai clip de freinage disponible")
  player.moves.step(player.model,0.0,.2)
  assert_true(player.moves.active())
  assert_gt(player.model.clip_weight,0.0)
  Settings.values.switches["mouvements_reduits"] = mode == "reduit"
  var party := place.state.party.to_dict()
  ScenePerformance.play(place.story,"tamo_soin")
  var care := _take(place,"tamo_soin")
  assert_eq(player.velocity,Vector3.ZERO,mode+": pas d’ancienne vitesse pendant le geste")
  assert_false(player.moves.active(),mode+": l’ancien freinage ne reste pas suspendu")
  assert_eq(player.model.clip_weight,0.0,mode+": aucun ancien clip sur la pose écrite")
  care.settle()
  ScenePerformance.play(place.story,"tamo_relever")
  var recovery := _take(place,"tamo_relever")
  recovery.settle()
  player.set_physics_process(false)
  var at := player.position
  for i in 12:
   player._physics_process(1.0/60.0)
   await wait_process_frames(1)
  assert_lt(player.position.distance_to(at),.025,mode+": pas de pas de freinage sous la première parole")
  assert_eq(player.model.clip_weight,0.0,mode+": le clip de freinage ne reprend pas après le relevé")
  assert_eq(place.state.party.to_dict(),party)
  place.story._end(false)
  await wait_process_frames(3)
  place.free()
