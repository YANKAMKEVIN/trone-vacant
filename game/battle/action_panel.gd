class_name ActionPanel
extends VBoxContainer
## Frapper en pleine largeur ; commandes secondaires sur deux colonnes, cibles ≥ 128 px.
## Détails au survol et au focus, garde commune des listes, et
## Défendre occupe la quatrième case secondaire, distincte de Frapper. Une action à liste ouvre sa
## liste à la même place ; une ligne impossible reste visible, grisée, avec sa raison.

signal command_pressed(id: String)
signal entry_pressed(entry: Dictionary)
signal defend_pressed

var airy: bool = false
var _defend: Button
## DÉFENDRE existe pour le joueur (faux tant que l'histoire ne l'a pas appris).
var defend_allowed: bool = true
var _context: Label
var _context_owner: Control
var _primary: VBoxContainer
var _grid: GridContainer
var _list_panel: PanelContainer
var _list: VBoxContainer
var _scroll: ScrollContainer
## Hauteur que la liste peut prendre sous la barre du haut (px) ; au-delà, elle défile.
var list_room: float = INF:
	set(value):
		list_room = value
		_cap_list()


func _ready() -> void:
	alignment = BoxContainer.ALIGNMENT_END
	add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	_primary = VBoxContainer.new()
	add_child(_primary)
	_grid = GridContainer.new()
	_grid.columns = 2
	_grid.add_theme_constant_override("h_separation", int(UiTokens.size("espacement")))
	_grid.add_theme_constant_override("v_separation", int(UiTokens.size("espacement")))
	add_child(_grid)
	_defend = _command_button(I18n.t("DÉFENDRE"), "", "defendre")
	_defend.pressed.connect(func() -> void: _tap(); defend_pressed.emit())
	_grid.add_child(_defend)
	_context = UiStyle.label(" ", "legende")
	if airy:
		CombatUi.airy_readable(_context)
	else:
		CombatUi.readable(_context)
	_context.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_context.custom_minimum_size.x = 1
	_context.modulate.a = 0.0
	add_child(_context)
	_list_panel = PanelContainer.new()
	_list_panel.add_theme_stylebox_override("panel", CombatUi.list_surface() if airy else UiStyle.panel("NUIT_FORTE"))
	_list_panel.custom_minimum_size.x = UiTokens.size("combat_liste_largeur")
	_list_panel.visible = false
	add_child(_list_panel)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	_list_panel.add_child(_scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 8)
	_list.minimum_size_changed.connect(_cap_list)
	_scroll.add_child(_list)


## Montre les grandes actions [param commands] (BattleMenu.commands).
func show_commands(commands: Array[Dictionary]) -> void:
	_list_panel.visible = false
	_grid.visible = true
	_primary.visible = true
	_context.visible = true
	_context.modulate.a = 0.0
	_context_owner = null
	_defend.visible = defend_allowed
	for child in command_buttons():
		child.get_parent().remove_child(child)
		child.queue_free()
	for cmd in commands:
		var b := _command_button(String(cmd["label"]), String(cmd["hint"]), String(cmd["id"]),
			String(cmd.get("weapon", "")))
		if b is CombatCommandButton and not b.primary:
			b.highlight_changed.connect(func(active: bool) -> void:
				if active:
					_context_owner = b
					_context.text = String(cmd["hint"])
					_context.modulate.a = 1.0
				elif _context_owner == b:
					_context.modulate.a = 0.0)
		b.disabled = not bool(cmd["enabled"])
		CombatUi.dim_if_disabled(b)
		var id := String(cmd["id"])
		b.pressed.connect(func() -> void: _tap(); command_pressed.emit(id))
		# Manette : la première grande action est tenue d'emblée ([PadNavigator]).
		b.set_meta("pad_premier", cmd == commands[0])
		(_primary if id == "frapper" else _grid).add_child(b)
	_grid.move_child(_defend, _grid.get_child_count() - 1)
	_slide_in(self)


## Ouvre la liste [param entries] (BattleMenu.entries) à la place des grandes actions.
func show_list(entries: Array[Dictionary]) -> void:
	_grid.visible = false
	_primary.visible = false
	_context.visible = false
	_defend.visible = false
	_list_panel.visible = true
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	_scroll.scroll_vertical = 0
	for entry in entries:
		_list.add_child(_entry_button(entry))
	_slide_in(_list_panel)


## Pendant le choix d'une cible, les actions se retirent.
func hide_all() -> void:
	_grid.visible = false
	_primary.visible = false
	_context.visible = false
	_defend.visible = false
	_list_panel.visible = false


func command_buttons() -> Array[Node]:
	var out: Array[Node] = []
	for child in _primary.get_children() + _grid.get_children():
		if child != _defend:
			out.append(child)
	return out


func set_defend_label(label: String) -> void:
	(_defend as CombatCommandButton).set_label(label)


func list_buttons() -> Array[Node]:
	return _list.get_children()


func _command_button(label: String, hint: String, id: String = "",
		weapon: String = "") -> Button:
	return CombatCommandButton.make(label, hint, id, weapon, airy)


func _entry_button(entry: Dictionary) -> Button:
	var b := UiStyle.button("", Vector2(UiTokens.size("combat_liste_largeur") - 32,
		UiTokens.size("cible_min") + 24.0))  # titre et deux lignes dans le cadre peint
	if airy:
		CombatUi.list_button(b)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.disabled = not bool(entry["enabled"])
	CombatUi.dim_if_disabled(b)
	var element := String(entry.get("element", ""))
	var tinted := UiSkin.command_color(UiStyle.skin, "techniques").a > 0.0
	if tinted and entry["kind"] == "technique" and not airy:
		var shade := 0.0 if UiStyle.glass() else 0.45
		UiStyle.tint_button(b, UiTokens.element_color(element).darkened(shade) if not element.is_empty()
			else UiSkin.command_color(UiStyle.skin, "defendre"))
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = UiTokens.size("marge_interne")
	row.offset_right = -UiTokens.size("marge_interne")
	if airy:
		row.offset_top = UiTokens.size("combat_liste_marge_verticale")
		row.offset_bottom = -UiTokens.size("combat_liste_marge_verticale")
	row.add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	b.add_child(row)
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(col)
	if airy:
		col.add_theme_constant_override("separation", int(UiTokens.size("combat_liste_lignes_ecart")))
	var name := UiStyle.label(String(entry["label"]), "bouton")
	if airy:
		name.name = "Intitule"
		CombatUi.airy_readable(name)
		name.add_theme_font_size_override("font_size", UiTokens.font_size("combat_liste_nom"))
	if bool(entry.get("liee", false)):
		name.add_theme_color_override("font_color", UiTokens.color("OR"))
	col.add_child(name)
	var why := String(entry.get("reason", ""))
	var detail := UiStyle.label(why if not why.is_empty() else String(entry["detail"]), "legende")
	# Sur deux lignes avant de couper : la description se lit en entier.
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.max_lines_visible = 2
	detail.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	detail.custom_minimum_size.x = 10
	if airy:
		detail.name = "Description"
		CombatUi.airy_readable(detail)
	col.add_child(detail)
	if tinted and not element.is_empty():
		row.add_child(_pill(element))
	if int(entry.get("cost", 0)) > 0:
		var cost := UiStyle.label("%d" % int(entry["cost"]), "bouton")
		cost.add_theme_color_override("font_color", UiTokens.color("ENERGIE"))
		cost.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		if airy:
			cost.name = "Cout"
			cost.custom_minimum_size.x = UiTokens.size("combat_liste_cout_largeur")
			cost.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			cost.add_theme_font_override("font", UiStyle.font(UiStyle.TEXT_FONT))
			cost.add_theme_font_size_override("font_size", UiTokens.font_size("combat_liste_cout"))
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


func _cap_list() -> void:
	if _scroll == null:
		return
	var frame := _list_panel.get_theme_stylebox("panel").get_minimum_size().y
	_scroll.custom_minimum_size.y = minf(_list.get_combined_minimum_size().y,
		maxf(list_room - frame, UiTokens.size("cible_min")))


func _slide_in(node: Control) -> void:
	if node.has_meta("entree_commandes"):
		var old: Tween = node.get_meta("entree_commandes")
		if old != null and old.is_valid():
			old.kill()
	if Settings.values.switch("mouvements_reduits"):
		node.modulate.a = 1.0
		return
	node.modulate.a = 0.0
	var t := create_tween()
	node.set_meta("entree_commandes", t)
	t.tween_property(node, "modulate:a", 1.0, UiTokens.duration("micro_max"))


func _tap() -> void:
	UiStyle.vibrate("toucher")


## Pose le panneau en bas de l'écran : [param anchor] 1 = à droite ; une autre valeur
## centre le panneau sur cet ancrage. À [param margin] du bord.
func dock(anchor: float, margin: float) -> void:
	set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	anchor_left = anchor
	anchor_right = anchor
	var centered := anchor < 1.0
	grow_horizontal = Control.GROW_DIRECTION_BOTH if centered else Control.GROW_DIRECTION_BEGIN
	grow_vertical = Control.GROW_DIRECTION_BEGIN
	offset_right = 0.0 if centered else -margin
	offset_left = 0.0 if centered else -margin
	offset_bottom = -margin
	offset_top = -margin
