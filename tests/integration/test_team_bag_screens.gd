extends GutTest
## Écrans Équipe et Sac dans l'arbre : toucher puis toucher, objet utilisé et jeté, partie
## sauvegardée à chaque changement (emplacement en mémoire).

const MemoryFs := preload("res://tests/helpers/memory_file_system.gd")

var fs: MemoryFs


func before_each() -> void:
	fs = MemoryFs.new()
	Saves.open("test_ecrans", fs)
	Saves.state.party = PartyState.from_dict({"actifs": ["kame", "alma"],
		"membres": {"kame": {"pv": 100}}, "sac": {"baume": 2, "tonique": 1}})
	Settings.values.switches["mouvements_reduits"] = true


func after_each() -> void:
	Settings.values.switches["mouvements_reduits"] = false
	Saves.open("partie")


func _saved_party() -> PartyState:
	return GameState.from_dict(SaveSystem.new(Saves.slot_path("test_ecrans"), fs).read()).party


func test_menu_opens_team_and_bag() -> void:
	var menu := KingdomMenu.create(KingdomMenuModel.build(Saves.state, "", _save_info()))
	add_child_autofree(menu)
	menu.open_entry("equipe")
	await wait_until(func() -> bool: return not menu.busy, 3.0)
	assert_true(menu.screen is TeamScreen)
	menu.go_back()
	await wait_until(func() -> bool: return menu.screen == null and not menu.busy, 3.0)
	menu.open_entry("sac")
	await wait_until(func() -> bool: return not menu.busy, 3.0)
	assert_true(menu.screen is BagScreen)


func _save_info() -> Dictionary:
	return {"last_saved_unix": 0, "now_unix": 0, "write_status": OK, "can_write": true}


func test_team_swap_is_saved() -> void:
	var screen := TeamScreen.create(Saves.state.party)
	add_child_autofree(screen)
	assert_eq(screen.cards.size(), 2 + 2 + 1, "deux compagnons, deux places libres, une place en réserve")
	screen.cards["alma"].pressed.emit(screen.cards["alma"])
	assert_true((screen.cards["alma"] as MemberCard).chosen)
	screen.cards["kame"].pressed.emit(screen.cards["kame"])
	assert_eq(Saves.state.party.active, ["alma", "kame"] as Array[String])
	assert_eq(_saved_party().active, ["alma", "kame"] as Array[String])


func test_team_refuses_leader_in_reserve() -> void:
	var screen := TeamScreen.create(Saves.state.party)
	add_child_autofree(screen)
	screen.cards["kame"].pressed.emit(screen.cards["kame"])
	var reserve_slot: MemberCard = screen.cards["Libre_reserve_0"]
	reserve_slot.pressed.emit(reserve_slot)
	assert_eq(screen.hint.text, "Kamé reste toujours en combat.")
	assert_true(Saves.state.party.active.has("kame"))


func test_bag_use_on_member() -> void:
	var screen := BagScreen.create(Saves.state)
	add_child_autofree(screen)
	assert_eq(screen.chosen, "baume")
	screen.detail.use_button.pressed.emit()
	assert_true(screen.detail.targets.visible)
	var kame: MemberCard = screen.detail.targets.get_child(0)
	kame.pressed.emit(kame)
	assert_eq(TeamModel.pv(Saves.state.party, "kame"), 160)
	assert_eq(Saves.state.party.count("baume"), 1)
	assert_eq(_saved_party().count("baume"), 1)
	assert_string_contains(screen.detail.message.text, "60")


func test_bag_discard_needs_two_touches() -> void:
	var screen := BagScreen.create(Saves.state)
	add_child_autofree(screen)
	screen.show_tab("combat")
	assert_eq(screen.chosen, "tonique")
	assert_null(screen.detail.use_button, "le tonique ne s'utilise qu'en combat")
	screen.detail.discard_button.pressed.emit()
	assert_eq(Saves.state.party.count("tonique"), 1, "premier toucher : rien n'est jeté")
	screen.detail.discard_button.pressed.emit()
	assert_eq(Saves.state.party.count("tonique"), 0)
	assert_eq(screen.rows.size(), 0)


func test_story_tab_has_no_actions() -> void:
	Saves.state.flags["objet.demi_cle_aube"] = true
	var screen := BagScreen.create(Saves.state)
	add_child_autofree(screen)
	screen.show_tab("histoire")
	assert_eq(screen.chosen, "demi_cle_aube")
	assert_null(screen.detail.discard_button)
	assert_null(screen.detail.use_button)


func test_a_touch_counts_once() -> void:
	# Bug trouvé par le bot : l'appui et le relâché d'un doigt choisissaient puis lâchaient.
	var screen := TeamScreen.create(Saves.state.party)
	add_child_autofree(screen)
	var card: MemberCard = screen.cards["alma"]
	for pressed in [true, false]:
		var touch := InputEventScreenTouch.new()
		touch.pressed = pressed
		card._gui_input(touch)
	assert_eq(screen.picker.chosen, "alma")
