class_name TitleCard
extends Button
## Carte de l'écran titre : verbe en Barlow Bold capitales, ligne d'aide en légende dessous.
## Trois états : repos (filet LAITON), principale (filet TURQUOISE, c'est l'action conseillée),
## avertissement (filet BRAISE, le second toucher efface la partie).

enum Look { REST, MAIN, WARNING }

var caption: Label
var help: Label
## Icône gravée posée sur le socle du long bouton peint (palais).
var mark: String = ""


static func create(text: String, help_text: String, icon_kind: String = "") -> TitleCard:
	var c := TitleCard.new()
	c.focus_mode = Control.FOCUS_NONE
	c.mark = icon_kind
	c.custom_minimum_size = Vector2(UiTokens.size("titre_bouton_largeur"), UiTokens.size("cible_min") + 24.0)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	if UiStyle.palace():
		# Long bouton à médaillon de la maquette 3 : le texte se tient entre le socle et la pointe.
		var size_: Array = UiSkin.spec(UiStyle.skin).get("bouton_taille", [560, 128])
		c.custom_minimum_size = Vector2(float(size_[0]), float(size_[1]))
		box.offset_left = float(size_[1]) * 0.95
		box.offset_right = -float(size_[1]) * 0.75
		c.draw.connect(c._draw_icon)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 0)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.caption = UiStyle.label(text.to_upper(), "bouton")
	c.help = UiStyle.label(help_text, "legende")
	for l: Label in [c.caption, c.help]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		box.add_child(l)
	c.help.visible = not help_text.is_empty()
	c.add_child(box)
	c.set_look(Look.REST)
	return c


func set_help(text: String) -> void:
	help.text = text
	help.visible = not text.is_empty()


func _draw_icon() -> void:
	var h := size.y
	var ink := UiSkin.color(UiStyle.skin, "icone", Color("2a1d0e"))
	var at := Vector2(h * 0.45, h / 2.0)
	EngravedIcon.draw(self, mark, at + Vector2(1.5, 1.5), h * 0.4, UiSkin.color(UiStyle.skin, "icone_reflet", Color.TRANSPARENT), 4.0)
	EngravedIcon.draw(self, mark, at, h * 0.4, ink, 4.0)


func set_look(look: Look) -> void:
	if UiStyle.palace():
		_palace_look(look)
		return
	var style: StyleBox
	match look:
		Look.MAIN:
			style = UiStyle.selected()
		Look.WARNING:
			style = UiStyle.panel("NUIT_FORTE", "BRAISE", false)
		_:
			style = UiStyle.panel()
	for state in ["normal", "hover", "focus", "disabled"]:
		add_theme_stylebox_override(state, style)
	add_theme_stylebox_override("pressed", UiStyle.selected())
	help.add_theme_color_override("font_color", UiTokens.color("BRAISE") if look == Look.WARNING else UiTokens.color("IVOIRE_DOUX"))
	caption.add_theme_color_override("font_color", UiTokens.color("TURQUOISE") if look == Look.MAIN else UiTokens.color("IVOIRE"))


func _palace_look(look: Look) -> void:
	var state := "choisi" if look == Look.MAIN else "normal"
	for st in ["normal", "hover", "focus"]:
		add_theme_stylebox_override(st, UiPalace.long_button(state))
	add_theme_stylebox_override("pressed", UiPalace.long_button("choisi"))
	add_theme_stylebox_override("disabled", UiPalace.long_button("eteint"))
	help.add_theme_color_override("font_color", UiTokens.color("BRAISE") if look == Look.WARNING else UiTokens.color("IVOIRE_DOUX"))
	caption.add_theme_color_override("font_color", UiTokens.color("TURQUOISE") if look == Look.MAIN
		else (UiTokens.color("BRAISE") if look == Look.WARNING else UiTokens.color("IVOIRE")))


## Largeur laissée au texte, entre le médaillon et la pointe du bouton.
func text_width() -> float:
	var box := help.get_parent() as Control
	return maxf(size.x, custom_minimum_size.x) - box.offset_left + box.offset_right
