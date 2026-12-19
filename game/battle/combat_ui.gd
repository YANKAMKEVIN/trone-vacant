class_name CombatUi
extends RefCounted
## Une surface sobre en combat ; les menus conservent leur habillage de palais.

static var _text_scrim: GradientTexture2D
static var _defense_scrim: ImageTexture


static func panel(selected: bool = false) -> StyleBoxFlat:
	var box := UiStyle.flat_panel("NUIT_FORTE", "TURQUOISE" if selected else "LAITON")
	box.bg_color = UiTokens.color("COMBAT_FOND")
	return box


## Une action impossible se voit : bouton à demi éteint (même panneau que l'actif sinon).
static func dim_if_disabled(b: Button) -> void:
	b.modulate = Color(1, 1, 1, 0.45) if b.disabled else Color.WHITE


static func readable(label: Label) -> void:
	label.add_theme_font_override("font", UiStyle.font(UiStyle.TEXT_FONT))
	label.add_theme_color_override("font_color", UiTokens.color("IVOIRE"))
	label.add_theme_color_override("font_outline_color", UiTokens.color("NUIT_FORTE"))
	label.add_theme_constant_override("outline_size", int(UiTokens.size("combat_texte_contour")))


static func command(label: String, hint: String, id: String, weapon: String = "") -> Button:
	return CombatCommandButton.make(label, hint, id, weapon)


## Grand texte posé sur la peinture (bandeau du centre) : contour épais et ombre, lisible sur un
## ciel clair comme de nuit.
static func outlined(label: Label) -> void:
	label.add_theme_color_override("font_outline_color", UiTokens.color("NUIT_FORTE"))
	label.add_theme_constant_override("outline_size", int(UiTokens.size("combat_titre_contour")))
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	label.add_theme_constant_override("shadow_offset_y", 4)


## Commande compacte sans les bouts peints du menu, pour les commandes de l'arène.
static func button(text: String) -> Button:
	var b := UiStyle.button(text)
	b.custom_minimum_size = Vector2.ONE * UiTokens.size("cible_min")
	for state in ["normal", "hover", "disabled"]:
		b.add_theme_stylebox_override(state, panel())
	for state in ["pressed", "focus"]:
		b.add_theme_stylebox_override(state, panel(true))
	return b


## Surface 3D : l’image reste visible entre les repères de laiton.
static func airy_panel(selected: bool = false) -> StyleBoxFlat:
	var box := UiStyle.flat_panel("COMBAT_AERE_ACTIF" if selected else "COMBAT_AERE_FOND",
		"TURQUOISE" if selected else "COMBAT_AERE_FILET")
	box.set_border_width_all(0)
	box.border_width_bottom = int(UiTokens.size("combat_aere_filet"))
	box.border_width_left = int(UiTokens.size("combat_commande_veine")) if selected else 0
	box.shadow_size = 0
	return box


## Quatre fiches prennent le bas : commandes et listes remontent sans réduire leurs cibles.
static func reserve_team_strip(hud: BattleHud, band: float, margin: float) -> void:
	if hud.stage is BattleStage2D:
		return
	var team_right := margin + hud._card_column.get_combined_minimum_size().x
	var menu_left := hud.size.x - margin - hud.actions.get_combined_minimum_size().x
	if team_right + UiTokens.size("espacement") > menu_left:
		hud.actions.offset_top -= band + margin
		hud.actions.offset_bottom -= band + margin


## Sur les petits fonds 3D, un trait fin protège le texte sans l’épaissir.
static func airy_readable(label: Label) -> void:
	readable(label)
	label.add_theme_constant_override("outline_size", int(UiTokens.size("combat_aere_texte_contour")))
	label.add_theme_color_override("font_shadow_color", UiTokens.color("COMBAT_AERE_OMBRE"))
	label.add_theme_constant_override("shadow_offset_y", int(UiTokens.size("combat_aere_texte_ombre")))


## Même recadrage tête/épaules sur le rail et la fiche, sans modifier l’image source.
static func portrait_material(texture: Texture2D = null) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = preload("res://game/battle/combat_portrait.gdshader")
	material.set_shader_parameter("crop_scale", UiTokens.size("combat_aere_portrait_zoom"))
	material.set_shader_parameter("center_y", UiTokens.size("combat_aere_portrait_centre_y"))
	material.set_shader_parameter("rim_color", UiTokens.color("LAITON"))
	if texture is AtlasTexture:
		var atlas := texture as AtlasTexture
		material.set_shader_parameter("atlas_origin", atlas.region.position / atlas.atlas.get_size())
		material.set_shader_parameter("atlas_extent", atlas.region.size / atlas.atlas.get_size())
		material.set_shader_parameter("crop_scale", 1.0)
		material.set_shader_parameter("center_y", 0.5)
		material.set_shader_parameter("background_color", UiTokens.color("COMBAT_PORTRAIT_ADULTE_FOND"))
	return material


## Dégradé limité au mot : le décor reste entièrement visible autour.
static func text_scrim() -> GradientTexture2D:
	if _text_scrim != null:
		return _text_scrim
	var texture := GradientTexture2D.new()
	texture.width = 128
	texture.height = 32
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(0.5, 0.0)
	texture.gradient = Gradient.new()
	texture.gradient.set_color(0, UiTokens.color("COMBAT_TEXTE_SOUTIEN"))
	texture.gradient.set_color(1, UiTokens.color("COMBAT_TEXTE_TRANSPARENT"))
	_text_scrim = texture
	return texture


## Surface de liste 3D sans cadre peint ; les marges et le défilement restent ceux du menu.
static func list_surface() -> StyleBoxFlat:
	var original := UiStyle.panel("NUIT_FORTE")
	var box := airy_panel()
	box.bg_color = UiTokens.color("COMBAT_AERE_LISTE")
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		box.set_content_margin(side, original.get_content_margin(side))
	return box


## Lignes de choix et Retour 3D : le toucher reste inchangé sous une surface fine.
static func list_button(button: Button) -> Button:
	for state in ["normal", "disabled", "hover", "pressed", "focus"]:
		var active: bool = state in ["hover", "pressed", "focus"]
		var box := airy_panel(active)
		if not active:
			box.bg_color = UiTokens.color("COMBAT_AERE_LIGNE")
		if state == "focus":
			box.draw_center = false
		button.add_theme_stylebox_override(state, box)
	return button


## Ombre chaude arrondie et progressive : la bordure ne forme plus un rectangle plein.
static func defense_scrim_image() -> Image:
	var image := Image.create(128, 32, false, Image.FORMAT_RGBA8)
	var color := UiTokens.color("COMBAT_DEFENSE_TEXTE_SOUTIEN")
	var fringe := Vector2(UiTokens.size("combat_defense_soutien_bord_x"),
		UiTokens.size("combat_defense_soutien_bord_y"))
	var power := UiTokens.size("combat_soutien_superellipse")
	for y in image.get_height():
		for x in image.get_width():
			var uv := Vector2(float(x) / (image.get_width() - 1), float(y) / (image.get_height() - 1))
			var edge_x := smoothstep(0.0, fringe.x, minf(uv.x, 1.0 - uv.x))
			var edge_y := smoothstep(0.0, fringe.y, minf(uv.y, 1.0 - uv.y))
			var from_center := ((uv - Vector2.ONE * 0.5) * 2.0).abs()
			var distance := pow(pow(from_center.x, power) + pow(from_center.y, power), 1.0 / power)
			var diffuse := 1.0 - smoothstep(UiTokens.size("combat_soutien_fondu_debut"),
				UiTokens.size("combat_soutien_fondu_fin"), distance)
			image.set_pixel(x, y, Color(color, color.a * edge_x * edge_y * diffuse))
	return image


static func defense_scrim() -> ImageTexture:
	if _defense_scrim == null:
		_defense_scrim = ImageTexture.create_from_image(defense_scrim_image())
	return _defense_scrim


## Vraies métriques de la police, plutôt que fs : protège aussi le haut et les descendantes.
static func defense_support_bounds(font: Font, fs: int, text: String, origin: Vector2) -> Rect2:
	var padding := Vector2(UiTokens.size("combat_texte_soutien_x"), UiTokens.size("combat_texte_soutien_y"))
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var ascent := font.get_ascent(fs)
	var descent := font.get_descent(fs)
	return Rect2(origin - Vector2(0, ascent) - padding,
		Vector2(width, ascent + descent) + padding * 2.0)


## Le mot principal porte l’ombre locale ; les compléments n’empilent plus de cartouches.
static func draw_word_support(canvas: CanvasItem, font: Font, fs: int, text: String,
		origin: Vector2, alpha: float = 1.0, secondary: bool = false) -> void:
	if text.is_empty():
		return
	if secondary:
		var color := UiTokens.color("COMBAT_DEFENSE_TEXTE_SOUTIEN")
		color.a *= alpha * UiTokens.size("combat_soutien_secondaire_opacite")
		canvas.draw_string_outline(font, origin + Vector2(0, UiTokens.size("combat_aere_texte_ombre")),
			text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs,
			int(UiTokens.size("combat_soutien_secondaire_contour")), color)
	else:
		canvas.draw_texture_rect(defense_scrim(), defense_support_bounds(font, fs, text, origin),
			false, Color(1, 1, 1, alpha))
