class_name PhotoPanel
extends PanelContainer
## Plaque des réglages du mode photo, à droite (langue de la bible : panneau NUIT et laiton,
## choix allumés en TURQUOISE avec leur mot, cibles ≥ 128 px) : zoom, inclinaison, flou (niveau
## haut seulement), filtre, compagnons, et l'action principale « Prendre la photo ».

signal changed
signal shoot_requested

const WIDTH: float = 700.0

var rules: PhotoRules
var blur_open: bool = false
var zoom_slider: HSlider
var tilt_slider: HSlider
var blur_slider: HSlider
var filter_rows: Array[HBoxContainer] = []
var companions_box: HBoxContainer
var shoot: Button


static func create(photo_rules: PhotoRules, blur_allowed: bool) -> PhotoPanel:
	var p := PhotoPanel.new()
	p.name = "ReglagesPhoto"
	p.rules = photo_rules
	p.blur_open = blur_allowed
	return p


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_theme_stylebox_override("panel", UiStyle.panel())
	custom_minimum_size.x = WIDTH
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", int(UiTokens.size("espacement") * 0.35))
	add_child(box)
	box.add_child(SettingsWidgets.section(rules.text("titre")))
	zoom_slider = _slider(box, rules.text("zoom"), rules.zoom(), func(v: float) -> void:
		rules.set_zoom(v), func(v: float) -> String: return "%d %%" % roundi(v * 100.0))
	tilt_slider = _slider(box, rules.text("inclinaison"), (rules.tilt() + 1.0) / 2.0, func(v: float) -> void:
		rules.set_tilt(v * 2.0 - 1.0), func(_v: float) -> String: return "%d°" % roundi(rad_to_deg(rules.roll)))
	if blur_open:
		blur_slider = _slider(box, rules.text("flou"), rules.blur, func(v: float) -> void:
			rules.set_blur(v), func(v: float) -> String: return "%d %%" % roundi(v * 100.0))
	else:
		var closed := UiStyle.label(rules.text("flou_ferme"), "legende")
		closed.name = "FlouFerme"
		closed.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(closed)
	box.add_child(UiStyle.label(rules.text("filtre"), "texte"))
	var options := rules.filters().map(func(f: Dictionary) -> Dictionary: return {"id": f.id, "nom": f.nom})
	for start in range(0, options.size(), 3):
		var row := SettingsWidgets.segments(options.slice(start, start + 3), rules.filter_id, _pick_filter)
		row.name = "Filtres%d" % (start / 3)
		filter_rows.append(row)
		box.add_child(row)
	companions_box = SettingsWidgets.segments([{"id": "montres", "nom": rules.text("montres")},
		{"id": "caches", "nom": rules.text("caches")}], "montres" if rules.companions else "caches",
		func(id: String) -> void:
			rules.companions = id == "montres"
			changed.emit())
	companions_box.name = "Compagnons"
	box.add_child(_row(rules.text("compagnons"), companions_box))
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)
	shoot = UiStyle.button(rules.text("prendre"))
	shoot.name = "Prendre"
	for state in ["normal", "hover", "focus"]:
		shoot.add_theme_stylebox_override(state, UiStyle.selected())
	shoot.add_theme_color_override("font_color", UiTokens.color("TURQUOISE"))
	shoot.pressed.connect(func() -> void: shoot_requested.emit())
	box.add_child(shoot)


## Remet les curseurs sur les réglages (après un pincement, par exemple).
func refresh() -> void:
	if zoom_slider != null:
		zoom_slider.set_value_no_signal(rules.zoom())


## Choisit le filtre [param id] (les deux rangées n'en allument qu'un).
func _pick_filter(id: String) -> void:
	rules.set_filter(id)
	for row in filter_rows:
		SettingsWidgets.select(row, id)
	changed.emit()


func _slider(box: VBoxContainer, title: String, value: float, on_change: Callable,
		shown: Callable) -> HSlider:
	var widget := SettingsWidgets.volume(value, on_change)
	var slider: HSlider = widget.get_node("Curseur")
	slider.step = 0.01
	var value_label := widget.get_child(1) as Label
	value_label.text = shown.call(value)
	slider.value_changed.connect(func(v: float) -> void:
		value_label.text = shown.call(v)
		changed.emit())
	box.add_child(_row(title, widget))
	return slider


## Ligne : nom à gauche (colonne fixe), commande à droite.
func _row(title: String, control: Control) -> HBoxContainer:
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", int(UiTokens.size("espacement") * 0.5))
	var l := UiStyle.label(title, "texte")
	l.custom_minimum_size.x = 210
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	line.add_child(l)
	control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(control)
	return line
