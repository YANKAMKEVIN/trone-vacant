class_name TitleScreen
extends Control
## Écran titre (composition [D], `data/ui/titre.json`) : la salle du trône la nuit derrière
## ([TitleBackdrop]), le titre gravé en Marcellus, la devise, puis trois cartes : CONTINUER
## (avec le lieu et le temps de la partie), NOUVELLE PARTIE, RÉGLAGES. L'action conseillée
## porte le filet turquoise. Une nouvelle partie sur une partie existante demande deux
## touchers ([TitleModel.Confirm]) ; une partie illisible ou plus récente n'est jamais effacée.

signal continue_requested
signal new_game_requested

var model: TitleModel
var cards: Dictionary = {}
var settings: SettingsScreen
var confirm := TitleModel.Confirm.new()

var _black: ColorRect
var _shade_top: TextureRect
var _shade_bottom: TextureRect
var _title_block: VBoxContainer
var _row: HBoxContainer
var _back: RoundButton
var _notice: Label
var _clock: float = 0.0
## Le blason au-dessus du titre (null sans texture).
var emblem: TextureRect


static func create(title_model: TitleModel) -> TitleScreen:
	var t := TitleScreen.new()
	t.name = "EcranTitre"
	t.model = title_model
	return t


func _ready() -> void:
	# Parcourable à la manette ([PadNavigator]).
	PadNavigator.screen_root(self)
	mouse_filter = Control.MOUSE_FILTER_STOP
	confirm.window_s = UiTokens.duration("confirmation")
	_shade_top = _shade(true)
	_shade_bottom = _shade(false)
	add_child(_shade_top)
	add_child(_shade_bottom)
	_title_block = VBoxContainer.new()
	_title_block.alignment = BoxContainer.ALIGNMENT_CENTER
	_title_block.add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	add_child(_title_block)
	var title := UiStyle.label(str(TitleModel.data().get("titre", "")).to_upper(), "titre", "titre_jeu")
	title.name = "Titre"
	title.add_theme_font_override("font", UiStyle.spaced_title_font(10))
	title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	title.add_theme_constant_override("shadow_offset_y", 4)
	title.add_theme_constant_override("shadow_outline_size", 12)
	var motto := UiStyle.label(str(TitleModel.data().get("devise", "")), "texte")
	motto.add_theme_color_override("font_color", UiTokens.color("IVOIRE_DOUX"))
	motto.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	motto.add_theme_constant_override("shadow_outline_size", 8)
	emblem = _emblem()
	if emblem != null:
		_title_block.add_child(emblem)
	for l: Label in [title, motto]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_title_block.add_child(l)
	if UiStyle.palace():
		var rail := PalaceDraw.rail_node(UiTokens.size("objectif_largeur") * 0.5)
		rail.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_title_block.add_child(rail)
		_title_block.move_child(rail, title.get_index() + 1)
	_row = HBoxContainer.new()
	_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_row.add_theme_constant_override("separation", int(UiTokens.size("marge_interne")))
	add_child(_row)
	_build_cards()
	_notice = UiStyle.label(model.notice, "legende")
	_notice.add_theme_color_override("font_color", UiTokens.color("BRAISE"))
	_notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_notice)
	var version := UiStyle.label(TitleModel.text("version").replace("{version}",
		str(ProjectSettings.get_setting("application/config/version", ""))), "legende")
	version.name = "Version"
	add_child(version)
	if UiStyle.palace():
		var frame := ScreenFrame.new()
		frame.name = "CadreEcran"
		add_child(frame)
	_black = ColorRect.new()
	_black.color = Color.BLACK
	_black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_black)
	get_viewport().size_changed.connect(_layout)
	_layout()
	_appear()


func _build_cards() -> void:
	var labels: Dictionary = TitleModel.data().get("boutons", {})
	if model.can_continue:
		cards["continuer"] = TitleCard.create(str(labels.get("continuer", "")), model.summary, "jouer")
		cards["continuer"].set_look(TitleCard.Look.MAIN)
	var fresh_help := model.summary if model.slot == TitleModel.Slot.EMPTY else ""
	cards["nouvelle_partie"] = TitleCard.create(str(labels.get("nouvelle_partie", "")), fresh_help, "nouveau")
	if model.slot == TitleModel.Slot.EMPTY:
		cards["nouvelle_partie"].set_look(TitleCard.Look.MAIN)
	cards["nouvelle_partie"].disabled = not model.can_start_new
	cards["reglages"] = TitleCard.create(str(labels.get("reglages", "")), "", "reglages")
	for id: String in cards:
		var card: TitleCard = cards[id]
		card.name = "Carte_" + id
		card.pressed.connect(press.bind(id))
		_row.add_child(card)


func _layout() -> void:
	var view := get_viewport_rect().size
	size = view
	var margin := UiTokens.size("marge_ecran")
	_black.size = view
	_shade_top.size = Vector2(view.x, view.y * 0.5)
	_shade_bottom.size = Vector2(view.x, view.y * 0.5)
	_shade_bottom.position.y = view.y * 0.5
	_title_block.size = Vector2(view.x, 0)
	_title_block.position = Vector2(0, view.y * (0.03 if emblem != null else 0.16))
	_row.reset_size()
	_row.size = Vector2(view.x, _row.get_combined_minimum_size().y)
	_row.position = Vector2(0, view.y - margin * 1.6 - _row.size.y)
	_notice.size = Vector2(view.x, 40)
	_notice.position = Vector2(0, _row.position.y - 56)
	var version := get_node("Version") as Label
	version.reset_size()
	version.position = view - version.size - Vector2(margin * 0.5, margin * 0.3)
	if settings != null:
		settings.size = view


## Le blason lion et soleil au-dessus du titre (`titre.json`, « embleme ») ; null sans texture.
func _emblem() -> TextureRect:
	var spec: Dictionary = TitleModel.data().get("embleme", {})
	var path := str(spec.get("texture", ""))
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	var r := TextureRect.new()
	r.name = "Embleme"
	r.texture = load(path)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.custom_minimum_size = Vector2(0, float(spec.get("hauteur", 230)))
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


## Voiles du haut et du bas : le texte ne passe jamais sur le décor sans fond (bible).
func _shade(top: bool) -> TextureRect:
	var g := Gradient.new()
	var dark := UiTokens.color("NUIT_FORTE")
	g.set_color(0, Color(dark, 0.85) if top else Color(dark, 0.0))
	g.set_color(1, Color(dark, 0.0) if top else Color(dark, 0.92))
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill_from = Vector2(0, 0)
	tex.fill_to = Vector2(0, 1)
	tex.width = 4
	tex.height = 128
	var r := TextureRect.new()
	r.texture = tex
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


func _appear() -> void:
	var total := UiTokens.duration("titre_apparition")
	_title_block.modulate.a = 0.0
	_row.modulate.a = 0.0
	var t := create_tween()
	t.tween_property(_black, "modulate:a", 0.0, total * 0.6)
	t.parallel().tween_property(_title_block, "modulate:a", 1.0, total * 0.6).set_delay(total * 0.3)
	t.tween_property(_row, "modulate:a", 1.0, UiTokens.duration("panneau_max"))
	t.tween_callback(func() -> void: _black.visible = false)


## Vrai une fois le titre et les cartes apparus (bot, captures).
func is_shown() -> bool:
	return _row.modulate.a >= 1.0 and not _black.visible


## Toucher la carte [param id] (`continuer`, `nouvelle_partie`, `reglages`).
func press(id: String) -> void:
	if settings != null or not cards.has(id) or (cards[id] as TitleCard).disabled:
		return
	Settings.vibrate("toucher")
	match id:
		"continuer":
			_leave(continue_requested)
		"nouvelle_partie":
			if confirm.touch(_clock, model.new_game_needs_confirm):
				_leave(new_game_requested)
			else:
				(cards[id] as TitleCard).set_look(TitleCard.Look.WARNING)
				(cards[id] as TitleCard).set_help(TitleModel.text("confirmer_effacement"))
		"reglages":
			open_settings()


func open_settings() -> void:
	settings = SettingsScreen.create(false)
	settings.back_requested.connect(close_settings)
	add_child(settings)
	_back = RoundButton.create("retour")
	_back.name = "Retour"
	_back.position = Vector2.ONE * UiTokens.size("marge_ecran") * 0.5
	_back.pressed.connect(close_settings)
	add_child(_back)
	_row.visible = false
	_title_block.visible = false


func close_settings() -> void:
	if settings == null:
		return
	settings.queue_free()
	_back.queue_free()
	settings = null
	_row.visible = true
	_title_block.visible = true


func _process(delta: float) -> void:
	_clock += delta
	var card: TitleCard = cards.get("nouvelle_partie")
	if card != null and model.new_game_needs_confirm and confirm.armed_at >= 0.0 and not confirm.is_armed(_clock):
		confirm.armed_at = -1.0
		card.set_look(TitleCard.Look.REST)
		card.set_help("")


func _leave(done: Signal) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for card: TitleCard in cards.values():
		card.disabled = true
	_black.visible = true
	_black.modulate.a = 0.0
	var t := create_tween()
	t.tween_property(_black, "modulate:a", 1.0, UiTokens.duration("panneau_max") * 1.5)
	await t.finished
	done.emit()
