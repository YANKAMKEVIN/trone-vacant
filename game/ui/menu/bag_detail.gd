class_name BagDetail
extends VBoxContainer
## Fiche d'un objet du Sac : icône gravée de sa sorte, nom, texte, effet, quantité, puis
## UTILISER (soins, sur un compagnon choisi dans la rangée qui s'ouvre) et JETER (deux touchers ;
## jamais un objet de l'histoire).

## Un objet a été utilisé ou jeté (la liste et la sauvegarde suivent).
signal changed

var state: GameState
var item_id: String = ""
## Commandes, pour les tests et le bot.
var use_button: Button
var discard_button: Button
var targets: HBoxContainer
var message: Label
var _confirm := TitleModel.Confirm.new()
var _pending: String = ""


func _init() -> void:
	add_theme_constant_override("separation", int(UiTokens.size("espacement") * 0.6))


## Montre la fiche de [param id] ("" = rien de choisi).
func show_item(game_state: GameState, id: String) -> void:
	state = game_state
	item_id = id
	_confirm.armed_at = -1.0
	for child in get_children():
		remove_child(child)
		child.queue_free()
	use_button = null
	discard_button = null
	targets = null
	if id.is_empty():
		_add_message()
		return
	var item := BagModel.item(id)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	var icon := Control.new()
	icon.custom_minimum_size = Vector2(72, 72)
	var kind := str(item.get("sorte", "tresor"))
	icon.draw.connect(func() -> void:
		icon.draw_arc(Vector2(36, 36), 34.0, 0, TAU, 48, UiTokens.color("OR"), 2.0, true)
		EngravedIcon.draw(icon, kind, Vector2(36, 36), 40.0, UiTokens.color("LAITON"), 2.5))
	head.add_child(icon)
	var title := UiStyle.label(str(item.nom).to_upper(), "titre", "titre_ecran")
	title.add_theme_font_override("font", UiStyle.spaced_title_font(4))
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	add_child(head)
	add_child(_rule())
	var body := UiStyle.label(str(item.get("texte", "")), "texte")
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(body)
	var effect := BagModel.effect_text(id)
	if not effect.is_empty():
		var e := UiStyle.label(effect, "texte")
		e.name = "Effet"
		e.add_theme_color_override("font_color", UiTokens.color("TURQUOISE"))
		add_child(e)
	var story := kind == BagModel.STORY
	var info := BagModel.text("garde") if story else BagModel.text("quantite",
		{"n": state.party.count(id), "max": PartyState.bag_max()})
	if not story and not BagModel.usable_outside(id):
		info += " · " + BagModel.text("en_combat")
	var line := UiStyle.label(info, "legende")
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.add_theme_color_override("font_color", UiTokens.color("IVOIRE_DOUX"))
	add_child(line)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(spacer)
	_add_message()
	if story:
		return
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	if BagModel.usable_outside(id):
		use_button = _action(BagModel.text("utiliser"), "Utiliser", _on_use)
		actions.add_child(use_button)
	discard_button = _action(BagModel.text("jeter"), "Jeter", _on_discard)
	actions.add_child(discard_button)
	add_child(actions)
	targets = HBoxContainer.new()
	targets.name = "Cibles"
	targets.visible = false
	targets.add_theme_constant_override("separation", int(UiTokens.size("espacement") * 0.5))
	add_child(targets)


func _add_message() -> void:
	message = UiStyle.label(_pending, "texte")
	message.name = "Message"
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.add_theme_color_override("font_color", UiTokens.color("OR"))
	add_child(message)
	_pending = ""


func _rule() -> Control:
	if UiStyle.palace():
		return PalaceDraw.rail_strip()
	var rule := ColorRect.new()
	rule.color = UiTokens.color("OR")
	rule.custom_minimum_size = Vector2(0, 2)
	return rule


func _action(text: String, node_name: String, on_press: Callable) -> Button:
	var b := UiStyle.button(text, Vector2(0, UiTokens.size("cible_min") * 0.8))
	b.name = node_name
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(on_press)
	return b


func _on_use() -> void:
	Settings.vibrate("toucher")
	if BagModel.heals_everyone(item_id):
		_apply("")
		return
	targets.visible = not targets.visible
	for child in targets.get_children():
		targets.remove_child(child)
		child.queue_free()
	message.text = BagModel.text("choisir") if targets.visible else ""
	if not targets.visible:
		return
	var party := state.party
	for id: String in party.active + party.reserve:
		var card := MemberCard.create(TeamModel.card(party, id), TeamModel.ACTIVE, Vector2(340, 136), true)
		card.pressed.connect(func(c: MemberCard) -> void: _apply(c.member_id()))
		targets.add_child(card)


func _apply(target: String) -> void:
	var result := BagModel.use(state.party, item_id, target)
	if not bool(result.ok):
		Audio.play_sound("ui_erreur")
		message.text = str(result.message)
		return
	Audio.play_sound("ui_valider")
	_pending = str(result.message)
	changed.emit()


func _on_discard() -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if not _confirm.touch(now, true):
		Settings.vibrate("toucher")
		discard_button.text = BagModel.text("jeter_confirmer")
		var button := discard_button
		get_tree().create_timer(_confirm.window_s, true).timeout.connect(func() -> void:
			if is_instance_valid(button) and not _confirm.is_armed(Time.get_ticks_msec() / 1000.0):
				button.text = BagModel.text("jeter"))
		return
	var name_ := str(BagModel.item(item_id).nom)
	if BagModel.discard(state.party, item_id):
		Audio.play_sound("ui_annuler")
		_pending = BagModel.text("jete", {"nom": name_})
		changed.emit()
