extends GutTest
## La jarre est un accessoire de la quête existante ; aucune récompense n'est portée par le rendu.
var previous_flags: Dictionary
var previous_reduced: bool

func before_each() -> void:
 previous_flags = HeroNames.flags
 previous_reduced = Settings.values.switch("mouvements_reduits")
 Settings.values.switches["mouvements_reduits"] = false

func after_each() -> void:
 HeroNames.flags = previous_flags
 Settings.values.switches["mouvements_reduits"] = previous_reduced

func _place(quest: String, room: String = "maison_soins", saved: GameState = null) -> Place:
 var state := saved if saved != null else Boot.debug_state("chapitre3_region")
 state.place = room
 state.flags["quete.eau"] = quest
 state.flags["ch3.etape"] = "soins"
 state.flags["recit.ch3_01_reve"] = true
 state.flags["recit.ch3_03_exercice"] = true
 state.position = Vector3(3, 0, 6.2) if room == "maison_soins" else Vector3(-35.4, 0, -40)
 state.position.y = RoomLayout.load_place(room).ground_y(state.position.x, state.position.z)
 ChapterCards.mark_seen(state.flags)
 HeroNames.flags = state.flags
 var place := Place.create(state)
 add_child_autofree(place)
 place.shots_enabled = true
 place.story.set_process(false)
 place.story.set_physics_process(false)
 place.player.set_physics_process(false)
 await wait_process_frames(6)
 return place

func _manager(place: Place) -> Node:
 return place.get_node("JarreDuRecit")

func _take(place: Place, key: String) -> ScenePerformance:
 place.story.runner = StoryRunner.new(StoryCatalog.shared().scene("ch3_q_eau_jarre" if key.ends_with("prendre") else "ch3_q_eau_2"), place.state.flags)
 ScenePerformance.play(place.story, key)
 for node: Node in place.get_children():
  if node is ScenePerformance and node.id == key:
   node.set_process(false)
   return node
 return null

func _at(take: ScenePerformance, at: float) -> void:
 take.time = at
 take._apply(at)
 _manager(take.place).refresh()
 await wait_process_frames(6)

func _contacts(manager: Node, limit: float) -> void:
 var errors: Dictionary = manager.grip.get("last_errors")
 assert_eq(errors.size(), 2)
 for side: String in errors: assert_lt(float(errors[side]), limit, side + " au contact de la vraie jarre")

func test_only_the_quest_jar_disappears_and_no_visual_exists_before_pickup() -> void:
 var place := await _place("en_cours")
 var manager := _manager(place)
 assert_null(manager.jar)
 for id: String in ["jarre_1", "jarre_2", "jarre_3"]:
  assert_true(place.get_node("Salle/Objets/" + id).visible)
 place.state.flags["quete.eau"] = "jarre"
 manager.refresh()
 await wait_process_frames(6)
 assert_not_null(manager.jar)
 assert_false(place.get_node("Salle/Objets/jarre_3").visible)
 assert_true(place.get_node("Salle/Objets/jarre_1").visible)
 assert_true(place.get_node("Salle/Objets/jarre_2").visible)
 assert_eq(place.player.model.find_children("JarrePortee", "", false, false).size(), 1)
 place.state.flags.erase("quete.eau")
 manager.refresh()
 assert_null(manager.jar)
 assert_true(place.get_node("Salle/Objets/jarre_3").visible)
 place.free()

func test_pickup_contacts_precede_lift_and_leave_the_reward_to_the_story() -> void:
 var place := await _place("en_cours")
 var take := _take(place, "sika_jarre_prendre")
 var manager := _manager(place)
 await _at(take, 2.1)
 assert_almost_eq(manager.jar.global_position.y, place.global_position.y, .005)
 _contacts(manager, .04)
 assert_lt(take.hero.pose.last_foot_error, .001)
 assert_gt(take.hero.pose.last_hip_drop, .10, "le bassin descend avant la levée")
 assert_eq(place.state.flags["quete.eau"], "en_cours")
 var money: int = place.state.party.cauris
 for at: float in [2.4, 2.7, 3.0, 3.3, 3.6, 3.9, 4.2, 4.4]:
  await _at(take, at)
  _contacts(manager, .06)
 take.settle()
 await wait_process_frames(6)
 assert_false(place.player.model.has_meta("garde_pose"))
 assert_eq(place.state.party.cauris, money)
 assert_eq(place.state.flags["quete.eau"], "en_cours")
 place.free()

func test_carry_survives_save_and_room_change_without_duplicate_or_reward() -> void:
 var place := await _place("jarre")
 var manager := _manager(place)
 _contacts(manager, .05)
 var money: int = place.state.party.cauris
 var result := SaveEnvelope.unwrap(SaveEnvelope.wrap(place.state.to_dict(), 8))
 assert_true(result.ok)
 var saved := GameState.from_dict(result.payload)
 place.free()
 var restored := await _place("jarre", "source_region", saved)
 var carried := _manager(restored)
 assert_not_null(carried.jar)
 _contacts(carried, .05)
 assert_eq(restored.state.party.cauris, money)
 assert_eq(restored.player.model.find_children("JarrePortee", "", false, false).size(), 1)
 restored.player.gesture = {"kind":"parler"}
 carried.refresh()
 assert_true(carried.jar.visible, "un geste de dialogue ne fait pas disparaître l'objet tenu")
 restored.free()

func test_return_solves_hands_after_the_new_pose_and_cleans_up_its_sibling() -> void:
 var place := await _place("jarre", "source_region")
 var manager := _manager(place)
 var take := _take(place, "sika_jarre_rendre")
 for at: float in [1.3, 1.6, 1.9, 2.2, 2.5, 2.8, 3.0, 3.2]:
  await _at(take, at)
  assert_eq(manager.grip.get_index(), place.player.model.skeleton.get_child_count() - 1)
  _contacts(manager, .06)
 take.settle()
 await wait_process_frames(4)
 place.story.scene_finished.emit("ch3_q_eau_2")
 place.state.flags["quete.eau"] = "finie"
 await wait_process_frames(6)
 assert_null(manager.jar)
 assert_not_null(manager.returned)
 assert_eq(place.find_children("JarreRendue", "", false, false).size(), 1)
 assert_almost_eq(manager.returned.position.y, place.layout.ground_y(-34.84, -40.95), .01)
 var reference: WeakRef = weakref(manager.returned)
 var grip_reference: WeakRef = weakref(manager)
 place.free()
 await wait_process_frames(3)
 assert_null(reference.get_ref())
 assert_null(grip_reference.get_ref())

func test_completed_save_restores_only_the_deposited_jar() -> void:
 var place := await _place("finie", "source_region")
 var manager := _manager(place)
 assert_null(manager.jar)
 assert_not_null(manager.returned)
 manager.refresh()
 assert_eq(place.find_children("JarreRendue", "", false, false).size(), 1)
 place.state.flags["quete.eau"] = "en_cours"
 manager.refresh()
 await wait_process_frames(3)
 assert_null(manager.returned)
 assert_eq(place.find_children("JarreRendue", "", false, false).size(), 0)
 place.free()

func test_reduced_motion_and_legacy_room_keep_the_same_existing_quest() -> void:
 Settings.values.switches["mouvements_reduits"] = true
 var place := await _place("jarre", "cour_novices")
 var take := _take(place, "sika_jarre_rendre")
 await wait_process_frames(6)
 assert_false(take.playing)
 assert_null(take.camera)
 assert_false(place.player.model.has_meta("garde_pose"))
 assert_eq(place.state.flags["quete.eau"], "jarre")
 assert_almost_eq(place.player.position.x, 7.1, .01)
 place.free()

func test_existing_lines_and_thirty_cauris_are_not_replaced_by_the_visuals() -> void:
 var pickup := StoryCatalog.shared().scene("ch3_q_eau_jarre").steps
 assert_eq(pickup[1].id, "sika_jarre_prendre")
 assert_eq(pickup[2].texte, "(Sika soulève la jarre vide. Elle est presque aussi grande qu'elle.)")
 var finish := StoryCatalog.shared().scene("ch3_q_eau_2").steps
 assert_eq(finish[1].id, "sika_jarre_rendre")
 assert_eq(int(finish[4].montant), 30)
 assert_eq(finish[5].pose["quete.eau"], "finie")

func test_real_locomotion_keeps_both_hands_on_the_carried_object() -> void:
 var place := await _place("jarre")
 var manager := _manager(place)
 var initial := place.player.position
 place.player.set_physics_process(true)
 for i in 30:
  place.player.forced_input = Vector2(.5, 0)
  place.player.forced_run = false
  await wait_physics_frames(1)
  await wait_process_frames(1)
  if i % 5 == 0: _contacts(manager, .06)
 place.player.forced_input = Vector2.ZERO
 assert_gt(place.player.position.distance_to(initial), .2)
 assert_true(manager.jar.visible)
 assert_eq(place.state.flags["quete.eau"], "jarre")
 place.free()

func test_restored_pickup_tableau_does_not_repeat_the_gesture_or_create_two_jars() -> void:
 var place := await _place("en_cours")
 var take := _take(place, "sika_jarre_prendre")
 take.settle()
 var envelope := SaveEnvelope.unwrap(SaveEnvelope.wrap(place.state.to_dict(), 8))
 assert_true(envelope.ok)
 var saved := GameState.from_dict(envelope.payload)
 place.free()
 var restored := await _place("en_cours", "maison_soins", saved)
 restored.story.runner = StoryRunner.new(StoryCatalog.shared().scene("ch3_q_eau_jarre"), saved.flags)
 ScenePerformance.restore(restored.story, "ch3_q_eau_jarre")
 await wait_process_frames(6)
 var manager := _manager(restored)
 assert_not_null(manager.jar)
 assert_false(restored.player.model.has_meta("garde_pose"))
 assert_eq(restored.player.model.find_children("JarrePortee", "", false, false).size(), 1)
 assert_eq(saved.flags["quete.eau"], "en_cours")
 _contacts(manager, .05)
 restored.free()
