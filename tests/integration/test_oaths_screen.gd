extends GutTest
## Écran des Serments dans l'arbre (dossier 05) : fermé avant la première province, ouvert
## ensuite ; la province, son cran sur la jauge, ses camps, le serment ou le refus, et « Ce qui
## a compté » dans l'ordre. Jamais un chiffre.

const MemoryFs := preload("res://tests/helpers/memory_file_system.gd")


func before_each() -> void:
	Saves.open("test_serments", MemoryFs.new())
	Settings.values.switches["mouvements_reduits"] = true


func after_each() -> void:
	Settings.values.switches["mouvements_reduits"] = false
	Saves.open("partie")


func _menu() -> KingdomMenu:
	var info := {"last_saved_unix": 0, "now_unix": 0, "write_status": OK, "can_write": true}
	var menu := KingdomMenu.create(KingdomMenuModel.build(Saves.state, "", info))
	add_child_autofree(menu)
	return menu


func _played(acts: Array[String]) -> Dictionary:
	var flags := {"prologue.fini": true, "serments.ouverts": true, "province.hautes_savanes": true}
	var p := ProvinceAllegiance.load_province("hautes_savanes")
	for a in acts:
		p.apply_act(flags, a)
	return flags


func test_menu_opens_the_oaths_once_the_province_is_met() -> void:
	var menu := _menu()
	menu.open_entry("serments")
	await wait_until(func() -> bool: return not menu.busy, 2.0)
	assert_null(menu.screen, "fermé avant la première province")
	Saves.state.flags = _played([])
	menu = _menu()
	await wait_frames(2)
	menu.open_entry("serments")
	await wait_until(func() -> bool: return not menu.busy, 3.0)
	assert_true(menu.screen is OathsScreen)


func test_a_neutral_province_waits_for_the_oath() -> void:
	Saves.state.flags = _played([])
	var screen := OathsScreen.create(Saves.state)
	add_child_autofree(screen)
	assert_eq(screen.rows.keys(), ["hautes_savanes"])
	assert_eq(screen.gauge.keys(), ["hostile", "mefiant", "neutre", "favorable", "jure"])
	assert_eq((screen.gauge["neutre"] as Label).get_theme_color("font_color"), UiTokens.color("TURQUOISE"))
	assert_string_contains((screen.find_child("Serment", true, false) as Label).text, "attend")
	assert_eq(screen.mattered.size(), 0)


func test_sworn_province_shows_what_mattered_in_order() -> void:
	var flags := _played(["puits_muet", "justice", "massamba_vaincu"] as Array[String])
	ProvinceAllegiance.load_province("hautes_savanes").swear(flags)
	Saves.state.flags = flags
	var screen := OathsScreen.create(Saves.state)
	add_child_autofree(screen)
	assert_eq((screen.gauge["jure"] as Label).get_theme_color("font_color"), UiTokens.color("TURQUOISE"))
	assert_string_contains((screen.rows["hautes_savanes"] as Button).text.to_upper(), "JURÉE")
	assert_eq(screen.mattered.size(), 3)
	assert_string_contains(screen.mattered[0].text, "puits muet")
	assert_string_contains(screen.mattered[1].text, "livré les déserteurs")
	assert_string_contains((screen.find_child("Serment", true, false) as Label).text, "prêté serment")


func test_refusal_is_quoted_and_no_number_is_shown() -> void:
	var flags := _played(["pardon", "massamba_vaincu"] as Array[String])
	ProvinceAllegiance.load_province("hautes_savanes").swear(flags)
	Saves.state.flags = flags
	var screen := OathsScreen.create(Saves.state)
	add_child_autofree(screen)
	assert_string_contains((screen.find_child("Serment", true, false) as Label).text, "Pas encore un peuple")
	var digits := RegEx.create_from_string("[0-9]")
	for label: Label in screen.find_children("*", "Label", true, false):
		assert_null(digits.search(label.text), "aucun chiffre : %s" % label.text)
