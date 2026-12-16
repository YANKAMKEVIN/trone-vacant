class_name CombatUi
extends RefCounted
## Une surface sobre en combat ; les menus conservent leur habillage de palais.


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


static func command(label: String, hint: String, id: String) -> Button:
	var button := UiStyle.button("", Vector2(UiTokens.size("combat_action_largeur"),
		UiTokens.size("cible_min")))
	for state in ["normal", "hover", "disabled"]:
		button.add_theme_stylebox_override(state, panel())
	button.add_theme_stylebox_override("pressed", panel(true))
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = UiTokens.size("marge_interne")
	row.offset_right = -UiTokens.size("marge_interne")
	row.add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	button.add_child(row)
	row.add_child(CommandIcon.make(id, UiTokens.size("cible_min") * 0.4, UiTokens.color("IVOIRE")))
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(column)
	var main := UiStyle.label(label.to_upper(), "bouton")
	column.add_child(main)
	var sub := UiStyle.label(hint, "legende")
	readable(sub)
	column.add_child(sub)
	button.set_meta("label", label)
	return button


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
