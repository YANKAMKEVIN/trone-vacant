extends GutTest
## Écran du Bestiaire : grille, silhouettes, page qui se débloque, modèle 3D qui tourne, ouverture
## depuis le menu du royaume ; et la faune aperçue de près qui s'y inscrit.


func _state() -> GameState:
	var s := GameState.new()
	s.flags["prologue.fini"] = true
	var won := {"ennemis": [{"id": "loup_gris", "vaincu": true}], "bestiaire": {"loup_gris": ["feu"]}}
	for i in 3:
		s.bestiary.record_battle(won)
	s.bestiary.record_battle({"ennemis": [{"id": "hyene", "vaincu": false}]})
	return s


func _screen(s: GameState) -> BestiaryScreen:
	var screen := BestiaryScreen.create(s)
	add_child_autofree(screen)
	return screen


func test_grid_shows_every_beast_and_hides_the_unknown() -> void:
	var screen := _screen(_state())
	assert_eq(screen.tab, "betes")
	assert_eq(screen.tiles.size(), BestiaryModel.rows("betes", screen.log, screen.catalog).size())
	assert_not_null((screen.tiles["loup_gris"] as BestiaryTile).picture, "vu : son portrait")
	assert_null((screen.tiles["varan"] as BestiaryTile).picture, "jamais vu : la silhouette gravée")
	for tile: BestiaryTile in screen.tiles.values():
		assert_true(tile.custom_minimum_size.x >= UiTokens.size("cible_min"), "cible tactile")


func test_studied_beast_shows_everything_and_turns() -> void:
	var screen := _screen(_state())
	assert_eq(screen.chosen, "loup_gris", "la première entrée vue est choisie")
	var page := screen.page
	assert_eq(page.shown.palier, "etudie")
	assert_eq((page.find_child("Nom", true, false) as Label).text, "Loup gris")
	assert_not_null(page.lore_label)
	assert_not_null(page.find_child("Faiblesses", true, false))
	assert_not_null(page.find_child("Caracteristiques", true, false))
	assert_true(page.visual is BestiaryTurntable)
	var spin := page.visual as BestiaryTurntable
	await wait_frames(2)
	assert_not_null(spin.body, "le modèle du loup est posé")
	assert_gt(spin.bounds().size.y, 0.1)
	var before := spin.pivot.rotation.y
	await wait_seconds(0.3)
	assert_ne(spin.pivot.rotation.y, before, "il tourne")


func test_unknown_and_seen_entries_say_what_is_missing() -> void:
	var screen := _screen(_state())
	screen.choose("varan")
	assert_eq(screen.page.shown.palier, "inconnu")
	assert_eq((screen.page.find_child("Nom", true, false) as Label).text, BestiaryModel.text("inconnu"))
	assert_null(screen.page.lore_label)
	assert_false(screen.page.visual is BestiaryTurntable, "aucun modèle tant qu'il n'est pas vu")
	screen.choose("hyene")
	assert_eq(screen.page.shown.palier, "vu")
	assert_null(screen.page.lore_label, "le lore attend une victoire")
	assert_eq(screen.page.lock_label.text, BestiaryModel.text("verrou_histoire"))


func test_tabs_switch_and_count() -> void:
	var screen := _screen(_state())
	screen.show_tab("faune")
	assert_eq(screen.tab, "faune")
	assert_eq(screen.count_label.text, BestiaryModel.count_text("faune", screen.log))
	assert_true(screen.tiles.keys().all(func(id: String) -> bool: return id.begins_with("faune_")))
	screen.show_tab("hommes")
	assert_true(screen.tiles.has("soldat_lance"))


func test_menu_opens_the_bestiary() -> void:
	Settings.values.switches["mouvements_reduits"] = true
	var saved := Saves.state
	Saves.state = _state()
	var model := KingdomMenuModel.build(Saves.state, "",
		{"last_saved_unix": 0, "now_unix": 0, "write_status": OK, "can_write": true})
	var menu := KingdomMenu.create(model)
	add_child_autofree(menu)
	menu.open_entry("bestiaire")
	await wait_until(func() -> bool: return not menu.busy, 3.0)
	assert_true(menu.screen is BestiaryScreen)
	menu.go_back()
	await wait_until(func() -> bool: return not menu.busy, 3.0)
	assert_null(menu.screen)
	Saves.state = saved


func test_fauna_close_to_kame_is_sighted() -> void:
	var near := Node3D.new()
	var far := Node3D.new()
	add_child_autofree(near)
	add_child_autofree(far)
	near.global_position = Vector3(10, 30, 0)
	far.global_position = Vector3(60, 0, 0)
	var found := FaunaLayer.sighted({near: "aigle", far: "belier"}, Vector3.ZERO, FaunaLayer.SIGHT)
	assert_eq(found, ["aigle"] as Array[String], "un oiseau au-dessus compte, une bête au loin non")
