class_name SiegeBattleScreen
extends Control
## La bataille d'armée de la plaine (dossier 11, sections 6.2, 7.3 et 7.4 ; bible UI/UX) : trois
## couloirs vus d'en haut, chacun avec son terrain (une jauge qui monte vers les murs), son état
## en mots et ses quatre ordres. La bataille ([SiegeBattle]) avance seule jusqu'à [member until]
## secondes, puis l'écran se ferme ([signal paused]) : la scène joue alors un moment de près
## (le combat de l'équipe au centre, Bakary, Modou) et peut rouvrir l'écran pour la suite.

signal paused

var battle: SiegeBattle
var until: float = 0.0
## Boutons d'ordre (« couloir:ordre » → Button) et jauges (couloir → ProgressBar).
var order_buttons: Dictionary = {}
var gauges: Dictionary = {}
var _states: Dictionary = {}
var _clock: ProgressBar
var _time: Label
var _news: Label
var _done: bool = false


static func create(siege: SiegeBattle, stop_at: float) -> SiegeBattleScreen:
	var s := SiegeBattleScreen.new()
	s.name = "Bataille"
	s.battle = siege
	s.until = minf(stop_at, siege.duration())
	return s


static func text(key: String) -> Variant:
	return (SiegeBattle.data().get("textes", {}) as Dictionary).get(key, key)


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
	var body := VBoxContainer.new()
	body.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["offset_left", "offset_top"]:
		body.set(side, pad)
	for side in ["offset_right", "offset_bottom"]:
		body.set(side, -pad)
	body.add_theme_constant_override("separation", int(UiTokens.size("espacement") * 0.5))
	frame.add_child(body)
	var title := UiStyle.label(str(text("titre")), "titre", "titre_ecran")
	title.add_theme_font_override("font", UiStyle.spaced_title_font(6))
	body.add_child(title)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", int(pad * 2.0))
	body.add_child(header)
	var goal := UiStyle.label(str(text("objectif")), "texte")
	goal.name = "Objectif"
	header.add_child(goal)
	_time = UiStyle.label("", "texte")
	_time.name = "Temps"
	header.add_child(_time)
	_clock = _bar(UiTokens.color("LAITON"))
	_clock.custom_minimum_size.y = 8
	body.add_child(_clock)
	_news = UiStyle.label("", "texte")
	_news.name = "Nouvelles"
	_news.add_theme_color_override("font_color", UiTokens.color("BRAISE"))
	body.add_child(_news)
	var lanes := HBoxContainer.new()
	lanes.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lanes.add_theme_constant_override("separation", int(pad))
	body.add_child(lanes)
	for lane in SiegeBattle.lanes():
		lanes.add_child(_lane(lane))
	battle.betrayed.connect(func(_l: String) -> void: _news.text = str(text("trahison")))
	battle.lane_lost.connect(func(_l: String) -> void: _news.text = str(text("perdu_notif")))
	_refresh()


func _process(delta: float) -> void:
	if _done:
		return
	battle.advance(minf(delta * float(SiegeBattle.data().get("vitesse", 1.0)), until - battle.elapsed))
	_refresh()
	if battle.elapsed >= until - 0.001:
		_done = true
		paused.emit()


## Donne un ordre comme le joueur (le bouton de ce couloir).
func give(lane: String, order: String) -> bool:
	if not battle.give(lane, order):
		return false
	Settings.vibrate("toucher")
	_refresh()
	return true


func _lane(lane: String) -> VBoxContainer:
	var col := VBoxContainer.new()
	col.name = "Couloir_" + lane
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", int(UiTokens.size("espacement") * 0.3))
	var names: Dictionary = text("couloirs")
	var head := UiStyle.label(str(names.get(lane, lane)), "titre")
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(head)
	var gauge := _bar(UiTokens.color("OR"))
	gauge.fill_mode = ProgressBar.FILL_BOTTOM_TO_TOP
	gauge.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gauge.custom_minimum_size = Vector2(36, 60)
	gauge.max_value = float(SiegeBattle.data().get("fin", 100.0))
	col.add_child(gauge)
	gauges[lane] = gauge
	var state := UiStyle.label("", "legende")
	state.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(state)
	_states[lane] = state
	for order: String in (SiegeBattle.data().get("ordres", {}) as Dictionary):
		var spec: Dictionary = SiegeBattle.data().ordres[order]
		var b := UiStyle.button(str(spec.get("nom", order)), Vector2(0, UiTokens.size("cible_min") * 0.8))
		b.name = "%s_%s" % [lane, order]
		b.toggle_mode = true
		b.tooltip_text = str(spec.get("texte", ""))
		b.pressed.connect(give.bind(lane, order))
		col.add_child(b)
		order_buttons["%s:%s" % [lane, order]] = b
	return col


func _refresh() -> void:
	_clock.value = 100.0 * battle.elapsed / battle.duration()
	_time.text = str(text("temps")).format({"s": ceili(battle.duration() - battle.elapsed)})
	var top := float(SiegeBattle.data().get("fin", 100.0))
	for lane in SiegeBattle.lanes():
		(gauges[lane] as ProgressBar).value = float(battle.terrain[lane])
		var word := "avance"
		if battle.lost_lanes().has(lane):
			word = "perdu"
		elif float(battle.terrain[lane]) >= top:
			word = "murs"
		elif battle.is_tired(lane):
			word = "epuise"
		elif (SiegeBattle.data().ordres.get(battle.orders[lane], {}) as Dictionary).get("tient", false):
			word = "tient"
		(_states[lane] as Label).text = str(text(word))
		for key: String in order_buttons:
			if key.begins_with(lane + ":"):
				(order_buttons[key] as Button).set_pressed_no_signal(key == "%s:%s" % [lane, battle.orders[lane]])


func _bar(color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.add_theme_stylebox_override("fill", UiStyle.bar(color))
	bar.add_theme_stylebox_override("background", UiStyle.bar(UiTokens.color("NUIT_FORTE")))
	return bar
