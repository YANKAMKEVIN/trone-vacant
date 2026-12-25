class_name EnemyPlate
extends Button
## Plaque fine au-dessus d'un ennemi (bible UI/UX) : nom, barre de vie, effets subis, faiblesses
## connues. Pendant le choix de la cible, elle se touche (cible ≥ 128 px avec le corps de
## l'ennemi) et montre l'aperçu : la part de vie que l'attaque devrait enlever et l'effet possible.

## Marge de toucher autour du fond (px) [D].
const GAP_TOUCH: float = 24.0

var airy: bool = false
var uid: String = ""
var _name: Label
## Faiblesses connues, sur leur ligne : à la suite du nom, elles le coupaient (« Léopard des brumes … »).
var _weak: Label
var _hp: GaugeBar
var _effects: EffectRow
var _hint: Label
var _break: GaugeBar
var _break_label: Label
var selected: bool = false
## Le fond ne couvre que le contenu, en bas de la plaque : la zone à toucher garde « cible_min »
## sans grand cadre vide au-dessus du nom (contrôle du Mac, lot 5 de la 2D).
var card: PanelContainer
var catalog: BattleCatalog
var _intent: Label


func _init(c: Combatant, catalog_: BattleCatalog = null, airy_: bool = false) -> void:
	airy = airy_
	catalog = catalog_
	uid = c.uid
	focus_mode = Control.FOCUS_NONE
	clip_contents = true
	custom_minimum_size = Vector2(UiTokens.size("combat_plaque_largeur"), UiTokens.size("cible_min"))
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		add_theme_stylebox_override(state, StyleBoxEmpty.new())
	card = PanelContainer.new()
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	card.grow_vertical = Control.GROW_DIRECTION_BEGIN
	card.add_theme_stylebox_override("panel", _surface(false))
	add_child(card)
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.alignment = BoxContainer.ALIGNMENT_END
	col.add_theme_constant_override("separation", 4)
	card.add_child(col)
	_hint = UiStyle.label("", "legende")
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_hint.hide()
	col.add_child(_hint)
	_name = UiStyle.label(c.display_name, "texte", "legende")
	_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CombatUi.readable(_name)
	col.add_child(_name)
	_weak = UiStyle.label("", "legende")
	_weak.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_weak.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_weak.add_theme_color_override("font_color", UiTokens.color("OR"))
	CombatUi.readable(_weak)
	_weak.hide()
	col.add_child(_weak)
	_hp = GaugeBar.new("vie")
	col.add_child(_hp)
	_break = GaugeBar.new("TURQUOISE")
	col.add_child(_break)
	_break_label = UiStyle.label("", "legende")
	_break_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_break_label)
	_effects = EffectRow.new()
	_effects.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(_effects)
	_intent = UiStyle.label("", "legende")
	for label in [_intent]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		# L'annonce passe à la ligne : coupée, on ne savait pas comment l'interrompre.
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		CombatUi.readable(label)
		col.add_child(label)
		label.hide()
	if airy:
		for label: Label in [_name, _weak, _hint, _break_label, _intent]:
			var tint := label.get_theme_color("font_color")
			CombatUi.airy_readable(label)
			CombatTextScrim.attach(label)
			label.add_theme_color_override("font_color", tint)
	refresh(c, [], false)


func refresh(c: Combatant, known_weaknesses: Array, animate: bool = true) -> void:
	_hp.set_ratio(c.hp_ratio(), animate)
	_effects.show_effects(c, catalog)
	var weak: Array[String] = []
	for e: String in known_weaknesses:
		weak.append(String((BattleCatalog.shared().imprints.get(e, {}) as Dictionary).get("nom",
			e.capitalize())))
	_name.text = c.display_name
	_weak.text = I18n.t("Faible : ") + ", ".join(weak)
	_weak.visible = not weak.is_empty()
	_fit()
	visible = c.is_up()


## Aperçu de la cible : part de vie enlevée et effet possible en mots ; "" pour l'effacer.
func show_preview(loss_ratio: float, words: String) -> void:
	_hp.set_preview(loss_ratio)
	_hint.text = words
	_hint.visible = not words.is_empty()  # vide, il laissait un blanc au-dessus du nom
	_hint.add_theme_color_override("font_color", UiTokens.color("TURQUOISE"))


func set_selected(on: bool) -> void:
	selected = on
	# Le choix se lit par le filet : les noms 3D gardent leur contraste sur le feuillage.
	modulate.a = 1.0 if airy or on else 0.85
	card.add_theme_stylebox_override("panel", _surface(on))


func show_break(value: float, opened: bool, shown: bool = true) -> void:
	_break.visible = shown
	_break_label.visible = shown
	_break.set_ratio(value, false)
	_break_label.text = BattleMomentum.text("ouverture" if opened else "desequilibre")
	_break_label.add_theme_color_override("font_color", UiTokens.color("TURQUOISE" if opened else "IVOIRE"))


func show_tactic(role: String, intent: String, danger: bool) -> void:
	if not role.is_empty():
		_name.text = role
	_intent.text = intent
	_intent.visible = not intent.is_empty()
	_intent.add_theme_color_override("font_color", UiTokens.color("BRAISE" if danger else "IVOIRE"))
	custom_minimum_size.y = UiTokens.size("combat_plaque_tactique_hauteur" if not role.is_empty()
		else "cible_min")
	_fit()


## Resserre la plaque : le nom et les faiblesses passent à la ligne au lieu d'être coupés.
func set_width(width: float) -> void:
	var narrow := width < UiTokens.size("combat_plaque_largeur") - 0.5
	for label: Label in [_name, _weak]:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if narrow else TextServer.AUTOWRAP_OFF
		label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING if narrow else TextServer.OVERRUN_TRIM_ELLIPSIS
	custom_minimum_size.x = width
	size.x = maxf(width, card.get_combined_minimum_size().x)


## Rectangle du fond visible, à l'écran (la zone transparente au-dessus n'en est pas).
func card_rect() -> Rect2:
	var height := card.get_combined_minimum_size().y
	return Rect2(position.x, position.y + size.y - height, size.x, height)


## Seul le fond (et un peu autour) se touche : deux plaques proches ne se volent pas le doigt ; le
## corps de l'ennemi se touche aussi ([method BattleStage.pick]).
func _has_point(point: Vector2) -> bool:
	return card.get_rect().grow(GAP_TOUCH).has_point(point)


## La zone à toucher garde « cible_min » et grandit si le contenu la dépasse.
func _fit() -> void:
	custom_minimum_size.y = maxf(custom_minimum_size.y, card.get_combined_minimum_size().y)


## Pose le fond des plaques [param ids] de [param plates] dans [param rects]. Celle que croise le bandeau
## du centre (« CONTRE-ATTAQUE ») s'efface le temps de le lire : les deux textes se mêlaient.
static func settle(plates: Dictionary, ids: Array[String], rects: Array[Rect2], banner: Label) -> void:
	var words := Rect2()
	if banner.visible and banner.modulate.a > 0.0 and not banner.text.is_empty():
		var wide := banner.get_theme_font("font").get_string_size(banner.text, HORIZONTAL_ALIGNMENT_LEFT, -1,
			banner.get_theme_font_size("font_size"))
		words = Rect2(banner.position + Vector2((banner.size.x - wide.x) * 0.5, 0), wide)
	for k in ids.size():
		var plate: EnemyPlate = plates[ids[k]]
		# Un nom passé à la ligne grandit la plaque : sans cela son haut était coupé.
		plate.size.y = maxf(plate.custom_minimum_size.y, rects[k].size.y)
		plate.position = rects[k].position - Vector2(0, plate.size.y - rects[k].size.y)
		plate.card.modulate.a = 0.0 if words.intersects(rects[k]) else 1.0


func _surface(on: bool) -> StyleBoxFlat:
	if not airy:
		return CombatUi.panel(on)
	var box := CombatUi.airy_panel(on)
	if not on:
		box.bg_color = UiTokens.color("COMBAT_AERE_PLAQUE")
	return box
