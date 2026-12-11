class_name SettingsWidgets
extends RefCounted
## Commandes des Réglages, dans la langue de la bible : choix en segments (la valeur choisie
## s'allume en TURQUOISE, toujours avec son mot), curseur de volume, ligne nom + aide.
## Toutes les cibles font au moins 128 px de haut (≈ 48 dp).


## Ligne : nom (et aide en légende) à gauche, [param control] à droite.
static func row(title: String, help: String, control: Control) -> VBoxContainer:
	var line := VBoxContainer.new()
	line.add_theme_constant_override("separation", int(UiTokens.size("marge_interne")))
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.alignment = BoxContainer.ALIGNMENT_CENTER
	left.add_theme_constant_override("separation", 0)
	left.add_child(UiStyle.label(title, "texte"))
	if not help.is_empty():
		var h := UiStyle.label(help, "legende")
		h.name = "Aide"
		h.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		left.add_child(h)
	line.add_child(left)
	control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(control)
	return line


## Choix exclusif : un bouton par option ({id, nom}) ; [param on_pick] reçoit l'id choisi.
static func segments(options: Array, current: String, on_pick: Callable) -> HBoxContainer:
	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation", int(UiTokens.size("espacement") * 0.5))
	for option: Dictionary in options:
		var b := UiStyle.button(str(option.get("nom", option.get("id", ""))), Vector2(0, UiTokens.size("cible_min")))
		b.name = "Choix_" + str(option.get("id", ""))
		b.custom_minimum_size.x = 0
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.clip_text = true
		b.set_meta("option_id", option.get("id", ""))
		b.pressed.connect(func() -> void:
			Settings.vibrate("toucher")
			select(box, str(option.get("id", "")))
			on_pick.call(str(option.get("id", ""))))
		box.add_child(b)
	select(box, current)
	return box


## Allume l'option [param id] de [param box] (segments).
static func select(box: HBoxContainer, id: String) -> void:
	box.set_meta("selected", id)
	for child in box.get_children():
		var b := child as Button
		var on := str(b.get_meta("option_id", "")) == id
		var style: StyleBox = (UiStyle.selected() if on else UiStyle.panel()).duplicate()
		# Les segments sont serrés : le mot passe au plus près des bords gravés de la plaque.
		style.content_margin_left = minf(style.content_margin_left, 14.0)
		style.content_margin_right = minf(style.content_margin_right, 14.0)
		for state in ["normal", "hover", "focus"]:
			b.add_theme_stylebox_override(state, style)
		b.add_theme_color_override("font_color", UiTokens.color("TURQUOISE") if on else UiTokens.color("IVOIRE"))
		b.add_theme_color_override("font_hover_color", UiTokens.color("TURQUOISE") if on else UiTokens.color("IVOIRE"))


## Id de l'option allumée de [param box].
static func selected_id(box: HBoxContainer) -> String:
	return str(box.get_meta("selected", ""))


## Curseur de volume 0..1 (pas de 5 %), avec sa valeur en mots à droite.
static func volume(value: float, on_change: Callable) -> HBoxContainer:
	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	var slider := HSlider.new()
	slider.name = "Curseur"
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = value
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.custom_minimum_size.y = UiTokens.size("cible_min")
	slider.focus_mode = Control.FOCUS_NONE
	var track := StyleBoxFlat.new()
	track.bg_color = UiTokens.color("NUIT_FORTE")
	track.border_color = UiTokens.color("LAITON")
	track.set_border_width_all(maxi(1, roundi(UiTokens.size("filet"))))
	track.content_margin_top = 5
	track.content_margin_bottom = 5
	slider.add_theme_stylebox_override("slider", track)
	var fill := UiStyle.bar(UiTokens.color("TURQUOISE"))
	fill.content_margin_top = 5
	fill.content_margin_bottom = 5
	slider.add_theme_stylebox_override("grabber_area", fill)
	slider.add_theme_stylebox_override("grabber_area_highlight", fill)
	var knob: Texture2D = PalaceDraw.knob() if UiStyle.palace() else null
	if knob == null:
		knob = _knob()
	slider.add_theme_icon_override("grabber", knob)
	slider.add_theme_icon_override("grabber_highlight", knob)
	var percent := UiStyle.label(_percent(value), "bouton", "locuteur")
	percent.custom_minimum_size.x = 96
	percent.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	slider.value_changed.connect(func(v: float) -> void:
		percent.text = _percent(v)
		on_change.call(v))
	box.add_child(slider)
	box.add_child(percent)
	return box


static func _percent(v: float) -> String:
	return "%d %%" % roundi(v * 100.0)


## Pastille du curseur : disque OR cerclé de laiton sombre.
static func _knob() -> Texture2D:
	var g := Gradient.new()
	g.set_color(0, UiTokens.color("OR"))
	g.set_color(1, Color(UiTokens.color("OR"), 0.0))
	g.add_point(0.8, UiTokens.color("OR"))
	g.add_point(0.86, UiTokens.color("LAITON").darkened(0.4))
	g.add_point(0.95, Color(UiTokens.color("LAITON").darkened(0.4), 0.0))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = 56
	t.height = 56
	return t


## Titre de section : Marcellus OR en capitales espacées, et le chevron gravé dessous.
static func section(title: String) -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	var l := UiStyle.label(title.to_upper(), "titre", "locuteur")
	l.add_theme_font_override("font", UiStyle.spaced_title_font(4))
	box.add_child(l)
	if UiStyle.palace():
		box.add_child(PalaceDraw.rail_strip())
		return box
	var line := ColorRect.new()
	line.color = Color(UiTokens.color("LAITON"), 0.6)
	line.custom_minimum_size = Vector2(0, maxf(1.0, UiTokens.size("filet")))
	box.add_child(line)
	return box
