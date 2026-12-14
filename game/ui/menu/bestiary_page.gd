class_name BestiaryPage
extends ScrollContainer
## Page de droite du Bestiaire : le modèle 3D qui tourne ([BestiaryTurntable], le portrait peint
## au niveau bas ou sans modèle), le nom, les régions, le nombre de victoires, les faiblesses
## connues, puis la ligne de lore, les caractéristiques et les techniques selon le palier atteint
## ([BestiaryModel.page]). Ce qui manque est dit en une phrase (« Le vaincre pour en savoir plus »).

const VIEW: Vector2 = Vector2(500, 440)

## Ce qui est affiché, pour les tests et le bot : la page reçue, le visuel, les lignes.
var shown: Dictionary = {}
var visual: Control
var lore_label: Label
var lock_label: Label
var _col: VBoxContainer


func _init() -> void:
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_col = VBoxContainer.new()
	_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_col.add_theme_constant_override("separation", int(UiTokens.size("espacement") * 0.8))
	add_child(_col)


func clear() -> void:
	for child in _col.get_children():
		_col.remove_child(child)
		child.queue_free()
	visual = null
	lore_label = null
	lock_label = null
	scroll_vertical = 0


func show_entry(p: Dictionary) -> void:
	clear()
	shown = p
	if p.is_empty():
		_body(BestiaryModel.text("vide"), "IVOIRE_DOUX")
		return
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", int(UiTokens.size("marge_interne") * 1.5))
	_col.add_child(head)
	visual = _visual(p)
	head.add_child(visual)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", int(UiTokens.size("espacement") * 0.7))
	head.add_child(info)
	var unknown := str(p.palier) == "inconnu"
	var regions: Array = p.get("regions", [])
	if not regions.is_empty():
		_kicker(info, (BestiaryModel.text("regions") + " · " + " · ".join(regions)).to_upper())
	var title := UiStyle.label(BestiaryModel.text("inconnu") if unknown else str(p.nom), "titre", "titre_ecran")
	title.name = "Nom"
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if unknown:
		title.add_theme_color_override("font_color", UiTokens.color("ETEINT"))
	info.add_child(title)
	if unknown:
		lock_label = _body(str(p.verrou), "IVOIRE_DOUX", info)
		return
	if bool(p.faune):
		_kicker(info, BestiaryModel.text("apercu"), "TURQUOISE")
		_body(BestiaryModel.text("paisible"), "IVOIRE_DOUX", info)
	else:
		_kicker(info, BestiaryModel.text("vaincus").replace("{n}", str(p.vaincus)), "TURQUOISE")
		if int(p.niveau) > 0:
			_kicker(info, BestiaryModel.text("niveau").replace("{n}", str(p.niveau)), "OR")
		_weaknesses(info, p)
		_stats(info, p.get("stats", []))
	_col.add_child(_rule())
	if not str(p.lore).is_empty():
		lore_label = _body(str(p.lore), "OR")
		lore_label.name = "Lore"
	var techs: Array = p.get("techniques", [])
	if not techs.is_empty():
		_kicker(_col, BestiaryModel.text("techniques").to_upper())
		_body(" · ".join(techs))
	var resists: Array = p.get("resistances", [])
	if not resists.is_empty():
		_kicker(_col, BestiaryModel.text("resistances").to_upper())
		_body(" · ".join(resists))
	if not str(p.verrou).is_empty():
		lock_label = _body(str(p.verrou), "IVOIRE_DOUX")
		lock_label.name = "Verrou"


## Modèle 3D qui tourne si le corps existe et que le niveau graphique le permet, sinon le portrait.
func _visual(p: Dictionary) -> Control:
	var known := str(p.palier) != "inconnu"
	if known and BestiaryTurntable.allowed() and CharacterModel.has_model(str(p.figure)):
		var spin := BestiaryTurntable.create(str(p.figure), str(p.portrait))
		spin.custom_minimum_size = VIEW
		return spin
	var box := Control.new()
	box.name = "Portrait"
	box.custom_minimum_size = VIEW
	var path := str(p.portrait)
	var frame := Rect2(Vector2(0, (VIEW.y - VIEW.x) / 2.0), Vector2(VIEW.x, VIEW.x))
	box.draw.connect(func() -> void:
		box.draw_rect(frame, UiTokens.color("NUIT_FORTE"))
		if not known:
			EngravedIcon.draw(box, "bestiaire", frame.get_center(), VIEW.x * 0.5, UiTokens.color("ETEINT"), 3.0)
		box.draw_rect(frame.grow(-2), UiTokens.color("LAITON"), false, 2.0))
	if known and ResourceLoader.exists(path):
		var pic := TextureRect.new()
		pic.texture = load(path)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		pic.position = frame.position + Vector2(6, 6)
		pic.size = frame.size - Vector2(12, 12)
		box.add_child(pic)
	return box


func _weaknesses(parent: Control, p: Dictionary) -> void:
	_kicker(parent, BestiaryModel.text("faiblesses").to_upper())
	var row := HFlowContainer.new()
	row.name = "Faiblesses"
	row.add_theme_constant_override("h_separation", int(UiTokens.size("espacement") * 0.6))
	for w: Dictionary in p.get("faiblesses", []):
		var chip := UiStyle.label(str(w.nom), "legende")
		chip.add_theme_color_override("font_color", UiTokens.element_color(str(w.id)))
		var style := StyleBoxFlat.new()
		style.bg_color = UiTokens.color("NUIT_FORTE")
		style.border_color = UiTokens.element_color(str(w.id))
		style.set_border_width_all(2)
		style.set_corner_radius_all(18)
		style.content_margin_left = 16
		style.content_margin_right = 16
		style.content_margin_top = 4
		style.content_margin_bottom = 4
		chip.add_theme_stylebox_override("normal", style)
		row.add_child(chip)
	parent.add_child(row)
	var note := str(p.get("faiblesses_texte", ""))
	if not note.is_empty():
		_body(note, "IVOIRE_DOUX", parent)


## Caractéristiques en barres courtes (valeur relative à la plus haute du profil, PV à part).
func _stats(parent: Control, stats: Array) -> void:
	if stats.is_empty():
		return
	var grid := GridContainer.new()
	grid.name = "Caracteristiques"
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", int(UiTokens.size("espacement")))
	var top := 1
	for s: Dictionary in stats:
		if s.id != "pv":
			top = maxi(top, int(s.valeur))
	for s: Dictionary in stats:
		var name_ := UiStyle.label("%s  %d" % [s.nom, int(s.valeur)], "legende")
		name_.custom_minimum_size.x = 210
		grid.add_child(name_)
		var bar := ProgressBar.new()
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(160, 10)
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		bar.max_value = 1.0
		bar.value = 1.0 if s.id == "pv" else float(s.valeur) / float(top)
		bar.add_theme_stylebox_override("background", UiStyle.bar(UiTokens.color("NUIT_FORTE")))
		bar.add_theme_stylebox_override("fill", UiStyle.bar(UiTokens.color("PV_HAUT" if s.id == "pv" else "OR")))
		grid.add_child(bar)
	parent.add_child(grid)


func _kicker(parent: Control, text: String, color: String = "LAITON") -> void:
	var k := UiStyle.label(text, "legende")
	k.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	k.add_theme_color_override("font_color", UiTokens.color(color))
	parent.add_child(k)


func _body(text: String, color: String = "IVOIRE", parent: Control = null) -> Label:
	var l := UiStyle.label(text, "texte")
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color", UiTokens.color(color))
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	(parent if parent != null else _col).add_child(l)
	return l


func _rule() -> Control:
	if UiStyle.palace():
		return PalaceDraw.rail_strip()
	var rule := ColorRect.new()
	rule.color = UiTokens.color("OR")
	rule.custom_minimum_size = Vector2(0, 2)
	return rule
