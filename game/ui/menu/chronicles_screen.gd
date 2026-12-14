class_name ChroniclesScreen
extends Control
## Écran des Chroniques (bible UI/UX) : onglets Le récit, Secrets du roi, Visages, Lexique ; liste à
## gauche, page à droite ([ChroniclesPage]), écrite comme un récit. Rien ne s'y modifie : il lit
## les drapeaux de la partie. Logique : [ChroniclesModel].

var flags: Dictionary
var tab: String = "recit"
var chosen: String = ""
## Onglets (segments), lignes de la liste (id → bouton) et page, pour les tests et le bot.
var tabs: HBoxContainer
var rows: Dictionary = {}
var page: ChroniclesPage
var _list: VBoxContainer


static func create(game_state: GameState) -> ChroniclesScreen:
	var s := ChroniclesScreen.new()
	s.name = "Chroniques"
	s.flags = game_state.flags
	return s


func _ready() -> void:
	# Parcourable à la manette ([PadNavigator]).
	PadNavigator.screen_root(self)
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	var view := get_viewport_rect().size
	size = view
	var frame := StonePanel.new()
	frame.name = "Cadre"
	var place := StonePanel.screen_rect(view)
	frame.position = place.position
	frame.size = place.size
	add_child(frame)
	var pad := UiTokens.size("marge_interne")
	var body := HBoxContainer.new()
	body.set_anchors_preset(Control.PRESET_FULL_RECT)
	body.offset_left = pad * 2.0
	body.offset_right = -pad * 2.0
	body.offset_top = pad
	body.offset_bottom = -pad
	body.add_theme_constant_override("separation", int(pad * 2.0))
	frame.add_child(body)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	body.add_child(column)
	var title := UiStyle.label(KingdomMenuModel.entry_name("chroniques").to_upper(), "titre", "titre_ecran")
	title.add_theme_font_override("font", UiStyle.spaced_title_font(6))
	column.add_child(title)
	tabs = SettingsWidgets.segments(ChroniclesModel.tabs(), tab, show_tab)
	tabs.name = "Onglets"
	column.add_child(tabs)
	var scroll := ScrollContainer.new()
	scroll.name = "Defilement"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	column.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", int(UiTokens.size("espacement") * 0.5))
	scroll.add_child(_list)
	page = ChroniclesPage.new()
	page.name = "Page"
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.size_flags_stretch_ratio = 1.5
	body.add_child(page)
	show_tab(tab)


## Lignes de l'onglet [param id] : {id, nom, droite}.
func lines(id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	match id:
		"recit":
			for c in ChroniclesModel.chapter_rows(flags):
				out.append({"id": c.id, "nom": "%s · %s" % [c.nom, c.titre],
					"droite": ChroniclesModel.text("en_cours" if c.etat == "en_cours" else "acheve")})
		"secrets":
			for s in ChroniclesModel.found_secrets(flags):
				out.append({"id": s.id, "nom": s.titre, "droite": ""})
		"visages":
			for f in ChroniclesModel.faces(flags):
				out.append({"id": f.id, "nom": f.nom, "droite": ""})
		"lexique":
			for w in ChroniclesModel.lexicon(flags):
				out.append({"id": w.id, "nom": w.mot, "droite": w.categorie})
	return out


## Affiche l'onglet [param id] et choisit sa première ligne.
func show_tab(id: String) -> void:
	tab = id
	SettingsWidgets.select(tabs, id)
	var found := lines(id)
	if not found.any(func(l: Dictionary) -> bool: return l.id == chosen):
		chosen = str(found[0].id) if not found.is_empty() else ""
	_fill_list(found)
	_show_page()


func choose(id: String) -> void:
	Settings.vibrate("toucher")
	chosen = id
	_fill_list(lines(tab))
	_show_page()


func _show_page() -> void:
	match tab:
		"recit":
			page.show_chapter(ChroniclesModel.chapter_page(flags, chosen))
		"secrets":
			var all := ChroniclesModel.found_secrets(flags)
			var pick: Array = all.filter(func(s: Dictionary) -> bool: return s.id == chosen)
			page.show_secret(pick[0] if not pick.is_empty() else {}, all.size())
		"visages":
			var pick: Array = ChroniclesModel.faces(flags).filter(func(f: Dictionary) -> bool:
				return f.id == chosen)
			page.show_face(pick[0] if not pick.is_empty() else {})
		"lexique":
			var all := ChroniclesModel.lexicon(flags)
			var pick: Array = all.filter(func(w: Dictionary) -> bool: return w.id == chosen)
			page.show_word(pick[0] if not pick.is_empty() else {}, all.size())


func _fill_list(found: Array[Dictionary]) -> void:
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	rows.clear()
	for line in found:
		var id: String = line.id
		var b := UiStyle.button(str(line.nom), Vector2(0, UiTokens.size("cible_min") * 0.75))
		b.name = "Ligne_" + id
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.clip_text = true
		var on := id == chosen
		for st in ["normal", "hover", "focus"]:
			b.add_theme_stylebox_override(st, UiStyle.selected() if on else UiStyle.panel())
		b.add_theme_color_override("font_color", UiTokens.color("TURQUOISE") if on else UiTokens.color("IVOIRE"))
		var right := str(line.droite)
		if not right.is_empty():
			var tag := UiStyle.label(right, "legende")
			tag.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
			tag.offset_left = -220
			tag.offset_right = -UiTokens.size("espacement") * 3.0
			tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			tag.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tag.add_theme_color_override("font_color", UiTokens.color("LAITON"))
			b.add_child(tag)
		b.pressed.connect(choose.bind(id))
		_list.add_child(b)
		rows[id] = b
