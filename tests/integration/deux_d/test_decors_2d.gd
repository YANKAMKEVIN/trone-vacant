extends GutTest
## QA 2D, décors et cohérence : le moment du récit se voit (rizières la nuit, Sentier au matin),
## pas de neige dans la Tour de Mvondo, la Pénombre et la crue sont montrées, les didascalies ne
## sont dites par personne, le nom du lieu se lit et la bannière laisse voir les personnages.

func after_each() -> void:
	Audio.stop_music()
	Audio.current_music = ""


func _state(id: String, moment: String = "", flags: Dictionary = {}) -> GameState:
	var state := GameState.new()
	state.place = id
	state.moment = moment
	state.flags.merge(flags)
	return state


func _place(id: String, moment: String = "", flags: Dictionary = {}) -> Place2D:
	var place := Place2D.create(_state(id, moment, flags))
	add_child_autofree(place)
	return place


func _tint(id: String, moment: String) -> float:
	var map := MapLayout2D.load_place(id)
	return PlaceLight2D.tint(map.data, id, "", moment, moment).get_luminance()


func test_night_terraces_are_darker_than_their_painting() -> void:
	assert_lt(_tint("rizieres_terrasses", "nuit"), 0.8, "la traque se joue de nuit, comme son combat")
	assert_gt(_tint("rizieres_terrasses", "jour"), 0.99, "de jour, la peinture reste entière")


func test_the_morning_on_the_mist_path_reads_as_morning() -> void:
	assert_gt(_tint("sentier_brumes", "matin"), 1.35, "nettement plus clair que la nuit peinte")


func test_no_snow_falls_inside_the_tower() -> void:
	assert_null(_place("tour_mvondo", "nuit").get_node_or_null("Meteo"))


func test_the_gloom_of_the_root_forest_shows() -> void:
	var state := _state("couvert", "jour", {"chapitre7.fini": true})
	assert_eq(TerrainMark2D.state_of("couvert", state), "penombre")
	var place := _place("couvert", "jour", {"chapitre7.fini": true})
	var mark := place.get_node_or_null("Terrain") as TerrainMark2D
	assert_not_null(mark)
	assert_not_null(mark.get_node_or_null("Ombre"))


func test_the_flood_shows_on_the_ford_and_under_the_fighters() -> void:
	var place := _place("gue_hippopotames", "soir")
	var water := place.get_node_or_null("Terrain/Eau") as ColorRect
	assert_not_null(water, "le gué est inondé")
	assert_lt(water.get_parent().z_index, 0, "sous les corps")
	assert_gt(water.size.y, 400.0)
	var backdrop := TextureRect.new()
	backdrop.size = Vector2(1920, 1080)
	add_child_autofree(backdrop)
	TerrainMark2D.attach_backdrop(backdrop, "gue_hippopotames", place.state)
	var sheet := backdrop.get_node("Terrain/Eau") as ColorRect
	assert_almost_eq(sheet.position.y + sheet.size.y, 1080.0, 1.0, "l'eau monte du bas du combat")


func test_every_flooded_band_is_inside_its_painting() -> void:
	for id: String in TerrainMark2D.data().crue.lieux:
		var map := MapLayout2D.load_place(id)
		for band: Array in TerrainMark2D.data().crue.lieux[id]:
			assert_between(float(band[0]), 0.0, float(band[1]), id)
			assert_lte(float(band[1]), map.size.y, id)


func test_a_dry_or_indoor_place_has_no_terrain_mark() -> void:
	assert_null(_place("ecole_monts", "jour").get_node_or_null("Terrain"))
	assert_null(_place("tour_mvondo", "nuit").get_node_or_null("Terrain"))


func test_a_stage_direction_belongs_to_nobody() -> void:
	assert_true(StageDirection.covers("(Au campement des sauniers, une pirogue accoste.)"))
	assert_false(StageDirection.covers("(Il tire son couteau.) Mon père est au fond du fleuve."))
	assert_false(StageDirection.covers("(Un temps.) Comme elle. (Il se tait.)"))
	assert_false(StageDirection.covers("Cours, petit."))
	var panel := DialoguePanel.new()
	add_child_autofree(panel)
	panel.show_line("Kamé", "(Ekwalla rame.)")
	assert_eq(panel.speaker_raw, "")
	panel.show_line("Kamé", "Cours, petit.")
	assert_eq(panel.speaker_raw, "Kamé")


func test_the_place_name_sits_on_a_veil() -> void:
	var title := PlaceTitle.new()
	add_child_autofree(title)
	title.show_place("Les Crêtes", "Les Monts Voilés")
	var veil := title.get_node("Voile") as TextureRect
	assert_gt(veil.size.x, title.name_label.get_minimum_size().x, "déborde le nom")
	assert_eq(veil.get_index(), 0, "derrière le texte")


func test_the_banner_lets_a_character_show_through() -> void:
	var banner := StoryBanner.new()
	add_child_autofree(banner)
	banner.covers_body = func(_rect: Rect2) -> bool: return true
	banner.announce_objective("Passer la soirée à l'École")
	banner._process(0.0)
	for i in 20:
		banner._process(0.05)
	assert_almost_eq(banner.current.self_modulate.a, StoryBanner.OVER_BODY_ALPHA, 0.01)
	banner.covers_body = func(_rect: Rect2) -> bool: return false
	for i in 20:
		banner._process(0.05)
	assert_almost_eq(banner.current.self_modulate.a, 1.0, 0.01)


func test_a_place_knows_where_its_characters_stand_on_screen() -> void:
	var place := _place("ecole_monts", "jour")
	await wait_frames(2)
	var at := place.hero.figure.get_global_transform_with_canvas().origin
	assert_true(place.body_under(Rect2(at - Vector2(20, 40), Vector2(40, 40))))
	assert_false(place.body_under(Rect2(at + Vector2(4000, 4000), Vector2(10, 10))))
