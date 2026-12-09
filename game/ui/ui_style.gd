class_name UiStyle
extends RefCounted
## Langue visuelle de la bible UI/UX, en objets Godot : panneaux NUIT à filet LAITON et coins
## coupés à 45° (StyleBoxFlat à un seul segment d'arrondi), sélection TURQUOISE avec LUEUR,
## polices Marcellus et Barlow Semi Condensed (OFL, registre des droits). Tout vient des jetons.

const TITLE_FONT: String = "res://assets/fonts/Marcellus-Regular.ttf"
const BOLD_FONT: String = "res://assets/fonts/BarlowSemiCondensed-Bold.ttf"
const TEXT_FONT: String = "res://assets/fonts/BarlowSemiCondensed-Medium.ttf"

static var _fonts: Dictionary = {}


## Panneau de la bible : fond [param fill], filet [param border], coins coupés.
static func panel(fill: String = "NUIT", border: String = "LAITON", glow: bool = false) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = UiTokens.color(fill)
	box.border_color = UiTokens.color(border)
	box.set_border_width_all(maxi(1, roundi(UiTokens.size("filet"))))
	box.set_corner_radius_all(int(UiTokens.size("coin_coupe")))
	box.corner_detail = 1
	box.anti_aliasing = true
	var pad := UiTokens.size("espacement")
	box.content_margin_left = pad
	box.content_margin_right = pad
	box.content_margin_top = pad * 0.5
	box.content_margin_bottom = pad * 0.5
	if glow:
		box.shadow_color = UiTokens.color("LUEUR")
		box.shadow_size = 12
	else:
		box.shadow_color = Color(0, 0, 0, 0.35)
		box.shadow_size = 6
	return box


## Panneau sélectionné : filet TURQUOISE et LUEUR autour.
static func selected() -> StyleBoxFlat:
	var box := panel("NUIT", "TURQUOISE", true)
	box.border_width_left = 4
	return box


## Barre pleine de couleur [param color] (vie, Énergie, traînée).
static func bar(color: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(2)
	box.corner_detail = 1
	return box


static func font(path: String) -> Font:
	if not _fonts.has(path):
		_fonts[path] = load(path)
	return _fonts[path]


## Étiquette : [param kind] = titre (Marcellus OR), bouton (Barlow Bold), texte, legende.
static func label(text: String, kind: String = "texte", size_token: String = "") -> Label:
	var l := Label.new()
	l.text = text
	style_label(l, kind, size_token)
	return l


static func style_label(l: Label, kind: String, size_token: String = "") -> void:
	var path := TEXT_FONT
	var color := "IVOIRE"
	var size := "dialogue"
	match kind:
		"titre":
			path = TITLE_FONT
			color = "OR"
			size = "locuteur"
		"bouton":
			path = BOLD_FONT
			size = "bouton"
		"legende":
			color = "IVOIRE_DOUX"
			size = "legende"
	l.add_theme_font_override("font", font(path))
	l.add_theme_font_size_override("font_size", UiTokens.font_size(
		size_token if not size_token.is_empty() else size))
	l.add_theme_color_override("font_color", UiTokens.color(color))


## Bouton de la bible : panneau, Barlow Bold en capitales, cible ≥ 128 px.
static func button(text: String, min_size: Vector2 = Vector2.ZERO) -> Button:
	var b := Button.new()
	b.text = text.to_upper()
	b.focus_mode = Control.FOCUS_NONE
	var floor_size := UiTokens.size("cible_min")
	b.custom_minimum_size = Vector2(maxf(min_size.x, floor_size), maxf(min_size.y, floor_size))
	b.add_theme_font_override("font", font(BOLD_FONT))
	b.add_theme_font_size_override("font_size", UiTokens.font_size("bouton"))
	b.add_theme_color_override("font_color", UiTokens.color("IVOIRE"))
	b.add_theme_color_override("font_disabled_color", UiTokens.color("IVOIRE_DOUX"))
	b.add_theme_stylebox_override("normal", panel())
	b.add_theme_stylebox_override("hover", panel())
	b.add_theme_stylebox_override("pressed", selected())
	b.add_theme_stylebox_override("disabled", panel("NUIT", "IVOIRE_DOUX"))
	return b


## Vibration de la bible (ignorée hors téléphone).
static func vibrate(name: String) -> void:
	Audio.on_feedback(name)
	var ms := UiTokens.vibration(name)
	if ms > 0 and OS.has_feature("mobile") and Settings.values.switch("vibrations"):
		Input.vibrate_handheld(ms)


## Marcellus espacée (capitales gravées des titres du menu et de l'écran titre).
static func spaced_title_font(spacing: int = 4) -> FontVariation:
	var key := "marcellus_%d" % spacing
	if not _fonts.has(key):
		var variation := FontVariation.new()
		variation.base_font = font(TITLE_FONT)
		variation.spacing_glyph = spacing
		_fonts[key] = variation
	return _fonts[key]


## Vrai pour un toucher (ou un clic gauche sur ordinateur). La souris émulée depuis un toucher
## est ignorée : le toucher lui-même est déjà traité (sinon un bouton réagirait deux fois, et un
## second doigt, qui n'émule pas de souris, ne réagirait pas).
static func is_tap(event: InputEvent) -> bool:
	if event is InputEventScreenTouch:
		return true
	var mouse := event as InputEventMouseButton
	return mouse != null and mouse.button_index == MOUSE_BUTTON_LEFT \
		and mouse.device != InputEvent.DEVICE_ID_EMULATION
