extends GutTest
## Écran de la Maîtrise dans l'arbre : ouvert depuis la fiche Équipe une fois la Maîtrise
## ouverte, un toucher lit un cran, un second le prend, la partie est sauvegardée ; RÉPARTIR
## au foyer rend les points.

const MemoryFs := preload("res://tests/helpers/memory_file_system.gd")

var fs: MemoryFs


func before_each() -> void:
	fs = MemoryFs.new()
	Saves.open("test_maitrise", fs)
	Saves.state.party = PartyState.from_dict({"actifs": ["kame"], "membres": {"kame": {"xp": 1080}}})
	Saves.state.flags = {"deblocage.maitrise": true, "deblocage.lance": true}
	Settings.values.switches["mouvements_reduits"] = true


func after_each() -> void:
	Settings.values.switches["mouvements_reduits"] = false
	Saves.open("partie")


func _saved_party() -> PartyState:
	return GameState.from_dict(SaveSystem.new(Saves.slot_path("test_maitrise"), fs).read()).party


func _button(root: Node, name_: String) -> Button:
	return root.find_child(name_, true, false) as Button


func test_no_mastery_button_before_the_story_opens_it() -> void:
	var screen := TeamScreen.create(Saves.state.party, {})
	add_child_autofree(screen)
	assert_null(_button(screen, "BoutonMaitrise"))


func test_take_a_cran_in_two_touches() -> void:
	var team := TeamScreen.create(Saves.state.party, Saves.state.flags)
	add_child_autofree(team)
	_button(team, "BoutonMaitrise").pressed.emit()
	var screen := team.mastery_screen
	assert_not_null(screen)
	assert_eq(screen.cran_buttons.size(), 5, "seule la lance est ouverte")
	screen.cran_buttons["lance_1"].pressed.emit()
	assert_eq(Saves.state.party.mastery("kame"), [] as Array[String], "le premier toucher lit")
	assert_string_contains(screen.message.text, "Touchez encore")
	screen.cran_buttons["lance_1"].pressed.emit()
	assert_eq(Saves.state.party.mastery("kame"), ["lance_1"] as Array[String])
	assert_eq(_saved_party().mastery("kame"), ["lance_1"] as Array[String], "sauvegardé")
	screen.cran_buttons["lance_3"].pressed.emit()
	screen.cran_buttons["lance_3"].pressed.emit()
	assert_eq(Saves.state.party.mastery("kame"), ["lance_1"] as Array[String], "dans l'ordre")
	screen.back_button.pressed.emit()
	await wait_process_frames(2)
	assert_null(team.mastery_screen)
	assert_string_contains(_button(team, "BoutonMaitrise").text, "2 POINTS LIBRES")
