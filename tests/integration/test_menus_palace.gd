extends GutTest
## Menus habillés en palais (maquette 3 validée) : les pièces peintes sont bien posées.


func before_all() -> void:
	assert_true(UiStyle.palace(), "la piste en cours est le palais")


func test_screen_panel_is_the_painted_plate() -> void:
	var panel := StonePanel.new()
	panel.size = Vector2(600, 400)
	add_child_autofree(panel)
	var plate := panel.get_node_or_null("Plaque") as Panel
	assert_not_null(plate, "plaque peinte au lieu du marbre")
	assert_true(plate.get_theme_stylebox("panel") is StyleBoxTexture)


func test_screen_rect_stays_inside_the_frame() -> void:
	var r := StonePanel.screen_rect(Vector2(2340, 1080))
	assert_true(r.position.y >= 64.0 and r.end.y <= 1080.0 - 64.0, "en dedans du grand cadre gravé")
	assert_true(r.position.x > UiTokens.size("menu_bouton"), "à droite du bouton retour")


func test_title_buttons_are_long_painted_buttons() -> void:
	var card := TitleCard.create("Continuer", "Palais d'Ekondo · 0 h 18", "jouer")
	add_child_autofree(card)
	assert_true(card.get_theme_stylebox("normal") is StyleBoxTexture)
	assert_eq(card.custom_minimum_size.y, 128.0, "cible ≥ 128 px")


func test_menu_has_the_screen_frame() -> void:
	var model := KingdomMenuModel.build(GameState.new(), "",
		{"last_saved_unix": 0, "now_unix": 0, "write_status": OK, "can_write": true})
	var menu := KingdomMenu.create(model)
	add_child_autofree(menu)
	var frame := menu.get_node_or_null("CadreEcran") as ScreenFrame
	assert_not_null(frame)
	assert_true(frame.complete(), "toutes les pièces du cadre sont là")
	assert_eq(frame.mouse_filter, Control.MOUSE_FILTER_IGNORE, "le cadre ne prend aucun toucher")


func test_slider_knob_is_the_bronze_socket() -> void:
	var knob := PalaceDraw.knob()
	assert_not_null(knob)
	assert_eq(knob.get_width(), 60)
