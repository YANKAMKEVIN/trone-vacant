class_name ChoiceCards
extends Control
## Choix de la bible UI/UX : cartes NUIT empilées à droite, au-dessus du panneau de dialogue ;
## une phrase de Kamé en gras et, dessous en IVOIRE_DOUX, ce qu'elle engage. Rien n'annonce un
## effet sur l'Allégeance. Le premier toucher allume la carte (TURQUOISE), le second valide ;
## hors serment, le premier suffit après 300 ms ([ChoiceConfirm]).

signal chosen(option: int)

var confirm: ChoiceConfirm
## Trône vacant 2D, joué sur téléphone : cartes plus larges et texte plus grand.
var scene_look: bool = false
var cards: Array[PanelContainer] = []
var _column: VBoxContainer
var _bottom: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Manette : la croix passe d'une carte à l'autre, A touche la carte tenue ([PadNavigator]).
	PadNavigator.screen_root(self)
	_column = VBoxContainer.new()
	_column.name = "Cartes"
	_column.add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	add_child(_column)
	_fit()
	get_viewport().size_changed.connect(_fit)


## Bas de la pile, en pixels depuis le haut de l'écran (haut du panneau de dialogue).
func set_bottom(y: float) -> void:
	_bottom = y
	_fit()


func _fit() -> void:
	position = Vector2.ZERO
	size = get_viewport_rect().size
	var width := _width()
	_column.size = Vector2(width, 0)
	_column.reset_size()
	var bottom := _bottom if _bottom > 0.0 else size.y - UiTokens.size("marge_ecran")
	_column.position = Vector2(size.x - width - UiTokens.size("marge_ecran"),
		bottom - _column.size.y - UiTokens.size("espacement"))


## Montre les options [param options] ({"texte", "engage"}) ; [param oath] = choix de serment.
func show_choices(options: Array, oath: bool = false) -> void:
	for card in cards:
		card.queue_free()
	cards.clear()
	confirm = ChoiceConfirm.new(oath, UiTokens.duration("choix_delai"))
	for i in options.size():
		var option: Dictionary = options[i]
		var card := PanelContainer.new()
		card.name = "Choix%d" % i
		card.custom_minimum_size = Vector2(_width(), UiTokens.size("cible_min"))
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.gui_input.connect(_on_card_input.bind(i))
		PadNavigator.target(card, tap.bind(i))
		var lines := VBoxContainer.new()
		lines.alignment = BoxContainer.ALIGNMENT_CENTER
		lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(lines)
		var phrase := UiStyle.label(str(option.get("texte", "")), "bouton", "choix_scene" if scene_look else "dialogue")
		phrase.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lines.add_child(phrase)
		var engage := str(option.get("engage", ""))
		if not engage.is_empty():
			lines.add_child(UiStyle.label(engage, "legende", "choix_engage_scene" if scene_look else ""))
		_column.add_child(card)
		cards.append(card)
	_restyle()
	visible = true
	_fit.call_deferred()


func _width() -> float:
	return UiTokens.size("choix_largeur_scene" if scene_look else "choix_largeur")


## Toucher la carte [param option] (aussi utilisé par le bot).
func tap(option: int) -> void:
	if confirm == null:
		return
	var picked := confirm.tap(option)
	_restyle()
	if picked != -1:
		_finish(picked)


## Cible de départ à la manette : la carte allumée, sinon la première.
func pad_default(found: Array[Control]) -> Control:
	if confirm != null and confirm.lit >= 0 and confirm.lit < cards.size() and cards[confirm.lit] in found:
		return cards[confirm.lit]
	return null


func _process(delta: float) -> void:
	if confirm == null or not visible:
		return
	var picked := confirm.step(delta)
	if picked != -1:
		_finish(picked)


func _finish(option: int) -> void:
	confirm = null
	visible = false
	chosen.emit(option)


func _restyle() -> void:
	for i in cards.size():
		var lit := confirm != null and confirm.lit == i
		cards[i].add_theme_stylebox_override("panel", UiStyle.selected() if lit else UiStyle.panel())


func _on_card_input(event: InputEvent, option: int) -> void:
	if event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		cards[option].accept_event()
		UiStyle.vibrate("toucher")
		tap(option)
