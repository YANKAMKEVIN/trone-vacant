class_name JourneyScreen
extends Control
## L'écran de la carte (dossier 11, chapitre 12 ; bible UI/UX) : la carte du royaume à gauche
## ([JourneyMap]), à droite la destination choisie et la liste des gens à retrouver ([Journey]).
## Ouvert du menu du royaume, il se lit seulement ; ouvert à la table du camp ([JourneyLayer]),
## PARTIR envoie l'équipe à la destination choisie.

signal destination_chosen(id: String)
signal back_requested

var flags: Dictionary
var here: String = ""
## Vrai quand PARTIR est offert (table de la carte, chapitre 12).
var can_travel: bool = false
var chosen: String = ""
var map: JourneyMap
var go: Button
var back: Button
## Lignes de la liste des quêtes (id → Label), pour les tests.
var quest_rows: Dictionary = {}
var _info: VBoxContainer
var _quests: VBoxContainer


static func create(game_state: GameState, travel: bool) -> JourneyScreen:
	var s := JourneyScreen.new()
	s.name = "Carte"
	s.flags = game_state.flags
	s.here = game_state.place
	s.can_travel = travel and Journey.travel_open(game_state.flags)
	return s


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
	var body := HBoxContainer.new()
	body.set_anchors_preset(Control.PRESET_FULL_RECT)
	body.offset_left = pad
	body.offset_right = -pad
	body.offset_top = pad
	body.offset_bottom = -pad
	body.add_theme_constant_override("separation", int(pad))
	frame.add_child(body)
	map = JourneyMap.new()
	map.name = "Plan"
	map.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map.size_flags_stretch_ratio = 1.6
	map.picked.connect(choose)
	body.add_child(map)
	var side := VBoxContainer.new()
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.add_theme_constant_override("separation", int(UiTokens.size("espacement") * 0.6))
	body.add_child(side)
	var title := UiStyle.label(KingdomMenuModel.entry_name("carte").to_upper(), "titre", "titre_ecran")
	title.add_theme_font_override("font", UiStyle.spaced_title_font(6))
	side.add_child(title)
	_info = VBoxContainer.new()
	_info.name = "Destination"
	_info.add_theme_constant_override("separation", int(UiTokens.size("espacement") * 0.4))
	side.add_child(_info)
	_quests = VBoxContainer.new()
	_quests.name = "Quetes"
	_quests.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side.add_child(_quests)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	side.add_child(buttons)
	back = UiStyle.button(Journey.text("retour"), Vector2(0, UiTokens.size("cible_min")))
	back.name = "Retour"
	back.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back.pressed.connect(func() -> void: back_requested.emit())
	buttons.add_child(back)
	go = UiStyle.button(Journey.text("partir"), Vector2(0, UiTokens.size("cible_min")))
	go.name = "Partir"
	go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	go.visible = can_travel
	go.pressed.connect(depart)
	buttons.add_child(go)
	chosen = _first_choice()
	_refresh()


## Première destination à proposer : une quête ouverte, sinon la première ouverte, sinon ici.
func _first_choice() -> String:
	var found := Journey.destinations(flags, here)
	for d in found:
		if d.ouverte and not str(d.quete).is_empty() and not d.faite:
			return str(d.id)
	for d in found:
		if d.ouverte:
			return str(d.id)
	return str(found[0].id) if not found.is_empty() else ""


func choose(id: String) -> void:
	Settings.vibrate("toucher")
	chosen = id
	_refresh()


## PARTIR : la destination choisie, si elle est ouverte.
func depart() -> void:
	if not can_travel:
		return
	for d in Journey.destinations(flags, here):
		if str(d.id) == chosen and bool(d.ouverte):
			Settings.vibrate("toucher")
			destination_chosen.emit(chosen)
			return


## Vrai si [param id] est une destination où l'on peut partir maintenant.
func can_go(id: String) -> bool:
	for d in Journey.destinations(flags, here):
		if str(d.id) == id:
			return can_travel and bool(d.ouverte)
	return false


func _refresh() -> void:
	var found := Journey.destinations(flags, here)
	map.set_destinations(found, chosen)
	_clear(_info)
	for d in found:
		if str(d.id) != chosen:
			continue
		_line(_info, str(d.nom), "titre", "IVOIRE").name = "Nom"
		_line(_info, str(d.texte), "texte", "IVOIRE_DOUX")
		if bool(d.ici):
			_line(_info, Journey.text("ici"), "legende", "LAITON")
		elif not bool(d.ouverte):
			_line(_info, str(d.raison), "legende", "BRAISE").name = "Raison"
	go.disabled = not can_go(chosen)
	_clear(_quests)
	quest_rows.clear()
	var list := Journey.quests(flags)
	if list.is_empty():
		return
	# Les quêtes de l'histoire, puis celles de la destination choisie ; les autres facultatives
	# tiennent en une ligne (lot 4b : jusqu'à vingt quêtes, l'écran du téléphone n'en tient pas tant).
	var here_quests: Array = []
	for d in found:
		if str(d.id) == chosen:
			here_quests = d.get("quetes", [])
	_line(_quests, Journey.text("titre_quetes").to_upper(), "legende", "LAITON")
	var left := 0
	var done := 0
	for q in list:
		if bool(q.facultative) and not str(q.id) in here_quests:
			if str(q.etat) == Journey.text("en_cours"):
				left += 1
			else:
				done += 1
			continue
		_quest_row(q)
	if left + done > 0:
		_line(_quests, Journey.text("autres_facultatives", {"reste": left, "faites": done}),
			"legende", "IVOIRE_DOUX").name = "Facultatives"


func _quest_row(q: Dictionary) -> void:
	var row := "%s · %s" % [q.nom, q.etat]
	if bool(q.facultative):
		row = "%s (%s) · %s" % [q.nom, Journey.text("facultative"), q.etat]
	var days := QuestDeadlines.days_left(flags, str(q.id))
	if days >= 0:
		row += " · " + (Journey.text("delai_1") if days == 1 else Journey.text("delai", {"jours": days}))
	var l := _line(_quests, row, "texte", "BRAISE" if days >= 0 and days <= 1 else "IVOIRE")
	l.name = "Quete_" + str(q.id)
	quest_rows[str(q.id)] = l


func _clear(box: Container) -> void:
	for child in box.get_children():
		box.remove_child(child)
		child.queue_free()


func _line(box: Container, text: String, kind: String, color: String) -> Label:
	var l := UiStyle.label(text, kind)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.add_theme_color_override("font_color", UiTokens.color(color))
	box.add_child(l)
	return l
