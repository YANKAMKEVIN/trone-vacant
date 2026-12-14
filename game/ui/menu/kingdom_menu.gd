class_name KingdomMenu
extends Control
## Menu du royaume, direction « Sceau solaire » (bible UI/UX v0, validée le 9 décembre).
## Le monde se fige (pause de l'arbre) et se floute en 250 ms ; à gauche, la plaque de Kamé ;
## à droite, sept médaillons sur des rayons solaires gravés ; en bas, le bandeau d'or (objectif
## et sauvegarde). Toucher un médaillon ouvert l'allume, il tourne en grandissant jusqu'au
## centre pendant que le reste s'écarte, puis s'ouvre sur son écran ([MenuTransition]).
## Fermer : ‹ en haut à gauche, retour Android, ou de nouveau le bouton du menu.

signal closed
## Le joueur demande l'écran titre (depuis les Réglages) : la partie a été sauvegardée.
signal title_requested
## Un médaillon ouvert s'ouvre sur son écran (id de l'entrée).
signal entry_opened(id: String)
## Le médaillon Photo : le menu se ferme sur le mode photo (le monde reste figé).
signal photo_requested

const VEIL: Shader = preload("res://game/ui/menu/blur_veil.gdshader")

var model: KingdomMenuModel
## Écran ouvert par un médaillon (null sur l'accueil).
var screen: Control
var plaque: KamePlaque
var banner: ObjectiveBanner
var back: RoundButton
var medallions: Dictionary = {}
var busy: bool = false
## Vrai une fois l'apparition finie (bot, captures).
var shown: bool = false

var _veil: ColorRect
var _rays: SunRays
var _grid: GridContainer
var _transition: MenuTransition


static func create(menu_model: KingdomMenuModel) -> KingdomMenu:
	var m := KingdomMenu.new()
	m.name = "MenuRoyaume"
	m.model = menu_model
	return m


func _ready() -> void:
	# Parcourable à la manette ([PadNavigator]).
	PadNavigator.screen_root(self)
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	_veil = ColorRect.new()
	_veil.name = "Voile"
	var veil_material := ShaderMaterial.new()
	veil_material.shader = VEIL
	veil_material.set_shader_parameter("blur_lod", UiTokens.size("flou_menu"))
	veil_material.set_shader_parameter("tint", UiTokens.color("VOILE_MENU"))
	_veil.material = veil_material
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_veil)
	_rays = SunRays.new()
	add_child(_rays)
	plaque = KamePlaque.create(model.hero)
	add_child(plaque)
	_grid = GridContainer.new()
	_grid.name = "Medaillons"
	# Deux rangées : huit médaillons en 3D (4 + 4), sept en 2D sans la photo (4 + 3) [D].
	_grid.columns = ceili(model.entries.size() / 2.0)
	_grid.add_theme_constant_override("v_separation", int(UiTokens.size("marge_interne")))
	add_child(_grid)
	for entry in model.entries:
		var m := Medallion.create(entry)
		m.pressed.connect(open_entry)
		medallions[m.id] = m
		_grid.add_child(m)
	banner = ObjectiveBanner.create()
	add_child(banner)
	banner.show_model(model)
	back = RoundButton.create("retour")
	back.name = "Retour"
	back.pressed.connect(go_back)
	add_child(back)
	if UiStyle.palace():
		_rays.visible = false
		var frame := ScreenFrame.new()
		frame.name = "CadreEcran"
		frame.z_index = 10
		add_child(frame)
	_transition = MenuTransition.new(self)
	get_viewport().size_changed.connect(_layout)
	_layout()
	_appear()


## Place tout pour la taille d'écran en cours (le S24 est plus large que la référence).
func _layout() -> void:
	var view := get_viewport_rect().size
	position = Vector2.ZERO
	size = view
	_veil.size = view
	var margin := UiTokens.size("marge_ecran")
	var band := UiTokens.size("bandeau_hauteur")
	# Palais : le bouton retour se tient sous la rosace du coin du grand cadre.
	back.position = Vector2(margin * 0.5, margin * 0.5) if not UiStyle.palace() else Vector2(margin * 1.1, margin * 2.4)
	banner.position = Vector2(margin, view.y - margin * 0.6 - band)
	banner.size = Vector2(view.x - margin * 2.0, band)
	var plaque_left := back.position.x + back.size.x + UiTokens.size("espacement")
	plaque.position = Vector2(plaque_left, margin * 0.75)
	plaque.size = Vector2(UiTokens.size("plaque_largeur"), banner.position.y - margin * 0.75 - margin * 0.6)
	var area := Rect2(plaque.position.x + plaque.size.x + margin, margin * 0.5,
		0.0, banner.position.y - margin)
	area.size.x = view.x - margin - area.position.x
	_grid.reset_size()
	var grid_size := _grid.get_combined_minimum_size()
	var gap := clampf((area.size.x - grid_size.x) / 2.0, 0.0, margin * 1.5)
	_grid.add_theme_constant_override("h_separation", int(gap))
	grid_size = _grid.get_combined_minimum_size()
	_grid.position = area.position + (area.size - grid_size) / 2.0
	_grid.size = grid_size
	_rays.center = _grid.position + grid_size / 2.0 - Vector2(0, 30)
	_rays.radius = maxf(grid_size.x, grid_size.y) * 0.62
	_rays.size = view


func _appear() -> void:
	var t := create_tween().set_parallel()
	(_veil.material as ShaderMaterial).set_shader_parameter("amount", 0.0)
	t.tween_method(func(a: float) -> void: (_veil.material as ShaderMaterial).set_shader_parameter("amount", a),
		0.0, 1.0, UiTokens.duration("menu_fige"))
	for node: CanvasItem in [plaque, _grid, banner, back, _rays]:
		node.modulate.a = 0.0
		t.tween_property(node, "modulate:a", 1.0, UiTokens.duration("panneau_max")).set_delay(0.08)
	var slide := 40.0
	plaque.position.x -= slide
	t.tween_property(plaque, "position:x", plaque.position.x + slide, UiTokens.duration("panneau_max")) \
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	await t.finished
	shown = true


## Ouvre l'entrée [param id] : refus doux si elle est fermée ou pas encore construite.
func open_entry(id: String) -> void:
	if busy or screen != null or not medallions.has(id):
		return
	var m: Medallion = medallions[id]
	var entry := model.entry(id)
	var screen_id := str(entry.get("ecran", ""))
	if not m.open or screen_id.is_empty():
		_transition.refuse(m)
		return
	if screen_id == "photo":
		Settings.vibrate("toucher")
		entry_opened.emit(id)
		photo_requested.emit()
		close()
		return
	busy = true
	Settings.vibrate("toucher")
	screen = _make_screen(screen_id)
	entry_opened.emit(id)
	await _transition.open(m, screen)
	busy = false


## ‹ : ferme l'écran ouvert, sinon le menu.
func go_back() -> void:
	if busy:
		return
	if screen != null:
		busy = true
		await _transition.close(screen)
		screen = null
		busy = false
	else:
		close()


func close() -> void:
	if busy or not is_inside_tree():
		return
	busy = true
	var t := create_tween().set_parallel()
	t.tween_method(func(a: float) -> void: (_veil.material as ShaderMaterial).set_shader_parameter("amount", a),
		1.0, 0.0, UiTokens.duration("menu_fige"))
	for node: CanvasItem in [plaque, _grid, banner, back, _rays]:
		t.tween_property(node, "modulate:a", 0.0, UiTokens.duration("panneau_min"))
	await t.finished
	closed.emit()
	queue_free()


func _make_screen(screen_id: String) -> Control:
	match screen_id:
		"reglages":
			var s := SettingsScreen.create()
			s.title_requested.connect(func() -> void: title_requested.emit())
			s.back_requested.connect(go_back)
			return s
		"equipe":
			return TeamScreen.create(Saves.state.party, Saves.state.flags)
		"sac":
			return BagScreen.create(Saves.state)
		"chroniques":
			return ChroniclesScreen.create(Saves.state)
		"bestiaire":
			return BestiaryScreen.create(Saves.state)
		"serments":
			return OathsScreen.create(Saves.state)
		"carte":
			var map := JourneyScreen.create(Saves.state, false)
			map.back_requested.connect(go_back)
			return map
	return null


## Ce qui s'efface quand un médaillon vole au centre (tout sauf lui et le voile).
func home_nodes() -> Array[CanvasItem]:
	return [plaque, banner, _rays]


func grid() -> GridContainer:
	return _grid


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		go_back()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu"):
		get_viewport().set_input_as_handled()
		go_back()
