extends GutTest
## Habillage « palais » (maquette 3 validée par Kevin) : chaque pièce déclarée existe, ses
## marges tiennent dans sa texture, et les écrans du combat s'habillent avec elle (long bouton à
## icône, fiche allumée de celui qui agit, médaillons, cadre d'écran complet).

var _skin_before: String = ""


func before_each() -> void:
	_skin_before = UiStyle.skin
	UiStyle.skin = UiPalace.ID


func after_each() -> void:
	UiStyle.skin = _skin_before


func test_current_skin_is_a_known_track() -> void:
	var current := String(UiSkin.data().get("actuelle", ""))
	assert_true(current == "bible" or not UiSkin.spec(current).is_empty(), current)


func test_every_piece_exists_and_its_margins_fit() -> void:
	assert_false(UiPalace.pieces().is_empty())
	for piece: String in UiPalace.pieces():
		var tex := UiPalace.texture(piece)
		assert_not_null(tex, piece)
		if tex == null:
			continue
		var b := UiPalace.box(piece)
		assert_lt(b.texture_margin_left + b.texture_margin_right, float(tex.get_width()) + 0.5, piece)
		assert_lt(b.texture_margin_top + b.texture_margin_bottom, float(tex.get_height()) + 0.5, piece)


func test_screen_frame_pieces_are_all_there() -> void:
	var frame := ScreenFrame.new()
	add_child_autofree(frame)
	assert_true(frame.complete())
	assert_eq(frame.mouse_filter, Control.MOUSE_FILTER_IGNORE, "le cadre ne prend aucun toucher")


func test_lit_states_use_the_glowing_pieces() -> void:
	assert_eq((UiPalace.card(true) as StyleBoxTexture).texture, UiPalace.texture("fiche_choisi"))
	assert_eq((UiPalace.card(false) as StyleBoxTexture).texture, UiPalace.texture("fiche"))
	assert_eq((UiPalace.medallion("choisi") as StyleBoxTexture).texture,
		UiPalace.texture("medaillon_actif"))
	assert_eq((UiPalace.medallion("ennemi") as StyleBoxTexture).texture,
		UiPalace.texture("medaillon_ennemi"))
	assert_eq((UiPalace.long_button("choisi") as StyleBoxTexture).texture,
		UiPalace.texture("bouton_choisi"))


func test_impossible_action_is_dimmed() -> void:
	var b := UiPalace.long_button("eteint") as StyleBoxTexture
	assert_lt(b.modulate_color.v, 0.8)


func test_long_button_carries_its_icon_on_the_socket() -> void:
	var b := UiStyle.button("", Vector2(560, 128))
	add_child_autofree(b)
	var icon := UiStyle.long_button(b, "frapper") as CommandIcon
	assert_not_null(icon)
	assert_eq(icon.kind, "frapper")
	assert_lt(icon.position.x + icon.size.x, 128.0, "l'icône reste sur le socle rond")
	assert_eq((b.get_theme_stylebox("pressed") as StyleBoxTexture).texture,
		UiPalace.texture("bouton_choisi"))


func test_small_button_never_shrinks_under_its_carved_ends() -> void:
	var b: Button = autofree(UiStyle.button("‹"))
	var pill := UiPalace.box("pastille")
	assert_gt(b.custom_minimum_size.x, pill.texture_margin_left + pill.texture_margin_right)


func test_commands_distinguish_the_primary_from_the_secondary_grid() -> void:
	var panel := ActionPanel.new()
	add_child_autofree(panel)
	var commands: Array[Dictionary] = [
		{"id": "frapper", "label": "Frapper", "hint": "Lance", "enabled": true},
		{"id": "objets", "label": "Objets", "hint": "", "enabled": false}]
	panel.show_commands(commands)
	assert_eq(panel._grid.columns, 2)
	var first := panel.command_buttons()[0] as Button
	assert_true(first.find_children("*", "", true, false).any(
		func(n: Node) -> bool: return n is CommandIcon))
	assert_true((panel.command_buttons()[1] as Button).disabled)
