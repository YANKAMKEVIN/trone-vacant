class_name DialoguePanel
extends Control
## Panneau de dialogue de la bible UI/UX : NUIT en bas de l'écran, 70 % de la largeur, centré à
## 64 px du bord ; nom du locuteur gravé (Marcellus OR, capitales) suivi d'un chevron ; texte en
## Barlow qui s'écrit à 45 caractères/s ([Typewriter]) ; trois lignes au plus par page
## ([TextPager]) ; indicateur › TURQUOISE qui pulse quand on peut avancer. Pas de portrait.
##
## Toucher n'importe où achève la page, puis passe à la suite ([signal advanced] à la dernière
## page). Appui long de 0,6 s sur le panneau : historique des dix dernières répliques.
## Le contrôle couvre tout l'écran pour recevoir le toucher « n'importe où ».

const SCENE_MARGIN_X: float = 56.0
const SCENE_MARGIN_Y: float = 24.0
const SCENE_WIDTH: float = 0.97

signal advanced
signal history_requested
## « Passer » : saute les répliques d'une scène déjà vue jusqu'au prochain choix ou événement.
signal skip_requested

var writer: Typewriter = Typewriter.new(reading_speed())
var box: PanelContainer
## Largeur de la boîte en part de l'écran ; 0 = celle de la bible UI (« dialogue_largeur »).
var width_share: float = 0.0
var speaker_label: Label
## Mise en scène des maquettes de Codex (2D) : boîte bleu nuit à liserés or et turquoise, texte à
## empattements en grand, nom porté par le cartouche [DialogueNameplate] ; posée par [DialoguePortrait].
var scene_look: bool = false:
	set(value):
		scene_look = value
		_apply_look()
## Scène forte (cinéma) : la boîte devient transparente, le texte se lit sur la bande noire.
var cinema_look: bool = false:
	set(value):
		cinema_look = value
		_apply_look()
## Nom du locuteur tel qu'il est écrit (sans les capitales de la boîte classique).
var speaker_raw: String = ""
var rim: DialogueRim
var text_label: Label
var indicator: Control
var _pages: PackedStringArray = PackedStringArray()
var _page: int = 0
var _press_time: float = -1.0
var _pulse: float = 0.0
var _holding: bool = false
var _long_fired: bool = false
## Scène déjà vue : le bouton PASSER est offert (posé par [DialogueAids]).
var skippable: bool = false:
	set(value):
		skippable = value
		if skip_button != null:
			skip_button.visible = value
var history_button: Button
var skip_button: Button


## Caractères par seconde choisis par le joueur (Réglages → Texte → Vitesse ; 0 = instantané),
## ceux de la bible (`dialogue_cps`) sans réglages.
static func reading_speed() -> float:
	if Settings != null and Settings.values != null:
		return Settings.values.characters_per_second()
	return UiTokens.duration("dialogue_cps")


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	box = PanelContainer.new()
	box.name = "Panneau"
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := UiStyle.panel("NUIT_FORTE")
	style.content_margin_left = UiTokens.size("marge_interne") * 1.5
	style.content_margin_right = UiTokens.size("marge_interne") * 1.5
	style.content_margin_top = UiTokens.size("marge_interne")
	style.content_margin_bottom = UiTokens.size("marge_interne")
	box.add_theme_stylebox_override("panel", style)
	add_child(box)
	rim = DialogueRim.new()
	rim.visible = false
	add_child(rim)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", int(UiTokens.size("espacement") * 0.5))
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(column)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	column.add_child(head)
	speaker_label = UiStyle.label("", "titre")
	speaker_label.add_theme_font_size_override("font_size", UiTokens.reading_size("locuteur"))
	head.add_child(speaker_label)
	var chevron := Chevron.new()
	chevron.custom_minimum_size = Vector2(28, 30)
	head.add_child(chevron)
	text_label = UiStyle.label("", "texte")
	text_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	column.add_child(text_label)
	indicator = Control.new()
	indicator.name = "Suite"
	indicator.custom_minimum_size = Vector2(24, 24)
	indicator.mouse_filter = Control.MOUSE_FILTER_IGNORE
	indicator.draw.connect(_draw_indicator)
	add_child(indicator)
	history_button = _aid_button("Historique", I18n.t("Historique"), history_requested)
	skip_button = _aid_button("Passer", I18n.t("Passer"), skip_requested)
	skip_button.visible = skippable
	_apply_look()
	get_viewport().size_changed.connect(_fit)


## Bouton d'aide à la lecture au bord de la boîte : cible de 128 px (bible), texte lisible
## ([param text] déjà traduit : le texte source passe par I18n.t à l'appel, que lit tools/i18n.py).
func _aid_button(node_name: String, text: String, target: Signal) -> Button:
	var b := UiStyle.button(text, Vector2(0, UiTokens.size("cible_min")))
	b.name = node_name
	b.focus_mode = Control.FOCUS_NONE
	b.modulate.a = 0.8
	b.pressed.connect(target.emit)
	add_child(b)
	return b


## Les boutons d'aide se posent au-dessus du coin droit de la boîte, côte à côte.
func _fit_aids() -> void:
	if history_button == null:
		return
	var gap := UiTokens.size("espacement")
	var x := box.position.x + box.size.x
	for b: Button in [history_button, skip_button]:
		b.reset_size()
		b.size.y = UiTokens.size("cible_min")
		x -= b.size.x
		b.position = Vector2(x, box.position.y - b.size.y - gap * 0.5)
		x -= gap


## Reprend la place de la boîte (après un changement de largeur).
func refit() -> void:
	_fit()


func _fit() -> void:
	position = Vector2.ZERO
	size = get_viewport_rect().size
	if scene_look:
		_fit_scene()
		return
	var width := size.x * (width_share if width_share > 0.0 else UiTokens.size("dialogue_largeur"))
	var line := UiTokens.reading_size("dialogue") * 1.3
	var height := UiTokens.reading_size("locuteur") * 1.4 + line * UiTokens.size("dialogue_lignes") \
		+ UiTokens.size("marge_interne") * 2.0 + UiTokens.size("espacement")
	box.size = Vector2(width, height)
	box.position = Vector2((size.x - width) / 2.0, size.y - height - UiTokens.size("marge_ecran"))
	indicator.size = indicator.custom_minimum_size
	var inset := UiTokens.size("marge_interne")
	indicator.position = box.position + box.size - indicator.size - Vector2(inset, inset)
	rim.visible = false
	_fit_aids()


## Boîte des maquettes : presque toute la largeur, collée au bas de l'écran.
func _fit_scene() -> void:
	var width := size.x * (width_share if width_share > 0.0 else SCENE_WIDTH)
	var line := UiTokens.reading_size("dialogue_scene") * 1.3
	var height := line * UiTokens.size("dialogue_lignes") + SCENE_MARGIN_Y * 2.0
	box.size = Vector2(width, height)
	box.position = Vector2((size.x - width) / 2.0, size.y - height - size.y * 0.014)
	indicator.custom_minimum_size = Vector2(34, 54)
	indicator.size = indicator.custom_minimum_size
	indicator.position = Vector2(box.position.x + box.size.x - 74.0, box.position.y + (height - indicator.size.y) / 2.0)
	rim.position = box.position
	rim.size = box.size
	rim.cut = 16.0
	rim.visible = not cinema_look
	rim.queue_redraw()
	_fit_aids()


func _apply_look() -> void:
	if box == null:
		return
	var style: StyleBox = UiStyle.panel("NUIT_FORTE")
	if scene_look:
		var flat := StyleBoxFlat.new()
		flat.bg_color = Color(0, 0, 0, 0) if cinema_look else DialogueNameplate.NAVY
		flat.set_corner_radius_all(16)
		flat.corner_detail = 1
		flat.anti_aliasing = true
		style = flat
		style.content_margin_left = SCENE_MARGIN_X
		style.content_margin_right = SCENE_MARGIN_X
		style.content_margin_top = SCENE_MARGIN_Y
		style.content_margin_bottom = SCENE_MARGIN_Y
		text_label.add_theme_font_override("font", UiStyle.font(UiStyle.TITLE_FONT))
		text_label.add_theme_font_size_override("font_size", UiTokens.reading_size("dialogue_scene"))
		text_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if cinema_look else HORIZONTAL_ALIGNMENT_LEFT
		text_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		text_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	else:
		style.content_margin_left = UiTokens.size("marge_interne") * 1.5
		style.content_margin_right = UiTokens.size("marge_interne") * 1.5
		style.content_margin_top = UiTokens.size("marge_interne")
		style.content_margin_bottom = UiTokens.size("marge_interne")
		UiStyle.style_label(text_label, "texte")
		text_label.add_theme_font_size_override("font_size", UiTokens.reading_size("dialogue"))
		text_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		text_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		text_label.size_flags_vertical = Control.SIZE_FILL
	box.add_theme_stylebox_override("panel", style)
	speaker_label.get_parent().visible = not scene_look and not speaker_raw.is_empty()
	_fit()


## Montre la réplique [param text] de [param speaker] (nom affiché, vide = sans locuteur).
func show_line(speaker: String, text: String) -> void:
	# Une didascalie n'est dite par personne : ni nom, ni visage.
	if StageDirection.covers(text):
		speaker = ""
	speaker_raw = speaker
	writer.set_speed(reading_speed())
	speaker_label.text = speaker.to_upper()
	speaker_label.get_parent().visible = not speaker.is_empty() and not scene_look
	var font := text_label.get_theme_font("font")
	var font_size := text_label.get_theme_font_size("font_size")
	var width := box.size.x - UiTokens.size("marge_interne") * 3.0 - 32.0
	if scene_look:
		width = box.size.x - SCENE_MARGIN_X * 2.0 - 40.0
	var measure := func(s: String) -> float:
		return font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	_pages = TextPager.pages(TextPager.wrap(text, measure, width), int(UiTokens.size("dialogue_lignes")))
	_show_page(0)
	visible = true


func _show_page(page: int) -> void:
	_page = page
	text_label.text = _pages[page]
	text_label.visible_characters = 0
	writer.restart(text_label.text.length(), text_label.text)


## Page en cours finie et prête à avancer (pour le bot et les tests).
func is_waiting() -> bool:
	return writer.is_done()


## Toucher : achève la page, sinon passe à la page suivante, sinon à la réplique suivante.
func tap() -> void:
	if not writer.tap():
		text_label.visible_characters = -1
		return
	if _page + 1 < _pages.size():
		_show_page(_page + 1)
		return
	advanced.emit()


func page_count() -> int:
	return _pages.size()


func _process(delta: float) -> void:
	if not visible:
		return
	writer.step(delta)
	var choosing := _choices_shown()
	history_button.visible = not choosing
	skip_button.visible = skippable and not choosing
	text_label.visible_characters = -1 if writer.is_done() else writer.visible()
	_pulse = fmod(_pulse + delta / maxf(0.01, UiTokens.duration("pulsation")), 1.0)
	indicator.queue_redraw()
	if _press_time >= 0.0:
		_press_time += delta
		if _press_time >= UiTokens.duration("historique_appui"):
			_press_time = -1.0
			_long_fired = true
			history_requested.emit()


## Manette (et clavier) : A avance comme un toucher, Y ouvre l'historique. Les cartes de choix,
## quand elles sont là, ont la main (parcourues par [PadNavigator]).
func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree() or event.is_echo() or _choices_shown():
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		tap()
	elif event.is_action_pressed("historique"):
		get_viewport().set_input_as_handled()
		history_requested.emit()
	elif skippable and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		skip_requested.emit()


func _choices_shown() -> bool:
	for sibling in get_parent().get_children():
		if sibling is ChoiceCards and (sibling as ChoiceCards).visible:
			return true
	return false


func _gui_input(event: InputEvent) -> void:
	# Seulement le toucher : la souris est convertie en toucher (project.godot), et le toucher
	# en souris ; lire les deux compterait chaque appui deux fois.
	if not event is InputEventScreenTouch:
		return
	var pressed := (event as InputEventScreenTouch).pressed
	var at := (event as InputEventScreenTouch).position
	accept_event()
	if pressed:
		_holding = true
		_long_fired = false
		_press_time = 0.0 if box.get_rect().has_point(at) else -1.0
		return
	if _holding and not _long_fired:
		tap()
	_holding = false
	_press_time = -1.0


func _draw_indicator() -> void:
	if not writer.is_done():
		return
	var color := UiTokens.color("OR" if scene_look else "TURQUOISE")
	color.a = 0.45 + 0.55 * (0.5 + 0.5 * sin(_pulse * TAU))
	var s := indicator.size
	if scene_look:  # chevron doré des maquettes
		indicator.draw_polyline(PackedVector2Array([Vector2(6, 4), Vector2(s.x - 4, s.y / 2), Vector2(6, s.y - 4)]),
			color, 9.0, true)
		return
	indicator.draw_colored_polygon(PackedVector2Array([Vector2(4, 2), Vector2(s.x - 4, s.y / 2),
		Vector2(4, s.y - 2)]), color)
	if Manette.is_pad():
		var r := maxf(14.0, s.y * 0.6)
		PadGlyph.draw(indicator, Vector2(-r - 6.0, s.y / 2.0), r, Manette.glyph("interact"))


## Court chevron gravé qui suit le nom du locuteur (ornement unique de la bible).
class Chevron:
	extends Control

	func _draw() -> void:
		var color := UiTokens.color("LAITON")
		var mid := size.y / 2.0
		var width := UiTokens.size("filet") * 1.5
		draw_polyline(PackedVector2Array([Vector2(4, mid - 8), Vector2(14, mid), Vector2(4, mid + 8)]),
			color, width, true)
		draw_line(Vector2(16, mid), Vector2(size.x, mid), color, width * 0.7, true)
