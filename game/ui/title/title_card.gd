class_name TitleCard
extends Button
## Carte de l'écran titre : verbe en Barlow Bold capitales, ligne d'aide en légende dessous.
## Trois états : repos (filet LAITON), principale (filet TURQUOISE, c'est l'action conseillée),
## avertissement (filet BRAISE, le second toucher efface la partie).

enum Look { REST, MAIN, WARNING }

var caption: Label
var help: Label


static func create(text: String, help_text: String) -> TitleCard:
	var c := TitleCard.new()
	c.focus_mode = Control.FOCUS_NONE
	c.custom_minimum_size = Vector2(UiTokens.size("titre_bouton_largeur"), UiTokens.size("cible_min") + 24.0)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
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


func set_look(look: Look) -> void:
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
