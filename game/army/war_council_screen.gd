class_name WarCouncilScreen
extends Control
## Le conseil de guerre (dossier 11, section 6.1 ; bible UI/UX) : à gauche les bannières, une par
## force ralliée, et les sièges vides des absents avec leurs mots (jamais de chiffre) ; à droite
## les unités et leur place sur la plaine (trois couloirs ou la garde du camp), qu'un toucher
## fait tourner. À L'AUBE ferme le conseil. Logique : [ArmyForce], [WarCouncil].

signal closed

var flags: Dictionary
var go: Button
## Boutons des unités (id → Button), pour les tests et le bot.
var unit_buttons: Dictionary = {}
var _units: VBoxContainer


static func create(game_flags: Dictionary) -> WarCouncilScreen:
	var s := WarCouncilScreen.new()
	s.name = "Conseil"
	s.flags = game_flags
	return s


static func text(key: String) -> String:
	return str((ArmyForce.data().get("textes", {}) as Dictionary).get(key, key))


func _ready() -> void:
	# Parcourable à la manette ([PadNavigator]).
	PadNavigator.screen_root(self)
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	var view := get_viewport_rect().size
	size = view
	var frame := StonePanel.new()
	frame.name = "Cadre"
	var rect := StonePanel.screen_rect(view)
	frame.position = rect.position
	frame.size = rect.size
	add_child(frame)
	var pad := UiTokens.size("marge_interne")
	var body := HBoxContainer.new()
	body.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["offset_left", "offset_top"]:
		body.set(side, pad)
	for side in ["offset_right", "offset_bottom"]:
		body.set(side, -pad)
	body.add_theme_constant_override("separation", int(pad))
	frame.add_child(body)
	var left := _column(body, text("titre"), 1.3)
	_line(left, text("sous_titre"), "legende", "LAITON")
	var banners := VBoxContainer.new()
	banners.name = "Bannieres"
	left.add_child(_scroll(banners))
	for s in ArmyForce.sources(flags, false):
		_banner(banners, s)
	var right := _column(body, text("unites"), 1.0)
	_line(right, text("aide"), "legende", "LAITON")
	_line(right, text("equipe"), "texte", "IVOIRE_DOUX")
	_units = VBoxContainer.new()
	_units.name = "Unites"
	_units.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(_units)
	go = UiStyle.button(text("valider"), Vector2(0, UiTokens.size("cible_min")))
	go.name = "Aube"
	go.pressed.connect(close)
	right.add_child(go)
	_refresh_units()


## Fait passer [param unit] à la place suivante (gauche, centre, droite, camp).
func cycle(unit: String) -> void:
	var all := WarCouncil.places()
	var now := str(WarCouncil.placement(flags).get(unit, all[0]))
	flags.merge(WarCouncil.move(flags, unit, all[(all.find(now) + 1) % all.size()]), true)
	Settings.vibrate("toucher")
	_refresh_units()


func close() -> void:
	var empty := false
	for s in ArmyForce.sources(flags, false):
		if not bool(s.present) and str(s.genre) != "bakary":
			empty = true
	if empty:
		flags["ch14.siege_vide"] = true
	closed.emit()


func _banner(box: Container, s: Dictionary) -> void:
	var row := VBoxContainer.new()
	row.name = "Banniere_" + str(s.id)
	var title := str(s.nom) if bool(s.present) else "%s · %s" % [s.nom, text("siege_vide")]
	var color := "OR" if bool(s.present) else ("BRAISE" if bool(s.ennemi) else "IVOIRE_DOUX")
	_line(row, title, "texte", color)
	if not str(s.mots).is_empty():
		_line(row, str(s.mots), "legende", "IVOIRE_DOUX")
	if bool(s.present) and not str(s.porteur).is_empty():
		_line(row, str(s.porteur), "legende", "LAITON")
	box.add_child(row)


func _refresh_units() -> void:
	for child in _units.get_children():
		_units.remove_child(child)
		child.queue_free()
	unit_buttons.clear()
	var places: Dictionary = ArmyForce.data().get("textes", {}).get("places", {})
	var placement := WarCouncil.placement(flags)
	for u in ArmyForce.allied_units(flags):
		var where := str(places.get(str(placement.get(u.id, "")), placement.get(u.id, "")))
		var b := UiStyle.button("%s · %s" % [u.nom, where], Vector2(0, UiTokens.size("cible_min")))
		b.name = "Unite_" + str(u.id)
		b.pressed.connect(cycle.bind(str(u.id)))
		_units.add_child(b)
		unit_buttons[str(u.id)] = b


func _column(body: Container, title: String, ratio: float) -> VBoxContainer:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_stretch_ratio = ratio
	col.add_theme_constant_override("separation", int(UiTokens.size("espacement") * 0.5))
	body.add_child(col)
	var l := UiStyle.label(title, "titre", "titre_ecran")
	l.add_theme_font_override("font", UiStyle.spaced_title_font(6))
	col.add_child(l)
	return col


func _scroll(content: Control) -> ScrollContainer:
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", int(UiTokens.size("espacement") * 0.4))
	sc.add_child(content)
	return sc


func _line(box: Container, t: String, kind: String, color: String) -> Label:
	var l := UiStyle.label(t, kind)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.add_theme_color_override("font_color", UiTokens.color(color))
	box.add_child(l)
	return l
