class_name TeamScreen
extends Control
## Écran Équipe (bible UI/UX) : les quatre places en combat et la réserve, sur la pierre rouge
## du palais ; la fiche du compagnon choisi s'ouvre à droite. Toucher un compagnon puis un autre
## les échange ; toucher une place libre y met le compagnon choisi ([TeamModel.Picker]).
## Chaque changement est sauvegardé tout de suite. Une fois la Maîtrise ouverte par l'histoire
## (`deblocage.maitrise`), la fiche porte MAÎTRISE, qui ouvre [MasteryScreen] par-dessus.


const MASTERY_FLAG: String = "deblocage.maitrise"

var party: PartyState
## Drapeaux de la partie (Maîtrise ouverte, branches ouvertes).
var flags: Dictionary = {}
## Écran de la Maîtrise ouvert par-dessus (null sinon).
var mastery_screen: MasteryScreen
var picker: TeamModel.Picker
## Cartes affichées (id ou « libre_<zone>_<n> » → MemberCard), pour les tests et le bot.
var cards: Dictionary = {}
var hint: Label
var _active_row: HBoxContainer
var _reserve_row: HBoxContainer
var _sheet: VBoxContainer
var _shown: String = ""


static func create(game_party: PartyState, game_flags: Dictionary = {}) -> TeamScreen:
	var s := TeamScreen.new()
	s.name = "Equipe"
	s.party = game_party
	s.flags = game_flags
	s.picker = TeamModel.Picker.new(game_party)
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
	var place := StonePanel.screen_rect(view)
	frame.position = place.position
	frame.size = place.size
	add_child(frame)
	var pad := UiTokens.size("marge_interne")
	var body := HBoxContainer.new()
	body.set_anchors_preset(Control.PRESET_FULL_RECT)
	body.offset_left = pad * 2.0
	body.offset_right = -pad * 2.0
	body.offset_top = pad
	body.offset_bottom = -pad
	body.add_theme_constant_override("separation", int(pad * 2.0))
	frame.add_child(body)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.size_flags_stretch_ratio = 1.9
	column.add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	body.add_child(column)
	var title := UiStyle.label(KingdomMenuModel.entry_name("equipe").to_upper(), "titre", "titre_ecran")
	title.add_theme_font_override("font", UiStyle.spaced_title_font(6))
	column.add_child(title)
	column.add_child(_section(TeamModel.text("actifs")))
	_active_row = _row()
	column.add_child(_active_row)
	column.add_child(_section(TeamModel.text("reserve")))
	_reserve_row = _row()
	column.add_child(_reserve_row)
	hint = UiStyle.label(TeamModel.text("aide"), "legende")
	hint.name = "Aide"
	hint.add_theme_color_override("font_color", UiTokens.color("IVOIRE_DOUX"))
	column.add_child(hint)
	_sheet = VBoxContainer.new()
	_sheet.name = "Fiche"
	_sheet.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sheet.add_theme_constant_override("separation", int(UiTokens.size("espacement") * 0.5))
	body.add_child(_sheet)
	_shown = party.chief
	rebuild()


func _section(text: String) -> Control:
	return SettingsWidgets.section(text)


func _row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	return row


## Taille d'une carte : quatre de front dans la colonne de gauche.
func _card_size(reserve: bool) -> Vector2:
	var w := clampf((size.x - 900.0) / 4.0 - 20.0, 220.0, 300.0)
	return Vector2(w, w * 1.25) if not reserve else Vector2(w * 1.3, 140.0)


## Refait les cartes et la fiche depuis [member party].
func rebuild() -> void:
	for row in [_active_row, _reserve_row]:
		for child in row.get_children():
			row.remove_child(child)
			child.queue_free()
	cards.clear()
	for i in PartyState.active_max():
		var id: String = party.active[i] if i < party.active.size() else ""
		_add_card(_active_row, id, TeamModel.ACTIVE, i)
	for id in party.reserve:
		_add_card(_reserve_row, id, TeamModel.RESERVE, 0)
	_add_card(_reserve_row, "", TeamModel.RESERVE, party.reserve.size())
	_fill_sheet(_shown if party.has_member(_shown) else party.chief)


func _add_card(row: HBoxContainer, id: String, zone: String, index: int) -> void:
	var reserve := zone == TeamModel.RESERVE
	var card := MemberCard.create(TeamModel.card(party, id) if not id.is_empty() else {}, zone,
		_card_size(reserve), reserve and not id.is_empty())
	card.empty_text = TeamModel.text("place_libre" if zone == TeamModel.ACTIVE else "vers_reserve")
	if id.is_empty():
		card.name = "Libre_%s_%d" % [zone, index]
	card.chosen = not id.is_empty() and id == picker.chosen
	card.pressed.connect(_on_card)
	row.add_child(card)
	cards[id if not id.is_empty() else card.name] = card


func _on_card(card: MemberCard) -> void:
	var result := picker.touch(card.zone, card.member_id())
	hint.text = str(result.message)
	match str(result.action):
		"rien":
			return
		"choisir":
			Settings.vibrate("toucher")
			_shown = card.member_id()
			for c: MemberCard in cards.values():
				c.chosen = c == card
			_fill_sheet(_shown)
		"refus":
			Audio.play_sound("ui_erreur")
			_shake(card)
			rebuild()
		"lacher":
			rebuild()
		_:
			Audio.play_sound("ui_valider")
			Saves.save_now()
			rebuild()


func _shake(card: Control) -> void:
	var x := card.position.x
	var t := create_tween()
	for dx in [10.0, -8.0, 5.0, 0.0]:
		t.tween_property(card, "position:x", x + dx, 0.05)


func _fill_sheet(id: String) -> void:
	for child in _sheet.get_children():
		_sheet.remove_child(child)
		child.queue_free()
	if id.is_empty():
		return
	var card := TeamModel.card(party, id)
	var title := UiStyle.label(str(card.nom).to_upper(), "titre", "titre_ecran")
	title.add_theme_font_override("font", UiStyle.spaced_title_font(5))
	_sheet.add_child(title)
	var level := UiStyle.label(TeamModel.text("niveau", {"n": card.niveau}), "texte")
	level.add_theme_color_override("font_color", UiTokens.color("IVOIRE_DOUX"))
	_sheet.add_child(level)
	if UiStyle.palace():
		_sheet.add_child(PalaceDraw.rail_strip())
	else:
		var rule := ColorRect.new()
		rule.color = UiTokens.color("OR")
		rule.custom_minimum_size = Vector2(0, 2)
		_sheet.add_child(rule)
	for line: Array in TeamModel.sheet(party, id):
		var row := HBoxContainer.new()
		var key := UiStyle.label(str(line[0]), "texte")
		key.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		key.add_theme_color_override("font_color", UiTokens.color("IVOIRE_DOUX"))
		var value := UiStyle.label(str(line[1]), "texte")
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		value.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(key)
		row.add_child(value)
		_sheet.add_child(row)
	if bool(flags.get(MASTERY_FLAG, false)):
		var b := CampWidgets.action("%s · %s" % [TeamModel.text("maitrise_bouton"),
			MasteryView.new().points_line(party, id)], "BoutonMaitrise", open_mastery.bind(id))
		_sheet.add_child(b)


## Ouvre la Maîtrise de [param id] par-dessus l'écran ; la fiche se refait à la fermeture.
func open_mastery(id: String) -> void:
	if mastery_screen != null:
		return
	Audio.play_sound("ui_valider")
	mastery_screen = MasteryScreen.create(party, flags, id)
	mastery_screen.closed.connect(func() -> void:
		mastery_screen = null
		rebuild())
	add_child(mastery_screen)
