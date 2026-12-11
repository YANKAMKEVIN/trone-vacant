class_name ActionPanel
extends VBoxContainer
## Actions, en colonne fine sur le bord droit (lot A1, combat vu de près) : quatre grandes
## actions de 128 px de haut, 48 dp (FRAPPER, TECHNIQUES ou VOIES, POSTURE, OBJETS), chacune
## avec son rappel en IVOIRE_DOUX, et
## DÉFENDRE à part, au-dessus, pour ne pas être touché par erreur. Une action à liste ouvre sa
## liste à la même place ; une ligne impossible reste visible, grisée, avec sa raison.

signal command_pressed(id: String)
signal entry_pressed(entry: Dictionary)
signal defend_pressed

var _defend: Button
## DÉFENDRE existe pour le joueur (faux tant que l'histoire ne l'a pas appris).
var defend_allowed: bool = true
var _grid: GridContainer
var _list_panel: PanelContainer
var _list: VBoxContainer


func _ready() -> void:
	alignment = BoxContainer.ALIGNMENT_END
	add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	var top := HBoxContainer.new()
	top.alignment = BoxContainer.ALIGNMENT_END
	add_child(top)
	_defend = _round_button(I18n.t("DÉFENDRE"))
	UiStyle.tint_command(_defend, "defendre")
	_defend.pressed.connect(func() -> void: _tap(); defend_pressed.emit())
	top.add_child(_defend)
	_grid = GridContainer.new()
	_grid.columns = int(UiSkin.spec(UiStyle.skin).get("commandes_colonnes", 2))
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
	_defend.visible = defend_allowed
	for child in _grid.get_children():
		child.queue_free()
	for cmd in commands:
		var b := _command_button(String(cmd["label"]), String(cmd["hint"]), String(cmd["id"]))
		b.disabled = not bool(cmd["enabled"])
		var id := String(cmd["id"])
		b.pressed.connect(func() -> void: _tap(); command_pressed.emit(id))
		_grid.add_child(b)
	if UiStyle.palace():
		_stagger(_grid)
	else:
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


func _command_button(label: String, hint: String, id: String = "") -> Button:
	if UiStyle.palace():
		return _palace_button(label, hint, id)
	var b := UiStyle.button("", Vector2(UiTokens.size("combat_action_largeur"),
		UiTokens.size("combat_action_hauteur")))
	var tinted := UiStyle.tint_command(b, id)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	b.add_child(row)
	if tinted:
		row.add_child(CommandIcon.make(id, UiTokens.size("combat_action_hauteur") * 0.42,
			UiSkin.command_color(UiStyle.skin, id) if UiStyle.glass() else UiTokens.color("IVOIRE")))
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(col)
	var main := UiStyle.label(label.to_upper(), "bouton")
	main.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if tinted else HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(main)
	var sub := UiStyle.label(hint, "legende")
	sub.horizontal_alignment = main.horizontal_alignment
	if tinted:
		sub.add_theme_color_override("font_color", Color(UiTokens.color("IVOIRE"), 0.85))
	col.add_child(sub)
	b.set_meta("label", label)
	return b


## Long bouton à médaillon du palais : icône gravée sur le socle, action et rappel dans le verre.
func _palace_button(label: String, hint: String, id: String) -> Button:
	var spec := UiSkin.spec(UiStyle.skin)
	var raw := spec.get("combat_bouton_taille", spec.get("bouton_taille", [560, 128])) as Array
	var b := UiStyle.button("", Vector2(float(raw[0]), float(raw[1])))
	UiStyle.long_button(b, id)
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 0)
	col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var inner := UiPalace.box("bouton")
	col.offset_left = inner.content_margin_left
	col.offset_right = -inner.content_margin_right
	b.add_child(col)
	var main := UiStyle.label(label.to_upper(), "bouton")
	main.add_theme_color_override("font_color", UiTokens.color("OR"))
	col.add_child(main)
	var sub := UiStyle.label(hint, "legende")
	col.add_child(sub)
	b.set_meta("label", label)
	return b


func _entry_button(entry: Dictionary) -> Button:
	var b := UiStyle.button("", Vector2(UiTokens.size("combat_liste_largeur") - 32,
		UiTokens.size("cible_min")))
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.disabled = not bool(entry["enabled"])
	var element := String(entry.get("element", ""))
	var tinted := UiSkin.command_color(UiStyle.skin, "techniques").a > 0.0
	if tinted and entry["kind"] == "technique":
		var shade := 0.0 if UiStyle.glass() else 0.45
		UiStyle.tint_button(b, UiTokens.element_color(element).darkened(shade) if not element.is_empty()
			else UiSkin.command_color(UiStyle.skin, "defendre"))
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = UiTokens.size("marge_interne")
	row.offset_right = -UiTokens.size("marge_interne")
	row.add_theme_constant_override("separation", int(UiTokens.size("espacement")))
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
	if tinted and not element.is_empty():
		row.add_child(_pill(element))
	if int(entry.get("cost", 0)) > 0:
		var cost := UiStyle.label("%d" % int(entry["cost"]), "bouton")
		cost.add_theme_color_override("font_color", UiTokens.color("ENERGIE"))
		cost.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(cost)
	b.pressed.connect(func() -> void: _tap(); entry_pressed.emit(entry))
	b.set_meta("entry", entry)
	return b


## Pastille d'élément (piste plate) : nom de l'élément sur sa couleur, texte sombre.
func _pill(element: String) -> Control:
	var pill := PanelContainer.new()
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var box := StyleBoxFlat.new()
	box.bg_color = UiTokens.element_color(element)
	box.set_corner_radius_all(18)
	box.content_margin_left = 14
	box.content_margin_right = 14
	box.content_margin_top = 2
	box.content_margin_bottom = 2
	pill.add_theme_stylebox_override("panel", box)
	var l := UiStyle.label(element.capitalize().to_upper(), "legende")
	l.add_theme_color_override("font_color", UiSkin.color(UiStyle.skin, "texte_choisi",
		Color("1c1c1c")))
	pill.add_child(l)
	return pill


func _round_button(text: String) -> Button:
	var side := UiTokens.size("combat_defendre")
	if UiStyle.palace():
		return UiStyle.button(text, Vector2(side * 2.4, UiTokens.size("cible_min")))
	var b := UiStyle.button(text, Vector2(side * 1.6, side))
	b.add_theme_font_size_override("font_size", UiTokens.font_size("legende") + 4)
	for state in ["normal", "hover", "disabled"]:
		b.add_theme_stylebox_override(state, UiStyle.medallion(side))
	b.add_theme_stylebox_override("pressed", UiStyle.medallion(side, "choisi"))
	return b


func _slide_in(node: Control) -> void:
	node.modulate.a = 0.0
	var t := create_tween().set_parallel()
	t.tween_property(node, "modulate:a", 1.0, UiTokens.duration("panneau_min"))


## Les grandes actions entrent l'une après l'autre, glissées de 40 px depuis la droite.
func _stagger(box: Control) -> void:
	box.modulate.a = 1.0
	var step := UiTokens.duration("micro_min") * 0.35
	var i := 0
	for child: Control in box.get_children():
		if child.is_queued_for_deletion():
			continue
		child.modulate.a = 0.0
		var t := child.create_tween().set_parallel()
		t.tween_property(child, "modulate:a", 1.0, UiTokens.duration("panneau_min")).set_delay(step * i)
		t.tween_method(_shift.bind(child), 40.0, 0.0, UiTokens.duration("panneau_min")) \
			.set_delay(step * i).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		i += 1


## Décalage horizontal d'un bouton de la colonne (une seule colonne : sa place est x = 0).
func _shift(x: float, child: Control) -> void:
	if is_instance_valid(child):
		child.position.x = x


func _tap() -> void:
	UiStyle.vibrate("toucher")
