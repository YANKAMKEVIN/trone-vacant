extends GutTest
## Mise en arrière-plan puis retour au milieu d'un dialogue et d'un combat (2D) : la partie est
## écrite sans rien interrompre, relue à l'identique, et reprise après un arrêt pendant l'absence.
## Données absentes : un message clair, jamais un plantage.

const MemoryFs := preload("res://tests/helpers/memory_file_system.gd")
const SLOT := "test_reprise_2d"

var fs: MemoryFs


func before_each() -> void:
	fs = MemoryFs.new()
	Saves.open(SLOT, fs)


func after_each() -> void:
	Saves.capture = Callable()
	Saves.open("partie")


func _place(place_id: String, flags: Dictionary) -> Place2D:
	var state := GameState.new()
	state.place = place_id
	state.flags = flags.duplicate()
	Saves.state = state
	var place := Place2D.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	Saves.capture = place.capture
	return place


func _on_disk() -> Dictionary:
	return SaveSystem.new(Saves.slot_path(SLOT), fs).read()


func test_background_in_the_middle_of_a_dialogue_keeps_it_going() -> void:
	var place := await _place("appartements_aube", {"eclairage": "fete", "prologue.en_cours": true})
	assert_true(place.story.is_playing(), "la scène d'arrivée parle")
	var scene_id: String = place.story.runner.scene.id
	place.hero.position = place.hero.position + Vector2(40, 0)
	Saves.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	assert_eq(Saves.last_write_status, OK, "écrite à la mise en arrière-plan")
	assert_true(place.story.is_playing(), "le dialogue n'est pas coupé")
	assert_eq(place.story.runner.scene.id, scene_id)
	var diff := SaveCheck.differences(Saves.state.to_dict(), _on_disk())
	assert_eq(diff, [] as Array[String], "relue identique")
	Saves.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	place.story.panel.tap()
	place.story.panel.tap()
	await wait_process_frames(2)
	assert_true(place.story.is_playing() or place.state.flags.has("recit.prologue_01"), "il continue au retour")


func test_killed_while_away_during_a_dialogue_resumes_the_place() -> void:
	var place := await _place("appartements_aube", {"eclairage": "fete", "prologue.en_cours": true})
	var at := place.hero.meters()
	Saves.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	Saves.open(SLOT, fs)  # le système a tué l'appli : relance
	assert_eq(Saves.open_status, OK)
	assert_eq(Saves.state.place, "appartements_aube")
	assert_almost_eq(Saves.state.position.x, at.x, 0.01)
	assert_almost_eq(Saves.state.position.z, at.y, 0.01)
	var again := Place2D.create(Saves.state)
	assert_not_null(again, "le lieu se reconstruit")
	add_child_autofree(again)
	await wait_physics_frames(3)
	assert_true(again.story.is_playing(), "la scène d'arrivée, pas encore vue, reprend")


func test_background_in_the_middle_of_a_fight_keeps_it_going() -> void:
	var place := await _place("jardins_fleuve", {"eclairage": "nuit", "prologue.en_cours": true})
	var field := place.get_node("Rencontres") as EncounterField2D
	field.with_curtain = false
	field.engage(field.group("soldats_porte"), "normal")
	assert_true(field.busy)
	Saves.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	assert_eq(Saves.last_write_status, OK)
	assert_true(field.busy, "le combat continue")
	assert_not_null(field.battle_scene)
	assert_false(_on_disk().get("flags", {}).has("combat.soldats_porte"), "pas encore gagné")
	assert_eq(SaveCheck.differences(Saves.state.to_dict(), _on_disk()), [] as Array[String])
	Saves.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	await wait_process_frames(2)
	assert_true(field.busy, "toujours en combat au retour")


func test_killed_while_away_during_a_fight_offers_it_again() -> void:
	var place := await _place("jardins_fleuve", {"eclairage": "nuit", "prologue.en_cours": true})
	var field := place.get_node("Rencontres") as EncounterField2D
	field.with_curtain = false
	field.engage(field.group("soldats_porte"), "normal")
	Saves.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	Saves.open(SLOT, fs)
	var again := Place2D.create(Saves.state)
	add_child_autofree(again)
	await wait_physics_frames(3)
	var field_again := again.get_node("Rencontres") as EncounterField2D
	assert_false(field_again.busy)
	assert_false(field_again.group("soldats_porte").is_empty(), "les soldats sont encore là : rien n'est perdu")


func test_unknown_encounter_gives_a_message_and_no_fight() -> void:
	var place := await _place("jardins_fleuve", {"eclairage": "nuit", "prologue.en_cours": true})
	var field := place.get_node("Rencontres") as EncounterField2D
	field.with_curtain = false
	field.engage({"id": "x", "rencontre": "rencontre_qui_n_existe_pas"}, "normal")
	assert_false(field.busy)
	assert_null(field.battle_scene)
	assert_eq(field.unknown_skipped, 1)


func test_unknown_place_has_no_map_and_no_crash() -> void:
	var state := GameState.new()
	state.place = "lieu_qui_n_existe_pas"
	assert_null(Place2D.create(state))
	assert_push_error("Carte 2D inconnue")
	assert_false(MapLayout2D.exists(state.place))
	assert_false(MapLayout2D.load_place(state.place).problems.is_empty())


func test_continue_on_an_unknown_place_shows_a_message_and_keeps_the_game() -> void:
	var boot: Boot2D = load("res://game/deux_d/boot_2d.tscn").instantiate()
	boot.slot_override = SLOT
	add_child_autofree(boot)  # ouvre l'emplacement sur le vrai disque (user://)
	var state := GameState.new()
	state.place = "lieu_qui_n_existe_pas"
	state.flags["recit.x"] = true
	Saves.state = state
	assert_eq(Saves.save_now(), OK, "partie écrite par une autre édition")
	var path := Saves.slot_path(SLOT)
	var before := FileAccess.get_file_as_string(path)
	boot.start_place()
	assert_push_error("Carte 2D inconnue")
	assert_null(boot.place, "pas de lieu")
	assert_not_null(boot.title, "retour au titre")
	assert_not_null(boot.title_layer.get_node_or_null("LieuIntrouvable"), "message clair")
	Saves.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	assert_eq(FileAccess.get_file_as_string(path), before, "la partie n'est pas écrasée")
	Saves.system.erase()
