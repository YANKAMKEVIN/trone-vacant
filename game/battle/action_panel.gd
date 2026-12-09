class_name ActionPanel
extends VBoxContainer
## Actions, en bas à droite (bible UI/UX) : quatre grandes actions d'au moins 128 px de haut
## (FRAPPER, TECHNIQUES ou VOIES, POSTURE, OBJETS), chacune avec son rappel en IVOIRE_DOUX, et
## DÉFENDRE à part, au-dessus, pour ne pas être touché par erreur. Une action à liste ouvre sa
## liste à la même place ; une ligne impossible reste visible, grisée, avec sa raison.

signal command_pressed(id: String)
signal entry_pressed(entry: Dictionary)
signal defend_pressed

var _defend: Button
var _grid: GridContainer
var _list_panel: PanelContainer
var _list: VBoxContainer


func _ready() -> void:
	alignment = BoxContainer.ALIGNMENT_END
	add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	var top := HBoxContainer.new()
	top.alignment = BoxContainer.ALIGNMENT_END
	add_child(top)
	_defend = _round_button("DÉFENDRE")
	_defend.pressed.connect(func() -> void: _tap(); defend_pressed.emit())
	top.add_child(_defend)
	_grid = GridContainer.new()
	_grid.columns = 2
	_grid.add_theme_constant_override("h_separation", int(UiTokens.size("espacement")))
	_grid.add_theme_constant_override("v_separation", int(UiTokens.size("espacement")))
	add_child(_grid)
	_list_panel = PanelContainer.new()
	_list_panel.add_theme_stylebox_override("panel", UiStyle.panel("NUIT_FORTE"))
	_list_panel.custom_minimum_size.x = UiTokens.size("combat_liste_largeur")
	_list_panel.visible = false
	add_child(_list_panel)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 8)
	_list_panel.add_child(_list)


## Montre les grandes actions [param commands] (BattleMenu.commands).
func show_commands(commands: Array[Dictionary]) -> void:
	_list_panel.visible = false
	_grid.visible = true
	_defend.visible = true
	for child in _grid.get_children():
		child.queue_free()
	for cmd in commands:
		var b := _command_button(String(cmd["label"]), String(cmd["hint"]))
		b.disabled = not bool(cmd["enabled"])
		var id := String(cmd["id"])
		b.pressed.connect(func() -> void: _tap(); command_pressed.emit(id))
		_grid.add_child(b)
	_slide_in(_grid)


## Ouvre la liste [param entries] (BattleMenu.entries) à la place des grandes actions.
func show_list(entries: Array[Dictionary]) -> void:
	_grid.visible = false
	_defend.visible = false
	_list_panel.visible = true
	for child in _list.get_children():
		child.queue_free()
	for entry in entries:
		_list.add_child(_entry_button(entry))
	_slide_in(_list_panel)


## Pendant le choix d'une cible, les actions se retirent.
func hide_all() -> void:
	_grid.visible = false
	_defend.visible = false
	_list_panel.visible = false


func command_buttons() -> Array[Node]:
	return _grid.get_children()


func list_buttons() -> Array[Node]:
	return _list.get_children()


func _command_button(label: String, hint: String) -> Button:
	var b := UiStyle.button("", Vector2(UiTokens.size("combat_action_largeur"),
		UiTokens.size("combat_action_hauteur")))
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	b.add_child(col)
	var main := UiStyle.label(label.to_upper(), "bouton")
	main.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(main)
	var sub := UiStyle.label(hint, "legende")
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(sub)
	b.set_meta("label", label)
	return b


func _entry_button(entry: Dictionary) -> Button:
	var b := UiStyle.button("", Vector2(UiTokens.size("combat_liste_largeur") - 32,
		UiTokens.size("cible_min")))
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.disabled = not bool(entry["enabled"])
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = UiTokens.size("marge_interne")
	row.offset_right = -UiTokens.size("marge_interne")
	b.add_child(row)
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(col)
	var name := UiStyle.label(String(entry["label"]), "bouton")
	if bool(entry.get("liee", false)):
		name.add_theme_color_override("font_color", UiTokens.color("OR"))
	col.add_child(name)
	var why := String(entry.get("reason", ""))
	var detail := UiStyle.label(why if not why.is_empty() else String(entry["detail"]), "legende")
	detail.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	detail.custom_minimum_size.x = 10
	col.add_child(detail)
	if int(entry.get("cost", 0)) > 0:
		var cost := UiStyle.label("%d" % int(entry["cost"]), "bouton")
		cost.add_theme_color_override("font_color", UiTokens.color("ENERGIE"))
		cost.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(cost)
	b.pressed.connect(func() -> void: _tap(); entry_pressed.emit(entry))
	b.set_meta("entry", entry)
	return b


func _round_button(text: String) -> Button:
	var side := UiTokens.size("combat_defendre")
	var b := UiStyle.button(text, Vector2(side * 1.6, side))
	b.add_theme_font_size_override("font_size", UiTokens.font_size("legende") + 4)
	for state in ["normal", "hover", "pressed", "disabled"]:
		var style: StyleBoxFlat = b.get_theme_stylebox(state).duplicate()
		style.set_corner_radius_all(int(side / 2.0))
		style.corner_detail = 16
		b.add_theme_stylebox_override(state, style)
	return b


func _slide_in(node: Control) -> void:
	node.modulate.a = 0.0
	var t := create_tween().set_parallel()
	t.tween_property(node, "modulate:a", 1.0, UiTokens.duration("panneau_min"))


func _tap() -> void:
	UiStyle.vibrate("toucher")
