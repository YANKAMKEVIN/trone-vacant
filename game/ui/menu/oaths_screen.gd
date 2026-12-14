class_name OathsScreen
extends Control
## Écran des Serments (dossier 05, bible UI/UX) : les provinces à gauche, la page à droite : son
## cran sur la jauge des cinq crans, ceux de ses camps, le serment, et « Ce qui a compté ». Rien
## ne s'y modifie : il lit les drapeaux de la partie ([OathsModel]).

var flags: Dictionary
var chosen: String = ""
## Lignes de la liste (id → bouton), jauge des crans (id → Label) et phrases, pour les tests.
var rows: Dictionary = {}
var gauge: Dictionary = {}
var mattered: Array[Label] = []
var _list: VBoxContainer
var _page: VBoxContainer


static func create(game_state: GameState) -> OathsScreen:
	var s := OathsScreen.new()
	s.name = "Serments"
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
	var title := UiStyle.label(KingdomMenuModel.entry_name("serments").to_upper(), "titre", "titre_ecran")
	title.add_theme_font_override("font", UiStyle.spaced_title_font(6))
	column.add_child(title)
	_list = VBoxContainer.new()
	_list.name = "Liste"
	_list.add_theme_constant_override("separation", int(UiTokens.size("espacement") * 0.5))
	column.add_child(_list)
	var scroll := ScrollContainer.new()
	scroll.name = "Page"
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_stretch_ratio = 1.5
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	body.add_child(scroll)
	_page = VBoxContainer.new()
	_page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_page.add_theme_constant_override("separation", int(UiTokens.size("espacement") * 0.8))
	scroll.add_child(_page)
	var found := OathsModel.rows(flags)
	chosen = str(found[0].id) if not found.is_empty() else ""
	_refresh()


func choose(id: String) -> void:
	Settings.vibrate("toucher")
	chosen = id
	_refresh()


func _refresh() -> void:
	_fill_list(OathsModel.rows(flags))
	_show_page(OathsModel.page(flags, chosen))


func _fill_list(found: Array[Dictionary]) -> void:
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	rows.clear()
	for line in found:
		var id: String = line.id
		var on := id == chosen
		var b := UiStyle.button("%s · %s" % [line.nom, line.droite], Vector2(0, UiTokens.size("cible_min") * 0.75))
		b.name = "Ligne_" + id
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.clip_text = true
		for st in ["normal", "hover", "focus"]:
			b.add_theme_stylebox_override(st, UiStyle.selected() if on else UiStyle.panel())
		b.add_theme_color_override("font_color", UiTokens.color("TURQUOISE") if on else UiTokens.color("IVOIRE"))
		b.pressed.connect(choose.bind(id))
		_list.add_child(b)
		rows[id] = b


func _show_page(page: Dictionary) -> void:
	for child in _page.get_children():
		_page.remove_child(child)
		child.queue_free()
	gauge.clear()
	mattered.clear()
	if page.is_empty():
		_line(OathsModel.text("aucune"), "texte", "IVOIRE_DOUX").name = "Vide"
		return
	_line(str(page.chef).to_upper(), "legende", "LAITON")
	var title := _line(str(page.nom), "titre", "IVOIRE", "titre_ecran")
	title.name = "Titre"
	_page.add_child(_gauge(page.crans))
	_line(str(page.cran.get("monde", "")), "legende", "IVOIRE_DOUX")
	_page.add_child(_rule())
	_line(OathsModel.text("camps").to_upper(), "legende", "LAITON")
	for camp: Dictionary in page.camps:
		_line(I18n.t("%s : %s") % [camp.nom, camp.cran], "texte", "IVOIRE")
	_line(str(page.serment), "texte", "OR").name = "Serment"
	_page.add_child(_rule())
	_line(OathsModel.text("titre_compte").to_upper(), "legende", "LAITON")
	if page.compte.is_empty():
		_line(OathsModel.text("rien_compte"), "texte", "IVOIRE_DOUX")
	for phrase: String in page.compte:
		mattered.append(_line("• " + phrase, "texte", "IVOIRE"))


## Les cinq crans côte à côte ; celui de la province brille.
func _gauge(tiers: Array) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = "Crans"
	row.add_theme_constant_override("separation", int(UiTokens.size("espacement") * 0.4))
	for t: Dictionary in tiers:
		var cell := PanelContainer.new()
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.add_theme_stylebox_override("panel", UiStyle.selected() if t.actif else UiStyle.panel())
		var l := UiStyle.label(str(t.nom), "legende")
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_color_override("font_color", UiTokens.color("TURQUOISE" if t.actif else "IVOIRE_DOUX"))
		cell.add_child(l)
		row.add_child(cell)
		gauge[str(t.id)] = l
	return row


func _line(text: String, kind: String, color: String, size_token: String = "") -> Label:
	var l := UiStyle.label(text, kind, size_token)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.add_theme_color_override("font_color", UiTokens.color(color))
	_page.add_child(l)
	return l


func _rule() -> Control:
	if UiStyle.palace():
		return PalaceDraw.rail_strip()
	var rule := ColorRect.new()
	rule.color = UiTokens.color("OR")
	rule.custom_minimum_size = Vector2(0, 2)
	return rule
