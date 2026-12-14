class_name BestiaryScreen
extends Control
## Écran du Bestiaire (menu du royaume) : onglets Bêtes, Hommes d'armes, Redoutables, Faune ;
## à gauche, la grille des portraits (une silhouette gravée tant que la bête n'a pas été vue) ;
## à droite, la page de l'entrée choisie ([BestiaryPage]) avec son modèle 3D qui tourne. Rien ne
## s'y modifie : il lit ce que la partie sait ([BestiaryLog]). Logique : [BestiaryModel].

const COLUMNS: int = 4

var log: BestiaryLog
var catalog: BattleCatalog
var tab: String = "betes"
var chosen: String = ""
## Onglets, tuiles (id → [BestiaryTile]) et page, pour les tests, le bot et les captures.
var tabs: HBoxContainer
var tiles: Dictionary = {}
var page: BestiaryPage
var count_label: Label
var _grid: GridContainer
var _scroll: ScrollContainer


static func create(game_state: GameState) -> BestiaryScreen:
	var s := BestiaryScreen.new()
	s.name = "Bestiaire"
	s.log = game_state.bestiary
	return s


func _ready() -> void:
	# Parcourable à la manette ([PadNavigator]).
	PadNavigator.screen_root(self)
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	catalog = BattleCatalog.shared()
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
	var head := HBoxContainer.new()
	var title := UiStyle.label(KingdomMenuModel.entry_name("bestiaire").to_upper(), "titre", "titre_ecran")
	title.add_theme_font_override("font", UiStyle.spaced_title_font(6))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	count_label = UiStyle.label("", "legende")
	count_label.name = "Compte"
	count_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	count_label.add_theme_color_override("font_color", UiTokens.color("LAITON"))
	head.add_child(count_label)
	column.add_child(head)
	tabs = SettingsWidgets.segments(BestiaryModel.tabs(), tab, show_tab)
	tabs.name = "Onglets"
	# Quatre onglets dans la colonne de la grille : ils se partagent sa largeur, en petites lettres.
	for b: Button in tabs.get_children():
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", int(UiTokens.font_size("legende")))
	column.add_child(tabs)
	_scroll = ScrollContainer.new()
	_scroll.name = "Defilement"
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	column.add_child(_scroll)
	_grid = GridContainer.new()
	_grid.name = "Grille"
	_grid.columns = COLUMNS
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var gap := int(UiTokens.size("espacement") * 0.75)
	_grid.add_theme_constant_override("h_separation", gap)
	_grid.add_theme_constant_override("v_separation", gap)
	_scroll.add_child(_grid)
	page = BestiaryPage.new()
	page.name = "Page"
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.size_flags_stretch_ratio = 1.55
	body.add_child(page)
	show_tab(tab)


## Affiche l'onglet [param id] et choisit sa première entrée vue (sinon la première).
func show_tab(id: String) -> void:
	tab = id
	SettingsWidgets.select(tabs, id)
	var rows := BestiaryModel.rows(id, log, catalog)
	if not rows.any(func(r: Dictionary) -> bool: return r.id == chosen):
		var seen: Array = rows.filter(func(r: Dictionary) -> bool: return r.palier != "inconnu")
		chosen = str((seen[0] if not seen.is_empty() else rows[0]).id) if not rows.is_empty() else ""
	count_label.text = BestiaryModel.count_text(id, log)
	_fill(rows)
	_show_page()


func choose(id: String) -> void:
	if id == chosen:
		return
	Settings.vibrate("toucher")
	chosen = id
	for key: String in tiles:
		(tiles[key] as BestiaryTile).set_selected(key == id)
	_show_page()


func _show_page() -> void:
	page.show_entry(BestiaryModel.page(chosen, log, catalog))


func _fill(rows: Array[Dictionary]) -> void:
	for child in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	tiles.clear()
	for row in rows:
		var tile := BestiaryTile.create(row)
		tile.set_selected(row.id == chosen)
		tile.pressed.connect(choose)
		_grid.add_child(tile)
		tiles[row.id] = tile
	_scroll.scroll_vertical = 0
