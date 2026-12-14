class_name MasteryScreen
extends Control
## Écran de la Maîtrise d'un compagnon, ouvert depuis sa fiche dans l'écran Équipe : une ligne
## par branche ouverte (nom, crans dans l'ordre), les points libres en haut à droite. Un
## toucher lit un cran, un second le prend (les points ne se rendent qu'au foyer : RÉPARTIR).
## Chaque cran pris est sauvegardé tout de suite. Logique : [Mastery], [MasteryView].

signal closed

## Largeur d'une rangée en crans (cinq : la branche d'une arme, d'un compagnon) [D].
const CRANS_PER_ROW: int = 5
## Largeur du cadre (px de référence) [D] ; un écran plus étroit le resserre.
const WIDTH: float = 1920.0

var party: PartyState
var flags: Dictionary
var fighter: String
var view: MasteryView
## Bouton de chaque cran (id → Button), pour les tests et le bot.
var cran_buttons: Dictionary = {}
var message: Label
var back_button: Button
var _points: Label
var _rows: VBoxContainer
var _selected: String = ""


static func create(game_party: PartyState, game_flags: Dictionary, fighter_: String) -> MasteryScreen:
	var s := MasteryScreen.new()
	s.name = "Maitrise"
	s.party = game_party
	s.flags = game_flags
	s.fighter = fighter_
	s.view = MasteryView.new()
	return s


func _ready() -> void:
	# Parcourable à la manette ([PadNavigator]).
	PadNavigator.screen_root(self)
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	var size_ := get_viewport_rect().size
	size = size_
	var veil := ColorRect.new()
	veil.color = UiTokens.color("VOILE_MENU")
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(veil)
	var panel := CampWidgets.frame(size_)
	# Cinq crans de front : plus large que le foyer (les pastilles peintes ne se rétrécissent pas).
	var w := minf(WIDTH, size_.x - UiTokens.size("marge_ecran") * 2.0)
	panel.position.x = (size_.x - w) / 2.0
	panel.size.x = w
	add_child(panel)
	var column := CampWidgets.body(panel)
	var head := CampWidgets.header("combat", TeamModel.text("maitrise_titre"),
		TeamModel.name_of(fighter))
	column.add_child(head[0])
	_points = head[1]
	_points.name = "Points"
	column.add_child(CampWidgets.rule())
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	_rows = VBoxContainer.new()
	_rows.name = "Branches"
	_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rows.add_theme_constant_override("separation", int(UiTokens.size("espacement") * 0.6))
	scroll.add_child(_rows)
	message = CampWidgets.message()
	message.text = TeamModel.text("maitrise_aide")
	column.add_child(message)
	var foot := HBoxContainer.new()
	var help := UiStyle.label(TeamModel.text("maitrise_repartir"), "legende")
	help.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	help.add_theme_color_override("font_color", UiTokens.color("IVOIRE_DOUX"))
	foot.add_child(help)
	back_button = CampWidgets.action(TeamModel.text("maitrise_retour"), "Retour", leave)
	foot.add_child(back_button)
	column.add_child(foot)
	refresh()


## Refait les lignes des branches et le compte des points.
func refresh() -> void:
	_points.text = view.points_line(party, fighter)
	for child in _rows.get_children():
		_rows.remove_child(child)
		child.queue_free()
	cran_buttons.clear()
	var rows := view.rows(party, fighter, flags)
	if rows.is_empty():
		_rows.add_child(_legend(TeamModel.text("maitrise_aucune")))
	for row: Dictionary in rows:
		_rows.add_child(_branch(row))
	var closed_n := view.closed_count(fighter, flags)
	if closed_n > 0 and not rows.is_empty():
		var key := "maitrise_fermees_1" if closed_n == 1 else "maitrise_fermees_n"
		_rows.add_child(_legend(TeamModel.text(key, {"n": closed_n})))


## Une branche : son icône et son nom à gauche, ses crans en une rangée qui partage la largeur.
func _branch(row: Dictionary) -> Control:
	var parts := CampWidgets.card("Branche_" + str(row.id))
	var line: HBoxContainer = parts[1]
	var head := VBoxContainer.new()
	head.custom_minimum_size.x = 110.0
	head.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_child(CampWidgets.engraved(str(row.icone), 48.0))
	head.add_child(UiStyle.label(str(row.nom), "bouton"))
	line.add_child(head)
	for c: Dictionary in row.crans:
		line.add_child(_cran_button(c))
	for i in range(row.crans.size(), CRANS_PER_ROW):
		var gap := Control.new()  # une branche courte garde des crans de la même largeur
		gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(gap)
	return parts[0]


func _cran_button(c: Dictionary) -> Button:
	var id := str(c.id)
	var label := "%s\n%s" % [c.nom, TeamModel.text("maitrise_cout", {"n": c.cout})]
	var b := UiStyle.button(label, Vector2(0, UiTokens.size("cible_min")))
	b.name = "Cran_" + id
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size.x = 0.0
	b.add_theme_font_size_override("font_size", UiTokens.font_size("legende"))
	b.toggle_mode = true
	b.button_pressed = c.etat == MasteryView.TAKEN or id == _selected
	b.modulate.a = 0.45 if c.etat == MasteryView.LOCKED else 1.0
	if c.etat == MasteryView.TAKEN:
		b.add_theme_color_override("font_color", UiTokens.color("OR"))
		b.add_theme_color_override("font_pressed_color", UiTokens.color("OR"))
	elif id == _selected:
		b.modulate = Color(1.2, 1.15, 0.95)  # cran lu, en attente du second toucher
	b.pressed.connect(touch.bind(id))
	cran_buttons[id] = b
	return b


func _legend(text: String) -> Label:
	var l := UiStyle.label(text, "legende")
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color", UiTokens.color("IVOIRE_DOUX"))
	return l


## Un toucher sur le cran [param id] : le premier le lit, le second le prend.
func touch(id: String) -> void:
	var again := id == _selected
	message.text = view.touch_message(party, fighter, id, flags, again)
	var mastery := view.mastery
	if not mastery.refusal(party, fighter, id, flags).is_empty():
		Audio.play_sound("ui_erreur" if again else "ui_focus")
		_selected = ""
	elif again:
		mastery.take(party, fighter, id, flags)
		Saves.save_now()
		Settings.vibrate("toucher")
		Audio.play_sound("ui_valider")
		_selected = ""
	else:
		Audio.play_sound("ui_focus")
		_selected = id
	refresh()


func leave() -> void:
	Audio.play_sound("ui_annuler")
	closed.emit()
	queue_free()
