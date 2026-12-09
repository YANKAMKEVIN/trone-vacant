class_name BagScreen
extends Control
## Écran Sac (bible UI/UX) : onglets Soins, Combat, Histoire, Trésors ; liste à gauche, fiche à
## droite ([BagDetail]). Les soins s'utilisent ici sur un compagnon ; un objet se jette en deux
## touchers ; les objets de l'histoire ne se jettent pas. Logique : [BagModel].


var state: GameState
var tab: String = "soins"
var chosen: String = ""
## Onglets (segments) et lignes de la liste (id → bouton), pour les tests et le bot.
var tabs: HBoxContainer
var rows: Dictionary = {}
var detail: BagDetail
var cauris_label: Label
var _list: VBoxContainer


static func create(game_state: GameState) -> BagScreen:
	var s := BagScreen.new()
	s.name = "Sac"
	s.state = game_state
	return s


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	var view := get_viewport_rect().size
	size = view
	var margin := UiTokens.size("marge_ecran")
	var left := margin * 1.5 + UiTokens.size("menu_bouton")
	var frame := StonePanel.new()
	frame.name = "Cadre"
	frame.position = Vector2(left, margin * 0.5)
	frame.size = Vector2(view.x - left - margin, view.y - margin)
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
	column.add_child(_header())
	var tab_names: Array = []
	for t: Dictionary in BagModel.tabs():
		tab_names.append({"id": t.id, "nom": t.nom})
	tabs = SettingsWidgets.segments(tab_names, tab, show_tab)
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
	detail = BagDetail.new()
	detail.name = "Fiche"
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail.size_flags_stretch_ratio = 1.1
	detail.changed.connect(_on_changed)
	body.add_child(detail)
	show_tab(tab)


func _header() -> Control:
	var head := HBoxContainer.new()
	var title := UiStyle.label(KingdomMenuModel.entry_name("sac").to_upper(), "titre", "titre_ecran")
	title.add_theme_font_override("font", UiStyle.spaced_title_font(6))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	cauris_label = UiStyle.label("", "texte")
	cauris_label.name = "Cauris"
	cauris_label.add_theme_color_override("font_color", UiTokens.color("OR"))
	head.add_child(cauris_label)
	return head


## Affiche l'onglet [param id] et choisit sa première ligne.
func show_tab(id: String) -> void:
	tab = id
	SettingsWidgets.select(tabs, id)
	var lines := BagModel.rows(state.party, state.flags, tab)
	if not lines.any(func(l: Dictionary) -> bool: return l.id == chosen):
		chosen = str(lines[0].id) if not lines.is_empty() else ""
	_fill_list(lines)
	detail.show_item(state, chosen)


func choose(id: String) -> void:
	Settings.vibrate("toucher")
	chosen = id
	_fill_list(BagModel.rows(state.party, state.flags, tab))
	detail.show_item(state, chosen)


func _fill_list(lines: Array[Dictionary]) -> void:
	cauris_label.text = "%s Cauris" % _thousands(state.party.cauris)
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	rows.clear()
	if lines.is_empty():
		var empty := UiStyle.label(BagModel.text("vide"), "texte")
		empty.add_theme_color_override("font_color", UiTokens.color("IVOIRE_DOUX"))
		_list.add_child(empty)
		return
	for line in lines:
		var id: String = line.id
		var b := UiStyle.button(str(line.nom), Vector2(0, UiTokens.size("cible_min") * 0.75))
		b.name = "Objet_" + id
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var on := id == chosen
		for st in ["normal", "hover", "focus"]:
			b.add_theme_stylebox_override(st, UiStyle.selected() if on else UiStyle.panel())
		b.add_theme_color_override("font_color", UiTokens.color("TURQUOISE") if on else UiTokens.color("IVOIRE"))
		var count := UiStyle.label("×%d" % int(line.quantite), "bouton")
		count.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
		count.offset_left = -120
		count.offset_right = -UiTokens.size("espacement")
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		count.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		count.mouse_filter = Control.MOUSE_FILTER_IGNORE
		count.visible = line.sorte != BagModel.STORY
		b.add_child(count)
		b.pressed.connect(choose.bind(id))
		_list.add_child(b)
		rows[id] = b


## Après un objet utilisé ou jeté : la liste se met à jour, la partie est sauvegardée.
func _on_changed() -> void:
	Saves.save_now()
	show_tab(tab)


static func _thousands(n: int) -> String:
	var digits := str(n)
	var out := ""
	for i in digits.length():
		if i > 0 and (digits.length() - i) % 3 == 0:
			out += " "
		out += digits[i]
	return out
