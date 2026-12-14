extends GutTest
## Écran des Chroniques dans l'arbre : fermé pendant le prologue, ouvert après ; onglets, lignes
## et pages écrites (récit, secret du roi, visage).

const MemoryFs := preload("res://tests/helpers/memory_file_system.gd")


func before_each() -> void:
	Saves.open("test_chroniques", MemoryFs.new())
	Settings.values.switches["mouvements_reduits"] = true


func after_each() -> void:
	Settings.values.switches["mouvements_reduits"] = false
	Saves.open("partie")


func _flags() -> Dictionary:
	return {"prologue.fini": true, "recit.prologue_01": true, "recit.prologue_01_lit": true,
		"recit.prologue_02": true, "recit.ch1_01_porte": true, "recit.ch1_02_foyer": true,
		"secret.roi_01": true, StoryRunner.OBJECTIVE_FLAG: "Balayer le Cercle des Rois"}


func _menu() -> KingdomMenu:
	var info := {"last_saved_unix": 0, "now_unix": 0, "write_status": OK, "can_write": true}
	var menu := KingdomMenu.create(KingdomMenuModel.build(Saves.state, "", info))
	add_child_autofree(menu)
	return menu


func test_closed_during_the_prologue() -> void:
	var menu := _menu()
	menu.open_entry("chroniques")
	await wait_until(func() -> bool: return not menu.busy, 2.0)
	assert_null(menu.screen)


func test_menu_opens_the_chronicles_after_the_prologue() -> void:
	Saves.state.flags = _flags()
	var menu := _menu()
	await wait_frames(2)
	menu.open_entry("chroniques")
	await wait_until(func() -> bool: return not menu.busy, 3.0)
	assert_true(menu.screen is ChroniclesScreen)


func test_tabs_rows_and_pages() -> void:
	Saves.state.flags = _flags()
	var screen := ChroniclesScreen.create(Saves.state)
	add_child_autofree(screen)
	assert_eq(screen.rows.keys(), ["chapitre1", "prologue"], "le chapitre en cours d'abord")
	assert_eq(screen.page.paragraphs.size(), 3, "porte, foyer, et le secret du Cercle")
	assert_not_null(screen.page.find_child("Objectif", true, false))
	(screen.rows["prologue"] as Button).pressed.emit()
	assert_eq(screen.page.paragraphs.size(), 3)
	assert_null(screen.page.find_child("Objectif", true, false), "un chapitre achevé n'a plus d'objectif")
	screen.show_tab("secrets")
	assert_eq(screen.rows.keys(), ["roi_01"])
	assert_string_contains(screen.page.paragraphs[0].text, "Ndoumbé")
	screen.show_tab("visages")
	assert_eq(screen.rows.keys().slice(0, 2), ["alma", "nale"])
	assert_eq(screen.chosen, "alma")
	(screen.rows["nale"] as Button).pressed.emit()
	assert_eq(screen.chosen, "nale")
	assert_eq(screen.page.paragraphs.size(), 1)


func test_nothing_written_yet() -> void:
	Saves.state.flags = {"prologue.fini": true}
	var screen := ChroniclesScreen.create(Saves.state)
	add_child_autofree(screen)
	screen.show_tab("secrets")
	assert_true(screen.rows.is_empty())
	assert_not_null(screen.page.find_child("Vide", true, false))


func test_lexicon_tab_lists_words_and_shows_a_page() -> void:
	Saves.state.flags = _flags()
	var screen := ChroniclesScreen.create(Saves.state)
	add_child_autofree(screen)
	screen.show_tab("lexique")
	assert_eq(screen.rows.keys(), ["aube", "cercle_rois", "ecole_monts", "ekondo", "foyer", "griot",
		"monts_voiles", "secret_roi"], "ordre alphabétique sans l'article")
	assert_eq(screen.chosen, "aube")
	assert_eq(screen.page.paragraphs.size(), 1)
	(screen.rows["monts_voiles"] as Button).pressed.emit()
	assert_eq(screen.chosen, "monts_voiles")
	assert_eq(screen.page.paragraphs.size(), 2, "prologue fini, puis le foyer de l'École")
	var count := screen.page.find_child("Compte", true, false) as Label
	assert_not_null(count)
	assert_string_contains(count.text, "8 mots sur %d" % ChroniclesModel.lexicon_size())


func test_lexicon_empty_before_any_word() -> void:
	Saves.state.flags = {"prologue.fini": true}
	var screen := ChroniclesScreen.create(Saves.state)
	add_child_autofree(screen)
	screen.show_tab("lexique")
	assert_eq(screen.rows.keys(), ["monts_voiles"], "la fin du prologue nomme les Monts Voilés")
	Saves.state.flags = {}
	screen.flags = {}
	screen.show_tab("lexique")
	assert_true(screen.rows.is_empty())
	assert_not_null(screen.page.find_child("Vide", true, false))
