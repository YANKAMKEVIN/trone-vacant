class_name BattleHud
extends Control
## Interface de combat (bible UI/UX, « Combat », resserrée par le lot A1 « combat vu de près ») :
## ordre des tours en haut au centre, bandeau d'équipe en bas à gauche, plaques au-dessus des
## ennemis, frappe principale et grille secondaire, DÉFENDRE à part, bouton ‹ à droite des
## fiches. Moins d'un quart de l'écran : la scène reste aux personnages. Elle propose, le joueur touche, puis elle émet [signal decided].
## Toute la partie « que proposer » vient de [BattleMenu] (testée sans écran).

signal decided(action: BattleAction)

## Écart minimal entre deux plaques côte à côte, en px de référence [D] (lot A6).
const PLATE_GAP: float = PlateDock.GAP

var _reacting: bool = false
var practice: bool = false:
	set(value):
		practice = value
		if actions != null:
			_layout()
var battle: Battle
var menu: BattleMenu
var stage: BattleStage
var order_bar: TurnOrderBar
var actions: ActionPanel
var prompt: Label
var _cards: Dictionary = {}
var _plates: Dictionary = {}
var _card_column: HBoxContainer
var _plate_layer: Control
var _float_layer: Control
## Chiffres encore à l'écran par combattant : le suivant monte d'un cran, sans se superposer.
var _floats: Dictionary = {}
var _back: Button
var _banner: Label
var _actor: Combatant
var _speed: Button
var _hold: HoldCounter
## Choix en cours : { kind, id, mode, choices, picked }.
var _pending: Dictionary = {}


func setup(battle_: Battle, stage_: BattleStage) -> void:
	battle = battle_
	menu = BattleMenu.new(battle)
	stage = stage_
	mouse_filter = Control.MOUSE_FILTER_PASS
	# Manette : actions et cibles parcourues au focus ([PadNavigator], [method pad_allows]).
	PadNavigator.screen_root(self)
	set_meta(PadNavigator.RULES_META, BattlePadRules.new(self))
	_fit()
	get_viewport().size_changed.connect(_fit)
	_plate_layer = _layer()
	_float_layer = _layer()
	order_bar = TurnOrderBar.new()
	add_child(order_bar)
	prompt = UiStyle.label("", "bouton")
	prompt.add_theme_color_override("font_color", UiTokens.color("TURQUOISE"))
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(prompt)
	_card_column = HBoxContainer.new()
	_card_column.add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	add_child(_card_column)
	for c in battle.side_of(Combatant.ALLY, true):
		var card := TeamCard.new(c)
		card.gui_input.connect(_on_card_input.bind(c.uid))
		PadNavigator.target(card, _on_target.bind(c.uid))
		_cards[c.uid] = card
		card.visible = c.active
		_card_column.add_child(card)
	for c in battle.side_of(Combatant.ENEMY, true):
		var plate := EnemyPlate.new(c, battle.catalog)
		plate.visible = c.active
		plate.pressed.connect(_on_target.bind(c.uid))
		_plates[c.uid] = plate
		_plate_layer.add_child(plate)
	actions = ActionPanel.new()
	add_child(actions)
	actions.command_pressed.connect(_on_command)
	actions.entry_pressed.connect(func(e: Dictionary) -> void: _choose(e["kind"], e["id"]))
	actions.defend_pressed.connect(func() -> void: _emit(BattleAction.make("defendre", _actor.uid)))
	_back = UiStyle.button("‹")
	_back.pressed.connect(_on_back)
	_back.visible = false
	add_child(_back)
	_banner = UiStyle.label("", "titre", "combat_bandeau")
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.modulate.a = 0.0
	CombatUi.outlined(_banner)
	add_child(_banner)
	_hold = HoldCounter.attach(self, battle)
	_layout()
	actions.minimum_size_changed.connect(_layout)
	refresh()


## Bouton de vitesse des animations (×1 → ×1,5 → ×2), en haut à droite ; le choix est gardé.
func add_speed_toggle(settings: BattleSettings) -> void:
	_speed = UiStyle.button(_speed_text(settings.speed()))
	_speed.name = "Vitesse"
	_speed.pressed.connect(func() -> void:
		UiStyle.vibrate("toucher")
		stage.speed = settings.cycle_speed()
		_speed.text = _speed_text(stage.speed))
	add_child(_speed)
	_layout()


static func _speed_text(v: float) -> String:
	return "×" + (str(int(v)) if is_equal_approx(v, roundf(v)) else str(v).replace(".", ","))


## Met à jour la file, les cartes et les plaques.
func refresh() -> void:
	var current := battle.current.uid if battle.current != null else ""
	order_bar.show_order(battle, battle.turn_order(), current)
	if _hold != null:
		_hold.refresh()
	for c in battle.side_of(Combatant.ALLY, true):
		var card: TeamCard = _cards[c.uid]
		card.visible = c.active
		card.refresh(c, c.uid == current)
	for uid: String in _plates:
		var c := battle.find(uid)
		var plate: EnemyPlate = _plates[uid]
		plate.refresh(c, battle.known_weaknesses(c))
		plate.show_break(battle.momentum.ratio(c), battle.momentum.is_open(c), battle.momentum.enabled)
		preload("res://game/battle/tactical_readability.gd").refresh(battle, c, plate)
		plate.visible = plate.visible and c.active  # un renfort pas encore appelé reste caché


## Au tour de [param c] : les grandes actions s'ouvrent.
func ask(c: Combatant) -> void:
	_actor = c
	_pending = {}
	for plate: EnemyPlate in _plates.values():
		plate.set_selected(false)
		plate.show_preview(0.0, "")
	_back.visible = false
	prompt.text = ""
	stage.show_rings([])
	actions.visible = true
	actions.defend_allowed = not battle.is_locked("defendre")
	actions.show_commands(menu.commands(c))


func hide_actions() -> void:
	actions.visible = false
	_back.visible = false
	prompt.text = ""
	stage.show_rings([])


## Un chiffre qui monte au-dessus de [param uid] : IVOIRE, OR plus grand si critique, PV_HAUT
## pour un soin, IVOIRE_DOUX pour un mot.
func reaction(active: bool) -> void:
	_reacting = active
	_plate_layer.modulate.a = UiTokens.size("combat_plaque_dim") if active else 1.0
	order_bar.visible = not active and not practice
	_banner.visible = not active
	if _speed != null:
		_speed.visible = not active and not practice


func float_text(uid: String, text: String, kind: String = "degats") -> void:
	var l := UiStyle.label(text, "titre", "combat_chiffre")
	var colors := {"degats": "IVOIRE", "critique": "OR", "soin": "PV_HAUT", "mot": "IVOIRE_DOUX",
		"faiblesse": "OR"}
	l.add_theme_color_override("font_color", UiTokens.color(colors.get(kind, "IVOIRE")))
	l.add_theme_color_override("font_outline_color", UiTokens.color("NUIT_FORTE"))
	l.add_theme_constant_override("outline_size", int(UiTokens.size("combat_titre_contour")))
	if kind == "critique":
		l.add_theme_font_size_override("font_size", int(UiTokens.font_size("combat_chiffre") * 1.4))
	_float_layer.add_child(l)
	var at := float_anchor(stage.head_on_screen(uid, 0.6), l.get_combined_minimum_size(),
		_plate_rect(uid), int(_floats.get(uid, 0)))
	_floats[uid] = int(_floats.get(uid, 0)) + 1
	at.y = maxf(at.y, _plate_top())  # sous la file des tours : « PARFAIT ! » s'y cachait
	var occupied := _float_layer.get_children().filter(func(n: Node) -> bool: return n != l)
	at = BattleFloatLayout.separate(at, l.get_combined_minimum_size(), occupied, size.x)
	l.position = at
	var t := l.create_tween().set_parallel()
	t.tween_property(l, "position:y", at.y - 90, 0.8 / stage.speed)
	t.tween_property(l, "modulate:a", 0.0, 0.8 / stage.speed).set_delay(0.4 / stage.speed)
	t.chain().tween_callback(func() -> void:
		_floats[uid] = maxi(0, int(_floats.get(uid, 1)) - 1)
		l.queue_free())


## Coin d'un chiffre de taille [param size] voulu centré en [param head] : toujours au-dessus de
## la plaque [param plate] du combattant (vide sans plaque), et d'un cran plus haut par chiffre
## [param stacked] encore à l'écran. Calcul pur.
static func float_anchor(head: Vector2, size: Vector2, plate: Rect2, stacked: int) -> Vector2:
	var at := Vector2(head.x - size.x / 2.0, head.y - size.y)
	if plate.has_area():
		at.y = minf(at.y, plate.position.y - size.y - 4.0)
	at.y -= float(stacked) * (size.y + 2.0)
	return at


func _plate_rect(uid: String) -> Rect2:
	var plate: EnemyPlate = _plates.get(uid)
	return plate.card_rect() if plate != null and plate.visible else Rect2()


## Bandeau au centre (« Avantage », « Victoire »…), [param token] = sa couleur.
func banner(text: String, token: String = "OR", hold: float = -1.0) -> void:
	_banner.text = text
	_banner.add_theme_color_override("font_color", UiTokens.color(token))
	var fade := UiTokens.duration("panneau_max") / stage.speed
	var t := create_tween()
	t.tween_property(_banner, "modulate:a", 1.0, fade)
	t.tween_interval((hold if hold >= 0.0 else UiTokens.duration("bandeau")) / stage.speed)
	t.tween_property(_banner, "modulate:a", 0.0, fade)


func _process(_delta: float) -> void:
	PlateDock.place(stage, battle, _plates, Rect2(0, _plate_top(), size.x, size.y), _banner)


func _on_command(id: String) -> void:
	if id == "frapper":
		_choose("technique", _actor.strike_technique())
		return
	if id == "avancer":
		_emit(BattleAction.make("avancer", _actor.uid))
		return
	actions.show_list(menu.entries(_actor, id))
	_back.visible = true


func _choose(kind: String, id: String) -> void:
	var mode := menu.target_mode(_actor, kind, id)
	if mode == "aucune":
		var targets: Array[String] = [id] if kind == "changer" else []
		_emit(BattleAction.make(kind, _actor.uid, "" if kind == "changer" else id, targets))
		return
	var choices := menu.target_choices(_actor, kind, id)
	_pending = {"kind": kind, "id": id, "mode": mode, "choices": choices, "picked": []}
	actions.hide_all()
	_back.visible = true
	prompt.text = I18n.t("TOUCHE POUR VALIDER") if mode == "zone" else I18n.t("TOUCHE LA CIBLE")
	var proposed := _proposed(choices)
	if mode == "zone":
		stage.show_rings(choices)
	elif not proposed.is_empty():
		_propose(proposed)


func _on_target(uid: String) -> void:
	if _pending.is_empty() or not uid in _pending["choices"]:
		return
	UiStyle.vibrate("toucher")
	var picked: Array = _pending["picked"]
	match String(_pending["mode"]):
		"zone":
			_emit(_pending_action(_pending["choices"]))
		"deux":
			if picked.size() == 1 and picked[0] != uid:
				_emit(_pending_action([picked[0], uid]))
			else:
				_pending["picked"] = [uid]
				_propose(uid)
				prompt.text = I18n.t("TOUCHE UNE SECONDE CIBLE")
		_:
			if picked.size() == 1 and picked[0] == uid:
				_emit(_pending_action([uid]))
			else:
				_pending["picked"] = [uid]
				_propose(uid)


func _propose(uid: String) -> void:
	_pending["picked"] = [uid]
	stage.show_rings([uid] as Array[String])
	for other: String in _plates:
		(_plates[other] as EnemyPlate).set_selected(other == uid)
		(_plates[other] as EnemyPlate).show_preview(0.0, "")
	if _plates.has(uid) and _pending["kind"] == "technique":
		preload("res://game/battle/battle_target_preview.gd").show(
			menu, _actor, String(_pending["id"]), uid, _plates)


func _proposed(choices: Array[String]) -> String:
	var last: Dictionary = battle.last_choice.get(_actor.uid, {})
	var targets: Array = last.get("targets", [])
	if not targets.is_empty() and targets[0] in choices:
		return targets[0]
	return choices[0] if not choices.is_empty() else ""


func _pending_action(targets: Array) -> BattleAction:
	var typed: Array[String] = []
	typed.assign(targets)
	return BattleAction.make(_pending["kind"], _actor.uid, _pending["id"], typed)


func _emit(action: BattleAction) -> void:
	for plate: EnemyPlate in _plates.values():
		plate.set_selected(false)
		plate.show_preview(0.0, "")
	hide_actions()
	_pending = {}
	decided.emit(action)


func _on_back() -> void:
	UiStyle.vibrate("toucher")
	ask(_actor)


func _on_card_input(event: InputEvent, uid: String) -> void:
	if (event is InputEventScreenTouch and event.pressed) \
			or (event is InputEventMouseButton and event.pressed):
		_on_target(uid)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and _back.visible and _back.is_visible_in_tree():
		get_viewport().set_input_as_handled()
		_on_back()
		return
	if _pending.is_empty():
		return
	if (event is InputEventScreenTouch and event.pressed) \
			or (event is InputEventMouseButton and event.pressed):
		var uid := stage.pick(event.position)
		if not uid.is_empty():
			_on_target(uid)


func show_team(on: bool) -> void:
	_card_column.visible = on


func _layer() -> Control:
	var layer := Control.new()
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(layer)
	return layer


## Sous un CanvasLayer, les ancres ne suivent pas la fenêtre : on couvre l'écran visible.
func _fit() -> void:
	position = Vector2.ZERO
	size = get_viewport().get_visible_rect().size
	if actions != null:
		_layout()


## Les plaques restent sous la file des tours.
## Pendant une réaction, elles descendent sous les annonces de la défense (bogue de la PR 162 :
## « SAUTEZ ! » couvrait la plaque d'un garde).
func _plate_top() -> float:
	var top := UiTokens.size("pratique_plaque_y") if practice else \
		UiTokens.size("marge_ecran") * 0.4 + UiTokens.size("combat_medaillon_actif") + 8.0
	top = preload("res://game/battle/tactical_readability.gd").plate_top(battle, practice, top)
	return maxf(top, DefenseWindow.cue_bottom()) if _reacting else top


## Rectangles de l'interface à l'écran (critère du lot A1 : moins d'un quart de l'écran) : la
## file, le bandeau, les actions visibles ; le cadre doré du palais n'en est pas (décor).
func footprint() -> Array[Rect2]:
	var out: Array[Rect2] = [order_bar.get_global_rect(), _card_column.get_global_rect()]
	if actions.visible:
		for b: Control in actions.command_buttons() + [actions._defend]:
			if b.visible and not b.is_queued_for_deletion():
				out.append(b.get_global_rect())
	if _speed != null:
		out.append(_speed.get_global_rect())
	return out


func _layout() -> void:
	var m := UiTokens.size("marge_ecran")
	var band := _card_column.get_combined_minimum_size().y
	_card_column.position = Vector2(m, size.y - m * 0.5 - band)
	actions.dock(float(stage.get("actions_anchor")) if "actions_anchor" in stage else 1.0, m)
	SpearMenu2D.place(self, band, m)
	# La liste s'arrête sous la barre du haut (vitesse, ou bandeau d'entraînement).
	var top := UiTokens.size("pratique_bandeau") if practice else m * 0.4 + UiTokens.size("cible_min")
	actions.list_room = size.y + actions.offset_bottom - top - UiTokens.size("espacement")
	# À droite des fiches, en bas : au-dessus d'elles, il couvrait les pieds du second combattant.
	_back.position = Vector2(_card_column.position.x + _card_column.get_combined_minimum_size().x
		+ UiTokens.size("espacement"), size.y - m - _back.custom_minimum_size.y)
	order_bar.set_anchors_preset(Control.PRESET_CENTER_TOP)
	order_bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	order_bar.offset_top = m * 0.4
	order_bar.offset_left = 0
	order_bar.offset_right = 0
	prompt.size = Vector2(size.x, 60)
	prompt.position = Vector2(0, m * 0.4 + UiTokens.size("combat_medaillon_actif") + 12)
	if _hold != null:
		_hold.place_at(size.x, prompt.position.y + 56)
	if _speed != null:
		_speed.position = Vector2(size.x - m - _speed.custom_minimum_size.x, m * 0.4)
	_banner.size = Vector2(size.x, 120)
	_banner.position = Vector2(0, size.y * 0.38)
